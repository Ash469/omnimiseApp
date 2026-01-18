import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/portfolio_model.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';

// Portfolio Provider
final portfolioListProvider =
    StateNotifierProvider<PortfolioListNotifier, List<PortfolioModel>>((ref) {
  final user = ref.watch(authProvider);
  final notifier = PortfolioListNotifier();
  if (user != null) {
    notifier.fetchPortfolios();
  }
  return notifier;
});

class PortfolioListNotifier extends StateNotifier<List<PortfolioModel>> {
  final ApiService _api = ApiService();

  PortfolioListNotifier() : super([]);

  Future<void> fetchPortfolios() async {
    try {
      final list = await _api.getPortfolioRoles();
      state = list;
    } catch (e) {
      // print('Error fetching portfolios: $e');
    }
  }

  Future<void> addPortfolio(String title,
      {String? description, String? slug}) async {
    try {
      final generatedSlug = slug?.replaceAll(' ', '-') ??
          title.toLowerCase().replaceAll(' ', '-');
      final newPort = await _api.createPortfolioRole({
        'title': title,
        'slug': generatedSlug,
        'description': description ?? '',
        'experienceIds': [],
        'educationIds': [],
        'projectIds': [],
      });
      state = [...state, newPort];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> setDefaultPortfolio(String portfolioId) async {
    try {
      await _api.updateMe({'defaultRoleId': portfolioId});
      // Optionally refresh user or just assume success if we want purely optimistic,
      // but refreshing user is safer to sync UI
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePortfolio(PortfolioModel updatedPortfolio) async {
    try {
      await _api.updatePortfolioRole(
          updatedPortfolio.id, updatedPortfolio.toJson());
      state = [
        for (final portfolio in state)
          if (portfolio.id == updatedPortfolio.id)
            updatedPortfolio
          else
            portfolio
      ];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePortfolio(String portfolioId) async {
    try {
      await _api.deletePortfolioRole(portfolioId);
      state = state.where((portfolio) => portfolio.id != portfolioId).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> toggleItemInPortfolio({
    required String portfolioId,
    required String itemId,
    required String type, // 'experience', 'education', 'project'
  }) async {
    try {
      final portfolioIndex = state.indexWhere((p) => p.id == portfolioId);
      if (portfolioIndex == -1) {
        print('Portfolio not found in state: $portfolioId');
        return;
      }

      final portfolio = state[portfolioIndex];
      List<String> newIds;

      String action;
      String payloadType;

      if (type == 'experience') {
        payloadType = 'experienceIds';
        newIds = List.from(portfolio.experienceIds);
        if (newIds.contains(itemId)) {
          newIds.remove(itemId);
          action = 'remove';
        } else {
          newIds.add(itemId);
          action = 'add';
        }
      } else if (type == 'education') {
        payloadType = 'educationIds';
        newIds = List.from(portfolio.educationIds);
        if (newIds.contains(itemId)) {
          newIds.remove(itemId);
          action = 'remove';
        } else {
          newIds.add(itemId);
          action = 'add';
        }
      } else if (type == 'project') {
        payloadType = 'projectIds';
        newIds = List.from(portfolio.projectIds);
        if (newIds.contains(itemId)) {
          newIds.remove(itemId);
          action = 'remove';
        } else {
          newIds.add(itemId);
          action = 'add';
        }
      } else {
        return;
      }

      // Optimistic update
      final updatedPortfolio = portfolio.copyWith(
        experienceIds: type == 'experience' ? newIds : null,
        educationIds: type == 'education' ? newIds : null,
        projectIds: type == 'project' ? newIds : null,
      );

      state = [
        for (final p in state)
          if (p.id == portfolioId) updatedPortfolio else p
      ];

      // API Call
      final patchData = {
        'action': action,
        'type': payloadType,
        'itemId': itemId,
      };

      print(
          'Sending PATCH request to update portfolio: $portfolioId with data: $patchData');
      try {
        await _api.updatePortfolioRole(portfolioId, patchData);
        print('PATCH success');
      } catch (e) {
        print('PATCH failed: $e');
        await fetchPortfolios();
        rethrow;
      }
    } catch (e) {
      // Revert on failure (reload from server)
      await fetchPortfolios();
      rethrow;
    }
  }
}
