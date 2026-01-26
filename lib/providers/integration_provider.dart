import '../models/integration_model.dart';
import '../services/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final integrationListProvider =
    StateNotifierProvider<IntegrationListNotifier, List<IntegrationModel>>(
        (ref) {
  return IntegrationListNotifier();
});

class IntegrationListNotifier extends StateNotifier<List<IntegrationModel>> {
  final AuthService _authService = AuthService();

  IntegrationListNotifier()
      : super([
          IntegrationModel(
            id: 'github',
            name: 'GitHub',
            description: 'Repositories, Contributions',
            icon: 'assets/icons/github.png',
            status: IntegrationStatus.disconnected,
            //lastSynced: DateTime.now(),
            //syncData: {'repositories': 24, 'contributions': 1247},
          ),
          IntegrationModel(
            id: 'linkedin',
            name: 'LinkedIn',
            description: 'Profile, Connections',
            icon: 'assets/icons/linkedin.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'dribbble',
            name: 'Dribbble',
            description: 'Shots, Likes',
            icon: 'assets/icons/dribbble.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'leetcode',
            name: 'LeetCode',
            description: 'Problems, Contest Rating',
            icon: 'assets/icons/leetcode.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'codeforces',
            name: 'Codeforces',
            description: 'Contest Rating',
            icon: 'assets/icons/codeforces.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'hackerrank',
            name: 'HackerRank',
            description: 'Certifications',
            icon: 'assets/icons/hackerrank.png',
            status: IntegrationStatus.disconnected,
          ),
        ]);

  Future<void> connectIntegration(String id) async {
    try {
      // Call the auth service to handle the OAuth flow
      await _authService.connectProvider(id);

      // Update state to connected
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
    } catch (e) {
      print('Integration connection failed: $e');
      // Optionally handle error state
    }
  }

  void disconnectIntegration(String id) {
    state = [
      for (final i in state)
        if (i.id == id)
          i.copyWith(
            status: IntegrationStatus.disconnected,
            lastSynced: null,
            syncData: null,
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
