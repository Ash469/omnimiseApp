class ConnectionStoryModel {
  final String platform;
  final String url;
  final String? iconPath; // Optional, if we want custom asset icons

  ConnectionStoryModel({
    required this.platform,
    required this.url,
    this.iconPath,
  });
}
