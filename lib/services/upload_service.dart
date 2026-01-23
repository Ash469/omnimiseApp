import 'dart:io';
import 'package:dio/dio.dart';
import 'api_client.dart';

class UploadService {
  final Dio _dio = ApiClient().dio;

  Future<String> uploadFile(File file) async {
    try {
      String fileName = file.path.split('/').last;
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      final response = await _dio.post('upload', data: formData);
      // Backend usually returns the URL in a field like 'url' or 'filePath'
      return response.data['url'] ?? response.data['filePath'] ?? '';
    } catch (e) {
      print('Error uploading file: $e');
      rethrow;
    }
  }
}
