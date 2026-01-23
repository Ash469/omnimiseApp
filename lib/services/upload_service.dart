import 'dart:io';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'api_client.dart';
import 'package:flutter/material.dart';

class UploadService {
  final Dio _dio = ApiClient().dio;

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
      String fileName = file.path.split('/').last;
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      final response = await _dio.post('upload', data: formData);
      return response.data['url'] ?? response.data['filePath'] ?? '';
    } catch (e) {
      print('Error uploading file: $e');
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