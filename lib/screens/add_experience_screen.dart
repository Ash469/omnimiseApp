import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/experience_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/validators.dart';
import '../widgets/common/custom_text_field.dart';
import '../models/experience_model.dart';
import '../widgets/documents_upload.dart';
import '../widgets/month_year_picker.dart';
import '../widgets/verification_section.dart';
import '../widgets/verification_tabs.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';

class AddExperienceScreen extends ConsumerStatefulWidget {
  const AddExperienceScreen({super.key});

  @override
  ConsumerState<AddExperienceScreen> createState() =>
      _AddExperienceScreenState();
}

class _AddExperienceScreenState extends ConsumerState<AddExperienceScreen> {
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _headlineController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();

  String _employmentType = 'Full-time';
  String _locationType = 'On-site';
  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  bool _isCurrentRole = false;
  int _selectedVerificationTab = 0; // 0: TruePortMe, 1: Via Email
  // ignore: unused_field
  UserModel? _selectedVerifierUser;
  List<String> _skills = [];

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _headlineController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    super.dispose();
  }

  Future<void> _saveExperience() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    // Validate required fields
    final titleError = Validators.validateRequired(_titleController.text, 'Title');
    final companyError = Validators.validateRequired(_companyController.text, 'Company');

    if (titleError != null || companyError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(titleError ?? companyError!)),
      );
      return;
    }

    // Rest of the method remains the same...

    final experience = ExperienceModel(
      id: const Uuid().v4(),
      userId: user.id,
      title: _titleController.text,
      employmentType: _employmentType,
      company: _companyController.text,
      location:
          _locationController.text.isNotEmpty ? _locationController.text : null,
      locationType: _locationType,
      currentlyWorking: _isCurrentRole,
      startMonth: _startMonth,
      startYear: _startYear ?? DateTime.now().year.toString(),
      endMonth: _endMonth,
      endYear: _endYear,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      skills: _skills,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final savedExp = await ref
          .read(experienceListProvider.notifier)
          .addExperience(experience);

      // Trigger verification if verifier is selected
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        await ApiService().createVerificationRequest({
          'itemId': savedExp.id,
          'itemType': 'experience',
          'verifierId': _selectedVerifierUser!.id,
          'message':
              'Please verify my experience at ${_companyController.text}',
        });
      } else if (_selectedVerificationTab == 1 &&
          _verifierEmailController.text.isNotEmpty) {
        await ApiService().createVerificationRequest({
          'itemId': savedExp.id,
          'itemType': 'experience',
          'verifierName': _verifierNameController.text,
          'verifierEmail': _verifierEmailController.text,
          'message':
              'Please verify my experience at ${_companyController.text}',
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Experience saved and verification requested')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Add Experience',
        showBackButton: true,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _saveExperience,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Save',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            CustomTextField(
              label: 'Title',
              hint: 'e.g. Senior Product Designer',
              controller: _titleController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Title'),
            ),
            const SizedBox(height: 16),

            // Employment Type
            Text('Employment Type',
                style: AppTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _employmentType,
                  isExpanded: true,
                  items: [
                    'Full-time',
                    'Part-time',
                    'Self-employed',
                    'Freelance',
                    'Contract',
                    'Internship',
                    'Apprenticeship',
                    'Seasonal'
                  ].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _employmentType = val!),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Company
            CustomTextField(
              label: 'Company or Organization',
              hint: 'e.g. Stripe',
              controller: _companyController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Company'),
            ),
            const SizedBox(height: 16),

            // Current Role Checkbox
            CheckboxListTile(
              value: _isCurrentRole,
              onChanged: (val) => setState(() {
                _isCurrentRole = val!;
                if (_isCurrentRole) {
                  _endMonth = null;
                  _endYear = null;
                }
              }),
              title: Text('I am currently working in this role',
                  style: AppTextStyles.bodyMedium),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
            ),
            const SizedBox(height: 16),

            // Start and End Date
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Start Date',
                          style: AppTextStyles.bodyMedium
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      MonthYearPicker(
                        month: _startMonth,
                        year: _startYear,
                        onMonthChanged: (val) => setState(() => _startMonth = val),
                        onYearChanged: (val) => setState(() => _startYear = val),
                        allowFuture: false,
                        allowPast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (!_isCurrentRole)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End Date',
                            style: AppTextStyles.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                          MonthYearPicker(
                            month: _endMonth,
                            year: _endYear,
                            onMonthChanged: (val) => setState(() => _endMonth = val),
                            onYearChanged: (val) => setState(() => _endYear = val),
                            allowFuture: false,
                            allowPast: true,
                            startMonth: _startMonth,
                            startYear: _startYear,
                            isEndDate: true, // Important!
                          ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Location
            CustomTextField(
              label: 'Location',
              hint: 'e.g. San Francisco, CA',
              controller: _locationController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Location'),
            ),
            const SizedBox(height: 16),

            // Location Type
            Text('Location Type',
                style: AppTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _locationType,
                  isExpanded: true,
                  items: ['On-site', 'Hybrid', 'Remote'].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _locationType = val!),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label: 'Description',
              hint: 'Describe your responsibilities and achievements',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Description'),
            ),
            const SizedBox(height: 16),
            // Verify Experience Section
            Text('Request Verification', style: AppTextStyles.h3),
            const SizedBox(height: 12),

            // Verification Tabs
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: VerificationTab(
                          label: 'TruePortMe',
                          isSelected: _selectedVerificationTab == 0,
                          onTap: () =>
                              setState(() => _selectedVerificationTab = 0),
                        ),
                      ),
                      Expanded(
                        child: VerificationTab(
                          label: 'Via Email',
                          isSelected: _selectedVerificationTab == 1,
                          onTap: () =>
                              setState(() => _selectedVerificationTab = 1),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildVerificationContent(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            DocumentUpload(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationContent() {
    switch (_selectedVerificationTab) {
      case 0:
        return VerificationSection(
          type: VerificationType.truePortMe,
          onUserSelected: (user) {
            setState(() {
              _selectedVerifierUser = user;
              // Auto-fill email if needed, or keep separate
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Selected verifier: ${user.name}')),
            );
          },
        );

      case 1:
        return VerificationSection(
          type: VerificationType.viaEmail,
          nameController: _verifierNameController,
          emailController: _verifierEmailController,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // Helpers removed
}
