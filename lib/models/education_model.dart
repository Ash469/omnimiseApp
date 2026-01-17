class EducationModel {
  final String id;
  final String userId;
  final String school;
  final String? degree;
  final String? fieldOfStudy;
  final String? grade;
  final String? startMonth;
  final String? startYear;
  final String? endMonth;
  final String? endYear;
  final String? activities;
  final String? description;
  final List<String> skills;
  final List<String> media;
  final String roleTag;
  final String verificationStatus;
  final bool isVisible;
  final String? logo;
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
    this.startYear,
    this.endMonth,
    this.endYear,
    this.activities,
    this.description,
    this.skills = const [],
    this.media = const [],
    this.roleTag = 'General',
    this.verificationStatus = 'unverified',
    this.isVisible = true,
    this.logo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EducationModel.fromJson(Map<String, dynamic> json) {
    return EducationModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      school: json['school'] ?? '',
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
      media: json['media'] != null ? List<String>.from(json['media']) : [],
      roleTag: json['roleTag'] ?? 'General',
      verificationStatus: json['verificationStatus'] ?? 'unverified',
      isVisible: json['isVisible'] ?? true,
      logo: json['logo'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'school': school,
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
      'media': media,
      'roleTag': roleTag,
      'verificationStatus': verificationStatus,
      'isVisible': isVisible,
      'logo': logo,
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
    String? startMonth,
    String? startYear,
    String? endMonth,
    String? endYear,
    String? activities,
    String? description,
    List<String>? skills,
    List<String>? media,
    String? roleTag,
    String? verificationStatus,
    bool? isVisible,
    String? logo,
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
      media: media ?? this.media,
      roleTag: roleTag ?? this.roleTag,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isVisible: isVisible ?? this.isVisible,
      logo: logo ?? this.logo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
