import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/project_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/common/custom_text_field.dart';
import '../widgets/common/custom_button.dart';
import '../models/project_model.dart';
import '../providers/portfolio_provider.dart';

class AddProjectScreen extends ConsumerStatefulWidget {
  const AddProjectScreen({super.key});

  @override
  ConsumerState<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends ConsumerState<AddProjectScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _urlController = TextEditingController();
  final _managerNameController = TextEditingController();
  final _managerEmailController = TextEditingController();
  final _orgEmailController = TextEditingController();

  int? _startMonth;
  int? _startYear;
  int? _endMonth;
  int? _endYear;
  bool _isCurrentlyWorking = false;
  bool _portfolioHighlight = false;
  int _selectedVerificationTab = 0;
  List<String> _techStack = [];
  List<String> _skills = [];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _managerNameController.dispose();
    _managerEmailController.dispose();
    _orgEmailController.dispose();
    super.dispose();
  }

  void _saveProject() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter project name')),
      );
      return;
    }

    final project = ProjectModel(
      id: const Uuid().v4(),
      userId: ref.read(currentUserProvider).id,
      name: _nameController.text,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      projectUrl: _urlController.text.isNotEmpty ? _urlController.text : null,
      techStack: _techStack,
      isCurrentlyWorking: _isCurrentlyWorking,
      startMonth: _startMonth,
      startYear: _startYear,
      endMonth: _endMonth,
      endYear: _endYear,
      skills: _skills,
      portfolioHighlight: _portfolioHighlight,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    ref.read(projectListProvider.notifier).addProject(project);
    Navigator.pop(context);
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
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
        ),
        leadingWidth: 80,
        title: Text('Add Project', style: AppTextStyles.h2),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _saveProject,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text('Post', style: AppTextStyles.button),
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
              controller: _nameController,
              required: true,
            ),
            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label: 'Description',
              hint: 'What was your specific contribution?',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
            ),
            const SizedBox(height: 16),

            // Project Link
            CustomTextField(
              label: 'Project Link',
              hint: 'https://github.com/project',
              controller: _urlController,
              //prefixIcon: const Icon(Icons.link, color: AppColors.iconGray),
            ),
            const SizedBox(height: 16),

            // Tech Stack
            Text('Tech Stack', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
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
                      Text('Add', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary)),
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
              value: _isCurrentlyWorking,
              onChanged: (val) => setState(() {
                _isCurrentlyWorking = val!;
                if (_isCurrentlyWorking) {
                  _endMonth = null;
                  _endYear = null;
                }
              }),
              title: Text('I am currently working on this project', style: AppTextStyles.bodyMedium),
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
                      Text('Start Date', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      _MonthYearPicker(
                        month: _startMonth,
                        year: _startYear,
                        onMonthChanged: (val) => setState(() => _startMonth = val),
                        onYearChanged: (val) => setState(() => _startYear = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (!_isCurrentlyWorking)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End Date', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        _MonthYearPicker(
                          month: _endMonth,
                          year: _endYear,
                          onMonthChanged: (val) => setState(() => _endMonth = val),
                          onYearChanged: (val) => setState(() => _endYear = val),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Portfolio Highlights Toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star_outline, color: AppColors.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Portfolio Highlights', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                          'Feature on your profile',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _portfolioHighlight,
                    onChanged: (val) => setState(() => _portfolioHighlight = val),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Verify Project Section
            Text('Verify this Project', style: AppTextStyles.h3),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified, color: AppColors.primary, size: 20),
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
                        child: _VerificationTab(
                          label: 'Manager',
                          isSelected: _selectedVerificationTab == 0,
                          onTap: () => setState(() => _selectedVerificationTab = 0),
                        ),
                      ),
                      Expanded(
                        child: _VerificationTab(
                          label: 'Organization',
                          isSelected: _selectedVerificationTab == 1,
                          onTap: () => setState(() => _selectedVerificationTab = 1),
                        ),
                      ),
                      Expanded(
                        child: _VerificationTab(
                          label: 'Document',
                          isSelected: _selectedVerificationTab == 2,
                          onTap: () => setState(() => _selectedVerificationTab = 2),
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
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationContent() {
    switch (_selectedVerificationTab) {
      case 0:
        return _ManagerVerification(
          nameController: _managerNameController,
          emailController: _managerEmailController,
        );
      case 1:
        return _OrganizationVerification(emailController: _orgEmailController);
      case 2:
        return _DocumentVerification();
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

class _MonthYearPicker extends StatelessWidget {
  final int? month;
  final int? year;
  final ValueChanged<int?>? onMonthChanged;
  final ValueChanged<int?>? onYearChanged;

  const _MonthYearPicker({
    this.month,
    this.year,
    this.onMonthChanged,
    this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final currentYear = DateTime.now().year;
    final years = List.generate(80, (index) => currentYear + 10 - index);

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: month,
                hint: Text('Month', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: List.generate(12, (index) {
                  return DropdownMenuItem(
                    value: index + 1,
                    child: Text(months[index]),
                  );
                }),
                onChanged: onMonthChanged,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: year,
                hint: Text('Year', style: AppTextStyles.bodySmall),
                isExpanded: true,
                items: years.map((y) {
                  return DropdownMenuItem(value: y, child: Text(y.toString()));
                }).toList(),
                onChanged: onYearChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VerificationTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _VerificationTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _ManagerVerification extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;

  const _ManagerVerification({
    required this.nameController,
    required this.emailController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MANAGER/LEAD NAME', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(hint: 'Enter full name', controller: nameController),
        const SizedBox(height: 16),
        Text('WORK EMAIL ADDRESS', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(
          hint: 'email@company.com',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }
}

class _OrganizationVerification extends StatelessWidget {
  final TextEditingController emailController;

  const _OrganizationVerification({required this.emailController});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LINK HR EMAIL', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(
          hint: 'Official company/institution',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }
}

class _DocumentVerification extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_upload, color: AppColors.primary, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upload Documentation',
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Screenshots, PDF, or Zip files',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}