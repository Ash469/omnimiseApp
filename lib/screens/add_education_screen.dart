import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/education_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/common/custom_text_field.dart';
import '../widgets/common/custom_button.dart';
import '../models/education_model.dart';
import '../providers/portfolio_provider.dart';
import '../widgets/documents_upload.dart';
import '../widgets/month_year_picker.dart';
import '../widgets/verification_section.dart';
import '../widgets/verification_tabs.dart';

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
  final _peerNameController = TextEditingController();
  final _peerEmailController = TextEditingController();
  final _instituteEmailController = TextEditingController();

  int? _startMonth;
  int? _startYear;
  int? _endMonth;
  int? _endYear;
  bool _notifyNetwork = false;
  int _selectedVerificationTab = 0; // 0: Admin/Peer, 1: Institute Email

  @override
  void dispose() {
    _schoolController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    _gradeController.dispose();
    _activitiesController.dispose();
    _descriptionController.dispose();
    _peerNameController.dispose();
    _peerEmailController.dispose();
    super.dispose();
  }

  void _saveEducation() {
    if (_schoolController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter school name')),
      );
      return;
    }

    final education = EducationModel(
      id: const Uuid().v4(),
      userId: ref.read(currentUserProvider).id,
      school: _schoolController.text,
      degree: _degreeController.text.isNotEmpty ? _degreeController.text : null,
      fieldOfStudy:
      _fieldController.text.isNotEmpty ? _fieldController.text : null,
      grade: _gradeController.text.isNotEmpty ? _gradeController.text : null,
      startMonth: _startMonth,
      startYear: _startYear ?? DateTime.now().year,
      endMonth: _endMonth,
      endYear: _endYear,
      activities: _activitiesController.text.isNotEmpty
          ? _activitiesController.text
          : null,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      skills: [],
      notifyNetwork: _notifyNetwork,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    ref.read(educationListProvider.notifier).addEducation(education);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel',
              style:
              AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
        ),
        leadingWidth: 80,
        title: Text('Add Education', style: AppTextStyles.h2),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _saveEducation,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: Text('Save', style: AppTextStyles.button),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notify Network Toggle
            Container(
              padding: const EdgeInsets.all(16),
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
                        Text('Notify network',
                            style: AppTextStyles.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                          'Turn on to notify your network of key profile changes',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _notifyNetwork,
                    onChanged: (val) => setState(() => _notifyNetwork = val),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // School/University Name
            CustomTextField(
              label: 'School/University Name',
              hint: 'Enter school name',
              controller: _schoolController,
              required: true,
            ),
            const SizedBox(height: 16),

            // Degree
            CustomTextField(
              label: 'Degree',
              hint: 'e.g. Bachelor of Science',
              controller: _degreeController,
            ),
            const SizedBox(height: 16),

            // Field of Study
            CustomTextField(
              label: 'Field of Study',
              hint: 'e.g. Computer Science',
              controller: _fieldController,
            ),
            const SizedBox(height: 16),

            // Grade/GPA
            CustomTextField(
              label: 'Grade/GPA',
              hint: 'e.g. 3.8/4.0',
              controller: _gradeController,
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
            ),
            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label: 'Description',
              hint: 'Describe your education experience',
              controller: _descriptionController,
              maxLines: 4,
              maxLength: 1000,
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
                          label: 'Admin/Peer',
                          isSelected: _selectedVerificationTab == 0,
                          onTap: () =>
                              setState(() => _selectedVerificationTab = 0),
                        ),
                      ),
                      Expanded(
                        child: VerificationTab(
                          label: 'Institution',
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
                      type: VerificationType.adminPeer,
                      nameController: _peerNameController,
                      emailController: _peerEmailController,
                    )

                    : VerificationSection(
                      type: VerificationType.institute,
                      emailController: _instituteEmailController,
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


