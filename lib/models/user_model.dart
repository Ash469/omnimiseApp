class UserModel {
  final String id;
  final String email;
  final String passwordHash;
  final String username;
  final String fullName;
  final String? avatarUrl;
  final String? bio;
  final String? title;
  final String? portfolioUrl;
  final String? publicPortfolioId;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.username,
    required this.fullName,
    this.avatarUrl,
    this.title,  // No longer required
    this.bio,    // No longer required
    this.portfolioUrl,
    this.publicPortfolioId,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'],
      email: json['email'],
      passwordHash: json['passwordHash'],
      username: json['username'],
      title: json['title'],
      fullName: json['fullName'],
      bio: json['bio'],
      avatarUrl: json['avatarUrl'],
      portfolioUrl: json['portfolioUrl'],
      publicPortfolioId: json['publicPortfolioId'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'email': email,
      'passwordHash': passwordHash,
      'username': username,
      'bio': bio,
      'title': title,
      'fullName': fullName,
      'avatarUrl': avatarUrl,
      'portfolioUrl': portfolioUrl,
      'publicPortfolioId': publicPortfolioId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? passwordHash,
    String? username,
    String? fullName,
    String? bio,
    String? title,
    String? avatarUrl,
    String? portfolioUrl,
    String? publicPortfolioId,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      title: title ?? this.title,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      publicPortfolioId: publicPortfolioId ?? this.publicPortfolioId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}