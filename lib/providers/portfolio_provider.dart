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

  Future<void> addPortfolio(PortfolioModel portfolio) async {
    try {
      final newPort = await _api.createPortfolioRole(portfolio.toJson());
      state = [...state, newPort];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> setDefaultPortfolio(String portfolioId) async {
    //to do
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
}
