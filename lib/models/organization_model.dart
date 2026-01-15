class OrganizationModel {
  final String id;
  final String name;
  final String type; // college | company | school
  final String? logo;
  final String? email;
  final String kycStatus; // pending | verified
  final String? description;
  final String? website;
  final String? contact;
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
    required this.createdAt,
  });

  /// Convert JSON to Model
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
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  /// Convert Model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'logo': logo,
      'email': email,
      'kyc_status': kycStatus,
      'description': description,
      'website': website,
      'contact': contact,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
