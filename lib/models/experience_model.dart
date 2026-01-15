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
  final EmploymentType? employmentType;
  final String company;
  final String? location;
  final LocationType? locationType;
  final bool isCurrentRole;
  final int? startMonth;
  final int startYear;
  final int? endMonth;
  final int? endYear;
  final String? description;
  final String? profileHeadline;
  final List<String> skills;
  final List<String>? mediaUrls;
  final bool notifyNetwork;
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
    this.isCurrentRole = false,
    this.startMonth,
    required this.startYear,
    this.endMonth,
    this.endYear,
    this.description,
    this.profileHeadline,
    this.skills = const [],
    this.mediaUrls,
    this.notifyNetwork = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    return ExperienceModel(
      id: json['experienceId'],
      userId: json['userId'],
      title: json['role'],
      employmentType: json['employmentType'] != null
          ? EmploymentType.values.firstWhere(
            (e) => e.toString() == 'EmploymentType.${json['employmentType']}',
        orElse: () => EmploymentType.fullTime,
      )
          : null,
      company: json['company'],
      location: json['location'],
      locationType: json['locationType'] != null
          ? LocationType.values.firstWhere(
            (e) => e.toString() == 'LocationType.${json['locationType']}',
        orElse: () => LocationType.onSite,
      )
          : null,
      isCurrentRole: json['isCurrentRole'] ?? false,
      startMonth: json['startMonth'],
      startYear: json['startYear'],
      endMonth: json['endMonth'],
      endYear: json['endYear'],
      description: json['description'],
      profileHeadline: json['profileHeadline'],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      mediaUrls: json['mediaUrls'] != null ? List<String>.from(json['mediaUrls']) : null,
      notifyNetwork: json['notifyNetwork'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'experienceId': id,
      'userId': userId,
      'role': title,
      'employmentType': employmentType?.toString().split('.').last,
      'company': company,
      'location': location,
      'locationType': locationType?.toString().split('.').last,
      'isCurrentRole': isCurrentRole,
      'startMonth': startMonth,
      'startYear': startYear,
      'endMonth': endMonth,
      'endYear': endYear,
      'description': description,
      'profileHeadline': profileHeadline,
      'skills': skills,
      'mediaUrls': mediaUrls,
      'notifyNetwork': notifyNetwork,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}