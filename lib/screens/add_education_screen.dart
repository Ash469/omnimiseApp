import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/education_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/common/custom_text_field.dart';
import '../models/education_model.dart';
import '../widgets/documents_upload.dart';
import '../widgets/month_year_picker.dart';
import '../widgets/verification_section.dart';
import '../widgets/verification_tabs.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../utils/validators.dart';
class AddEducationScreen extends ConsumerStatefulWidget {
  const AddEducationScreen({super.key});

  @override
  ConsumerState<AddEducationScreen> createState() => _AddEducationScreenState();
}

class _AddEducationScreenState extends ConsumerState<AddEducationScreen> {
  final _schoolController = TextEditingController();
  final _degreeController = TextEditingController();
  final _fieldController = TextEditingController();
  final _gradeController = TextEditingController();
  final _activitiesController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();

  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  int _selectedVerificationTab = 0; // 0: TruePortMe, 1: Via Email
  // ignore: unused_field
  UserModel? _selectedVerifierUser;

  @override
  void dispose() {
    _schoolController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    _gradeController.dispose();
    _activitiesController.dispose();
    _descriptionController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    super.dispose();
  }

  Future<void> _saveEducation() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    // Validate required fields
    final schoolError = Validators.validateRequired(_schoolController.text, 'School name');

    if (schoolError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(schoolError)),
      );
      return;
    }

    // Rest of the method remains the same...

    final education = EducationModel(
      id: const Uuid().v4(),
      userId: user.id,
      school: _schoolController.text,
      degree: _degreeController.text.isNotEmpty ? _degreeController.text : null,
      fieldOfStudy:
          _fieldController.text.isNotEmpty ? _fieldController.text : null,
      grade: _gradeController.text.isNotEmpty ? _gradeController.text : null,
      startMonth: _startMonth,
      startYear: _startYear,
      endMonth: _endMonth,
      endYear: _endYear,
      activities: _activitiesController.text.isNotEmpty
          ? _activitiesController.text
          : null,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      skills: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final savedEdu = await ref
          .read(educationListProvider.notifier)
          .addEducation(education);

      // Trigger verification if verifier is selected
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        await ApiService().createVerificationRequest({
          'itemId': savedEdu.id,
          'itemType': 'education',
          'verifierId': _selectedVerifierUser!.id,
          'message': 'Please verify my education at ${_schoolController.text}',
        });
      } else if (_selectedVerificationTab == 1 &&
          _verifierEmailController.text.isNotEmpty) {
        await ApiService().createVerificationRequest({
          'itemId': savedEdu.id,
          'itemType': 'education',
          'verifierName': _verifierNameController.text,
          'verifierEmail': _verifierEmailController.text,
          'message': 'Please verify my education at ${_schoolController.text}',
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Education saved and verification requested')),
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
        title: 'Add Education',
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
              onPressed: _saveEducation,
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
            // School/University Name
            CustomTextField(
              label: 'School/University Name',
              hint: 'Enter school name',
              controller: _schoolController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'School name'),
            ),
            const SizedBox(height: 16),

            // Degree
            CustomTextField(
              label: 'Degree',
              hint: 'e.g. Bachelor of Science',
              controller: _degreeController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Degree name'),
            ),
            const SizedBox(height: 16),

            // Field of Study
            CustomTextField(
              label: 'Field of Study',
              hint: 'e.g. Computer Science',
              controller: _fieldController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Field name'),
            ),
            const SizedBox(height: 16),

            // Grade/GPA
            CustomTextField(
              label: 'Grade/GPA',
              hint: 'e.g. 3.8/4.0',
              controller: _gradeController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),

            // Start and End Date
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Start Year',
                          style: AppTextStyles.bodyMedium
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      YearDropdown(
                        value: _startYear,
                        onChanged: (val) => setState(() => _startYear = val),
                        allowFuture: true, // Education can start in future
                        allowPast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Graduation Year',
                          style: AppTextStyles.bodyMedium
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      YearDropdown(
                        value: _endYear,
                        onChanged: (val) => setState(() => _endYear = val),
                        allowFuture: true, // Graduation can be in future
                        allowPast: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Activities and societies
            CustomTextField(
              label: 'Activities and societies',
              hint: 'e.g. Debate team, Student council',
              controller: _activitiesController,
              maxLines: 3,
              maxLength: 500,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Activities'),
            ),
            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label: 'Description',
              hint: 'Describe your education experience',
              controller: _descriptionController,
              maxLines: 4,
              maxLength: 1000,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Description'),
            ),
            const SizedBox(height: 24),

            // Verify Education Section
            Text('Verify Education', style: AppTextStyles.h3),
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
                    child: _selectedVerificationTab == 0
                        ? VerificationSection(
                            type: VerificationType.truePortMe,
                            onUserSelected: (user) {
                              setState(() {
                                _selectedVerifierUser = user;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Selected verifier: ${user.name}')),
                              );
                            },
                          )
                        : VerificationSection(
                            type: VerificationType.viaEmail,
                            nameController: _verifierNameController,
                            emailController: _verifierEmailController,
                          ),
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
}
