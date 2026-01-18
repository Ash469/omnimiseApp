
// ==================== FILE: lib/providers/verification_provider.dart ====================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/verification_request_model.dart';

class VerificationState {
  final List<VerificationRequestModel> incomingRequests;
  final List<VerificationRequestModel> outgoingRequests;
  final bool isLoading;

  VerificationState({
    required this.incomingRequests,
    required this.outgoingRequests,
    this.isLoading = false,
  });

  VerificationState copyWith({
    List<VerificationRequestModel>? incomingRequests,
    List<VerificationRequestModel>? outgoingRequests,
    bool? isLoading,
  }) {
    return VerificationState(
      incomingRequests: incomingRequests ?? this.incomingRequests,
      outgoingRequests: outgoingRequests ?? this.outgoingRequests,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class VerificationNotifier extends StateNotifier<VerificationState> {
  VerificationNotifier() : super(VerificationState(
    incomingRequests: _mockIncoming,
    outgoingRequests: _mockOutgoing,
  ));

  static final _mockIncoming = [
    VerificationRequestModel(
      id: '1',
      subjectId: 'user1',
      predicateId: 'org1',
      status: VerificationStatus.pending,
      claimType: ClaimType.experience,
      claimRefId: 'claim1',
      requestedAt: DateTime.now().subtract(Duration(hours: 5)),
      requesterName: 'John Doe',
      companyName: 'Aadhaar Verification',
    ),
    VerificationRequestModel(
      id: '2',
      subjectId: 'user2',
      predicateId: 'org1',
      status: VerificationStatus.pending,
      claimType: ClaimType.experience,
      claimRefId: 'claim2',
      requestedAt: DateTime.now().subtract(Duration(days: 2)),
      requesterName: 'Corporate Partners',
      companyName: 'Work Experience',
    ),
    VerificationRequestModel(
      id: '3',
      subjectId: 'user3',
      predicateId: 'org1',
      status: VerificationStatus.pending,
      claimType: ClaimType.certification,
      claimRefId: 'claim3',
      requestedAt: DateTime.now().subtract(Duration(days: 7)),
      requesterName: 'Government Agency',
      companyName: 'Criminal Record Check',
    ),
  ];

  static final _mockOutgoing = [
    VerificationRequestModel(
      id: '4',
      subjectId: 'currentUser',
      predicateId: 'org2',
      status: VerificationStatus.pending,
      claimType: ClaimType.experience,
      claimRefId: 'claim4',
      requestedAt: DateTime.now().subtract(Duration(days: 3)),
      requesterName: 'Alex Rivera',
      companyName: 'TechFlow Systems',
      role: 'Senior Product Designer',
      dates: 'Jan 2022 - Present',
    ),
  ];

  void approveRequest(String id) {
    final updated = state.incomingRequests.map((req) {
      if (req.id == id) {
        return VerificationRequestModel(
          id: req.id,
          subjectId: req.subjectId,
          predicateId: req.predicateId,
          status: VerificationStatus.approved,
          claimType: req.claimType,
          claimRefId: req.claimRefId,
          requestedAt: req.requestedAt,
          verifiedAt: DateTime.now(),
          requesterName: req.requesterName,
          companyName: req.companyName,
        );
      }
      return req;
    }).toList();

    state = state.copyWith(incomingRequests: updated);
  }

  void denyRequest(String id) {
    final updated = state.incomingRequests.where((req) => req.id != id).toList();
    state = state.copyWith(incomingRequests: updated);
  }

  void cancelOutgoingRequest(String id) {
    final updated = state.outgoingRequests.where((req) => req.id != id).toList();
    state = state.copyWith(outgoingRequests: updated);
  }
}

final verificationProvider = StateNotifierProvider<VerificationNotifier, VerificationState>(
      (ref) => VerificationNotifier(),
);
