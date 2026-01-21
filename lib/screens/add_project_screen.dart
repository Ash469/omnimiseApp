import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/widgets/documents_upload.dart';
import 'package:uuid/uuid.dart';
import '../providers/project_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/validators.dart';
import '../widgets/common/custom_text_field.dart';
import '../models/project_model.dart';
import '../widgets/month_year_picker.dart';
import '../widgets/verification_section.dart';
import '../widgets/verification_tabs.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';

class AddProjectScreen extends ConsumerStatefulWidget {
  const AddProjectScreen({super.key});

  @override
  ConsumerState<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends ConsumerState<AddProjectScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _urlController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  bool _isCurrentRole = false;
  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  bool _currentlyWorking = false;
  int _selectedVerificationTab = 0; // 0: TruePortMe, 1: Via Email
  // ignore: unused_field
  UserModel? _selectedVerifierUser;
  final List<String> _techStack = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final titleError = Validators.validateRequired(_titleController.text, 'Project title');
    final urlError = _urlController.text.isNotEmpty
        ? Validators.validateUrl(_urlController.text)
        : null;

    if (titleError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(titleError)),
      );
      return;
    }

    if (urlError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(urlError)),
      );
      return;
    }

    // Rest of the method remains the same...

    final project = ProjectModel(
      id: const Uuid().v4(),
      userId: user.id,
      title: _titleController.text,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      url: _urlController.text.isNotEmpty ? _urlController.text : null,
      currentlyWorking: _currentlyWorking,
      startMonth: _startMonth,
      startYear: _startYear,
      endMonth: _endMonth,
      endYear: _endYear,
      skills: _techStack,
      image: null,
      media: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final savedProj =
          await ref.read(projectListProvider.notifier).addProject(project);

      // Trigger verification if verifier is selected
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        await ApiService().createVerificationRequest({
          'itemId': savedProj.id,
          'itemType': 'projects',
          'verifierId': _selectedVerifierUser!.id,
          'message': 'Please verify my project: ${_titleController.text}',
        });
      } else if (_selectedVerificationTab == 1 &&
          _verifierEmailController.text.isNotEmpty) {
        await ApiService().createVerificationRequest({
          'itemId': savedProj.id,
          'itemType': 'projects',
          'verifierName': _verifierNameController.text,
          'verifierEmail': _verifierEmailController.text,
          'message': 'Please verify my project: ${_titleController.text}',
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Project saved and verification requested')),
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

  void _addTechStack(String tech) {
    if (tech.isNotEmpty && !_techStack.contains(tech)) {
      setState(() => _techStack.add(tech));
    }
  }

  void _removeTechStack(String tech) {
    setState(() => _techStack.remove(tech));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Add Project',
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
              onPressed: _saveProject,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Post',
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
              const Color(0xFFFCE4EC).withOpacity(0.3),
              const Color(0xFFF3E5F5).withOpacity(0.3),
              const Color(0xFFE3F2FD).withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Aurora Header
              //_buildAuroraHeader(context),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Project Title
                      CustomTextField(
                        label: 'Project Title',
                        hint: 'e.g. Mobile Banking App',
                        controller: _titleController,
                        icon: Icons.rocket_launch_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Description
                      CustomTextField(
                        label: 'Description',
                        hint: 'What was your specific contribution?',
                        controller: _descriptionController,
                        maxLines: 5,
                        icon: Icons.description_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Project Link
                      CustomTextField(
                        label: 'Project Link',
                        hint: 'https://github.com/project',
                        controller: _urlController,
                        icon: Icons.link_rounded,
                      ),
                      const SizedBox(height: 20),

                      // Tech Stack with Aurora Style
                      _buildAuroraTechStack(),
                      const SizedBox(height: 20),

                      // Currently Working Checkbox
                      _buildAuroraCheckbox(
                        value: _currentlyWorking,
                        label: 'I am currently working on this project',
                        onChanged: (val) => setState(() {
                          _currentlyWorking = val!;
                          if (_currentlyWorking) {
                            _endMonth = null;
                            _endYear = null;
                          }
                        }),
                      ),
                      const SizedBox(height: 20),

                      // Date Section
                      _buildAuroraDateSection(),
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

  Widget _buildAuroraTechStack() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tech Stack',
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
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ..._techStack.map((tech) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.2),
                      const Color(0xFF5CB6B0).withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tech,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _removeTechStack(tech),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              )),
              GestureDetector(
                onTap: _showTechStackDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        const Color(0xFF5EAA9F),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5EAA9F).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'Add Tech',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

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
          // Info Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'OPTIONAL: REQUEST CONFIRMATION',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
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
                          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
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
                          color: _selectedVerificationTab == 0 ? Colors.white : Colors.grey[600],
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
                          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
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
                          color: _selectedVerificationTab == 1 ? Colors.white : Colors.grey[600],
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


  void _showTechStackDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Technology', style: AppTextStyles.h3),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g. React, Node.js',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _addTechStack(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

