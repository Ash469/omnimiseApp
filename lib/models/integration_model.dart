enum IntegrationStatus {
  connected,
  disconnected,
}

class IntegrationModel {
  final String id;
  final String name;
  final String description;
  final String icon;
  final IntegrationStatus status;
  final DateTime? lastSynced;
  final Map<String, dynamic>? syncData;

  IntegrationModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.status,
    this.lastSynced,
    this.syncData,
  });

  factory IntegrationModel.fromJson(Map<String, dynamic> json) {
    return IntegrationModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      status: IntegrationStatus.values.firstWhere(
            (e) => e.toString() == 'IntegrationStatus.${json['status']}',
      ),
      lastSynced: json['lastSynced'] != null
          ? DateTime.parse(json['lastSynced'])
          : null,
      syncData: json['syncData'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'status': status.toString().split('.').last,
      'lastSynced': lastSynced?.toIso8601String(),
      'syncData': syncData,
    };
  }

  IntegrationModel copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    IntegrationStatus? status,
    DateTime? lastSynced,
    Map<String, dynamic>? syncData,
  }) {
    return IntegrationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      status: status ?? this.status,
      lastSynced: lastSynced ?? this.lastSynced,
      syncData: syncData ?? this.syncData,
    );
  }
}