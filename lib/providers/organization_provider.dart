import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/organization_model.dart';
import '../models/org_membership_model.dart';
import '../models/verification_request_model.dart';
import '../services/organization_service.dart';
import '../services/verification_service.dart';
import './auth_provider.dart';

class OrganizationFormState {
  final int currentStep;
  final String orgType; // 'institution' or 'company'
  final String name;
  final String pageUrl;
  final String website;
  final String industry;
  final String orgSize;
  final String organizationType;
  final File? logo;
  final String tagline;
  final bool termsAccepted;

  // Step 2 fields
  final String? description;
  final String? location;
  final String? email;
  final String? phone;

  // Step 3 fields
  final bool publicProfile;
  final bool autoVerification;
  final bool allowFollowers;

  // Status fields
  final bool isLoading;
  final String? error;
  final OrganizationModel? createdOrg;

  OrganizationFormState({
    this.currentStep = 1,
    this.orgType = '',
    this.name = '',
    this.pageUrl = '',
    this.website = '',
    this.industry = '',
    this.orgSize = '',
    this.organizationType = '',
    this.logo,
    this.tagline = '',
    this.termsAccepted = false,
    this.description,
    this.location,
    this.email,
    this.phone,
    this.publicProfile = true,
    this.autoVerification = false,
    this.allowFollowers = true,
    this.isLoading = false,
    this.error,
    this.createdOrg,
  });

  OrganizationFormState copyWith({
    int? currentStep,
    String? orgType,
    String? name,
    String? pageUrl,
    String? website,
    String? industry,
    String? orgSize,
    String? organizationType,
    File? logo,
    String? tagline,
    bool? termsAccepted,
    String? description,
    String? location,
    String? email,
    String? phone,
    bool? publicProfile,
    bool? autoVerification,
    bool? allowFollowers,
    bool? isLoading,
    String? error,
    OrganizationModel? createdOrg,
  }) {
    return OrganizationFormState(
      currentStep: currentStep ?? this.currentStep,
      orgType: orgType ?? this.orgType,
      name: name ?? this.name,
      pageUrl: pageUrl ?? this.pageUrl,
      website: website ?? this.website,
      industry: industry ?? this.industry,
      orgSize: orgSize ?? this.orgSize,
      organizationType: organizationType ?? this.organizationType,
      logo: logo ?? this.logo,
      tagline: tagline ?? this.tagline,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      description: description ?? this.description,
      location: location ?? this.location,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      publicProfile: publicProfile ?? this.publicProfile,
      autoVerification: autoVerification ?? this.autoVerification,
      allowFollowers: allowFollowers ?? this.allowFollowers,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      createdOrg: createdOrg ?? this.createdOrg,
    );
  }

  bool isStep1Valid() {
    // Step 1 validation - NO termsAccepted check here
    bool basicFieldsValid = name.trim().isNotEmpty &&
        pageUrl.trim().isNotEmpty &&
        website.trim().isNotEmpty &&
        industry.isNotEmpty &&
        orgSize.isNotEmpty;

    // For companies, also check organizationType
    // For institutions, organizationType is not required
    if (orgType == 'company') {
      return basicFieldsValid && organizationType.isNotEmpty;
    }

    return basicFieldsValid;
  }

  bool isStep2Valid() {
    // Step 2 validation - description AND termsAccepted required
    return description != null &&
        description!.trim().isNotEmpty &&
        termsAccepted;
  }
}

class OrganizationFormNotifier extends StateNotifier<OrganizationFormState> {
  OrganizationFormNotifier() : super(OrganizationFormState());

  void setOrgType(String type) {
    state = state.copyWith(orgType: type);
  }

  void setLogo(File file) {
    state = state.copyWith(logo: file);
  }

  void updateField(String field, dynamic value) {
    switch (field) {
      case 'name':
        state = state.copyWith(name: value);
        // Auto-generate page URL from name
        final url = value
            .toString()
            .toLowerCase()
            .replaceAll(' ', '-')
            .replaceAll(RegExp(r'[^a-z0-9-]'), '');
        state = state.copyWith(pageUrl: url);
        break;
      case 'pageUrl':
        state = state.copyWith(pageUrl: value);
        break;
      case 'website':
        state = state.copyWith(website: value);
        break;
      case 'industry':
        state = state.copyWith(industry: value);
        break;
      case 'orgSize':
        state = state.copyWith(orgSize: value);
        break;
      case 'organizationType':
        state = state.copyWith(organizationType: value);
        break;
      case 'tagline':
        state = state.copyWith(tagline: value);
        break;
      case 'termsAccepted':
        state = state.copyWith(termsAccepted: value);
        break;
      case 'description':
        state = state.copyWith(description: value);
        break;
      case 'location':
        state = state.copyWith(location: value);
        break;
      case 'email':
        state = state.copyWith(email: value);
        break;
      case 'phone':
        state = state.copyWith(phone: value);
        break;
      case 'publicProfile':
        state = state.copyWith(publicProfile: value);
        break;
      case 'autoVerification':
        state = state.copyWith(autoVerification: value);
        break;
      case 'allowFollowers':
        state = state.copyWith(allowFollowers: value);
        break;
    }
  }

  void nextStep() {
    if (state.currentStep == 1 && state.isStep1Valid()) {
      state = state.copyWith(currentStep: 2);
    }
  }

  void previousStep() {
    if (state.currentStep > 1) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  Future<bool> submit() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final org = await OrganizationService().createOrganization({
        'name': state.name,
        'slug': state.pageUrl,
        'type': state.orgType,
        'email': state.email,
        'website': state.website,
        'tagline': state.tagline,
        'description': state.description,
        'location': state.location,
        'industry': state.industry,
        'org_size': state.orgSize,
        'organization_type': state.organizationType,
        'phone': state.phone,
      });
      state = state.copyWith(isLoading: false, createdOrg: org);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void resetForm() {
    state = OrganizationFormState();
  }
}

final myOrganizationsProvider =
    FutureProvider<List<OrganizationModel>>((ref) async {
  return OrganizationService().getMyOrganizations();
});

final organizationByIdProvider = FutureProvider.autoDispose
    .family<OrganizationModel, String>((ref, id) async {
  return OrganizationService().getOrganization(id);
});

final organizationMembersProvider = FutureProvider.autoDispose
    .family<List<OrgMembershipModel>, String>((ref, orgId) async {
  return OrganizationService().getOrganizationMembers(orgId);
});

final orgVerificationRequestsProvider =
    FutureProvider.family<List<VerificationRequestModel>, String>(
        (ref, orgId) async {
  return VerificationService().getOrgVerificationRequests(orgId);
});

final userRoleInOrgProvider =
    Provider.autoDispose.family<String?, String>((ref, orgId) {
  final members = ref.watch(organizationMembersProvider(orgId)).value;
  final currentUser = ref.watch(currentUserProvider);
  if (members == null || currentUser == null) return null;

  try {
    return members.firstWhere((m) => m.userId == currentUser.id).role;
  } catch (_) {
    return null;
  }
});

final organizationFormProvider =
    StateNotifierProvider<OrganizationFormNotifier, OrganizationFormState>(
  (ref) => OrganizationFormNotifier(),
);

final orgAnalyticsProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, orgId) async {
  return OrganizationService().getAnalytics(orgId);
});

final orgFollowStatusProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, orgId) async {
  return OrganizationService().getFollowStatus(orgId);
});
