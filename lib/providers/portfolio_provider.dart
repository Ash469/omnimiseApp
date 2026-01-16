import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/portfolio_model.dart';
import '../models/education_model.dart';
import '../models/experience_model.dart';
import '../models/project_model.dart';
import '../models/integration_model.dart';
import '../data/dummy_data.dart';

// Portfolio Provider
final portfolioListProvider = StateNotifierProvider<PortfolioListNotifier, List<PortfolioModel>>((ref) {
  return PortfolioListNotifier();
});

class PortfolioListNotifier extends StateNotifier<List<PortfolioModel>> {
  PortfolioListNotifier() : super(DummyData.portfolios);

  void addPortfolio(PortfolioModel portfolio) {
    state = [...state, portfolio];
  }

  void setDefaultPortfolio(String portfolioId) {
    state = [
      for (final portfolio in state)
        portfolio.copyWith(isDefault: portfolio.id == portfolioId)
    ];
  }

  void updatePortfolio(PortfolioModel updatedPortfolio) {
    state = [
      for (final portfolio in state)
        if (portfolio.id == updatedPortfolio.id) updatedPortfolio else portfolio
    ];
  }

  void deletePortfolio(String portfolioId) {
    state = state.where((portfolio) => portfolio.id != portfolioId).toList();
  }
}

