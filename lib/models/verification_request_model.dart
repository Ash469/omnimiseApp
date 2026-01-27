enum VerificationStatus {
  pending,
  approved,
  rejected,
}

enum ItemType {
  experience,
  education,
  projects,
}

class VerificationRequestModel {
  final String id;
  final String requesterId;
  final String? verifierId;
  final String? verifierName;
  final String? verifierEmail;
  final String itemId;
  final ItemType itemType;
  final VerificationStatus status;
  final String message;
  final String? documentUrl;
  final String? organizationId;
  final DateTime createdAt;
  final Map<String, dynamic>? itemDetails;

  // UI helper fields from populated objects
  final String? requesterName;
  final String? requesterAvatar;
  final String? verifierNamePopulated;
  final String? verifierAvatar;

  VerificationRequestModel({
    required this.id,
    required this.requesterId,
    this.verifierId,
    this.verifierName,
    this.verifierEmail,
    required this.itemId,
    required this.itemType,
    required this.status,
    required this.message,
    this.documentUrl,
    this.organizationId,
    required this.createdAt,
    this.itemDetails,
    this.requesterName,
    this.requesterAvatar,
    this.verifierNamePopulated,
    this.verifierAvatar,
  });

  factory VerificationRequestModel.fromJson(Map<String, dynamic> json) {
    final requesterObj = json['requesterId'];
    final verifierObj = json['verifierId'];
    final orgObj = json['organizationId'];

    return VerificationRequestModel(
      id: json['_id'] ?? '',
      requesterId:
          requesterObj is Map ? requesterObj['_id'] ?? '' : requesterObj ?? '',
      verifierId: verifierObj is Map ? verifierObj['_id'] : verifierObj,
      verifierName: json['verifierName'],
      verifierEmail: json['verifierEmail'],
      itemId: json['itemId'] ?? '',
      itemType: ItemType.values.firstWhere(
        (e) => e.toString().split('.').last == json['itemType'],
        orElse: () => ItemType.projects,
      ),
      status: VerificationStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => VerificationStatus.pending,
      ),
      message: json['message'] ?? 'Please verify this item.',
      documentUrl: json['documentUrl'],
      organizationId: orgObj is Map ? orgObj['_id'] : orgObj,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      itemDetails: json['itemDetails'] ?? json['item'],
      requesterName: requesterObj is Map ? requesterObj['name'] : null,
      requesterAvatar: requesterObj is Map ? requesterObj['avatarUrl'] : null,
      verifierNamePopulated: verifierObj is Map ? verifierObj['name'] : null,
      verifierAvatar: verifierObj is Map ? verifierObj['avatarUrl'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'requesterId': requesterId,
      'verifierId': verifierId,
      'verifierName': verifierName,
      'verifierEmail': verifierEmail,
      'itemId': itemId,
      'itemType': itemType.toString().split('.').last,
      'status': status.toString().split('.').last,
      'message': message,
      'documentUrl': documentUrl,
      'organizationId': organizationId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String getTimeAgo() {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 7)
      return '${(diff.inDays / 7).floor()} week${(diff.inDays / 7).floor() > 1 ? 's' : ''} ago';
    if (diff.inDays > 0)
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    if (diff.inHours > 0)
      return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    if (diff.inMinutes > 0)
      return '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''} ago';
    return 'Just now';
  }

  String getDisplayTitle() {
    if (itemDetails == null)
      return itemType.toString().split('.').last.toUpperCase();
    switch (itemType) {
      case ItemType.experience:
        return itemDetails!['role'] ?? 'Experience';
      case ItemType.education:
        return itemDetails!['degree'] ?? 'Education';
      case ItemType.projects:
        return itemDetails!['title'] ?? 'Project';
    }
  }

  String getDisplaySubtitle() {
    if (itemDetails == null) return '';
    switch (itemType) {
      case ItemType.experience:
        return itemDetails!['company'] ?? '';
      case ItemType.education:
        return itemDetails!['school'] ?? '';
      case ItemType.projects:
        return itemDetails!['description'] ?? '';
    }
  }
}
