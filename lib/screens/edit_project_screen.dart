import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/project_model.dart';
import '../providers/project_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/common/custom_text_field.dart';
import '../widgets/month_year_picker.dart';

class EditProjectScreen extends ConsumerStatefulWidget {
  final ProjectModel project;

  const EditProjectScreen({super.key, required this.project});

  @override
  ConsumerState<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends ConsumerState<EditProjectScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _urlController;

  late int? _startMonth;
  late int? _startYear;
  late int? _endMonth;
  late int? _endYear;
  late bool _isCurrentlyWorking;
  late bool _portfolioHighlight;
  late List<String> _techStack;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.project.name);
    _descriptionController = TextEditingController(text: widget.project.description ?? '');
    _urlController = TextEditingController(text: widget.project.projectUrl ?? '');

    _startMonth = widget.project.startMonth;
    _startYear = widget.project.startYear;
    _endMonth = widget.project.endMonth;
    _endYear = widget.project.endYear;
    _isCurrentlyWorking = widget.project.isCurrentlyWorking;
    _portfolioHighlight = widget.project.portfolioHighlight;
    _techStack = List.from(widget.project.techStack);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    final updatedProject = ProjectModel(
      id: widget.project.id,
      userId: widget.project.userId,
      name: _nameController.text,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      projectUrl: _urlController.text.isNotEmpty ? _urlController.text : null,
      techStack: _techStack,
      isCurrentlyWorking: _isCurrentlyWorking,
      startMonth: _startMonth,
      startYear: _startYear,
      endMonth: _endMonth,
      endYear: _endYear,
      skills: widget.project.skills,
      portfolioHighlight: _portfolioHighlight,
      createdAt: widget.project.createdAt,
      updatedAt: DateTime.now(),
    );

    ref.read(projectListProvider.notifier).updateProject(updatedProject);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Project updated successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _deleteProject() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Project?', style: AppTextStyles.h3),
        content: Text('This action cannot be undone.', style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(projectListProvider.notifier).deleteProject(widget.project.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Project deleted'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Edit Project', style: AppTextStyles.h2),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: _deleteProject,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _saveChanges,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
            CustomTextField(
              label: 'Project Title',
              controller: _nameController,
              required: true,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Description',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Project Link',
              controller: _urlController,
            ),
            const SizedBox(height: 16),

            Text('Tech Stack', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._techStack.map((tech) => Chip(
                  label: Text(tech, style: AppTextStyles.bodySmall),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () => setState(() => _techStack.remove(tech)),
                  backgroundColor: AppColors.lightGreen,
                )),
                ActionChip(
                  label: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 18, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text('Add', style: TextStyle(color: AppColors.primary)),
                    ],
                  ),
                  onPressed: () => _showTechStackDialog(),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 16),

            CheckboxListTile(
              value: _portfolioHighlight,
              onChanged: (val) => setState(() => _portfolioHighlight = val!),
              title: Text('Portfolio Highlight', style: AppTextStyles.bodyMedium),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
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
              if (controller.text.isNotEmpty && !_techStack.contains(controller.text)) {
                setState(() => _techStack.add(controller.text));
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}