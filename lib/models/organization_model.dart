class OrganizationModel {
  final String id;
  final String name;
  final String slug;
  final String type; // 'company' | 'institution'
  final String? logo;
  final String? coverImage;
  final String? tagline;
  final String? description;
  final String? website;
  final String? email;
  final String? location;
  final String kycStatus;
  final String creatorId;
  final DateTime createdAt;
  final String? industry;
  final String? phone;
  final int followersCount;
  final int membersCount;
  final int postsCount;

  OrganizationModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    this.logo,
    this.coverImage,
    this.tagline,
    this.description,
    this.website,
    this.email,
    this.location,
    required this.kycStatus,
    required this.creatorId,
    required this.createdAt,
    this.industry,
    this.phone,
    this.followersCount = 0,
    this.membersCount = 0,
    this.postsCount = 0, // ✅ add
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    return OrganizationModel(
      id: json['_id'] ?? (json['id'] ?? ''),
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      type: json['type'] ?? '',
      logo: json['logo'],
      coverImage: json['coverImage'],
      tagline: json['tagline'],
      description: json['description'],
      website: json['website'],
      email: json['email'],
      location: json['location'],
      kycStatus: json['kycStatus'] ?? 'pending',
      creatorId: json['creatorId'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      industry: json['industry'],
      phone: json['phone'],
      followersCount: json['followersCount'] ?? 0,
      membersCount: json['membersCount'] ?? 0,
      postsCount: json['postsCount'] ?? 0,

    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'slug': slug,
        'type': type,
        'logo': logo,
        'coverImage': coverImage,
        'tagline': tagline,
        'description': description,
        'website': website,
        'email': email,
        'location': location,
        'industry': industry,
        'phone': phone,
      };
}
