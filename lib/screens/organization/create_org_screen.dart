import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../org_logo_upload.dart';
import '../../providers/organization_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/input_formatters.dart';
import '../../utils/validators.dart';
import 'organization_profile_screen.dart';

class CreateOrgFormScreen extends ConsumerStatefulWidget {
  final String type;
  const CreateOrgFormScreen({Key? key, required this.type}) : super(key: key);

  @override
  ConsumerState<CreateOrgFormScreen> createState() =>
      _CreateOrgFormScreenState();
}

class _CreateOrgFormScreenState extends ConsumerState<CreateOrgFormScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _pageUrlController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _taglineController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // Error tracking for validation
  String? _nameError;
  String? _slugError;
  String? _websiteError;
  String? _descriptionError;
  String? _emailError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(organizationFormProvider.notifier).resetForm();
      ref.read(organizationFormProvider.notifier).setOrgType(widget.type);

      final formState = ref.read(organizationFormProvider);
      _nameController.text = formState.name;
      _pageUrlController.text = formState.pageUrl;
      _websiteController.text = formState.website;
      _taglineController.text = formState.tagline ?? '';
      _descriptionController.text = formState.description ?? '';
      _locationController.text = formState.location ?? '';
      _emailController.text = formState.email ?? '';
      _phoneController.text = formState.phone ?? '';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pageUrlController.dispose();
    _websiteController.dispose();
    _taglineController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _validateStep1() {
    setState(() {
      _nameError = Validators.validateName(_nameController.text);
      _slugError = Validators.validateSlug(_pageUrlController.text);
      _websiteError = Validators.validateWebsite(_websiteController.text);
    });

    return _nameError == null && _slugError == null && _websiteError == null;
  }

  bool _validateStep2() {
    setState(() {
      _descriptionError = Validators.validateDescription(_descriptionController.text);
      _emailError = Validators.validateEmail(_emailController.text);
      _phoneError = Validators.validatePhone(_phoneController.text);
    });

    return _descriptionError == null && _emailError == null && _phoneError == null;
  }

  Future<void> _handleNext() async {
    final formState = ref.read(organizationFormProvider);

    if (formState.currentStep == 1) {
      if (_validateStep1()) {
        // Auto-format website URL before moving to next step
        String website = _websiteController.text.trim();
        if (!website.startsWith('http://') && !website.startsWith('https://')) {
          website = 'https://$website';
          _websiteController.text = website;
          ref.read(organizationFormProvider.notifier).updateField('website', website);
        }

        ref.read(organizationFormProvider.notifier).nextStep();
      }
    } else if (formState.currentStep == 2) {
      if (_validateStep2()) {
        final success = await ref.read(organizationFormProvider.notifier).submit();
        if (success) {
          final createdOrg = ref.read(organizationFormProvider).createdOrg;
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Organization created successfully!'),
              backgroundColor: AppColors.darkBackground,
            ),
          );
          if (createdOrg != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => OrganizationProfileScreen(orgId: createdOrg.id),
              ),
            );
          }
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  ref.read(organizationFormProvider).error ?? 'Failed to create organization'
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(organizationFormProvider);
    const isDark = true;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        bottom: false,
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
                padding: const EdgeInsets.all(24),
                child: formState.currentStep == 1
                    ? _Step1Content(
                  orgType: widget.type,
                  nameController: _nameController,
                  pageUrlController: _pageUrlController,
                  websiteController: _websiteController,
                  nameError: _nameError,
                  slugError: _slugError,
                  websiteError: _websiteError,
                  onNameChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('name', v);
                    setState(() => _nameError = null);
                  },
                  onSlugChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('pageUrl', v);
                    setState(() => _slugError = null);
                  },
                  onWebsiteChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('website', v);
                    setState(() => _websiteError = null);
                  },
                )
                    : _Step2Content(
                  taglineController: _taglineController,
                  descriptionController: _descriptionController,
                  locationController: _locationController,
                  emailController: _emailController,
                  phoneController: _phoneController,
                  descriptionError: _descriptionError,
                  emailError: _emailError,
                  phoneError: _phoneError,
                  onTaglineChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('tagline', v);
                  },
                  onDescriptionChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('description', v);
                    setState(() => _descriptionError = null);
                  },
                  onLocationChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('location', v);
                  },
                  onEmailChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('email', v);
                    setState(() => _emailError = null);
                  },
                  onPhoneChanged: (v) {
                    ref.read(organizationFormProvider.notifier).updateField('phone', v);
                    setState(() => _phoneError = null);
                  },
                ),
              ),
            ),
            _BottomButton(
              currentStep: formState.currentStep,
              isValid: (formState.currentStep == 1 && formState.isStep1Valid()) ||
                  (formState.currentStep == 2 && formState.isStep2Valid()),
              isLoading: formState.isLoading,
              onNext: _handleNext,
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== STEP 1: Basic Information ====================
class _Step1Content extends ConsumerWidget {
  final String orgType;
  final TextEditingController nameController;
  final TextEditingController pageUrlController;
  final TextEditingController websiteController;
  final String? nameError;
  final String? slugError;
  final String? websiteError;
  final Function(String) onNameChanged;
  final Function(String) onSlugChanged;
  final Function(String) onWebsiteChanged;

  const _Step1Content({
    required this.orgType,
    required this.nameController,
    required this.pageUrlController,
    required this.websiteController,
    this.nameError,
    this.slugError,
    this.websiteError,
    required this.onNameChanged,
    required this.onSlugChanged,
    required this.onWebsiteChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(organizationFormProvider);
    final isInstitution = orgType == 'institution';
    const isDark = true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isInstitution ? "Let's create your institution page" : "Let's create your company page",
          style: AppTextStyles.h2.copyWith(
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter basic information about your organization',
          style: AppTextStyles.bodyMedium.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star, size: 10, color: AppColors.error),
            const SizedBox(width: 4),
            Text(
              'Required field',
              style: AppTextStyles.caption.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        LogoUploadSection(
          initialLogo: formState.logo,
          onLogoSelected: (file) {
            ref.read(organizationFormProvider.notifier).setLogo(file);
          },
        ),
        const SizedBox(height: 24),
        _InputField(
          label: 'Organization Name',
          hint: isInstitution ? 'e.g. Mumbai University' : 'e.g. Acme Corp',
          isRequired: true,
          controller: nameController,
          onChanged: onNameChanged,
          errorText: nameError,
          inputFormatters: [CapitalizeWordsFormatter()],
        ),
        const SizedBox(height: 20),
        _PageUrlField(
          controller: pageUrlController,
          onChanged: onSlugChanged,
          errorText: slugError,
        ),
        const SizedBox(height: 20),
        _InputField(
          label: 'Official Website',
          hint: 'https://example.com',
          isRequired: true,
          controller: websiteController,
          onChanged: onWebsiteChanged,
          errorText: websiteError,
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 20),
        _DropdownField(
          label: 'Industry',
          value: formState.industry,
          items: isInstitution
              ? ['Higher Education', 'Primary/Secondary Education', 'E-Learning', 'Research']
              : ['Technology', 'Healthcare', 'Finance', 'Retail', 'Manufacturing', 'Consulting'],
          onChanged: (v) {
            if (v != null) {
              ref.read(organizationFormProvider.notifier).updateField('industry', v);
            }
          },
          placeholder: 'Select industry',
          isRequired: true,
        ),
        const SizedBox(height: 20),
        _DropdownField(
          label: 'Organization size',
          value: formState.orgSize,
          items: const [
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
          onChanged: (v) {
            if (v != null) {
              ref.read(organizationFormProvider.notifier).updateField('orgSize', v);
            }
          },
          placeholder: 'Select size',
          isRequired: true,
        ),
        if (!isInstitution) ...[
          const SizedBox(height: 20),
          _DropdownField(
            label: 'Organization type',
            value: formState.organizationType,
            items: const [
              'Public company',
              'Self-employed',
              'Government agency',
              'Nonprofit',
              'Sole proprietorship',
              'Privately held',
              'Partnership'
            ],
            onChanged: (v) {
              if (v != null) {
                ref.read(organizationFormProvider.notifier).updateField('organizationType', v);
              }
            },
            placeholder: 'Select type',
            isRequired: true,
          ),
        ],
      ],
    );
  }
}

// ==================== STEP 2: Additional Details ====================
class _Step2Content extends ConsumerWidget {
  final TextEditingController taglineController;
  final TextEditingController descriptionController;
  final TextEditingController locationController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final String? descriptionError;
  final String? emailError;
  final String? phoneError;
  final Function(String) onTaglineChanged;
  final Function(String) onDescriptionChanged;
  final Function(String) onLocationChanged;
  final Function(String) onEmailChanged;
  final Function(String) onPhoneChanged;

  const _Step2Content({
    required this.taglineController,
    required this.descriptionController,
    required this.locationController,
    required this.emailController,
    required this.phoneController,
    this.descriptionError,
    this.emailError,
    this.phoneError,
    required this.onTaglineChanged,
    required this.onDescriptionChanged,
    required this.onLocationChanged,
    required this.onEmailChanged,
    required this.onPhoneChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const isDark = true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Details',
          style: AppTextStyles.h2.copyWith(
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Add more information to complete your page',
          style: AppTextStyles.bodyMedium.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 24),
        _InputField(
          label: 'Tagline',
          hint: 'Brief description of your organization',
          maxLength: 120,
          maxLines: 2,
          controller: taglineController,
          onChanged: onTaglineChanged,
          inputFormatters: [CapitalizeFirstLetterFormatter()],
        ),
        const SizedBox(height: 20),
        _InputField(
          label: 'Description',
          hint: 'Tell us about your organization... (minimum 20 words)',
          maxLines: 2,
          isRequired: true,
          controller: descriptionController,
          onChanged: onDescriptionChanged,
          errorText: descriptionError,
          inputFormatters: [CapitalizeFirstLetterFormatter()],
        ),
        const SizedBox(height: 20),
        _InputField(
          label: 'Location',
          hint: 'City, State, Country',
          controller: locationController,
          onChanged: onLocationChanged,
          inputFormatters: [CapitalizeWordsFormatter()],
        ),
        const SizedBox(height: 20),
        _InputField(
          label: 'Contact Email',
          hint: 'contact@example.com',
          controller: emailController,
          onChanged: onEmailChanged,
          errorText: emailError,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        _InputField(
          label: 'Phone Number',
          hint: '+1 (555) 123-4567',
          controller: phoneController,
          onChanged: onPhoneChanged,
          errorText: phoneError,
          keyboardType: TextInputType.phone,
          inputFormatters: [PhoneNumberFormatter()],
        ),
        const SizedBox(height: 24),
        _TermsCheckbox(
          value: ref.watch(organizationFormProvider).termsAccepted,
          onChanged: (v) => ref
              .read(organizationFormProvider.notifier)
              .updateField('termsAccepted', v ?? false),
        ),
      ],
    );
  }
}

// Reusable widgets remain largely the same but with added error handling
class _InputField extends StatelessWidget {
  final String label;
  final String hint;
  final int? maxLength;
  final int maxLines;
  final bool isRequired;
  final TextEditingController controller;
  final Function(String) onChanged;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _InputField({
    required this.label,
    required this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.isRequired = false,
    required this.controller,
    required this.onChanged,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    const isDark = true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.lightText,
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
          controller: controller,
          onChanged: onChanged,
          maxLength: maxLength,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: AppTextStyles.bodyMedium.copyWith(
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? AppColors.darkTextSecondary.withOpacity(0.5) : AppColors.lightTextSecondary,
            ),
            filled: true,
            fillColor: isDark ? AppColors.darkBackground : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null ? AppColors.error : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: errorText != null ? AppColors.error : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: errorText != null ? AppColors.error : AppColors.lightBackground,
                  width: 2
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            counterText: '',
          ),
        ),
      ],
    );
  }
}

