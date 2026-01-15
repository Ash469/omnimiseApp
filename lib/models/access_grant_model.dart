class AccessGrantModel {
  final String id;
  final String vaultItemId;
  final String ownerId;
  final String requesterId;
  final String status; // pending | approved | expired
  final DateTime? expiresAt;

  AccessGrantModel({
    required this.id,
    required this.vaultItemId,
    required this.ownerId,
    required this.requesterId,
    required this.status,
    this.expiresAt,
  });

  factory AccessGrantModel.fromJson(Map<String, dynamic> json) {
    return AccessGrantModel(
      id: json['id'],
      vaultItemId: json['vault_item_id'],
      ownerId: json['owner_id'],
      requesterId: json['requester_id'],
      status: json['status'],
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vault_item_id': vaultItemId,
      'owner_id': ownerId,
      'requester_id': requesterId,
      'status': status,
      'expires_at': expiresAt?.toIso8601String(),
    };
  }
}
