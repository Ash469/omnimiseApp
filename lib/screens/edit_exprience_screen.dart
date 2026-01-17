import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/experience_model.dart';
import '../providers/experience_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/common/custom_text_field.dart';
import '../widgets/month_year_picker.dart';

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

    ref
        .read(experienceListProvider.notifier)
        .updateExperience(updatedExperience);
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
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Edit Experience', style: AppTextStyles.h2),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: _deleteExperience,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _saveChanges,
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
            CustomTextField(
              label: 'Title',
              controller: _titleController,
              required: true,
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
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Location',
              controller: _locationController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Description',
              hint: 'Describe your responsibilities and achievements',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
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
                        onMonthChanged: (val) =>
                            setState(() => _startMonth = val),
                        onYearChanged: (val) =>
                            setState(() => _startYear = val),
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
                          onMonthChanged: (val) =>
                              setState(() => _endMonth = val),
                          onYearChanged: (val) =>
                              setState(() => _endYear = val),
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
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Description',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
            ),
          ],
        ),
      ),
    );
  }
}
