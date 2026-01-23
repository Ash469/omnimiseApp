import 'organization_model.dart';
import 'user_model.dart';

class OrgMembershipModel {
  final String id;
  final String organizationId;
  final String userId;
  final UserModel? user; // For populated requests
  final String role; // 'super_admin' | 'admin' | 'verifier' | 'member'
  final String status;
  final DateTime joinedAt;
  final OrganizationModel? organization; // For populated requests
  final String? title;
  final String? createdBy;

  OrgMembershipModel({
    required this.id,
    required this.organizationId,
    required this.userId,
    this.user,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.organization,
    this.title,
    this.createdBy,
  });

  factory OrgMembershipModel.fromJson(Map<String, dynamic> json) {
    return OrgMembershipModel(
      id: json['_id'] ?? (json['id'] ?? ''),
      organizationId: json['organizationId'] is Map
          ? json['organizationId']['_id']
          : (json['organizationId'] ?? ''),
      userId: json['userId'] is Map
          ? json['userId']['_id']
          : (json['userId'] ?? ''),
      user: json['userId'] is Map ? UserModel.fromJson(json['userId']) : null,
      role: json['role'] ?? 'member',
      status: json['status'] ?? 'active',
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now()),
      organization: json['organizationId'] is Map
          ? OrganizationModel.fromJson(json['organizationId'])
          : null,
      title: json['title'],
      createdBy: json['createdBy'] is Map
          ? json['createdBy']['_id']
          : (json['createdBy'] ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'organizationId': organizationId,
      'userId': userId,
      'role': role,
      'status': status,
      'title': title,
    };
  }
}
