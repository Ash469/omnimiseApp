import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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
      backgroundColor: const Color(0xFFF5F7FA),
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFC9FFF1).withOpacity(0.3),
              const Color(0xFFABF8F2).withOpacity(0.3),
              const Color(0xFFC8EAE6).withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              //_buildAuroraHeader(context),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // School/University
                      CustomTextField(
                        label: 'School/University Name',
                        hint: 'Enter school name',
                        controller: _schoolController,
                        icon: Icons.school_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Degree
                      CustomTextField(
                        label: 'Degree',
                        hint: 'e.g. Bachelor of Science',
                        controller: _degreeController,
                        icon: Icons.workspace_premium_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Field of Study
                      CustomTextField(
                        label: 'Field of Study',
                        hint: 'e.g. Computer Science',
                        controller: _fieldController,
                        icon: Icons.interests_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Grade/GPA
                      CustomTextField(
                        label: 'Grade/GPA',
                        hint: 'e.g. 3.8/4.0',
                        controller: _gradeController,
                        icon: Icons.grade_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Year Selection with Aurora Style
                      _buildAuroraYearSection(),
                      const SizedBox(height: 20),

                      // Activities
                      CustomTextField(
                        label: 'Activities and societies',
                        hint: 'e.g. Debate team, Student council',
                        controller: _activitiesController,
                        maxLines: 3,
                        icon: Icons.groups_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Description
                      CustomTextField(
                        label: 'Description',
                        hint: 'Describe your education experience',
                        controller: _descriptionController,
                        maxLines: 4,
                        icon: Icons.description_rounded,
                      ),
                      const SizedBox(height: 30),

                      // Verification Section
                      _buildAuroraVerificationSection(),
                      const SizedBox(height: 30),

                      // Document Upload
                      DocumentUpload(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// Aurora Year Section
  Widget _buildAuroraYearSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Start Year',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey[200]!,
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        color: const Color(0xFF63B1A8),
                        size: 20
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: YearDropdown(
                        value: _startYear,
                        onChanged: (val) => setState(() => _startYear = val),
                        allowFuture: true,
                        allowPast: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Graduation Year',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey[200]!,
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.event_rounded,
                        color: const Color(0xFF63B1A8),
                        size: 20
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: YearDropdown(
                        value: _endYear,
                        onChanged: (val) => setState(() => _endYear = val),
                        allowFuture: true,
                        allowPast: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

// Aurora Verification Section
  Widget _buildAuroraVerificationSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFC5EDE7).withOpacity(0.5),
            const Color(0xFFB5F1E9).withOpacity(0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      const Color(0xFF63B1A8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Verify Education',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Verification Tabs
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedVerificationTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: _selectedVerificationTab == 0
                            ? LinearGradient(
                          colors: [
                            AppColors.primary,
                            const Color(0xFF63B1A8),
                          ],
                        )
                            : null,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'TruePortMe',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _selectedVerificationTab == 0
                              ? Colors.white
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedVerificationTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: _selectedVerificationTab == 1
                            ? LinearGradient(
                          colors: [
                            AppColors.primary,
                            const Color(0xFF63B1A8),
                          ],
                        )
                            : null,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Via Email',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _selectedVerificationTab == 1
                              ? Colors.white
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _selectedVerificationTab == 0
              ? VerificationSection(
            type: VerificationType.truePortMe,
            onUserSelected: (user) {
              setState(() => _selectedVerifierUser = user);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Selected verifier: ${user.name}')),
              );
            },
          )
              : VerificationSection(
            type: VerificationType.viaEmail,
            nameController: _verifierNameController,
            emailController: _verifierEmailController,
          ),
        ],
      ),
    );
  }


}
