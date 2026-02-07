import 'package:omnimise/models/certification_model.dart';

import 'user_model.dart';
import 'experience_model.dart';
import 'project_model.dart';
import 'education_model.dart';
import 'achievement_model.dart';

class PublicProfileData {
  final UserModel user;
  final List<PortfolioRoleSimplified> allRoles;
  final PortfolioDetailedData portfolioData;

  PublicProfileData({
    required this.user,
    required this.allRoles,
    required this.portfolioData,
  });

  factory PublicProfileData.fromJson(Map<String, dynamic> json) {
    return PublicProfileData(
      user: UserModel.fromJson(json['user']),
      allRoles: (json['allRoles'] as List)
          .map((e) => PortfolioRoleSimplified.fromJson(e))
          .toList(),
      portfolioData: PortfolioDetailedData.fromJson(json['portfolioData']),
    );
  }
}

class PortfolioRoleSimplified {
  final String id;
  final String title;
  final String slug;
  final List<String> hiddenSocials;
  final List<String> activeCustomLinkIds;

  PortfolioRoleSimplified({
    required this.id,
    required this.title,
    required this.slug,
    this.hiddenSocials = const [],
    this.activeCustomLinkIds = const [],
  });

  factory PortfolioRoleSimplified.fromJson(Map<String, dynamic> json) {
    return PortfolioRoleSimplified(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      hiddenSocials: json['hiddenSocials'] != null
          ? List<String>.from(json['hiddenSocials'])
          : [],
      activeCustomLinkIds: json['activeCustomLinkIds'] != null
          ? List<String>.from(json['activeCustomLinkIds'])
          : [],
    );
  }
}

class PortfolioDetailedData {
  final String? roleTitle;
  final String? roleDescription;
  final List<ExperienceModel> experience;
  final List<EducationModel> education;
  final List<ProjectModel> projects;
  final List<AchievementModel> achievements;
  final List<CertificationModel> certifications;
  final Map<String, dynamic> stats;

  PortfolioDetailedData({
    this.roleTitle,
    this.roleDescription,
    required this.experience,
    required this.education,
    required this.projects,
    required this.achievements,
    required this.certifications,
    required this.stats,
  });

  factory PortfolioDetailedData.fromJson(Map<String, dynamic> json) {
    return PortfolioDetailedData(
      roleTitle: json['roleTitle'],
      roleDescription: json['roleDescription'],
      experience: (json['experience'] as List? ?? [])
          .map((e) => ExperienceModel.fromJson(e))
          .toList(),
      education: (json['education'] as List? ?? [])
          .map((e) => EducationModel.fromJson(e))
          .toList(),
      projects: (json['projects'] as List? ?? [])
          .map((e) => ProjectModel.fromJson(e))
          .toList(),
      achievements: (json['achievements'] as List? ?? [])
          .map((e) => AchievementModel.fromJson(e))
          .toList(),
      certifications: (json['certifications'] as List? ?? [])
          .map((e) => CertificationModel.fromJson(e))
          .toList(),
      stats: json['stats'] ?? {},
    );
  }
}
