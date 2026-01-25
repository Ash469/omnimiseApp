import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/education_model.dart';
import '../../providers/education_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/month_year_picker.dart';
import '../../widgets/common/custom_app_bar.dart';

class EditEducationScreen extends ConsumerStatefulWidget {
  final EducationModel education;

  const EditEducationScreen({super.key, required this.education});

  @override
  ConsumerState<EditEducationScreen> createState() => _EditEducationScreenState();
}

class _EditEducationScreenState extends ConsumerState<EditEducationScreen> {
  late TextEditingController _schoolController;
  late TextEditingController _degreeController;
  late TextEditingController _fieldController;
  late TextEditingController _gradeController;
  late TextEditingController _activitiesController;
  late TextEditingController _descriptionController;

  late String? _startMonth;
  late String? _startYear;
  late String? _endMonth;
  late String? _endYear;

  @override
  void initState() {
    super.initState();
    _schoolController = TextEditingController(text: widget.education.school);
    _degreeController = TextEditingController(text: widget.education.degree ?? '');
    _fieldController = TextEditingController(text: widget.education.fieldOfStudy ?? '');
    _gradeController = TextEditingController(text: widget.education.grade ?? '');
    _activitiesController = TextEditingController(text: widget.education.activities ?? '');
    _descriptionController = TextEditingController(text: widget.education.description ?? '');

    _startMonth = widget.education.startMonth;
    _startYear = widget.education.startYear;
    _endMonth = widget.education.endMonth;
    _endYear = widget.education.endYear;
  }

  @override
  void dispose() {
    _schoolController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    _gradeController.dispose();
    _activitiesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    final schoolError = Validators.validateRequired(_schoolController.text, 'School name');

    if (schoolError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(schoolError)),
      );
      return;
    }

    final updatedEducation = EducationModel(
      id: widget.education.id,
      userId: widget.education.userId,
      school: _schoolController.text,
      degree: _degreeController.text.isNotEmpty ? _degreeController.text : null,
      fieldOfStudy: _fieldController.text.isNotEmpty ? _fieldController.text : null,
      grade: _gradeController.text.isNotEmpty ? _gradeController.text : null,
      startMonth: _startMonth,
      startYear: _startYear ?? DateTime.now().year.toString(),
      endMonth: _endMonth,
      endYear: _endYear,
      activities: _activitiesController.text.isNotEmpty ? _activitiesController.text : null,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      skills: widget.education.skills,
      media: widget.education.media,
      roleTag: widget.education.roleTag,
      verificationStatus: widget.education.verificationStatus,
      isVisible: widget.education.isVisible,
      logo: widget.education.logo,
      createdAt: widget.education.createdAt,
      updatedAt: DateTime.now(),
    );

    ref.read(educationListProvider.notifier).updateEducation(updatedEducation);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Education updated successfully!'),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  void _deleteEducation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Delete Education?', style: AppTextStyles.h3),
        content: Text('This action cannot be undone.', style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              ref.read(educationListProvider.notifier).deleteEducation(widget.education.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Education deleted'),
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
      appBar: CustomAppBar(
        title: 'Edit Education',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _deleteEducation,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _saveChanges,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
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
              label: 'School/University Name',
              controller: _schoolController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'School name'),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Degree',
              controller: _degreeController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Field of Study',
              controller: _fieldController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Grade/GPA',
              controller: _gradeController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Start Year',
                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      YearDropdown(
                        value: _startYear,
                        onChanged: (val) => setState(() => _startYear = val),
                        allowFuture: true,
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
                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      YearDropdown(
                        value: _endYear,
                        onChanged: (val) => setState(() => _endYear = val),
                        allowFuture: true,
                        allowPast: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Activities and societies',
              controller: _activitiesController,
              maxLines: 3,
              maxLength: 500,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Description',
              controller: _descriptionController,
              maxLines: 4,
              maxLength: 1000,
            ),
          ],
        ),
      ),
    );
  }
}