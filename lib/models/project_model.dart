class ProjectModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String? url; // Legacy - keep for backward compatibility
  final List<String> urls; // New: multiple URLs
  final List<String> skills;
  final bool currentlyWorking;
  final String? startMonth;
  final String? startYear;
  final String? endMonth;
  final String? endYear;
  final List<String> contributors;
  final String? associatedWith;
  final List<String> media;
  final String roleTag;
  final String verificationStatus;
  final bool isVisible;
  final String? image;
  final String projectType; // New field
  final String? customProjectType; // New field for "Other" option
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.url,
    this.urls = const [],
    this.skills = const [],
    this.currentlyWorking = false,
    this.startMonth,
    this.startYear,
    this.endMonth,
    this.endYear,
    this.contributors = const [],
    this.associatedWith,
    this.media = const [],
    this.roleTag = 'General',
    this.verificationStatus = 'unverified',
    this.isVisible = true,
    this.image,
    this.projectType = 'Personal',
    this.customProjectType,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      url: json['url'],
      urls: json['urls'] != null ? List<String>.from(json['urls']) : [],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      currentlyWorking: json['currentlyWorking'] ?? false,
      startMonth: json['startMonth'],
      startYear: json['startYear'],
      endMonth: json['endMonth'],
      endYear: json['endYear'],
      contributors: json['contributors'] != null
          ? List<String>.from(json['contributors'])
          : [],
      associatedWith: json['associatedWith'],
      media: json['media'] != null ? List<String>.from(json['media']) : [],
      roleTag: json['roleTag'] ?? 'General',
      verificationStatus: json['verificationStatus'] ?? 'unverified',
      isVisible: json['isVisible'] ?? true,
      image: json['image'],
      projectType: json['projectType'] ?? 'Personal',
      customProjectType: json['customProjectType'],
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
      'description': description,
      'url': url,
      'urls': urls,
      'skills': skills,
      'currentlyWorking': currentlyWorking,
      'startMonth': startMonth,
      'startYear': startYear,
      'endMonth': endMonth,
      'endYear': endYear,
      'contributors': contributors,
      'associatedWith': associatedWith,
      'media': media,
      'roleTag': roleTag,
      'verificationStatus': verificationStatus,
      'isVisible': isVisible,
      'image': image,
      'projectType': projectType,
      'customProjectType': customProjectType,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  ProjectModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? url,
    List<String>? urls,
    List<String>? skills,
    bool? currentlyWorking,
    String? startMonth,
    String? startYear,
    String? endMonth,
    String? endYear,
    List<String>? contributors,
    String? associatedWith,
    List<String>? media,
    String? roleTag,
    String? verificationStatus,
    bool? isVisible,
    String? image,
    String? projectType,
    String? customProjectType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      url: url ?? this.url,
      urls: urls ?? this.urls,
      skills: skills ?? this.skills,
      currentlyWorking: currentlyWorking ?? this.currentlyWorking,
      startMonth: startMonth ?? this.startMonth,
      startYear: startYear ?? this.startYear,
      endMonth: endMonth ?? this.endMonth,
      endYear: endYear ?? this.endYear,
      contributors: contributors ?? this.contributors,
      associatedWith: associatedWith ?? this.associatedWith,
      media: media ?? this.media,
      roleTag: roleTag ?? this.roleTag,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isVisible: isVisible ?? this.isVisible,
      image: image ?? this.image,
      projectType: projectType ?? this.projectType,
      customProjectType: customProjectType ?? this.customProjectType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}