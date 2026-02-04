class PortfolioModel {
  final String id;
  final String userId;
  final String title;
  final String slug;
  final String? description;
  final List<String> educationIds;
  final List<String> experienceIds;
  final List<String> projectIds;
  final List<String> achievementIds;
  final List<String> certificationIds;
  final List<String> hiddenSocials;
  final List<String> activeCustomLinkIds;
  final DateTime createdAt;

  PortfolioModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.slug,
    this.description,
    this.educationIds = const [],
    this.experienceIds = const [],
    this.projectIds = const [],
    this.achievementIds = const [],
    this.certificationIds = const [],
    this.hiddenSocials = const [],
    this.activeCustomLinkIds = const [],
    required this.createdAt,
  });

  factory PortfolioModel.fromJson(Map<String, dynamic> json) {
    final educationIds = json['educationIds'] != null
        ? List<String>.from(json['educationIds'])
        : <String>[];
    final experienceIds = json['experienceIds'] != null
        ? List<String>.from(json['experienceIds'])
        : <String>[];
    final projectIds = json['projectIds'] != null
        ? List<String>.from(json['projectIds'])
        : <String>[];
    final achievementIds = json['achievementIds'] != null
        ? List<String>.from(json['achievementIds'])
        : <String>[];
    final certificationIds = json['certificationIds'] != null
        ? List<String>.from(json['certificationIds'])
        : <String>[];
    final hiddenSocials = json['hiddenSocials'] != null
        ? List<String>.from(json['hiddenSocials'])
        : <String>[];
    final activeCustomLinkIds = json['activeCustomLinkIds'] != null
        ? List<String>.from(json['activeCustomLinkIds'])
        : <String>[];

    return PortfolioModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      educationIds: educationIds,
      experienceIds: experienceIds,
      projectIds: projectIds,
      achievementIds: achievementIds,
      certificationIds: certificationIds,
      hiddenSocials: hiddenSocials,
      activeCustomLinkIds: activeCustomLinkIds,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'title': title,
      'slug': slug,
      'description': description,
      'educationIds': educationIds,
      'experienceIds': experienceIds,
      'projectIds': projectIds,
      'achievementIds': achievementIds,
      'certificationIds': certificationIds,
      'hiddenSocials': hiddenSocials,
      'activeCustomLinkIds': activeCustomLinkIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  PortfolioModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? slug,
    String? description,
    List<String>? educationIds,
    List<String>? experienceIds,
    List<String>? projectIds,
    List<String>? achievementIds,
    List<String>? certificationIds,
    List<String>? hiddenSocials,
    List<String>? activeCustomLinkIds,
    DateTime? createdAt,
  }) {
    return PortfolioModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      educationIds: educationIds ?? this.educationIds,
      experienceIds: experienceIds ?? this.experienceIds,
      projectIds: projectIds ?? this.projectIds,
      achievementIds: achievementIds ?? this.achievementIds,
      certificationIds: certificationIds ?? this.certificationIds,
      hiddenSocials: hiddenSocials ?? this.hiddenSocials,
      activeCustomLinkIds: activeCustomLinkIds ?? this.activeCustomLinkIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
