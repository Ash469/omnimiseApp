enum ContactRequestStatus {
  pending,
  submitted,
  rejected,
}

class ContactRequestModel {
  final String id;
  final String requesterId;
  final String targetUserId;
  final ContactRequestStatus status;

  // Response details
  final String? whatsapp;
  final String? email;
  final String? phone;

  final DateTime createdAt;
  final String? requesterName;
  final String? requesterAvatar;

  ContactRequestModel({
    required this.id,
    required this.requesterId,
    required this.targetUserId,
    required this.status,
    this.whatsapp,
    this.email,
    this.phone,
    required this.createdAt,
    this.requesterName,
    this.requesterAvatar,
  });

  factory ContactRequestModel.fromJson(Map<String, dynamic> json) {
    final requesterObj = json['requesterId'];
    return ContactRequestModel(
      id: json['_id'] ?? '',
      requesterId:
          requesterObj is Map ? requesterObj['_id'] ?? '' : requesterObj ?? '',
      targetUserId: json['targetUserId'] is Map
          ? json['targetUserId']['_id']
          : json['targetUserId'],
      status: ContactRequestStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => ContactRequestStatus.pending,
      ),
      whatsapp: json['response']?['whatsapp'] ?? json['whatsapp'],
      email: json['response']?['email'] ?? json['email'],
      phone: json['response']?['phone'] ?? json['phone'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      requesterName: requesterObj is Map ? requesterObj['name'] : null,
      requesterAvatar: requesterObj is Map ? requesterObj['avatarUrl'] : null,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'requesterId': requesterId,
        'targetUserId': targetUserId,
        'status': status.toString().split('.').last,
        'whatsapp': whatsapp,
        'email': email,
        'phone': phone,
        'createdAt': createdAt.toIso8601String(),
      };
}
