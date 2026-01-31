import '../models/integration_model.dart';
import '../models/user_model.dart';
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
          IntegrationModel(
            id: 'facebook',
            name: 'Facebook',
            description: 'Profile',
            icon: 'assets/icons/facebook.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'behance',
            name: 'Behance',
            description: 'Projects',
            icon: 'assets/icons/behance.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'instagram',
            name: 'Instagram',
            description: 'Projects',
            icon: 'assets/icons/instagram.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'twitter',
            name: 'Twitter',
            description: 'Projects',
            icon: 'assets/icons/twitter.png',
            status: IntegrationStatus.disconnected,
          ),
          IntegrationModel(
            id: 'resume',
            name: 'Resume',
            description: 'Document',
            icon: 'assets/icons/resume.png',
            status: IntegrationStatus.disconnected,
          ),
        ]);

  // Add this new method
  void updateManualConnection(String id, String? url) {
    state = [
      for (final i in state)
        if (i.id == id)
          i.copyWith(
            status: (url != null && url.isNotEmpty)
                ? IntegrationStatus.connected
                : IntegrationStatus.disconnected,
            syncData:
                (url != null && url.isNotEmpty) ? {'manualUrl': url} : null,
            lastSynced: (url != null && url.isNotEmpty) ? DateTime.now() : null,
          )
        else
          i,
    ];
  }

  Future<void> connectIntegration(String id) async {
    try {
      await _authService.connectProvider(id);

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

  void syncWithUser(UserModel user) {
    state = [
      for (final i in state)
        i.copyWith(
          status: _isLinked(i.id, user)
              ? IntegrationStatus.connected
              : IntegrationStatus.disconnected,
        )
    ];
  }

  bool _isLinked(String providerId, UserModel user) {
    if (user.socialLinks == null) return false;
    final links = user.socialLinks!.toJson();
    final url = links[providerId.toLowerCase()];
    return url != null && (url as String).isNotEmpty;
  }
}
