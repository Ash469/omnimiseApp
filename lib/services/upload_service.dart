import 'dart:io';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'api_client.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

class UploadService {
  final Dio _dio = ApiClient().dio;

  /// Compress image to reduce file size
  Future<File?> compressImage(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = path.join(
        dir.path,
        '${DateTime.now().millisecondsSinceEpoch}_compressed.jpg',
      );

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70, // Adjust quality (0-100)
        minWidth: 1920, // Max width
        minHeight: 1920, // Max height
      );

      if (result != null) {
        final compressedFile = File(result.path);
        final fileSize = await compressedFile.length();
        debugPrint('Compressed file size: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB');
        return compressedFile;
      }
      return null;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return null;
    }
  }

  /// Crop image before uploading
  Future<File?> cropImage(File imageFile, BuildContext context) async {
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: const Color(0xFF7BC5BD),
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
          IOSUiSettings(
            title: 'Crop Image',
          ),
          WebUiSettings(
            context: context,
          ),
        ],
      );

      if (croppedFile == null) return null;
      return File(croppedFile.path);
    } catch (e) {
      debugPrint('Crop error: $e');
      return null;
    }
  }

  /// Upload file to server
  Future<String> uploadFile(File file) async {
    try {
      // Compress the image first
      final compressedFile = await compressImage(file);
      final fileToUpload = compressedFile ?? file;

      // Check file size
      final fileSize = await fileToUpload.length();
      final fileSizeMB = fileSize / 1024 / 1024;
      debugPrint('Uploading file size: ${fileSizeMB.toStringAsFixed(2)} MB');

      // If file is still too large (>10MB), show warning
      if (fileSizeMB > 10) {
        throw Exception('File size too large. Please select a smaller image.');
      }

      String fileName = fileToUpload.path.split('/').last;
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          fileToUpload.path,
          filename: fileName,
        ),
      });

      final response = await _dio.post('upload', data: formData);

      // Clean up compressed file if it was created
      if (compressedFile != null && compressedFile.path != file.path) {
        try {
          await compressedFile.delete();
        } catch (_) {}
      }

      return response.data['url'] ?? response.data['filePath'] ?? '';
    } catch (e) {
      debugPrint('Error uploading file: $e');
      rethrow;
    }
  }

  /// Complete flow: Crop then Upload
  Future<String?> cropAndUpload(
      File imageFile,
      BuildContext context,
      ) async {
    final croppedFile = await cropImage(imageFile, context);
    if (croppedFile == null) return null;

    final url = await uploadFile(croppedFile);

    try {
      await croppedFile.delete();
    } catch (_) {}

    return url;
  }
}





// import 'dart:io';
// import 'dart:ui';
// import 'package:dio/dio.dart';
// import 'package:image_cropper/image_cropper.dart';
// import 'package:path_provider/path_provider.dart';
// import 'api_client.dart';
// import 'package:flutter/material.dart';
//
// class UploadService {
//   final Dio _dio = ApiClient().dio;
//
//   /// Crop image before uploading
//   Future<File?> cropImage(File imageFile, BuildContext context) async {
//     try {
//       final croppedFile = await ImageCropper().cropImage(
//         sourcePath: imageFile.path,
//         compressFormat: ImageCompressFormat.jpg,
//         compressQuality: 90,
//         uiSettings: [
//           AndroidUiSettings(
//             toolbarTitle: 'Crop Image',
//             toolbarColor: const Color(0xFF7BC5BD),
//             toolbarWidgetColor: Colors.white,
//             initAspectRatio: CropAspectRatioPreset.original,
//             lockAspectRatio: false,
//           ),
//           IOSUiSettings(
//             title: 'Crop Image',
//           ),
//           WebUiSettings(
//             context: context,
//           ),
//         ],
//       );
//
//       if (croppedFile == null) return null;
//       return File(croppedFile.path);
//     } catch (e) {
//       debugPrint('Crop error: $e');
//       return null;
//     }
//   }
//
//   /// Upload file to server
//   Future<String> uploadFile(File file) async {
//     try {
//       String fileName = file.path.split('/').last;
//       FormData formData = FormData.fromMap({
//         "file": await MultipartFile.fromFile(file.path, filename: fileName),
//       });
//
//       final response = await _dio.post('upload', data: formData);
//       return response.data['url'] ?? response.data['filePath'] ?? '';
//     } catch (e) {
//       print('Error uploading file: $e');
//       rethrow;
//     }
//   }
//
//   /// Complete flow: Crop then Upload
//   Future<String?> cropAndUpload(
//       File imageFile,
//       BuildContext context,
//       ) async {
//     final croppedFile = await cropImage(imageFile, context);
//     if (croppedFile == null) return null;
//
//     final url = await uploadFile(croppedFile);
//
//     try {
//       await croppedFile.delete();
//     } catch (_) {}
//
//     return url;
//   }
// }