class EducationModel {
  final String id;
  final String userId;
  final String school;
  final String? degree;
  final String? fieldOfStudy;
  final String? grade;
  final int? startMonth;
  final int startYear;
  final int? endMonth;
  final int? endYear;
  final String? activities;
  final String? description;
  final List<String> skills;
  final List<String>? mediaUrls;
  final bool notifyNetwork;
  final DateTime createdAt;
  final DateTime updatedAt;

  EducationModel({
    required this.id,
    required this.userId,
    required this.school,
    this.degree,
    this.fieldOfStudy,
    this.grade,
    this.startMonth,
    required this.startYear,
    this.endMonth,
    this.endYear,
    this.activities,
    this.description,
    this.skills = const [],
    this.mediaUrls,
    this.notifyNetwork = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EducationModel.fromJson(Map<String, dynamic> json) {
    return EducationModel(
      id: json['educationId'],
      userId: json['userId'],
      school: json['institution'],
      degree: json['degree'],
      fieldOfStudy: json['fieldOfStudy'],
      grade: json['grade'],
      startMonth: json['startMonth'],
      startYear: json['startYear'],
      endMonth: json['endMonth'],
      endYear: json['endYear'],
      activities: json['activities'],
      description: json['description'],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      mediaUrls: json['mediaUrls'] != null ? List<String>.from(json['mediaUrls']) : null,
      notifyNetwork: json['notifyNetwork'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'educationId': id,
      'userId': userId,
      'institution': school,
      'degree': degree,
      'fieldOfStudy': fieldOfStudy,
      'grade': grade,
      'startMonth': startMonth,
      'startYear': startYear,
      'endMonth': endMonth,
      'endYear': endYear,
      'activities': activities,
      'description': description,
      'skills': skills,
      'mediaUrls': mediaUrls,
      'notifyNetwork': notifyNetwork,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  EducationModel copyWith({
    String? id,
    String? userId,
    String? school,
    String? degree,
    String? fieldOfStudy,
    String? grade,
    int? startMonth,
    int? startYear,
    int? endMonth,
    int? endYear,
    String? activities,
    String? description,
    List<String>? skills,
    List<String>? mediaUrls,
    bool? notifyNetwork,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EducationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      school: school ?? this.school,
      degree: degree ?? this.degree,
      fieldOfStudy: fieldOfStudy ?? this.fieldOfStudy,
      grade: grade ?? this.grade,
      startMonth: startMonth ?? this.startMonth,
      startYear: startYear ?? this.startYear,
      endMonth: endMonth ?? this.endMonth,
      endYear: endYear ?? this.endYear,
      activities: activities ?? this.activities,
      description: description ?? this.description,
      skills: skills ?? this.skills,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      notifyNetwork: notifyNetwork ?? this.notifyNetwork,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}