class _PageUrlField extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final String? errorText;

  const _PageUrlField({
    required this.controller,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    const isDark = true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Page Handle',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.star, size: 10, color: AppColors.error),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: errorText != null
                  ? AppColors.error
                  : (isDark ? AppColors.textTertiary : AppColors.lightBorder),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBorder.withOpacity(0.3)
                      : AppColors.primary.withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: Text(
                  'trueport.me/org/',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  inputFormatters: [SlugFormatter()],
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    hintText: 'your-page-url',
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: isDark ? AppColors.darkTextSecondary.withOpacity(0.5) : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText!,
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }
}

// Keep existing _DropdownField, _TermsCheckbox, _Header, and _BottomButton widgets as they are...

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
      const isDark = true;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
              if (isRequired) ...[
                const SizedBox(width: 4),
                const Icon(Icons.star, size: 10, color: AppColors.error),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBackground : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: DropdownButtonFormField<String>(
              value: (value.isEmpty || !items.contains(value)) ? null : value,
              dropdownColor: isDark ? AppColors.darkBackground : Colors.white,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding:
                EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              hint: Text(
                placeholder,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark ? AppColors.darkTextSecondary.withOpacity(0.5) : AppColors.lightTextSecondary,
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: isDark ? AppColors.darkTextSecondary : AppColors.iconGray,
              ),
              isExpanded: true,
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      );
    }
  }

  class _TermsCheckbox extends StatelessWidget {
    final bool value;
    final Function(bool?) onChanged;

    const _TermsCheckbox({required this.value, required this.onChanged});

    @override
    Widget build(BuildContext context) {
      const isDark = true;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? AppColors.lightBackground : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.darkBackground,
              checkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'I verify that I am an authorized representative of this organization'
                        ' and have the right to act on its behalf in the creation and management '
                        'of this page.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () {
                      // Show terms dialog
                    },
                    child: Text(
                      'Read the Terms & Conditions',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.lightBackground,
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
      const isDark = true;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: (isValid && !isLoading) ? onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isValid
                    ? AppColors.authGradientEnd
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                disabledBackgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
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
                      currentStep == 2 ? 'Create Page' : 'Continue',
                      style: AppTextStyles.button.copyWith(
                        color: isValid ? Colors.black :
                        (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      currentStep == 2 ? Icons.check_circle : Icons.arrow_forward,
                      color: isValid ? Colors.black : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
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

  class _Header extends StatelessWidget {
    final int currentStep;
    final VoidCallback onBack;

    const _Header({required this.currentStep, required this.onBack});

    @override
    Widget build(BuildContext context) {
      final stepLabels = ['Basic Info', 'Complete'];
      const isDark = true;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: isDark ? AppColors.darkBackground : Colors.white,
        ),
        child: Column(
          children: [
            Row(
              children: [
                InkWell(
                  onTap: onBack,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                      size: 20,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Create Page',
                  style: AppTextStyles.h2.copyWith(
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                const Spacer(),
                const SizedBox(width: 40),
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
                        'STEP $currentStep OF 2',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: currentStep / 2,
                          backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.accent),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    stepLabels[currentStep - 1],
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }
  
  
  
  
  // import 'package:flutter/material.dart';
  // import 'package:flutter_riverpod/flutter_riverpod.dart';
  // import '../../org_logo_upload.dart';
  // import '../../providers/organization_provider.dart';
  // import '../../utils/colors.dart';
  // import '../../utils/text_styles.dart';
  // import 'organization_profile_screen.dart';
  //
  // class CreateOrgFormScreen extends ConsumerStatefulWidget {
  //   final String type;
  //   const CreateOrgFormScreen({Key? key, required this.type}) : super(key: key);
  //
  //   @override
  //   ConsumerState<CreateOrgFormScreen> createState() =>
  //       _CreateOrgFormScreenState();
  // }
  //
  // class _CreateOrgFormScreenState extends ConsumerState<CreateOrgFormScreen> {
  //   @override
  //   void initState() {
  //     super.initState();
  //     // Set organization type when screen loads
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       ref.read(organizationFormProvider.notifier).setOrgType(widget.type);
  //     });
  //   }
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     final formState = ref.watch(organizationFormProvider);
  //
  //     return Scaffold(
  //       backgroundColor: AppColors.background,
  //       body: SafeArea(
  //         bottom: false,
  //         child: Column(
  //           children: [
  //             _Header(
  //               currentStep: formState.currentStep,
  //               onBack: () {
  //                 if (formState.currentStep == 1) {
  //                   Navigator.pop(context);
  //                 } else {
  //                   ref.read(organizationFormProvider.notifier).previousStep();
  //                 }
  //               },
  //             ),
  //             Expanded(
  //               child: SingleChildScrollView(
  //                 padding: EdgeInsets.all(20),
  //                 child: formState.currentStep == 1
  //                     ? _Step1Content(orgType: widget.type)
  //                     : formState.currentStep == 2
  //                         ? _Step2Content(orgType: widget.type)
  //                         : Container(),
  //               ),
  //             ),
  //             _BottomButton(
  //                 currentStep: formState.currentStep,
  //                 isValid: (formState.currentStep == 1 &&
  //                         formState.isStep1Valid()) ||
  //                     (formState.currentStep == 2 && formState.isStep2Valid()) ||
  //                     (formState.currentStep == 3 && formState.termsAccepted),
  //                 isLoading: formState.isLoading,
  //                 onNext: () async {
  //                   if (formState.currentStep == 3) {
  //                     final success = await ref
  //                         .read(organizationFormProvider.notifier)
  //                         .submit();
  //                     if (success) {
  //                       final createdOrg =
  //                           ref.read(organizationFormProvider).createdOrg;
  //                       if (!mounted) return;
  //                       ScaffoldMessenger.of(context).showSnackBar(
  //                         const SnackBar(
  //                             content:
  //                                 Text('Organization created successfully!')),
  //                       );
  //                       // Navigate to the organization profile screen with the new org ID
  //                       if (createdOrg != null) {
  //                         Navigator.pushReplacement(
  //                           context,
  //                           MaterialPageRoute(
  //                             builder: (_) =>
  //                                 OrganizationProfileScreen(orgId: createdOrg.id),
  //                           ),
  //                         );
  //                       }
  //                     } else {
  //                       if (!mounted) return;
  //                       ScaffoldMessenger.of(context).showSnackBar(
  //                         SnackBar(
  //                           content: Text(
  //                               ref.read(organizationFormProvider).error ??
  //                                   'Failed to create organization'),
  //                           backgroundColor: AppColors.error,
  //                         ),
  //                       );
  //                     }
  //                   } else {
  //                     ref.read(organizationFormProvider.notifier).nextStep();
  //                   }
  //                 }),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  // }
  //
  // // ==================== STEP 1: Basic Information ====================
  // class _Step1Content extends ConsumerWidget {
  //   final String orgType;
  //   const _Step1Content({required this.orgType});
  //
  //   @override
  //   Widget build(BuildContext context, WidgetRef ref) {
  //     final formState = ref.watch(organizationFormProvider);
  //     final isInstitution = orgType == 'institution';
  //
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           isInstitution
  //               ? "Let's get started with a few details about your educational institute."
  //               : "Let's get started with a few details about your company.",
  //           style:
  //               AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
  //         ),
  //         if (isInstitution) ...[
  //           SizedBox(height: 8),
  //           Text(
  //             'After creating the page, you can request to get additional education features like the Alumni tool.',
  //             style:
  //                 AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary),
  //           ),
  //         ],
  //         SizedBox(height: 8),
  //         Row(
  //           children: [
  //             Icon(Icons.star, size: 12, color: AppColors.error),
  //             SizedBox(width: 4),
  //             Text(
  //               'indicates required',
  //               style: AppTextStyles.caption
  //                   .copyWith(color: AppColors.textSecondary),
  //             ),
  //           ],
  //         ),
  //         SizedBox(height: 24),
  //         LogoUploadSection(
  //           initialLogo: formState.logo, // ✅ MATCHED
  //           onLogoSelected: (file) {
  //             ref.read(organizationFormProvider.notifier).setLogo(file);
  //           },
  //         ),
  //         SizedBox(height: 24),
  //         _InputField(
  //           label: 'Organization Name',
  //           hint: isInstitution ? 'e.g. Mumbai University' : 'e.g. Acme Corp',
  //           isRequired: true,
  //           value: formState.name,
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('name', v),
  //         ),
  //         SizedBox(height: 20),
  //         _PageUrlField(
  //           value: formState.pageUrl,
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('pageUrl', v),
  //         ),
  //         SizedBox(height: 20),
  //         _InputField(
  //           label: 'Official Website',
  //           hint: 'https://example.com',
  //           isRequired: true,
  //           value: formState.website,
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('website', v),
  //         ),
  //         SizedBox(height: 20),
  //         _DropdownField(
  //           label: 'Industry',
  //           value: formState.industry,
  //           items: isInstitution
  //               ? [
  //                   'Higher Education',
  //                   'Primary/Secondary Education',
  //                   'E-Learning',
  //                   'Research'
  //                 ]
  //               : [
  //                   'Technology',
  //                   'Healthcare',
  //                   'Finance',
  //                   'Retail',
  //                   'Manufacturing',
  //                   'Consulting'
  //                 ],
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('industry', v),
  //           placeholder: 'Please select an industry',
  //           isRequired: true,
  //         ),
  //         SizedBox(height: 20),
  //         _DropdownField(
  //           label: 'Organization size',
  //           value: formState.orgSize,
  //           items: [
  //             '0-1 employees',
  //             '2-10 employees',
  //             '11-50 employees',
  //             '51-200 employees',
  //             '201-500 employees',
  //             '501-1,000 employees',
  //             '1,001-5,000 employees',
  //             '5,001-10,000 employees',
  //             '10,000+ employees'
  //           ],
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('orgSize', v),
  //           placeholder: 'Select size',
  //           isRequired: true,
  //         ),
  //         if (!isInstitution) ...[
  //           SizedBox(height: 20),
  //           _DropdownField(
  //             label: 'Organization type',
  //             value: formState.organizationType,
  //             items: const [
  //               'Public company',
  //               'Self-employed',
  //               'Government agency',
  //               'Nonprofit',
  //               'Sole proprietorship',
  //               'Privately held',
  //               'Partnership'
  //             ],
  //             onChanged: (v) => ref
  //                 .read(organizationFormProvider.notifier)
  //                 .updateField('organizationType', v),
  //             placeholder: 'Select type',
  //             isRequired: true,
  //           ),
  //         ],
  //         SizedBox(height: 20),
  //         _InputField(
  //           label: 'Tagline',
  //           hint: 'Briefly describe your organization',
  //           maxLength: 120,
  //           maxLines: 2,
  //           value: formState.tagline,
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('tagline', v),
  //         ),
  //         SizedBox(height: 24),
  //         _TermsCheckbox(
  //           value: formState.termsAccepted,
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('termsAccepted', v),
  //         ),
  //       ],
  //     );
  //   }
  // }
  //
  // // ==================== STEP 2: Additional Details ====================
  // class _Step2Content extends ConsumerWidget {
  //   final String orgType;
  //   const _Step2Content({required this.orgType});
  //
  //   @override
  //   Widget build(BuildContext context, WidgetRef ref) {
  //     final formState = ref.watch(organizationFormProvider);
  //
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           'Add more details to make your page stand out',
  //           style:
  //               AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
  //         ),
  //         SizedBox(height: 24),
  //         _InputField(
  //           label: 'Description',
  //           hint: 'Tell us about your organization...',
  //           maxLines: 5,
  //           isRequired: true,
  //           value: formState.description ?? '',
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('description', v),
  //         ),
  //         SizedBox(height: 20),
  //         _InputField(
  //           label: 'Location',
  //           hint: 'City, State, Country',
  //           value: formState.location ?? '',
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('location', v),
  //         ),
  //         SizedBox(height: 20),
  //         _InputField(
  //           label: 'Contact Email',
  //           hint: 'contact@example.com',
  //           value: formState.email ?? '',
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('email', v),
  //         ),
  //         SizedBox(height: 20),
  //         _InputField(
  //           label: 'Phone Number',
  //           hint: '+1 (555) 123-4567',
  //           value: formState.phone ?? '',
  //           onChanged: (v) => ref
  //               .read(organizationFormProvider.notifier)
  //               .updateField('phone', v),
  //         ),
  //       ],
  //     );
  //   }
  // }
  //
  // class _Header extends StatelessWidget {
  //   final int currentStep;
  //   final VoidCallback onBack;
  //
  //   const _Header({required this.currentStep, required this.onBack});
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     final stepLabels = ['Basic Info', 'Details', 'Settings'];
  //
  //     return Container(
  //       padding: const EdgeInsets.all(20),
  //       decoration: const BoxDecoration(
  //         color: Colors.white,
  //         boxShadow: [
  //           BoxShadow(
  //             color: AppColors.shadow,
  //             blurRadius: 4,
  //             offset: Offset(0, 2),
  //           ),
  //         ],
  //       ),
  //       child: Column(
  //         children: [
  //           Row(
  //             children: [
  //               InkWell(
  //                 onTap: onBack,
  //                 child: Container(
  //                   width: 48,
  //                   height: 48,
  //                   decoration: BoxDecoration(
  //                     color: AppColors.background,
  //                     borderRadius: BorderRadius.circular(12),
  //                   ),
  //                   child: Icon(Icons.arrow_back, color: AppColors.textPrimary),
  //                 ),
  //               ),
  //               const Spacer(),
  //               Text('Create Page', style: AppTextStyles.h2),
  //               const Spacer(),
  //               const SizedBox(width: 48),
  //             ],
  //           ),
  //           const SizedBox(height: 16),
  //           Row(
  //             children: [
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text(
  //                       'STEP $currentStep OF 3',
  //                       style: AppTextStyles.label.copyWith(
  //                         color: AppColors.primary,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                     const SizedBox(height: 8),
  //                     ClipRRect(
  //                       borderRadius: BorderRadius.circular(4),
  //                       child: LinearProgressIndicator(
  //                         value: currentStep / 3,
  //                         backgroundColor: AppColors.divider,
  //                         valueColor:
  //                             AlwaysStoppedAnimation<Color>(AppColors.primary),
  //                         minHeight: 6,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               const SizedBox(width: 16),
  //               Text(
  //                 stepLabels[currentStep - 1],
  //                 style: AppTextStyles.bodyMedium.copyWith(
  //                   color: AppColors.textSecondary,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }
  //
  // class _PageUrlField extends StatelessWidget {
  //   final String value;
  //   final Function(String) onChanged;
  //
  //   const _PageUrlField({required this.value, required this.onChanged});
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           'Handle',
  //           style: AppTextStyles.bodyMedium.copyWith(
  //             fontWeight: FontWeight.w600,
  //             color: AppColors.textPrimary,
  //           ),
  //         ),
  //         SizedBox(height: 8),
  //         Container(
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(12),
  //             border: Border.all(color: AppColors.divider),
  //           ),
  //           child: Row(
  //             children: [
  //               Container(
  //                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  //                 decoration: BoxDecoration(
  //                   color: AppColors.background,
  //                   borderRadius: BorderRadius.only(
  //                     topLeft: Radius.circular(12),
  //                     bottomLeft: Radius.circular(12),
  //                   ),
  //                 ),
  //                 child: Text(
  //                   'trueport.me/org/',
  //                   style: AppTextStyles.bodySmall
  //                       .copyWith(color: AppColors.textSecondary),
  //                 ),
  //               ),
  //               Expanded(
  //                 child: TextField(
  //                   onChanged: onChanged,
  //                   style: AppTextStyles.bodyMedium,
  //                   decoration: InputDecoration(
  //                     border: InputBorder.none,
  //                     contentPadding:
  //                         EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  //                     hintText: 'your-page-url',
  //                     hintStyle: AppTextStyles.bodyMedium
  //                         .copyWith(color: AppColors.textTertiary),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         SizedBox(height: 4),
  //         InkWell(
  //           onTap: () {
  //             // Show info dialog
  //           },
  //           child: Text(
  //             'Learn more about the Page Public URL',
  //             style: AppTextStyles.caption.copyWith(
  //               color: AppColors.primary,
  //               decoration: TextDecoration.underline,
  //             ),
  //           ),
  //         ),
  //       ],
  //     );
  //   }
  // }
  //
  // class _InputField extends StatelessWidget {
  //   final String label;
  //   final String hint;
  //   final int? maxLength;
  //   final int maxLines;
  //   final bool isRequired;
  //   final String value; // keep for validation logic if needed
  //   final Function(String) onChanged;
  //
  //   const _InputField({
  //     required this.label,
  //     required this.hint,
  //     this.maxLength,
  //     this.maxLines = 1,
  //     this.isRequired = false,
  //     required this.value,
  //     required this.onChanged,
  //   });
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: [
  //             Text(
  //               label,
  //               style: AppTextStyles.bodyMedium.copyWith(
  //                 fontWeight: FontWeight.w600,
  //                 color: AppColors.textPrimary,
  //               ),
  //             ),
  //             if (isRequired) ...[
  //               const SizedBox(width: 4),
  //               const Icon(Icons.star, size: 10, color: AppColors.error),
  //             ],
  //           ],
  //         ),
  //         const SizedBox(height: 8),
  //         TextField(
  //           onChanged: onChanged,
  //           maxLength: maxLength,
  //           maxLines: maxLines,
  //           style: AppTextStyles.bodyMedium,
  //           decoration: InputDecoration(
  //             hintText: hint,
  //             hintStyle: AppTextStyles.bodyMedium.copyWith(
  //               color: AppColors.textTertiary,
  //             ),
  //             border: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(12),
  //               borderSide: BorderSide(color: AppColors.divider),
  //             ),
  //             enabledBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(12),
  //               borderSide: BorderSide(color: AppColors.divider),
  //             ),
  //             focusedBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(12),
  //               borderSide: BorderSide(color: AppColors.primary, width: 2),
  //             ),
  //             contentPadding: const EdgeInsets.symmetric(
  //               horizontal: 16,
  //               vertical: 14,
  //             ),
  //           ),
  //         ),
  //       ],
  //     );
  //   }
  // }
  //
  // class _DropdownField extends StatelessWidget {
  //   final String label;
  //   final String value;
  //   final List<String> items;
  //   final String placeholder;
  //   final Function(String?) onChanged;
  //   final bool isRequired;
  //
  //   const _DropdownField({
  //     required this.label,
  //     required this.value,
  //     required this.items,
  //     required this.placeholder,
  //     required this.onChanged,
  //     this.isRequired = false,
  //   });
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: [
  //             Text(
  //               label,
  //               style: AppTextStyles.bodyMedium.copyWith(
  //                 fontWeight: FontWeight.w600,
  //                 color: AppColors.textPrimary,
  //               ),
  //             ),
  //             if (isRequired) ...[
  //               SizedBox(width: 4),
  //               Icon(Icons.star, size: 10, color: AppColors.error),
  //             ],
  //           ],
  //         ),
  //         SizedBox(height: 8),
  //         Container(
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(12),
  //             border: Border.all(color: AppColors.divider),
  //           ),
  //           child: DropdownButtonFormField<String>(
  //             value: value.isEmpty ? null : value,
  //             decoration: InputDecoration(
  //               border: InputBorder.none,
  //               contentPadding:
  //                   EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  //             ),
  //             hint: Text(placeholder,
  //                 style: AppTextStyles.bodyMedium
  //                     .copyWith(color: AppColors.textTertiary)),
  //             icon: Icon(Icons.keyboard_arrow_down, color: AppColors.iconGray),
  //             isExpanded: true,
  //             items: items.map((item) {
  //               return DropdownMenuItem<String>(
  //                 value: item,
  //                 child: Text(item,
  //                     style: AppTextStyles.bodyMedium
  //                         .copyWith(color: AppColors.textPrimary)),
  //               );
  //             }).toList(),
  //             onChanged: onChanged,
  //           ),
  //         ),
  //       ],
  //     );
  //   }
  // }
  //
  // class _SwitchTile extends StatelessWidget {
  //   final String title;
  //   final String subtitle;
  //   final bool value;
  //   final Function(bool) onChanged;
  //
  //   const _SwitchTile({
  //     required this.title,
  //     required this.subtitle,
  //     required this.value,
  //     required this.onChanged,
  //   });
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Container(
  //       margin: EdgeInsets.only(bottom: 16),
  //       padding: EdgeInsets.all(16),
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.circular(12),
  //       ),
  //       child: Row(
  //         children: [
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   title,
  //                   style: AppTextStyles.bodyMedium.copyWith(
  //                     fontWeight: FontWeight.w600,
  //                     color: AppColors.textPrimary,
  //                   ),
  //                 ),
  //                 SizedBox(height: 4),
  //                 Text(
  //                   subtitle,
  //                   style: AppTextStyles.bodySmall.copyWith(
  //                     color: AppColors.textSecondary,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           SizedBox(width: 12),
  //           Switch(
  //             value: value,
  //             onChanged: onChanged,
  //             activeColor: AppColors.primary,
  //             activeTrackColor: AppColors.primaryLight,
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }
  //
  // class _TermsCheckbox extends StatelessWidget {
  //   final bool value;
  //   final Function(bool?) onChanged;
  //
  //   const _TermsCheckbox({required this.value, required this.onChanged});
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Container(
  //       padding: EdgeInsets.all(16),
  //       decoration: BoxDecoration(
  //         color: Colors.black,
  //         borderRadius: BorderRadius.circular(12),
  //         border: Border.all(
  //           color: value ? AppColors.primary : AppColors.divider,
  //           width: value ? 2 : 1,
  //         ),
  //       ),
  //       child: Row(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Checkbox(
  //             value: value,
  //             onChanged: onChanged,
  //             activeColor: AppColors.primary,
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(4),
  //             ),
  //           ),
  //           SizedBox(width: 12),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   'I verify that I am an authorized representative of this organization and have the right to act on its behalf in the creation and management of this page. The organization and I agree to the additional terms for Pages.',
  //                   style: AppTextStyles.bodySmall.copyWith(
  //                     color: AppColors.textPrimary,
  //                   ),
  //                 ),
  //                 SizedBox(height: 8),
  //                 InkWell(
  //                   onTap: () {
  //                     // Show terms dialog
  //                   },
  //                   child: Text(
  //                     'Read the LinkedIn Pages Terms',
  //                     style: AppTextStyles.bodySmall.copyWith(
  //                       color: AppColors.primary,
  //                       decoration: TextDecoration.underline,
  //                       fontWeight: FontWeight.w600,
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }
  //
  // class _BottomButton extends StatelessWidget {
  //   final int currentStep;
  //   final bool isValid;
  //   final bool isLoading;
  //   final VoidCallback onNext;
  //
  //   const _BottomButton({
  //     required this.currentStep,
  //     required this.isValid,
  //     this.isLoading = false,
  //     required this.onNext,
  //   });
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     return Container(
  //       padding: EdgeInsets.all(20),
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         boxShadow: [
  //           BoxShadow(
  //             color: AppColors.shadow,
  //             blurRadius: 8,
  //             offset: Offset(0, -2),
  //           ),
  //         ],
  //       ),
  //       child: SafeArea(
  //         child: SizedBox(
  //           width: double.infinity,
  //           height: 56,
  //           child: ElevatedButton(
  //             onPressed: (isValid && !isLoading) ? onNext : null,
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: isValid ? AppColors.primary : AppColors.divider,
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(16),
  //               ),
  //               elevation: 0,
  //             ),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 if (isLoading)
  //                   const SizedBox(
  //                     width: 20,
  //                     height: 20,
  //                     child: CircularProgressIndicator(
  //                       color: Colors.white,
  //                       strokeWidth: 2,
  //                     ),
  //                   )
  //                 else ...[
  //                   Text(
  //                     currentStep == 3 ? 'Create Page' : 'Next Step',
  //                     style: AppTextStyles.button.copyWith(
  //                       color: isValid ? Colors.white : AppColors.textTertiary,
  //                     ),
  //                   ),
  //                   SizedBox(width: 8),
  //                   Icon(
  //                     currentStep == 3 ? Icons.check_circle : Icons.arrow_forward,
  //                     color: isValid ? Colors.white : AppColors.textTertiary,
  //                     size: 20,
  //                   ),
  //                 ],
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     );
  //   }
  // }
