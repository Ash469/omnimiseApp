// ==================== FILE: lib/models/organization_model.dart ====================
class OrganizationModel {
  final String id;
  final String name;
  final String type;
  final String? logo;
  final String? email;
  final String kycStatus;
  final String? description;
  final String? website;
  final String? contact;
  final String? industry;
  final String? orgSize;
  final String? orgType;
  final String? tagline;
  final DateTime createdAt;

  OrganizationModel({
    required this.id,
    required this.name,
    required this.type,
    this.logo,
    this.email,
    required this.kycStatus,
    this.description,
    this.website,
    this.contact,
    this.industry,
    this.orgSize,
    this.orgType,
    this.tagline,
    required this.createdAt,
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    return OrganizationModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      logo: json['logo'],
      email: json['email'],
      kycStatus: json['kyc_status'] as String,
      description: json['description'],
      website: json['website'],
      contact: json['contact'],
      industry: json['industry'],
      orgSize: json['org_size'],
      orgType: json['org_type'],
      tagline: json['tagline'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'logo': logo,
    'email': email,
    'kyc_status': kycStatus,
    'description': description,
    'website': website,
    'contact': contact,
    'industry': industry,
    'org_size': orgSize,
    'org_type': orgType,
    'tagline': tagline,
    'created_at': createdAt.toIso8601String(),
  };
}





// class OrganizationModel {
//   final String id;
//   final String name;
//   final String type; // college | company | school
//   final String? logo;
//   final String? email;
//   final String kycStatus; // pending | verified
//   final String? description;
//   final String? website;
//   final String? contact;
//   final DateTime createdAt;
//
//   OrganizationModel({
//     required this.id,
//     required this.name,
//     required this.type,
//     this.logo,
//     this.email,
//     required this.kycStatus,
//     this.description,
//     this.website,
//     this.contact,
//     required this.createdAt,
//   });
//
//   /// Convert JSON to Model
//   factory OrganizationModel.fromJson(Map<String, dynamic> json) {
//     return OrganizationModel(
//       id: json['id'] as String,
//       name: json['name'] as String,
//       type: json['type'] as String,
//       logo: json['logo'],
//       email: json['email'],
//       kycStatus: json['kyc_status'] as String,
//       description: json['description'],
//       website: json['website'],
//       contact: json['contact'],
//       createdAt: DateTime.parse(json['created_at']),
//     );
//   }
//
//   /// Convert Model to JSON
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'type': type,
//       'logo': logo,
//       'email': email,
//       'kyc_status': kycStatus,
//       'description': description,
//       'website': website,
//       'contact': contact,
//       'created_at': createdAt.toIso8601String(),
//     };
//   }
// }
