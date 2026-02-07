class SkillModel {
  final String name;
  final String? mediaUrls;

  SkillModel({required this.name, this.mediaUrls});
}


class PublicationModel {
  final String title;
  final String description;
  final String? mediaUrls;

  PublicationModel({
    required this.title,
    required this.description,
    this.mediaUrls,
  });
}
