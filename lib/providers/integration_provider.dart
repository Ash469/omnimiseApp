// Integration Provider
// import '../data/dummy_data.dart'; // STOP USING DUMMY DATA
import '../models/integration_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final integrationListProvider =
    StateNotifierProvider<IntegrationListNotifier, List<IntegrationModel>>(
        (ref) {
  return IntegrationListNotifier();
});

class IntegrationListNotifier extends StateNotifier<List<IntegrationModel>> {
  IntegrationListNotifier()
      : super([
          IntegrationModel(
            id: '1',
            name: 'GitHub',
            description: 'Repositories, Contributions',
            icon: 'assets/icons/github.png',
            status: IntegrationStatus.connected,
            //connectedAt: DateTime.now().subtract(const Duration(days: 30)),
            lastSynced: DateTime.now(),
            syncData: {'repositories': 24, 'contributions': 1247},
          ),
          IntegrationModel(
            id: '2',
            name: 'LinkedIn',
            description: 'Profile, Connections',
            icon: 'assets/icons/linkedin.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: '3',
            name: 'Behance',
            description: 'Projects, Appreciation',
            icon: 'assets/icons/behance.png',
            status: IntegrationStatus.connected,
          //  connectedAt: DateTime.now().subtract(const Duration(days: 60)),
            lastSynced: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ]);

  void connectIntegration(String id) {
    state = [
      for (final i in state)
        if (i.id == id)
          i.copyWith(
            status: IntegrationStatus.connected,
            lastSynced: DateTime.now(),
          )
        else
          i,
    ];
  }

  void disconnectIntegration(String id) {
    state = [
      for (final i in state)
        if (i.id == id)
          i.copyWith(
            status: IntegrationStatus.disconnected,
            lastSynced: null,
          )
        else
          i,
    ];
  }

  void syncIntegration(String id) {
    state = [
      for (final i in state)
        if (i.id == id) i.copyWith(lastSynced: DateTime.now()) else i,
    ];
  }
}
