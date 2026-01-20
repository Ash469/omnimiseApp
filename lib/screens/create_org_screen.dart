// ==================== FILE: lib/screens/create_org_screen.dart ====================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../image_upload.dart';
import '../providers/organization_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import 'organization_profile_screen.dart';

class CreateOrgFormScreen extends ConsumerStatefulWidget {
  final String type;
  const CreateOrgFormScreen({Key? key, required this.type}) : super(key: key);

  @override
  ConsumerState<CreateOrgFormScreen> createState() =>
      _CreateOrgFormScreenState();
}

class _CreateOrgFormScreenState extends ConsumerState<CreateOrgFormScreen> {
  @override
  void initState() {
    super.initState();
    // Set organization type when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(organizationFormProvider.notifier).setOrgType(widget.type);
    });
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(organizationFormProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              currentStep: formState.currentStep,
              onBack: () {
                if (formState.currentStep == 1) {
                  Navigator.pop(context);
                } else {
                  ref.read(organizationFormProvider.notifier).previousStep();
                }
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: formState.currentStep == 1
                    ? _Step1Content(orgType: widget.type)
                    : formState.currentStep == 2
                        ? _Step2Content(orgType: widget.type)
                        : Container(),
              ),
            ),
            _BottomButton(
                currentStep: formState.currentStep,
                isValid: (formState.currentStep == 1 &&
                        formState.isStep1Valid()) ||
                    (formState.currentStep == 2 && formState.isStep2Valid()) ||
                    (formState.currentStep == 3 && formState.termsAccepted),
                isLoading: formState.isLoading,
                onNext: () async {
                  if (formState.currentStep == 3) {
                    final success = await ref
                        .read(organizationFormProvider.notifier)
                        .submit();
                    if (success) {
                      final createdOrg =
                          ref.read(organizationFormProvider).createdOrg;
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Organization created successfully!')),
                      );
                      // Navigate to the organization profile screen with the new org ID
                      if (createdOrg != null) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                OrganizationProfileScreen(orgId: createdOrg.id),
                          ),
                        );
                      }
                    } else {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              ref.read(organizationFormProvider).error ??
                                  'Failed to create organization'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  } else {
                    ref.read(organizationFormProvider.notifier).nextStep();
                  }
                }),
          ],
        ),
      ),
    );
  }
}

