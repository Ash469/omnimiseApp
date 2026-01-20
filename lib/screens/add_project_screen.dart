import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Title
            CustomTextField(
              label: 'Project Title',
              hint: 'e.g. Mobile Banking App',
              controller: _titleController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Project title'),
            ),
            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label: 'Description',
              hint: 'What was your specific contribution?',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Description'),
            ),
            const SizedBox(height: 16),

            // Project Link
            CustomTextField(
              label: 'Project Link',
              hint: 'https://github.com/project',
              controller: _urlController,
              keyboardType: TextInputType.url,
              autoValidate: true,
              validator: (value) => Validators.validateUrl(value, required: false),
            ),
            const SizedBox(height: 16),

            // Tech Stack
            Text('Tech Stack',
                style: AppTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._techStack.map((tech) => Chip(
                      label: Text(tech, style: AppTextStyles.bodySmall),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () => _removeTechStack(tech),
                      backgroundColor: AppColors.lightGreen,
                    )),
                ActionChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 18, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text('Add',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.primary)),
                    ],
                  ),
                  onPressed: () => _showTechStackDialog(),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Currently Working Checkbox
            CheckboxListTile(
              value: _currentlyWorking,
              onChanged: (val) => setState(() {
                _currentlyWorking = val!;
                if (_currentlyWorking) {
                  _endMonth = null;
                  _endYear = null;
                }
              }),
              title: Text('I am currently working on this project',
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
                        allowFuture: true, // Projects can start in future
                        allowPast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (!_currentlyWorking)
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
                          allowFuture: true, // Projects can end in future
                          allowPast: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Verify Project Section
            Text('Verify this Project', style: AppTextStyles.h3),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withAlpha(128),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'OPTIONAL: REQUEST CONFIRMATION',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
            const SizedBox(height: 10),
            const DocumentUpload(),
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

//
// class _ManagerVerification extends StatelessWidget {
//   final TextEditingController nameController;
//   final TextEditingController emailController;
//
//   const _ManagerVerification({
//     required this.nameController,
//     required this.emailController,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('MANAGER/LEAD NAME', style: AppTextStyles.label),
//         const SizedBox(height: 8),
//         CustomTextField(hint: 'Enter full name', controller: nameController),
//         const SizedBox(height: 16),
//         Text('WORK EMAIL ADDRESS', style: AppTextStyles.label),
//         const SizedBox(height: 8),
//         CustomTextField(
//           hint: 'email@company.com',
//           controller: emailController,
//           keyboardType: TextInputType.emailAddress,
//         ),
//       ],
//     );
//   }
// }
//
// class _OrganizationVerification extends StatelessWidget {
//   final TextEditingController emailController;
//
//   const _OrganizationVerification({required this.emailController});
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('LINK HR EMAIL', style: AppTextStyles.label),
//         const SizedBox(height: 8),
//         CustomTextField(
//           hint: 'Official company/institution',
//           controller: emailController,
//           keyboardType: TextInputType.emailAddress,
//         ),
//       ],
//     );
//   }
// }
