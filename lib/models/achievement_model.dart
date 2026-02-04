class AchievementModel {
  final String id;
  final String userId;
  final String title;
  final String issuer;
  final String? issueMonth;
  final String? issueYear;
  final String? issueDate;
  final String? description;
  final String? url;
  final List<String> media;
  final String verificationStatus;
  final String? verificationId;
  final DateTime createdAt;

  AchievementModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.issuer,
    this.issueMonth,
    this.issueYear,
    this.issueDate,
    this.description,
    this.url,
    this.media = const [],
    this.verificationStatus = 'unverified',
    this.verificationId,
    required this.createdAt,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      issuer: json['issuer'] ?? '',
      issueMonth: json['issueMonth'],
      issueYear: json['issueYear'],
      issueDate: json['issueDate'],
      description: json['description'],
      url: json['url'],
      media: json['media'] != null ? List<String>.from(json['media']) : [],
      verificationStatus: json['verificationStatus'] ?? 'unverified',
      verificationId: json['verificationId']?.toString(),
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
      'issuer': issuer,
      'issueMonth': issueMonth,
      'issueYear': issueYear,
      'issueDate': issueDate,
      'description': description,
      'url': url,
      'media': media,
      'verificationStatus': verificationStatus,
      'verificationId': verificationId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  AchievementModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? issuer,
    String? issueMonth,
    String? issueYear,
    String? issueDate,
    String? description,
    String? url,
    List<String>? media,
    String? verificationStatus,
    String? verificationId,
    DateTime? createdAt,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      issuer: issuer ?? this.issuer,
      issueMonth: issueMonth ?? this.issueMonth,
      issueYear: issueYear ?? this.issueYear,
      issueDate: issueDate ?? this.issueDate,
      description: description ?? this.description,
      url: url ?? this.url,
      media: media ?? this.media,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationId: verificationId ?? this.verificationId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