// ==================== STEP 1: Basic Information ====================
class _Step1Content extends ConsumerWidget {
  final String orgType;
  const _Step1Content({required this.orgType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(organizationFormProvider);
    final isInstitution = orgType == 'institution';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isInstitution
              ? "Let's get started with a few details about your educational institute."
              : "Let's get started with a few details about your company.",
          style:
              AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        if (isInstitution) ...[
          SizedBox(height: 8),
          Text(
            'After creating the page, you can request to get additional education features like the Alumni tool.',
            style:
                AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary),
          ),
        ],
        SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.star, size: 12, color: AppColors.error),
            SizedBox(width: 4),
            Text(
              'indicates required',
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        SizedBox(height: 24),
        LogoUploadSection(
          initialLogo: formState.logo, // ✅ MATCHED
          onLogoSelected: (file) {
            ref.read(organizationFormProvider.notifier).setLogo(file);
          },
        ),
        SizedBox(height: 24),
        _InputField(
          label: 'Name',
          hint: isInstitution ? 'Enter institution name' : 'Enter company name',
          isRequired: true,
          value: formState.name,
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('name', v),
        ),
        SizedBox(height: 20),
        _PageUrlField(
          value: formState.pageUrl,
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('pageUrl', v),
        ),
        SizedBox(height: 20),
        _InputField(
          label: 'Website',
          hint: 'https://example.com',
          isRequired: true,
          value: formState.website,
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('website', v),
        ),
        SizedBox(height: 20),
        _DropdownField(
          label: 'Industry',
          value: formState.industry,
          items: isInstitution
              ? [
                  'Higher Education',
                  'Primary/Secondary Education',
                  'E-Learning',
                  'Research'
                ]
              : [
                  'Technology',
                  'Healthcare',
                  'Finance',
                  'Retail',
                  'Manufacturing',
                  'Consulting'
                ],
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('industry', v),
          placeholder: 'Please select an industry',
          isRequired: true,
        ),
        SizedBox(height: 20),
        _DropdownField(
          label: 'Organization size',
          value: formState.orgSize,
          items: [
            '0-1 employees',
            '2-10 employees',
            '11-50 employees',
            '51-200 employees',
            '201-500 employees',
            '501-1,000 employees',
            '1,001-5,000 employees',
            '5,001-10,000 employees',
            '10,000+ employees'
          ],
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('orgSize', v),
          placeholder: 'Select size',
          isRequired: true,
        ),
        if (!isInstitution) ...[
          SizedBox(height: 20),
          _DropdownField(
            label: 'Organization type',
            value: formState.organizationType,
            items: [
              'Public company',
              'Self-employed',
              'Government agency',
              'Nonprofit',
              'Sole proprietorship',
              'Privately held',
              'Partnership'
            ],
            onChanged: (v) => ref
                .read(organizationFormProvider.notifier)
                .updateField('organizationType', v),
            placeholder: 'Select type',
            isRequired: true,
          ),
        ],
        SizedBox(height: 20),
        _InputField(
          label: 'Tagline',
          hint: 'Briefly describe your organization',
          maxLength: 120,
          maxLines: 2,
          value: formState.tagline,
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('tagline', v),
        ),
        SizedBox(height: 24),
        _TermsCheckbox(
          value: formState.termsAccepted,
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('termsAccepted', v),
        ),
      ],
    );
  }
}

// ==================== STEP 2: Additional Details ====================
class _Step2Content extends ConsumerWidget {
  final String orgType;
  const _Step2Content({required this.orgType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(organizationFormProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add more details to make your page stand out',
          style:
              AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        SizedBox(height: 24),
        _InputField(
          label: 'Description',
          hint: 'Tell people about your organization...',
          maxLines: 5,
          isRequired: true,
          value: formState.description ?? '',
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('description', v),
        ),
        SizedBox(height: 20),
        _InputField(
          label: 'Location',
          hint: 'City, State, Country',
          value: formState.location ?? '',
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('location', v),
        ),
        SizedBox(height: 20),
        _InputField(
          label: 'Contact Email',
          hint: 'contact@example.com',
          value: formState.email ?? '',
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('email', v),
        ),
        SizedBox(height: 20),
        _InputField(
          label: 'Phone Number',
          hint: '+1 (555) 123-4567',
          value: formState.phone ?? '',
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('phone', v),
        ),
      ],
    );
  }
}

// ==================== STEP 3: Privacy & Settings ====================
// class _Step3Content extends ConsumerWidget {
//   final String orgType;
//   const _Step3Content({required this.orgType});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final formState = ref.watch(organizationFormProvider);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Configure your page settings',
//           style:
//               AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
//         ),
//         SizedBox(height: 24),
//         Text('Privacy & Permissions', style: AppTextStyles.h3),
//         SizedBox(height: 16),
//         _SwitchTile(
//           title: 'Public Profile',
//           subtitle: 'Allow anyone to view your page content',
//           value: formState.publicProfile,
//           onChanged: (v) => ref
//               .read(organizationFormProvider.notifier)
//               .updateField('publicProfile', v),
//         ),
//         _SwitchTile(
//           title: 'Automatic Verification',
//           subtitle: 'Verify members via email domain',
//           value: formState.autoVerification,
//           onChanged: (v) => ref
//               .read(organizationFormProvider.notifier)
//               .updateField('autoVerification', v),
//         ),
//         _SwitchTile(
//           title: 'Allow Followers',
//           subtitle: 'Let people follow your page for updates',
//           value: formState.allowFollowers,
//           onChanged: (v) => ref
//               .read(organizationFormProvider.notifier)
//               .updateField('allowFollowers', v),
//         ),
//         SizedBox(height: 24),
//         Container(
//           padding: EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.lightGreen,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: AppColors.primary.withOpacity(0.3)),
//           ),
//           child: Row(
//             children: [
//               Icon(Icons.info_outline, color: AppColors.primary),
//               SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   'You can change these settings anytime from your page admin panel.',
//                   style: AppTextStyles.bodySmall
//                       .copyWith(color: AppColors.textPrimary),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

