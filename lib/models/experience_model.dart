enum EmploymentType {
  fullTime,
  partTime,
  selfEmployed,
  freelance,
  internship,
  trainee,
}

enum LocationType {
  onSite,
  hybrid,
  remote,
}

class ExperienceModel {
  final String id;
  final String userId;
  final String title;
  final String? employmentType;
  final String company;
  final String? location;
  final String? locationType;
  final bool currentlyWorking;
  final String? startMonth;
  final String? startYear;
  final String? endMonth;
  final String? endYear;
  final String? description;
  final List<String> skills;
  final List<String> media;
  final String roleTag;
  final String verificationStatus;
  final bool isVisible;
  final String? logo;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExperienceModel({
    required this.id,
    required this.userId,
    required this.title,
    this.employmentType,
    required this.company,
    this.location,
    this.locationType,
    this.currentlyWorking = false,
    this.startMonth,
    this.startYear,
    this.endMonth,
    this.endYear,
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

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    return ExperienceModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      employmentType: json['employmentType'],
      company: json['company'] ?? '',
      location: json['location'],
      locationType: json['locationType'],
      currentlyWorking: json['currentlyWorking'] ?? false,
      startMonth: json['startMonth'],
      startYear: json['startYear'],
      endMonth: json['endMonth'],
      endYear: json['endYear'],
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
      'title': title,
      'employmentType': employmentType,
      'company': company,
      'location': location,
      'locationType': locationType,
      'currentlyWorking': currentlyWorking,
      'startMonth': startMonth,
      'startYear': startYear,
      'endMonth': endMonth,
      'endYear': endYear,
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

  ExperienceModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? employmentType,
    String? company,
    String? location,
    String? locationType,
    bool? currentlyWorking,
    String? startMonth,
    String? startYear,
    String? endMonth,
    String? endYear,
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
    return ExperienceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      employmentType: employmentType ?? this.employmentType,
      company: company ?? this.company,
      location: location ?? this.location,
      locationType: locationType ?? this.locationType,
      currentlyWorking: currentlyWorking ?? this.currentlyWorking,
      startMonth: startMonth ?? this.startMonth,
      startYear: startYear ?? this.startYear,
      endMonth: endMonth ?? this.endMonth,
      endYear: endYear ?? this.endYear,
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
