class UserModel {
  final String id;
  final String email;
  final String passwordHash;
  final String username;
  final String fullName;
  final String? avatarUrl;
  final String? publicPortfolioId;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.username,
    required this.fullName,
    this.avatarUrl,
    this.publicPortfolioId,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'],
      email: json['email'],
      passwordHash: json['passwordHash'],
      username: json['username'],
      fullName: json['fullName'],
      avatarUrl: json['avatarUrl'],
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
      'fullName': fullName,
      'avatarUrl': avatarUrl,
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
    String? avatarUrl,
    String? publicPortfolioId,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      publicPortfolioId: publicPortfolioId ?? this.publicPortfolioId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}