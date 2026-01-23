import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/verification_request_model.dart';
import '../services/verification_service.dart';

class VerificationState {
  final List<VerificationRequestModel> incomingRequests;
  final List<VerificationRequestModel> outgoingRequests;
  final bool isLoading;
  final String? error;

  VerificationState({
    required this.incomingRequests,
    required this.outgoingRequests,
    this.isLoading = false,
    this.error,
  });

  VerificationState copyWith({
    List<VerificationRequestModel>? incomingRequests,
    List<VerificationRequestModel>? outgoingRequests,
    bool? isLoading,
    String? error,
  }) {
    return VerificationState(
      incomingRequests: incomingRequests ?? this.incomingRequests,
      outgoingRequests: outgoingRequests ?? this.outgoingRequests,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class VerificationNotifier extends StateNotifier<VerificationState> {
  final VerificationService _verificationService = VerificationService();

  VerificationNotifier()
      : super(VerificationState(
          incomingRequests: [],
          outgoingRequests: [],
        )) {
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final incoming =
          await _verificationService.getVerificationRequests(type: 'incoming');
      final outgoing =
          await _verificationService.getVerificationRequests(type: 'outgoing');
      state = state.copyWith(
        incomingRequests: incoming,
        outgoingRequests: outgoing,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> approveRequest(String id, {String? remarks}) async {
    try {
      await _verificationService.updateVerificationRequest(id, 'approved',
          remarks: remarks);
      await fetchRequests();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> denyRequest(String id, {String? remarks}) async {
    try {
      await _verificationService.updateVerificationRequest(id, 'rejected',
          remarks: remarks);
      await fetchRequests();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> cancelOutgoingRequest(String id) async {
    try {
      await _verificationService.updateVerificationRequest(id, 'rejected');
      await fetchRequests();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateMessage(String id, String message) async {
    try {
      await _verificationService.updateMessage(id, message);
      await fetchRequests();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final verificationProvider =
    StateNotifierProvider<VerificationNotifier, VerificationState>(
  (ref) => VerificationNotifier(),
);
