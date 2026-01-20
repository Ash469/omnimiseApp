import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/experience_model.dart';
import '../providers/experience_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/validators.dart';
import '../widgets/common/custom_text_field.dart';
import '../widgets/month_year_picker.dart';
import '../widgets/custom_app_bar.dart';

class EditExperienceScreen extends ConsumerStatefulWidget {
  final ExperienceModel experience;

  const EditExperienceScreen({super.key, required this.experience});

  @override
  ConsumerState<EditExperienceScreen> createState() =>
      _EditExperienceScreenState();
}

class _EditExperienceScreenState extends ConsumerState<EditExperienceScreen> {
  late TextEditingController _titleController;
  late TextEditingController _companyController;
  late TextEditingController _locationController;
  late TextEditingController _descriptionController;

  late String? _employmentType;
  late String? _locationType;
  late String? _startMonth;
  late String? _startYear;
  late String? _endMonth;
  late String? _endYear;
  late bool _currentlyWorking;
  late List<String> _skills;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.experience.title);
    _companyController = TextEditingController(text: widget.experience.company);
    _locationController =
        TextEditingController(text: widget.experience.location ?? '');
    _descriptionController =
        TextEditingController(text: widget.experience.description ?? '');

    _employmentType = widget.experience.employmentType;
    _locationType = widget.experience.locationType;
    _startMonth = widget.experience.startMonth;
    _startYear = widget.experience.startYear;
    _endMonth = widget.experience.endMonth;
    _endYear = widget.experience.endYear;
    _currentlyWorking = widget.experience.currentlyWorking;
    _skills = List.from(widget.experience.skills);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    // Validate required fields
    final titleError = Validators.validateRequired(_titleController.text, 'Title');
    final companyError = Validators.validateRequired(_companyController.text, 'Company');

    if (titleError != null || companyError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(titleError ?? companyError!)),
      );
      return;
    }
    final updatedExperience = ExperienceModel(
      id: widget.experience.id,
      userId: widget.experience.userId,
      title: _titleController.text,
      employmentType: _employmentType,
      company: _companyController.text,
      location:
          _locationController.text.isNotEmpty ? _locationController.text : null,
      locationType: _locationType,
      currentlyWorking: _currentlyWorking,
      startMonth: _startMonth,
      startYear: _startYear,
      endMonth: _endMonth,
      endYear: _endYear,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      skills: _skills,
      media: widget.experience.media,
      verificationStatus: widget.experience.verificationStatus,
      isVisible: widget.experience.isVisible,
      createdAt: widget.experience.createdAt,
      updatedAt: DateTime.now(),
    );

    ref.read(experienceListProvider.notifier).updateExperience(updatedExperience);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Experience updated successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _deleteExperience() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Experience?', style: AppTextStyles.h3),
        content: Text(
          'This action cannot be undone.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(experienceListProvider.notifier)
                  .deleteExperience(widget.experience.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to profile
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Experience deleted'),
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
      appBar: CustomAppBar(
        title: 'Edit Experience',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: _deleteExperience,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _saveChanges,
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
            CustomTextField(
              label: 'Title',
              controller: _titleController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Title'),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _employmentType,
                  isExpanded: true,
                  items: [
                    'Full-time',
                    'Part-time',
                    'Self-employed',
                    'Freelance',
                    'Contract',
                    'Internship',
                    'Apprenticeship',
                    'Seasonal'
                  ].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _employmentType = val!),
                ),
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Company',
              controller: _companyController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Company'),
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
              title: Text('Currently working here',
                  style: AppTextStyles.bodyMedium),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
            ),
            const SizedBox(height: 16),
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
                        allowFuture: false, // Experience can't start in future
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
                          allowFuture: false, // Experience can't end in future
                          allowPast: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Location',
              controller: _locationController,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Location'),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Description',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
              required: true,
              autoValidate: true,
              validator: (value) => Validators.validateRequired(value, 'Description'),
            ),
          ],
        ),
      ),
    );
  }
}
