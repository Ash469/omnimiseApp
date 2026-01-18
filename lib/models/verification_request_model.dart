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
  skill,
  certification,
}

class VerificationRequestModel {
  final String id;
  final String subjectId;
  final String predicateId;
  final VerificationStatus status;
  final ClaimType claimType;
  final String claimRefId;
  final Map<String, dynamic>? submittedFormDetails;
  final Map<String, dynamic>? supportingDocs;
  final DateTime requestedAt;
  final DateTime? verifiedAt;
  final String? verifiedBy;
  final String? requesterName;
  final String? companyName;
  final String? role;
  final String? dates;

  VerificationRequestModel({
    required this.id,
    required this.subjectId,
    required this.predicateId,
    required this.status,
    required this.claimType,
    required this.claimRefId,
    this.submittedFormDetails,
    this.supportingDocs,
    required this.requestedAt,
    this.verifiedAt,
    this.verifiedBy,
    this.requesterName,
    this.companyName,
    this.role,
    this.dates,
  });

  factory VerificationRequestModel.fromJson(Map<String, dynamic> json) {
    return VerificationRequestModel(
      id: json['_id'] ?? '',
      subjectId: json['subjetId'] ??
          '', // Match typical typo in provided schema or fix if backend fixed
      predicateId: json['predicateId'] ?? '',
      status: json['status'] != null
          ? VerificationStatus.values.firstWhere(
              (e) =>
                  e.toString().split('.').last ==
                  json['status'].toString().toLowerCase(),
              orElse: () => VerificationStatus.pending,
            )
          : VerificationStatus.pending,
      claimType: json['claimType'] != null
          ? ClaimType.values.firstWhere(
              (e) =>
                  e.toString().split('.').last ==
                  json['claimType'].toString().toLowerCase(),
              orElse: () => ClaimType.education, // Default or handle error
            )
          : ClaimType.education,
      claimRefId: json['clamRef_id'] ?? '',
      submittedFormDetails: json['submittedFormDetails'],
      supportingDocs: json['supportingDocs'],
      requestedAt: json['requestedAt'] != null
          ? DateTime.parse(json['requestedAt'])
          : DateTime.now(),
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.parse(json['verifiedAt'])
          : null,
      verifiedBy: json['verifiedBy'],
      requesterName: json['requesterName'],
      companyName: json['companyName'],
      role: json['role'],
      dates: json['dates'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'subjetId': subjectId,
      'predicateId': predicateId,
      'status': status.toString().split('.').last,
      'claimType': claimType.toString().split('.').last,
      'clamRef_id': claimRefId,
      'submittedFormDetails': submittedFormDetails,
      'supportingDocs': supportingDocs,
      'requestedAt': requestedAt.toIso8601String(),
      'verifiedAt': verifiedAt?.toIso8601String(),
      'verifiedBy': verifiedBy,
      'requesterName': requesterName,
      'companyName': companyName,
      'role': role,
      'dates': dates,

    };
  }
  String getTimeAgo() {
    final diff = DateTime.now().difference(requestedAt);
    if (diff.inDays > 7) return '${(diff.inDays / 7).floor()} week${diff.inDays > 14 ? 's' : ''} ago';
    if (diff.inDays > 0) return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    if (diff.inHours > 0) return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    return 'Just now';
  }
}
