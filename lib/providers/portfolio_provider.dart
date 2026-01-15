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

  void updatePortfolio(PortfolioModel portfolio) {
    state = [
      for (final p in state)
        if (p.id == portfolio.id) portfolio else p,
    ];
  }

  void deletePortfolio(String id) {
    state = state.where((p) => p.id != id).toList();
  }
}


//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/portfolio_model.dart';
// import '../data/dummy_data.dart';
//
// final portfolioListProvider =
// NotifierProvider<PortfolioListNotifier, List<PortfolioModel>>(
//   PortfolioListNotifier.new,
// );
//
// class PortfolioListNotifier extends Notifier<List<PortfolioModel>> {
//   @override
//   List<PortfolioModel> build() {
//     return DummyData.portfolios;
//   }
//
//   void addPortfolio(PortfolioModel portfolio) {
//     state = [...state, portfolio];
//   }
//
//   void updatePortfolio(PortfolioModel portfolio) {
//     state = [
//       for (final p in state)
//         if (p.id == portfolio.id) portfolio else p,
//     ];
//   }
//
//   void deletePortfolio(String id) {
//     state = state.where((p) => p.id != id).toList();
//   }
// }
