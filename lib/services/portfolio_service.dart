import 'package:dio/dio.dart';
import '../models/portfolio_model.dart';
import 'api_client.dart';

class PortfolioService {
  final Dio _dio = ApiClient().dio;

  Future<List<PortfolioModel>> getPortfolioRoles() async {
    try {
      final response = await _dio.get('portfolio-roles');
      print('getPortfolioRoles Response: ${response.data}'); // DEBUG LOG
      final List<dynamic> list =
          response.data is List ? response.data : response.data['roles'] ?? [];
      return list.map((e) => PortfolioModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<PortfolioModel> getPortfolioRole(String id) async {
    try {
      final response = await _dio.get('portfolio-roles/$id');
      return PortfolioModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<PortfolioModel> createPortfolioRole(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('portfolio-roles', data: data);
      return PortfolioModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<PortfolioModel> updatePortfolioRole(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('portfolio-roles/$id', data: data);
      return PortfolioModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePortfolioRole(String id) async {
    try {
      await _dio.delete('portfolio-roles/$id');
    } catch (e) {
      rethrow;
    }
  }
}
