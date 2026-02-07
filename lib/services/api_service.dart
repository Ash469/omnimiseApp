import 'package:dio/dio.dart';
import '../models/achievement_model.dart';
import '../models/certification_model.dart';
import '../models/user_model.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../models/project_model.dart';
import '../models/portfolio_model.dart';
import '../models/verification_request_model.dart';
import 'achievement_service.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'certification_service.dart';
import 'user_service.dart';
import 'experience_service.dart';
import 'education_service.dart';
import 'project_service.dart';
import 'portfolio_service.dart';
import 'verification_service.dart';
import 'import_service.dart';

class ApiService {
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final ExperienceService _experienceService = ExperienceService();
  final AchievementService _achievementService = AchievementService();
  final CertificationService _certificationService = CertificationService();
  final EducationService _educationService = EducationService();
  final ProjectService _projectService = ProjectService();
  final PortfolioService _portfolioService = PortfolioService();
  final VerificationService _verificationService = VerificationService();
  final ImportService _importService = ImportService();

  // --- Health Check ---
  Future<bool> healthCheck() async {
    try {
      final response = await ApiClient().dio.get('health');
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
  Future<Map<String, dynamic>> syncFirebaseUser(
          Map<String, dynamic> userData) =>
      _authService.syncFirebaseUser(userData);

  Future<void> logout() => _authService.logout();

  Future<Map<String, dynamic>> register(
          String email, String password, String fullName, String username) =>
      _authService.register(email, password, fullName, username);

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) =>
      _authService.verifyOtp(email, otp);

  Future<Map<String, dynamic>> forgotPassword(String email) =>
      _authService.forgotPassword(email);

  Future<Map<String, dynamic>> resetPassword(String token, String password) =>
      _authService.resetPassword(token, password);

  // --- User Endpoints ---
  Future<UserModel> getMe() => _userService.getMe();

  Future<UserModel> updateMe(Map<String, dynamic> data) =>
      _userService.updateMe(data);

  Future<List<UserModel>> searchUsers(String query) =>
      _userService.searchUsers(query);

  Future<List<Map<String, dynamic>>> globalSearch(String query) =>
      _userService.globalSearch(query);

  Future<void> updateFCMToken(String token, String deviceType) =>
      _userService.updateFCMToken(token, deviceType);

  Future<void> deleteFCMToken(String token) =>
      _userService.deleteFCMToken(token);

  Future<String> uploadAvatar(dynamic file) => _userService.uploadAvatar(file);

  // --- Education Endpoints ---
  Future<List<EducationModel>> getEducations() =>
      _educationService.getEducations();

  Future<EducationModel> addEducation(Map<String, dynamic> data) =>
      _educationService.addEducation(data);

  Future<EducationModel> updateEducation(
          String id, Map<String, dynamic> data) =>
      _educationService.updateEducation(id, data);

  Future<void> deleteEducation(String id) =>
      _educationService.deleteEducation(id);

  // --- Experience Endpoints ---
  Future<List<ExperienceModel>> getExperiences() =>
      _experienceService.getExperiences();

  Future<ExperienceModel> addExperience(Map<String, dynamic> data) =>
      _experienceService.addExperience(data);

  Future<ExperienceModel> updateExperience(
          String id, Map<String, dynamic> data) =>
      _experienceService.updateExperience(id, data);

  Future<void> deleteExperience(String id) =>
      _experienceService.deleteExperience(id);

  // --- Achievement Endpoints ---
  Future<List<AchievementModel>> getAchievements() =>
      _achievementService.getAchievements();

  Future<AchievementModel> addAchievement(Map<String, dynamic> data) =>
      _achievementService.addAchievement(data);

  Future<AchievementModel> updateAchievement(
          String id, Map<String, dynamic> data) =>
      _achievementService.updateAchievement(id, data);

  Future<void> deleteAchievement(String id) =>
      _achievementService.deleteAchievement(id);

  // --- Certification Endpoints ---
  Future<List<CertificationModel>> getCertification() =>
      _certificationService.getCertifications();

  Future<CertificationModel> addCertification(Map<String, dynamic> data) =>
      _certificationService.addCertification(data);

  Future<CertificationModel> updateCertification(
      String id, Map<String, dynamic> data) =>
      _certificationService.updateCertification(id, data);

  Future<void> deleteCertification(String id) =>
      _certificationService.deleteCertification(id);

  // --- Project Endpoints ---
  Future<List<ProjectModel>> getProjects() => _projectService.getProjects();

  Future<ProjectModel> addProject(Map<String, dynamic> data) =>
      _projectService.addProject(data);

  Future<ProjectModel> updateProject(String id, Map<String, dynamic> data) =>
      _projectService.updateProject(id, data);

  Future<void> deleteProject(String id) => _projectService.deleteProject(id);

  // --- Portfolio Role Endpoints ---
  Future<List<PortfolioModel>> getPortfolioRoles() =>
      _portfolioService.getPortfolioRoles();

  Future<PortfolioModel> getPortfolioRole(String id) =>
      _portfolioService.getPortfolioRole(id);

  Future<PortfolioModel> createPortfolioRole(Map<String, dynamic> data) =>
      _portfolioService.createPortfolioRole(data);

  Future<PortfolioModel> updatePortfolioRole(
          String id, Map<String, dynamic> data) =>
      _portfolioService.updatePortfolioRole(id, data);

  Future<void> deletePortfolioRole(String id) =>
      _portfolioService.deletePortfolioRole(id);

  // --- Verification Endpoints ---
  Future<List<VerificationRequestModel>> getVerificationRequests() =>
      _verificationService.getVerificationRequests();

  Future<VerificationRequestModel> createVerificationRequest(
          Map<String, dynamic> data) =>
      _verificationService.createVerificationRequest(data);

  Future<Map<String, dynamic>> getVerificationProof(String itemId) =>
      _verificationService.getVerificationProof(itemId);

  // --- Import Endpoints ---
  Future<List<dynamic>> fetchGithubRepos() => _importService.fetchGithubRepos();

  Future<List<dynamic>> fetchDribbbleShots() =>
      _importService.fetchDribbbleShots();
}
