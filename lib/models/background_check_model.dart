enum BackgroundCheckStatus {
  pending,
  submitted,
  rejected,
}

class BackgroundCheckRequestModel {
  final String id;
  final String requesterId;
  final String targetUserId;
  final String? experienceId; // Optional link to experience
  final BackgroundCheckStatus status;

  // Response details (HR/Manager info)
  final String? hrName;
  final String? hrEmail;
  final String? hrContact;
  final String? previousRole;
  final String? company;

  final DateTime createdAt;
  final String? requesterName;
  final String? requesterAvatar;

  BackgroundCheckRequestModel({
    required this.id,
    required this.requesterId,
    required this.targetUserId,
    this.experienceId,
    required this.status,
    this.hrName,
    this.hrEmail,
    this.hrContact,
    this.previousRole,
    this.company,
    required this.createdAt,
    this.requesterName,
    this.requesterAvatar,
  });

  factory BackgroundCheckRequestModel.fromJson(Map<String, dynamic> json) {
    final requesterObj = json['requesterId'];
    return BackgroundCheckRequestModel(
      id: json['_id'] ?? '',
      requesterId:
          requesterObj is Map ? requesterObj['_id'] ?? '' : requesterObj ?? '',
      targetUserId: json['targetUserId'] is Map
          ? json['targetUserId']['_id']
          : json['targetUserId'],
      experienceId: json['experienceId'] is Map
          ? json['experienceId']['_id']
          : json['experienceId'],
      status: BackgroundCheckStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => BackgroundCheckStatus.pending,
      ),
      hrName: json['response']?['hrName'] ?? json['hrName'],
      hrEmail: json['response']?['hrEmail'] ?? json['hrEmail'],
      hrContact: json['response']?['hrContact'] ?? json['hrContact'],
      previousRole: json['response']?['previousRole'] ??
          json['previousRole'] ??
          json['role'],
      company: json['response']?['company'] ?? json['company'],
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
        'experienceId': experienceId,
        'status': status.toString().split('.').last,
        'hrName': hrName,
        'hrEmail': hrEmail,
        'hrContact': hrContact,
        'previousRole': previousRole,
        'company': company,
        'createdAt': createdAt.toIso8601String(),
      };
}
