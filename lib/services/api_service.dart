import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../const/baseUrl.dart';
import '../models/user_model.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../models/project_model.dart';
import '../models/portfolio_model.dart';
import '../models/verification_request_model.dart';

class ApiService {
  late Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptor for Firebase ID token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Get Firebase ID token
        final user = _auth.currentUser;
        if (user != null) {
          try {
            final token = await user.getIdToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (e) {
            print('Error getting Firebase ID token: $e');
          }
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          // Handle token expiry - Firebase will auto-refresh
          // If still failing, user needs to re-authenticate
          await _auth.signOut();
        }
        return handler.next(e);
      },
    ));
  }

  // --- Health Check ---
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get('health');
      print('Health Check: ${response.statusCode} - ${response.data}');
      return response.statusCode == 200;
    } catch (e) {
      if (e is DioException) {
        print(
            'Health Check Error: ${e.response?.statusCode} - ${e.response?.data}');
      } else {
        print('Health Check Error: $e');
      }
      return false;
    }
  }

  // --- Auth Endpoints ---

  // Sync Firebase user with backend
  Future<Map<String, dynamic>> syncFirebaseUser(
      Map<String, dynamic> userData) async {
    try {
      final response = await _dio.post('auth/firebase/sync', data: userData);
      return response.data;
    } catch (e) {
      if (e is DioException) {
        print(
            'Firebase Sync Error: ${e.response?.statusCode} - ${e.response?.data}');
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    // No need to delete tokens, Firebase handles this
    // Just clear any local storage if needed
    await _storage.deleteAll();
  }

  // --- User Endpoints ---

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get('users/me');
      print('getMe Response: ${response.data}'); // DEBUG LOG
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel> updateMe(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('users/me', data: data);
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // --- Education Endpoints ---

  Future<List<EducationModel>> getEducations() async {
    try {
      final response = await _dio.get('users/me/education');
      print('getEducations Response: ${response.data}'); // DEBUG LOG
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['education'] ?? [];
      return list.map((e) => EducationModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<EducationModel> addEducation(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/education', data: data);
      return EducationModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<EducationModel> updateEducation(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('users/me/education/$id', data: data);
      return EducationModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteEducation(String id) async {
    try {
      await _dio.delete('users/me/education/$id');
    } catch (e) {
      rethrow;
    }
  }

  // --- Experience Endpoints ---

  Future<List<ExperienceModel>> getExperiences() async {
    try {
      final response = await _dio.get('users/me/experience');
      print('getExperiences Response: ${response.data}'); // DEBUG LOG
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['experience'] ?? [];
      return list.map((e) => ExperienceModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ExperienceModel> addExperience(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/experience', data: data);
      return ExperienceModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ExperienceModel> updateExperience(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('users/me/experience/$id', data: data);
      return ExperienceModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteExperience(String id) async {
    try {
      await _dio.delete('users/me/experience/$id');
    } catch (e) {
      rethrow;
    }
  }

  // --- Project Endpoints ---

  Future<List<ProjectModel>> getProjects() async {
    try {
      final response = await _dio.get('users/me/projects');
      print('getProjects Response: ${response.data}'); // DEBUG LOG
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['projects'] ?? [];
      return list.map((e) => ProjectModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ProjectModel> addProject(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/projects', data: data);
      return ProjectModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ProjectModel> updateProject(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('users/me/projects/$id', data: data);
      return ProjectModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProject(String id) async {
    try {
      await _dio.delete('users/me/projects/$id');
    } catch (e) {
      rethrow;
    }
  }

  // --- Portfolio Role Endpoints ---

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

  // --- Verification Endpoints ---

  Future<List<VerificationRequestModel>> getVerificationRequests() async {
    try {
      final response = await _dio.get('verification-requests/me');
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['requests'] ?? [];
      return list.map((e) => VerificationRequestModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<VerificationRequestModel> createVerificationRequest(
      Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('verification-requests', data: data);
      return VerificationRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
