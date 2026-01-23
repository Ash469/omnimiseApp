class PostModel {
  final String id;
  final String content;
  final String? imageUrl;
  final String authorId;
  final String authorType; // 'User' or 'Organization'
  final int likes;
  final int comments;
  final DateTime createdAt;
  final String authorName;
  final String? authorAvatar;
  final String authorUsername;
  final String? authorSlug;
  final bool isLiked;

  PostModel({
    required this.id,
    required this.content,
    this.imageUrl,
    required this.authorId,
    required this.authorType,
    required this.likes,
    required this.comments,
    required this.createdAt,
    required this.authorName,
    required this.authorUsername,
    this.authorSlug,
    this.authorAvatar,
    this.isLiked = false,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final authorData = json['authorId'];
    String name = 'Unknown';
    String username = '';
    String? avatar;
    String? slug;
    String authorIdStr = '';

    if (authorData is Map<String, dynamic>) {
      authorIdStr = authorData['_id'] ?? '';
      name = authorData['name'] ?? 'Unknown';
      username = authorData['username'] ?? '';
      avatar = authorData['avatarUrl'] ?? authorData['logo'];
      slug = authorData['slug'];
    } else {
      authorIdStr = authorData?.toString() ?? '';
      name = json['authorName'] ?? 'Unknown';
      username = json['authorUsername'] ?? '';
      avatar = json['authorAvatar'];
      slug = json['authorSlug'];
    }

    return PostModel(
      id: json['_id'] ?? '',
      content: json['content'] ?? '',
      imageUrl: (json['media'] as List?)?.firstOrNull ?? json['imageUrl'],
      authorId: authorIdStr,
      authorType: json['authorType'] ?? 'User',
      likes: json['likesCount'] ??
          (json['likes'] is List
              ? (json['likes'] as List).length
              : (json['likes'] ?? 0)),
      comments: json['commentsCount'] ?? json['comments'] ?? 0,
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      authorName: name,
      authorUsername: username,
      authorAvatar: avatar,
      authorSlug: slug,
      isLiked: json['isLiked'] ?? false,
    );
  }
}
