class PostModel {
  final String id;
  final String imageUrl;
  final String caption;
  final int likes;
  final bool isLiked;

  PostModel({
    required this.id,
    required this.imageUrl,
    required this.caption,
    required this.likes,
    this.isLiked = false,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'],
      imageUrl: json['imageUrl'],
      caption: json['caption'],
      likes: json['likes'],
      isLiked: json['isLiked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'caption': caption,
      'likes': likes,
      'isLiked': isLiked,
    };
  }

  PostModel copyWith({
    String? id,
    String? imageUrl,
    String? caption,
    int? likes,
    bool? isLiked,
  }) {
    return PostModel(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      caption: caption ?? this.caption,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}