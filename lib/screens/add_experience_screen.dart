import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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
      backgroundColor: const Color(0xFFF5F7FA),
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFE8F5E9).withOpacity(0.3),
              const Color(0xFFE3F2FD).withOpacity(0.3),
              const Color(0xFFFCE4EC).withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom Aurora Header
              //_buildAuroraHeader(context),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Field with Aurora Style
                      CustomTextField(
                        label: 'Title',
                        hint: 'e.g. Senior Product Designer',
                        controller: _titleController,
                        icon: Icons.work_outline_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Employment Type with Aurora Dropdown
                      _buildAuroraDropdown(
                        label: 'Employment Type',
                        value: _employmentType,
                        items: [
                          'Full-time',
                          'Part-time',
                          'Self-employed',
                          'Freelance',
                          'Contract',
                          'Internship',
                          'Apprenticeship',
                          'Seasonal'
                        ],
                        onChanged: (val) => setState(() => _employmentType = val!),
                        icon: Icons.business_center_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Company Field
                      CustomTextField(
                        label: 'Company or Organization',
                        hint: 'e.g. Stripe',
                        controller: _companyController,
                        icon: Icons.apartment_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Current Role Aurora Checkbox
                      _buildAuroraCheckbox(
                        value: _isCurrentRole,
                        label: 'I am currently working in this role',
                        onChanged: (val) => setState(() {
                          _isCurrentRole = val!;
                          if (_isCurrentRole) {
                            _endMonth = null;
                            _endYear = null;
                          }
                        }),
                      ),
                      const SizedBox(height: 20),

                      // Date Pickers with Aurora Style
                      _buildAuroraDateSection(),
                      const SizedBox(height: 20),

                      // Location Field
                      CustomTextField(
                        label: 'Location',
                        hint: 'e.g. San Francisco, CA',
                        controller: _locationController,
                        icon: Icons.location_on_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Location Type Dropdown
                      _buildAuroraDropdown(
                        label: 'Location Type',
                        value: _locationType,
                        items: ['On-site', 'Hybrid', 'Remote'],
                        onChanged: (val) => setState(() => _locationType = val!),
                        icon: Icons.place_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Description Field
                      CustomTextField(
                        label: 'Description',
                        hint: 'Describe your responsibilities and achievements',
                        controller: _descriptionController,
                        maxLines: 5,
                        icon: Icons.description_rounded,
                      ),
                      const SizedBox(height: 30),

                      // Verification Section with Aurora Style
                      _buildAuroraVerificationSection(),
                      const SizedBox(height: 30),

                      // Document Upload with Aurora Style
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

  Widget _buildAuroraDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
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
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: const Color(0xFF1A1A1A),
                    ),
                    items: items.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

// Aurora Checkbox Widget
  Widget _buildAuroraCheckbox({
    required bool value,
    required String label,
    required Function(bool?) onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.all(16),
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
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                gradient: value
                    ? LinearGradient(
                  colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                )
                    : null,
                color: value ? null : Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: value
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

// Aurora Date Section Widget
  Widget _buildAuroraDateSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Start Date',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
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
                child: MonthYearPicker(
                  month: _startMonth,
                  year: _startYear,
                  onMonthChanged: (val) => setState(() => _startMonth = val),
                  onYearChanged: (val) => setState(() => _startYear = val),
                  allowFuture: false,
                  allowPast: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        if (!_isCurrentRole)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'End Date',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: MonthYearPicker(
                    month: _endMonth,
                    year: _endYear,
                    onMonthChanged: (val) => setState(() => _endMonth = val),
                    onYearChanged: (val) => setState(() => _endYear = val),
                    allowFuture: false,
                    allowPast: true,
                    startMonth: _startMonth,
                    startYear: _startYear,
                    isEndDate: true,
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
            const Color(0xFFE8F5E9).withOpacity(0.5),
            const Color(0xFFE3F2FD).withOpacity(0.5),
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
                      AppColors.primary.withOpacity(0.7)
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                    Icons.verified_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Request Verification',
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
                          colors: [AppColors.primary, AppColors.primary
                              .withOpacity(0.7)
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
                          colors: [AppColors.primary, AppColors.primary
                              .withOpacity(0.7)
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
          _buildVerificationContent(),
        ],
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
