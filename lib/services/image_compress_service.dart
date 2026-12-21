import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

class PreparedImage {
  final File file;

  /// Size of the picked picture, before any compression.
  final int width;
  final int height;

  const PreparedImage({
    required this.file,
    required this.width,
    required this.height,
  });
}

class ImageCompressService {
  static const _allowedExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

  /// Returns a JPG / PNG / WEBP file of at most [maxBytes], or null when the
  /// file is not a readable image.
  static Future<PreparedImage?> prepare(
    File file, {
    required int maxBytes,
  }) async {
    try {
      final result = await compute(_process, (
        bytes: await file.readAsBytes(),
        maxBytes: maxBytes,
        canKeep: _allowedExtensions.contains(
          p.extension(file.path).toLowerCase(),
        ),
      ));
      if (result == null) return null;

      var output = file;
      if (result.jpg != null) {
        final dir = await Directory.systemTemp.createTemp('property_img');
        output = File(
          p.join(dir.path, '${p.basenameWithoutExtension(file.path)}.jpg'),
        );
        await output.writeAsBytes(result.jpg!);
      }
      return PreparedImage(
        file: output,
        width: result.width,
        height: result.height,
      );
    } catch (e) {
      debugPrint('image compress error: $e');
      return null;
    }
  }
}

typedef _Job = ({Uint8List bytes, int maxBytes, bool canKeep});

/// `jpg` is null when the original file can be used as it is.
({Uint8List? jpg, int width, int height})? _process(_Job job) {
  final decoded = img.decodeImage(job.bytes);
  if (decoded == null) return null;

  var image = img.bakeOrientation(decoded);
  final width = image.width;
  final height = image.height;

  if (job.canKeep && job.bytes.length <= job.maxBytes) {
    return (jpg: null, width: width, height: height);
  }

  // JPG has no transparency, so put transparent pictures on white.
  if (image.hasAlpha) {
    final background = img.Image(width: width, height: height)
      ..clear(img.ColorRgb8(255, 255, 255));
    image = img.compositeImage(background, image);
  }

  while (true) {
    for (final quality in const [85, 75, 65, 55]) {
      final jpg = img.encodeJpg(image, quality: quality);
      if (jpg.length <= job.maxBytes) {
        return (jpg: jpg, width: width, height: height);
      }
    }
    if (image.width < 200 || image.height < 200) return null;
    image = img.copyResize(
      image,
      width: (image.width * 0.8).round(),
      interpolation: img.Interpolation.average,
    );
  }
}
