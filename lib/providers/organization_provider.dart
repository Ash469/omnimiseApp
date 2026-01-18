// ==================== FILE: lib/providers/organization_provider.dart ====================
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    );
  }

  bool isStep1Valid() {
    return name.isNotEmpty &&
        pageUrl.isNotEmpty &&
        website.isNotEmpty &&
        industry.isNotEmpty &&
        orgSize.isNotEmpty &&
        (orgType == 'institution' || organizationType.isNotEmpty) &&
        termsAccepted;
  }

  bool isStep2Valid() {
    return description != null && description!.isNotEmpty;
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
        // Auto-generate URL from name
        final url = value.toString().toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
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
    if (state.currentStep < 3) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 1) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void reset() {
    state = OrganizationFormState();
  }
}

final organizationFormProvider = StateNotifierProvider<OrganizationFormNotifier, OrganizationFormState>(
      (ref) => OrganizationFormNotifier(),
);
