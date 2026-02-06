
import '../models/certification_model.dart';
import '../services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'portfolio_provider.dart';

final certificationListProvider =
StateNotifierProvider<CertificationListNotifier, List<CertificationModel>>((ref) {
  final user = ref.watch(authProvider);
  final notifier = CertificationListNotifier(ref);
  if (user != null) {
    notifier.fetchCertifications();
  }
  return notifier;
});

class CertificationListNotifier extends StateNotifier<List<CertificationModel>> {
  final ApiService _api = ApiService();
  final Ref ref;

  CertificationListNotifier(this.ref) : super([]);

  Future<void> fetchCertifications() async {
    try {
      final list = await _api.getCertification();
      state = list;
    } catch (e) {
      print('Error fetching Certification: $e');
    }
  }

  Future<CertificationModel> addCertification(CertificationModel certification) async {
    try {
      final newCer = await _api.addCertification(certification.toJson());
      state = [...state, newCer];
      ref.read(portfolioListProvider.notifier).fetchPortfolios();
      return newCer;
    } catch (e) {
      print('Error adding Certification: $e');
      rethrow;
    }
  }

  Future<void> updateCertification(CertificationModel updatedCertification) async {
    try {
      final newCer = await _api.updateCertification(
          updatedCertification.id, updatedCertification.toJson());
      state = [
        for (final cer in state)
          if (cer.id == newCer.id) newCer else cer
      ];
    } catch (e) {
      print('Error updating Certification: $e');
      rethrow;
    }
  }

  Future<void> deleteCertification(String certificationId) async {
    try {
      await _api.deleteCertification(certificationId);
      state = state.where((cer) => cer.id != certificationId).toList();
    } catch (e) {
      print('Error deleting Certification: $e');
      rethrow;
    }
  }
}
