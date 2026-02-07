class CustomLink {
  final String name;
  final String url;

  CustomLink({required this.name, required this.url});

  factory CustomLink.fromJson(Map<String, dynamic> json) {
    return CustomLink(
      name: json['name'] ?? '',
      url: json['url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'url': url,
    };
  }
}

class SocialLinks {
  final String? github;
  final String? linkedin;
  final String? twitter;
  final String? website;
  final String? dribbble;
  final String? leetcode;
  final String? codeforces;
  final String? hackerrank;
  final String? instagram;
  final String? facebook;
  final String? behance;
  final String? resume;
  SocialLinks({
    this.github,
    this.linkedin,
    this.twitter,
    this.website,
    this.dribbble,
    this.leetcode,
    this.codeforces,
    this.hackerrank,
    this.instagram,
    this.facebook,
    this.behance,
    this.resume,
  });

  factory SocialLinks.fromJson(Map<String, dynamic> json) {
    return SocialLinks(
      github: json['github'],
      linkedin: json['linkedin'],
      twitter: json['twitter'],
      website: json['website'],
      dribbble: json['dribbble'],
      leetcode: json['leetcode'],
      codeforces: json['codeforces'],
      hackerrank: json['hackerrank'],
      instagram: json['instagram'],
      facebook: json['facebook'],
      behance: json['behance'],
      resume: json['resume'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'github': github,
      'linkedin': linkedin,
      'twitter': twitter,
      'website': website,
      'dribbble': dribbble,
      'leetcode': leetcode,
      'codeforces': codeforces,
      'hackerrank': hackerrank,
      'instagram': instagram,
      'facebook': facebook,
      'behance': behance,
      'resume': resume,
    };
  }

  String? getFullUrl(String platform) {
    final handle = toJson()[platform.toLowerCase()] as String?;
    if (handle == null || handle.isEmpty) return null;
    // Case-insensitive check for URLs (handles http, Https, HTTP, etc.)
    if (handle.toLowerCase().startsWith('http')) return handle;

    switch (platform.toLowerCase()) {
      case 'github':
        return 'https://github.com/$handle';
      case 'linkedin':
        return 'https://linkedin.com/in/$handle';
      case 'twitter':
      case 'x':
        return 'https://x.com/$handle';
      case 'dribbble':
        return 'https://dribbble.com/$handle';
      case 'leetcode':
        return 'https://leetcode.com/$handle';
      case 'codeforces':
        return 'https://codeforces.com/profile/$handle';
      case 'hackerrank':
        return 'https://hackerrank.com/$handle';
      case 'instagram':
        return 'https://instagram.com/$handle';
      case 'facebook':
        return 'https://facebook.com/$handle';
      case 'behance':
        return 'https://behance.com/$handle';
      case 'resume':
        return 'https://resume.com/$handle';
      default:
        return handle;
    }
  }

  String? getDisplayHandle(String platform) {
    String? url = toJson()[platform.toLowerCase()] as String?;
    if (url == null || url.isEmpty) return null;

    // Remove trailing slash if exists
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }

    // Get part after last slash
    final parts = url.split('/');
    if (parts.isEmpty) return url;

    String handle = parts.last;

    // For twitter/x, add @
    if (platform.toLowerCase() == 'twitter' || platform.toLowerCase() == 'x') {
      if (!handle.startsWith('@')) {
        handle = '@$handle';
      }
    }

    return handle;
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
  final List<CustomLink>? customLinks;
  final DateTime createdAt;
  final int followersCount;
  final int followingCount;
  final String? type; // 'user' or 'organization'
  final String? location;          // ✅ ADD THIS
  final List<String>? languages;   // ✅ ADD THIS
  final String? phoneNumber;
  final bool showResume;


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
    this.customLinks,
    required this.createdAt,
    this.followersCount = 0,
    this.followingCount = 0,
    this.type,
    this.location,        // ✅ ADD THIS
    this.languages,       // ✅ ADD THIS
    this.phoneNumber,
    this.showResume = true,

  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      firebaseUid: json['firebaseUid'],
      username: json['username'] ?? json['slug'] ?? '',
      name:
          json['name'] ?? json['fullName'] ?? '', // Fallback for compatibility
      avatarUrl: json['avatarUrl'] ?? json['logo'] ?? json['image'],
      publicPortfolioId: json['publicPortfolioId'],
      defaultRoleId: json['defaultRoleId'],
      portfolioRoles: json['portfolioRoles'] != null
          ? List<String>.from(json['portfolioRoles'])
          : ['General'],
      socialLinks: json['socialLinks'] != null
          ? SocialLinks.fromJson(json['socialLinks'])
          : null,
      customLinks: json['customLinks'] != null
          ? (json['customLinks'] as List)
              .map((i) => CustomLink.fromJson(i))
              .toList()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      followersCount: json['followersCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
      type: json['onModel'] == 'Organization'
          ? 'organization'
          : (json['type'] ?? json['userType'] ?? 'user'),
      location: json['location'],                              // ✅ ADD THIS
      languages: json['languages'] != null
          ? List<String>.from(json['languages'])
          : null,                                               // ✅ ADD THIS
      phoneNumber: json['mobile']?.toString(),
      showResume: json['showResume'] ?? true,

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
      'customLinks': customLinks?.map((i) => i.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'followersCount': followersCount,
      'followingCount': followingCount,
      'type': type,
      'location': location,         // ✅ ADD THIS
      'languages': languages,       // ✅ ADD THIS
      'mobile': phoneNumber,
      'showResume': showResume,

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
    List<CustomLink>? customLinks,
    DateTime? createdAt,
    int? followersCount,
    int? followingCount,
    String? location,               // ✅ ADD THIS
    List<String>? languages,        // ✅ ADD THIS
    String? phoneNumber,
    bool? showResume,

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
      customLinks: customLinks ?? this.customLinks,
      createdAt: createdAt ?? this.createdAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      type: type ?? this.type,
      location: location ?? this.location,          // ✅ ADD THIS
      languages: languages ?? this.languages,       // ✅ ADD THIS
      phoneNumber: phoneNumber ?? this.phoneNumber,
      showResume: showResume ?? this.showResume,

    );
  }
}
