import 'dart:io';

// import 'package:file_picker/file_picker.dart';
import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';

class FileServices {
  static final ImagePicker _picker = ImagePicker();

  /// PICK IMAGE FROM GALLERY
  static Future<File?> pickImageFromGallery({double? maxSize}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: maxSize,
        maxHeight: maxSize,
      );

      if (image == null) return null;

      return File(image.path);
    } catch (e) {
      return null;
    }
  }

  /// PICK MULTIPLE IMAGES FROM GALLERY
  static Future<List<File>> pickImagesFromGallery({double? maxSize}) async {
    try {
      final images = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: maxSize,
        maxHeight: maxSize,
      );

      return images.map((image) => File(image.path)).toList();
    } catch (e) {
      return [];
    }
  }

  /// PICK VIDEO FROM GALLERY
  static Future<File?> pickVideoFromGallery() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);

      if (video == null) return null;

      return File(video.path);
    } catch (e) {
      return null;
    }
  }

  /// PICK IMAGE FROM CAMERA
  static Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) return null;

      return File(image.path);
    } catch (e) {
      return null;
    }
  }

  /// PICK PDF
  static Future<File?> pickPdf() async {
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'PDF',
            extensions: ['pdf'],
            mimeTypes: ['application/pdf'],
            uniformTypeIdentifiers: ['com.adobe.pdf'],
          ),
        ],
      );

      if (file == null) return null;

      return File(file.path);
    } catch (e) {
      return null;
    }
  }

  /// PICK FILE
  // static Future<File?> pickFile() async {
  //   try {
  //     FilePickerResult? result = await FilePicker.pickFiles(
  //       allowMultiple: false,
  //     );

  //     if (result == null) return null;

  //     final path = result.files.single.path;

  //     if (path == null) return null;

  //     return File(path);
  //   } catch (e) {
  //     return null;
  //   }
  // }
}
