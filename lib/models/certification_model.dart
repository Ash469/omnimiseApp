class CertificationModel {
  final String id;
  final String userId;
  final String title;
  final String issuer;
  final String? issueMonth;
  final String? issueYear;
  final String? expirationMonth;
  final String? expirationYear;
  final bool doesNotExpire;
  final String? credentialId;
  final String? description;
  final String url;
  final List<String> media;
  final List<String> skills;
  final String verificationStatus;
  final DateTime createdAt;

  CertificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.issuer,
    this.issueMonth,
    this.issueYear,
    this.expirationMonth,
    this.expirationYear,
    this.doesNotExpire = false,
    this.credentialId,
    this.description,
    required this.url,
    this.media = const [],
    this.skills = const [],
    this.verificationStatus = 'unverified',
    required this.createdAt,
  });

  factory CertificationModel.fromJson(Map<String, dynamic> json) {
    return CertificationModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      issuer: json['issuer'] ?? '',
      issueMonth: json['issueMonth'],
      issueYear: json['issueYear'],
      expirationMonth: json['expirationMonth'],
      expirationYear: json['expirationYear'],
      doesNotExpire: json['doesNotExpire'] ?? false,
      credentialId: json['credentialId'],
      description: json['description'],
      url: json['url'] ?? '',
      media: json['media'] != null ? List<String>.from(json['media']) : [],
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
      verificationStatus: json['verificationStatus'] ?? 'unverified',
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
      'expirationMonth': expirationMonth,
      'expirationYear': expirationYear,
      'doesNotExpire': doesNotExpire,
      'credentialId': credentialId,
      'description': description,
      'url': url,
      'media': media,
      'skills': skills,
      'verificationStatus': verificationStatus,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  CertificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? issuer,
    String? issueMonth,
    String? issueYear,
    String? expirationMonth,
    String? expirationYear,
    bool? doesNotExpire,
    String? credentialId,
    String? description,
    String? url,
    List<String>? media,
    List<String>? skills,
    String? verificationStatus,
    DateTime? createdAt,
  }) {
    return CertificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      issuer: issuer ?? this.issuer,
      issueMonth: issueMonth ?? this.issueMonth,
      issueYear: issueYear ?? this.issueYear,
      expirationMonth: expirationMonth ?? this.expirationMonth,
      expirationYear: expirationYear ?? this.expirationYear,
      doesNotExpire: doesNotExpire ?? this.doesNotExpire,
      credentialId: credentialId ?? this.credentialId,
      description: description ?? this.description,
      url: url ?? this.url,
      media: media ?? this.media,
      skills: skills ?? this.skills,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
