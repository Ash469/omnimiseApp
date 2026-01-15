class PortfolioModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final bool isDefault;
  final List<String> educationIds;
  final List<String> experienceIds;
  final List<String> projectIds;
  final int itemsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  PortfolioModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.isDefault = false,
    this.educationIds = const [],
    this.experienceIds = const [],
    this.projectIds = const [],
    required this.itemsCount,
    required this.createdAt,
    required this.updatedAt,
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

    return PortfolioModel(
      id: json['portfolioId'],
      userId: json['userId'],
      name: json['title'] ?? json['name'],
      description: json['description'],
      isDefault: json['isDefault'] ?? false,
      educationIds: educationIds,
      experienceIds: experienceIds,
      projectIds: projectIds,
      itemsCount: educationIds.length + experienceIds.length + projectIds.length,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'portfolioId': id,
      'userId': userId,
      'title': name,
      'description': description,
      'isDefault': isDefault,
      'educationIds': educationIds,
      'experienceIds': experienceIds,
      'projectIds': projectIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  PortfolioModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    bool? isDefault,
    List<String>? educationIds,
    List<String>? experienceIds,
    List<String>? projectIds,
    int? itemsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PortfolioModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      isDefault: isDefault ?? this.isDefault,
      educationIds: educationIds ?? this.educationIds,
      experienceIds: experienceIds ?? this.experienceIds,
      projectIds: projectIds ?? this.projectIds,
      itemsCount: itemsCount ?? this.itemsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}