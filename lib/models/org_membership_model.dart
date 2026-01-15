class OrgMembershipModel {
  final String id;
  final String organizationId;
  final String userId;
  final String role; // admin | verifier | member
  final String createdBy;
  final DateTime createdAt;

  OrgMembershipModel({
    required this.id,
    required this.organizationId,
    required this.userId,
    required this.role,
    required this.createdBy,
    required this.createdAt,
  });

  factory OrgMembershipModel.fromJson(Map<String, dynamic> json) {
    return OrgMembershipModel(
      id: json['id'],
      organizationId: json['organization_id'],
      userId: json['user_id'],
      role: json['role'],
      createdBy: json['created_by'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'organization_id': organizationId,
      'user_id': userId,
      'role': role,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
