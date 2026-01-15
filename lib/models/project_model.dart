class ProjectModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? projectUrl;
  final List<String> techStack;
  final bool isCurrentlyWorking;
  final int? startMonth;
  final int? startYear;
  final int? endMonth;
  final int? endYear;
  final List<String> contributors;
  final String? associatedWith; // Company or education
  final List<String> skills;
  final List<String>? mediaUrls;
  final bool portfolioHighlight;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.projectUrl,
    this.techStack = const [],
    this.isCurrentlyWorking = false,
    this.startMonth,
    this.startYear,
    this.endMonth,
    this.endYear,
    this.contributors = const [],
    this.associatedWith,
    this.skills = const [],
    this.mediaUrls,
    this.portfolioHighlight = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['projectId'] ?? json['proj1'],
      userId: json['userId'],
      name: json['name'],
      description: json['description'],
      projectUrl: json['projectUrl'],
      techStack: json['techStack'] != null ? List<String>.from(json['techStack']) : [],
      isCurrentlyWorking: json['isCurrentlyWorking'] ?? false,
      startMonth: json['startMonth'],
      startYear: json['startYear'],
      endMonth: json['endMonth'],
      endYear: json['endYear'],
      contributors: json['contributors'] != null ? List<String>.from(json['contributors']) : [],
      associatedWith: json['associatedWith'],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      mediaUrls: json['mediaUrls'] != null ? List<String>.from(json['mediaUrls']) : null,
      portfolioHighlight: json['portfolioHighlight'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'projectId': id,
      'userId': userId,
      'name': name,
      'description': description,
      'projectUrl': projectUrl,
      'techStack': techStack,
      'isCurrentlyWorking': isCurrentlyWorking,
      'startMonth': startMonth,
      'startYear': startYear,
      'endMonth': endMonth,
      'endYear': endYear,
      'contributors': contributors,
      'associatedWith': associatedWith,
      'skills': skills,
      'mediaUrls': mediaUrls,
      'portfolioHighlight': portfolioHighlight,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}