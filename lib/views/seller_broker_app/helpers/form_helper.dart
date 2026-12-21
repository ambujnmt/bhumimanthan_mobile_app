import 'dart:io';

import 'package:bhumi_manthan/services/image_compress_service.dart';

import '../../../utils/app_imports.dart';

/// The backend takes property and project images up to this size.
const maxUploadImageKb = 200;

/// Compresses picked images to at most [maxKb], behind a loader.
Future<List<PreparedImage>> prepareUploadImages(
  List<File> files, {
  int maxKb = maxUploadImageKb,
}) async {
  AppLoader.show(message: 'Preparing images...', canClose: false);
  final images = <PreparedImage>[];
  for (final file in files) {
    final image = await ImageCompressService.prepare(
      file,
      maxBytes: maxKb * 1024,
    );
    if (image != null) images.add(image);
  }
  await AppLoader.close();
  if (images.length < files.length) {
    AppToast.error('Some images could not be used. Try JPG, PNG or WEBP.');
  }
  return images;
}

/// Puts the field errors of a 422 response under their fields and returns
/// the message for the toast.
String showServerErrors(dynamic data, Map<String, RxString> errors) {
  final fieldErrors = data is Map ? data['errors'] : null;
  if (fieldErrors is! Map || fieldErrors.isEmpty) {
    return getErrorMessageFromRes(data);
  }
  String messageOf(dynamic value) =>
      value is List ? value.join(' ') : value.toString();

  fieldErrors.forEach((key, value) {
    // Laravel names array items like "gallery_images.0".
    errors['$key'.split('.').first]?.call(messageOf(value));
  });
  return messageOf(fieldErrors.values.first);
}

/// "24500000" becomes "₹2.45 Cr". Empty for a missing or zero price.
String shortPrice(String value) {
  final price = double.tryParse(value) ?? 0;
  if (price <= 0) return '';
  if (price >= 10000000) return '₹${(price / 10000000).toStringAsFixed(2)} Cr';
  if (price >= 100000) return '₹${(price / 100000).toStringAsFixed(2)} Lakh';
  return '₹${price.toStringAsFixed(0)}';
}

/// Scrolls to the form field with this key.
void scrollToField(GlobalKey? key) {
  final context = key?.currentContext;
  if (context == null) return;
  Scrollable.ensureVisible(
    context,
    duration: const Duration(milliseconds: 350),
    alignment: .1,
  );
}

/// The price text of a project, else its starting price.
String projectPrice(String label, String startingPrice) {
  if (label.isNotEmpty) return label;
  final price = shortPrice(startingPrice);
  return price.isEmpty ? 'Price on request' : '$price onwards';
}
