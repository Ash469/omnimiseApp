
// Integration Provider
import '../data/dummy_data.dart';
import '../models/integration_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
final integrationListProvider = StateNotifierProvider<IntegrationListNotifier, List<IntegrationModel>>((ref) {
  return IntegrationListNotifier();
});

class IntegrationListNotifier extends StateNotifier<List<IntegrationModel>> {
  IntegrationListNotifier() : super(DummyData.integrations);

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
        if (i.id == id)
          i.copyWith(lastSynced: DateTime.now())
        else
          i,
    ];
  }
}



//
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/integration_model.dart';
// import '../data/dummy_data.dart';
//
// final integrationListProvider =
// NotifierProvider<IntegrationListNotifier, List<IntegrationModel>>(
//   IntegrationListNotifier.new,
// );
//
// class IntegrationListNotifier extends Notifier<List<IntegrationModel>> {
//   @override
//   List<IntegrationModel> build() {
//     return DummyData.integrations;
//   }
//
//   void connectIntegration(String id) {
//     state = [
//       for (final i in state)
//         if (i.id == id)
//           i.copyWith(
//             status: IntegrationStatus.connected,
//             lastSynced: DateTime.now(),
//           )
//         else
//           i,
//     ];
//   }
//
//   void disconnectIntegration(String id) {
//     state = [
//       for (final i in state)
//         if (i.id == id)
//           i.copyWith(
//             status: IntegrationStatus.disconnected,
//             lastSynced: null,
//           )
//         else
//           i,
//     ];
//   }
//
//   void syncIntegration(String id) {
//     state = [
//       for (final i in state)
//         if (i.id == id)
//           i.copyWith(lastSynced: DateTime.now())
//         else
//           i,
//     ];
//   }
// }