// ==================== WIDGETS ====================

class _Header extends StatelessWidget {
  final int currentStep;
  final VoidCallback onBack;

  const _Header({required this.currentStep, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final stepLabels = ['Basic Info', 'Details', 'Settings'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                onTap: onBack,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.arrow_back, color: AppColors.textPrimary),
                ),
              ),
              const Spacer(),
              Text('Create Page', style: AppTextStyles.h2),
              const Spacer(),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STEP $currentStep OF 3',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: currentStep / 3,
                        backgroundColor: AppColors.divider,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.primary),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                stepLabels[currentStep - 1],
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageUrlField extends StatelessWidget {
  final String value;
  final Function(String) onChanged;

  const _PageUrlField({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Page Public URL',
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: Text(
                  'linkedin.com/company/',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
              Expanded(
                child: TextField(
                  onChanged: onChanged,
                  style: AppTextStyles.bodyMedium,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    hintText: 'your-page-url',
                    hintStyle: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textTertiary),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4),
        InkWell(
          onTap: () {
            // Show info dialog
          },
          child: Text(
            'Learn more about the Page Public URL',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}

class _InputField extends StatelessWidget {
  final String label;
  final String hint;
  final int? maxLength;
  final int maxLines;
  final bool isRequired;
  final String value; // keep for validation logic if needed
  final Function(String) onChanged;

  const _InputField({
    required this.label,
    required this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.isRequired = false,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: 4),
              const Icon(Icons.star, size: 10, color: AppColors.error),
            ],
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          onChanged: onChanged,
          maxLength: maxLength,
          maxLines: maxLines,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final String placeholder;
  final Function(String?) onChanged;
  final bool isRequired;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.placeholder,
    required this.onChanged,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (isRequired) ...[
              SizedBox(width: 4),
              Icon(Icons.star, size: 10, color: AppColors.error),
            ],
          ],
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: DropdownButtonFormField<String>(
            value: value.isEmpty ? null : value,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            hint: Text(placeholder,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textTertiary)),
            icon: Icon(Icons.keyboard_arrow_down, color: AppColors.iconGray),
            isExpanded: true,
            items: items.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item,
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textPrimary)),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Function(bool) onChanged;

  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            activeTrackColor: AppColors.primaryLight,
          ),
        ],
      ),
    );
  }
}

class _TermsCheckbox extends StatelessWidget {
  final bool value;
  final Function(bool?) onChanged;

  const _TermsCheckbox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? AppColors.primary : AppColors.divider,
          width: value ? 2 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'I verify that I am an authorized representative of this organization and have the right to act on its behalf in the creation and management of this page. The organization and I agree to the additional terms for Pages.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                InkWell(
                  onTap: () {
                    // Show terms dialog
                  },
                  child: Text(
                    'Read the LinkedIn Pages Terms',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  final int currentStep;
  final bool isValid;
  final bool isLoading;
  final VoidCallback onNext;

  const _BottomButton({
    required this.currentStep,
    required this.isValid,
    this.isLoading = false,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: (isValid && !isLoading) ? onNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isValid ? AppColors.primary : AppColors.divider,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                else ...[
                  Text(
                    currentStep == 3 ? 'Create Page' : 'Next Step',
                    style: AppTextStyles.button.copyWith(
                      color: isValid ? Colors.white : AppColors.textTertiary,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    currentStep == 3 ? Icons.check_circle : Icons.arrow_forward,
                    color: isValid ? Colors.white : AppColors.textTertiary,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
