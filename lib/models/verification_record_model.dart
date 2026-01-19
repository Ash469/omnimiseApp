enum RecordStatus {
  verified,
  revoked,
}

enum ClaimType {
  Experience,
  Education,
  Project,
}

class VerificationRecordModel {
  final String? id;
  final String? requestId;
  final String subjectId;
  final String? verifierId; // Organization ID
  final String? verifiedByUserId; // Human who approved
  final ClaimType claimType;
  final String claimId;
  final RecordStatus status;
  final DateTime issuedAt;
  final String? blockchainHash;

  VerificationRecordModel({
    this.id,
    this.requestId,
    required this.subjectId,
    this.verifierId,
    this.verifiedByUserId,
    required this.claimType,
    required this.claimId,
    required this.status,
    required this.issuedAt,
    this.blockchainHash,
  });

  factory VerificationRecordModel.fromJson(Map<String, dynamic> json) {
    return VerificationRecordModel(
      id: json['_id'],
      requestId: json['requestId'],
      subjectId: json['subjectId'] ?? '',
      verifierId: json['verifierId'],
      verifiedByUserId: json['verifiedByUserId'],
      claimType: ClaimType.values.firstWhere(
        (e) => e.toString().split('.').last == json['claimType'],
        orElse: () => ClaimType.Experience,
      ),
      claimId: json['claimId'] ?? '',
      status: RecordStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => RecordStatus.verified,
      ),
      issuedAt: json['issuedAt'] != null
          ? DateTime.parse(json['issuedAt'])
          : DateTime.now(),
      blockchainHash: json['blockchainHash'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      if (requestId != null) 'requestId': requestId,
      'subjectId': subjectId,
      'verifierId': verifierId,
      'verifiedByUserId': verifiedByUserId,
      'claimType': claimType.toString().split('.').last,
      'claimId': claimId,
      'status': status.toString().split('.').last,
      'issuedAt': issuedAt.toIso8601String(),
      'blockchainHash': blockchainHash,
    };
  }
}
