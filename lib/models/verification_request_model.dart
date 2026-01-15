enum VerificationStatus {
  pending,
  approved,
  rejected,
  remarked,
}

enum ClaimType {
  education,
  experience,
  project,
}

enum VerificationMethod {
  adminPeer,
  instituteEmail,
  document,
  colleague,
  hrEmail,
}

class VerificationRequestModel {
  final String id;
  final String subjectId; // userId who wants verification
  final String predicateId; // organization or user id to whom request is going
  final VerificationStatus status;
  final ClaimType claimType;
  final String claimRefId; // education/project/experience object id
  final Map<String, dynamic> submittedFormDetails;
  final Map<String, dynamic>? supportingDocs;
  final VerificationMethod method;
  final DateTime requestedAt;

  VerificationRequestModel({
    required this.id,
    required this.subjectId,
    required this.predicateId,
    required this.status,
    required this.claimType,
    required this.claimRefId,
    required this.submittedFormDetails,
    this.supportingDocs,
    required this.method,
    required this.requestedAt,
  });

  factory VerificationRequestModel.fromJson(Map<String, dynamic> json) {
    return VerificationRequestModel(
      id: json['_id'],
      subjectId: json['subjectId'],
      predicateId: json['predicateId'],
      status: VerificationStatus.values.firstWhere(
            (e) => e.toString() == 'VerificationStatus.${json['status']}',
      ),
      claimType: ClaimType.values.firstWhere(
            (e) => e.toString() == 'ClaimType.${json['claimType']}',
      ),
      claimRefId: json['claimRef_id'],
      submittedFormDetails: json['submittedFormDetails'],
      supportingDocs: json['supportingDocs'],
      method: VerificationMethod.values.firstWhere(
            (e) => e.toString() == 'VerificationMethod.${json['method']}',
      ),
      requestedAt: DateTime.parse(json['requestedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'subjectId': subjectId,
      'predicateId': predicateId,
      'status': status.toString().split('.').last,
      'claimType': claimType.toString().split('.').last,
      'claimRef_id': claimRefId,
      'submittedFormDetails': submittedFormDetails,
      'supportingDocs': supportingDocs,
      'method': method.toString().split('.').last,
      'requestedAt': requestedAt.toIso8601String(),
    };
  }
}

class VerificationRecordModel {
  final String id;
  final String subjectId;
  final String predicateId;
  final VerificationStatus verifiedStatus;
  final ClaimType claimType;
  final String claimRefId;
  final String? verifiedBy; // member id if verified by org member
  final DateTime verifiedAt;

  VerificationRecordModel({
    required this.id,
    required this.subjectId,
    required this.predicateId,
    required this.verifiedStatus,
    required this.claimType,
    required this.claimRefId,
    this.verifiedBy,
    required this.verifiedAt,
  });

  factory VerificationRecordModel.fromJson(Map<String, dynamic> json) {
    return VerificationRecordModel(
      id: json['_id'],
      subjectId: json['subjectId'],
      predicateId: json['predicateId'],
      verifiedStatus: VerificationStatus.values.firstWhere(
            (e) => e.toString() == 'VerificationStatus.${json['verified_status']}',
      ),
      claimType: ClaimType.values.firstWhere(
            (e) => e.toString() == 'ClaimType.${json['claimType']}',
      ),
      claimRefId: json['claimRef_id'],
      verifiedBy: json['verified_by'],
      verifiedAt: DateTime.parse(json['verified_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'subjectId': subjectId,
      'predicateId': predicateId,
      'verified_status': verifiedStatus.toString().split('.').last,
      'claimType': claimType.toString().split('.').last,
      'claimRef_id': claimRefId,
      'verified_by': verifiedBy,
      'verified_at': verifiedAt.toIso8601String(),
    };
  }
}