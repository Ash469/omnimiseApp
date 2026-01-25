import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/project_model.dart';
import '../../../providers/project_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../utils/validators.dart';
import '../../../widgets/common/custom_text_field.dart';
import '../../../widgets/month_year_picker.dart';

class EditProjectScreen extends ConsumerStatefulWidget {
  final ProjectModel project;

  const EditProjectScreen({super.key, required this.project});

  @override
  ConsumerState<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends ConsumerState<EditProjectScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _urlController;

  late String? _startMonth;
  late String? _startYear;
  late String? _endMonth;
  late String? _endYear;
  late bool _currentlyWorking;
  late List<String> _skills;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.project.title);
    _descriptionController = TextEditingController(text: widget.project.description ?? '');
    _urlController = TextEditingController(text: widget.project.url ?? '');

    _startMonth = widget.project.startMonth;
    _startYear = widget.project.startYear;
    _endMonth = widget.project.endMonth;
    _endYear = widget.project.endYear;
    _currentlyWorking = widget.project.currentlyWorking;
    _skills = List.from(widget.project.skills);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    final titleError = Validators.validateRequired(_titleController.text, 'Project title');
    final urlError = _urlController.text.isNotEmpty ? Validators.validateUrl(_urlController.text) : null;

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

    final updatedProject = ProjectModel(
      id: widget.project.id,
      userId: widget.project.userId,
      title: _titleController.text,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      url: _urlController.text.isNotEmpty ? _urlController.text : null,
      skills: _skills,
      currentlyWorking: _currentlyWorking,
      startMonth: _startMonth,
      startYear: _startYear,
      endMonth: _endMonth,
      endYear: _endYear,
      image: widget.project.image,
      media: widget.project.media,
      createdAt: widget.project.createdAt,
      updatedAt: DateTime.now(),
    );

    ref.read(projectListProvider.notifier).updateProject(updatedProject);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Project updated successfully!'),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  void _deleteProject() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Delete Project?', style: AppTextStyles.h3),
        content: Text('This action cannot be undone.', style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              ref.read(projectListProvider.notifier).deleteProject(widget.project.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Project deleted'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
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
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _deleteProject,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _saveChanges,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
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
              controller: _titleController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Project title'),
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
              keyboardType: TextInputType.url,
              autoValidate: true,
              validator: (value) => Validators.validateUrl(value, required: false),
            ),
            const SizedBox(height: 16),

            Text('Tech Stack',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._skills.map((tech) => Chip(
                  label: Text(tech, style: GoogleFonts.inter(fontSize: 13)),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () => setState(() => _skills.remove(tech)),
                  backgroundColor: AppColors.textPrimary.withOpacity(0.1),
                  labelStyle: GoogleFonts.inter(color: AppColors.textPrimary),
                )),
                ActionChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 18, color: AppColors.accent),
                      SizedBox(width: 4),
                      Text('Add', style: TextStyle(color: AppColors.accent)),
                    ],
                  ),
                  onPressed: () => _showTechStackDialog(),
                  backgroundColor: AppColors.background,
                  side: BorderSide(color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 16),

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
              activeColor: AppColors.accent,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Start Date',
                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      MonthYearPicker(
                        month: _startMonth,
                        year: _startYear,
                        onMonthChanged: (val) => setState(() => _startMonth = val),
                        onYearChanged: (val) => setState(() => _startYear = val),
                        allowFuture: true,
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
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        MonthYearPicker(
                          month: _endMonth,
                          year: _endYear,
                          onMonthChanged: (val) => setState(() => _endMonth = val),
                          onYearChanged: (val) => setState(() => _endYear = val),
                          allowFuture: true,
                          allowPast: true,
                        ),
                      ],
                    ),
                  ),
              ],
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
        backgroundColor: AppColors.background,
        title: Text('Add Technology', style: AppTextStyles.h3),
        content: TextField(
          controller: controller,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'e.g. React, Node.js',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.textPrimary.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.textPrimary.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.accent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty && !_skills.contains(controller.text)) {
                setState(() => _skills.add(controller.text));
              }
              Navigator.pop(context);
            },
            child: Text('Add', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }
}