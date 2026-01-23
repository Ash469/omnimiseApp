class SocialLinks {
  final String? github;
  final String? linkedin;
  final String? twitter;
  final String? website;

  SocialLinks({
    this.github,
    this.linkedin,
    this.twitter,
    this.website,
  });

  factory SocialLinks.fromJson(Map<String, dynamic> json) {
    return SocialLinks(
      github: json['github'],
      linkedin: json['linkedin'],
      twitter: json['twitter'],
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'github': github,
      'linkedin': linkedin,
      'twitter': twitter,
      'website': website,
    };
  }
}

class UserModel {
  final String id;
  final String email;
  final String? firebaseUid;
  final String username;
  final String name;
  final String? avatarUrl;
  final String? publicPortfolioId;
  final String? defaultRoleId;
  final List<String> portfolioRoles;
  final SocialLinks? socialLinks;
  final DateTime createdAt;
  final int followersCount;
  final int followingCount;

  UserModel({
    required this.id,
    required this.email,
    this.firebaseUid,
    required this.username,
    required this.name,
    this.avatarUrl,
    this.publicPortfolioId,
    this.defaultRoleId,
    this.portfolioRoles = const ['General'],
    this.socialLinks,
    required this.createdAt,
    this.followersCount = 0,
    this.followingCount = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      firebaseUid: json['firebaseUid'],
      username: json['username'] ?? '',
      name:
          json['name'] ?? json['fullName'] ?? '', // Fallback for compatibility
      avatarUrl: json['avatarUrl'],
      publicPortfolioId: json['publicPortfolioId'],
      defaultRoleId: json['defaultRoleId'],
      portfolioRoles: json['portfolioRoles'] != null
          ? List<String>.from(json['portfolioRoles'])
          : ['General'],
      socialLinks: json['socialLinks'] != null
          ? SocialLinks.fromJson(json['socialLinks'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      followersCount: json['followersCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'email': email,
      'firebaseUid': firebaseUid,
      'username': username,
      'name': name,
      'avatarUrl': avatarUrl,
      'publicPortfolioId': publicPortfolioId,
      'defaultRoleId': defaultRoleId,
      'portfolioRoles': portfolioRoles,
      'socialLinks': socialLinks?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'followersCount': followersCount,
      'followingCount': followingCount,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? firebaseUid,
    String? username,
    String? name,
    String? avatarUrl,
    String? publicPortfolioId,
    String? defaultRoleId,
    List<String>? portfolioRoles,
    SocialLinks? socialLinks,
    DateTime? createdAt,
    int? followersCount,
    int? followingCount,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      username: username ?? this.username,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      publicPortfolioId: publicPortfolioId ?? this.publicPortfolioId,
      defaultRoleId: defaultRoleId ?? this.defaultRoleId,
      portfolioRoles: portfolioRoles ?? this.portfolioRoles,
      socialLinks: socialLinks ?? this.socialLinks,
      createdAt: createdAt ?? this.createdAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
    );
  }
}
