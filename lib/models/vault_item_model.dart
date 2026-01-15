class VaultItemModel {
  final String id;
  final String ownerId;
  final String title;
  final String fileUrl;
  final String category; // academic | government
  final DateTime createdAt;

  VaultItemModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.fileUrl,
    required this.category,
    required this.createdAt,
  });

  factory VaultItemModel.fromJson(Map<String, dynamic> json) {
    return VaultItemModel(
      id: json['id'],
      ownerId: json['owner_id'],
      title: json['title'],
      fileUrl: json['file_url'],
      category: json['category'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'file_url': fileUrl,
      'category': category,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
