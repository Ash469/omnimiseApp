import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/experience_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/common/custom_text_field.dart';
import '../models/experience_model.dart';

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
  final _colleagueNameController = TextEditingController();
  final _colleagueEmailController = TextEditingController();
  final _hrEmailController = TextEditingController();

  EmploymentType _employmentType = EmploymentType.fullTime;
  LocationType _locationType = LocationType.onSite;
  int? _startMonth;
  int? _startYear;
  int? _endMonth;
  int? _endYear;
  bool _isCurrentRole = false;
  bool _notifyNetwork = false;
  int _selectedVerificationTab = 0; // 0: Colleague, 1: HR Email, 2: Document
  List<String> _skills = [];

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _headlineController.dispose();
    _colleagueNameController.dispose();
    _colleagueEmailController.dispose();
    _hrEmailController.dispose();
    super.dispose();
  }

  void _saveExperience() {
    if (_titleController.text.isEmpty || _companyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields')),
      );
      return;
    }

    final experience = ExperienceModel(
      id: const Uuid().v4(),
      userId: ref.read(currentUserProvider).id,
      title: _titleController.text,
      employmentType: _employmentType,
      company: _companyController.text,
      location:
          _locationController.text.isNotEmpty ? _locationController.text : null,
      locationType: _locationType,
      isCurrentRole: _isCurrentRole,
      startMonth: _startMonth,
      startYear: _startYear ?? DateTime.now().year,
      endMonth: _endMonth,
      endYear: _endYear,
      description: _descriptionController.text.isNotEmpty
          ? _descriptionController.text
          : null,
      profileHeadline:
          _headlineController.text.isNotEmpty ? _headlineController.text : null,
      skills: _skills,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    ref.read(experienceListProvider.notifier).addExperience(experience);
    Navigator.pop(context);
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
          child: Text('Cancel',
              style:
                  AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
        ),
        leadingWidth: 80,
        title: Text('Add Experience', style: AppTextStyles.h2),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _saveExperience,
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
            // Notify Network Toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notify network',
                            style: AppTextStyles.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                          'Turn on to notify your network of key profile changes',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _notifyNetwork,
                    onChanged: (val) => setState(() => _notifyNetwork = val),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Title
            CustomTextField(
              label: 'Title',
              hint: 'e.g. Senior Product Designer',
              controller: _titleController,
              required: true,
            ),
            const SizedBox(height: 16),

            // Employment Type
            Text('Employment Type',
                style: AppTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<EmploymentType>(
                  value: _employmentType,
                  isExpanded: true,
                  items: EmploymentType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(_employmentTypeLabel(type)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _employmentType = val!),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Company
            CustomTextField(
              label: 'Company or Organization',
              hint: 'e.g. Stripe',
              controller: _companyController,
              required: true,
            ),
            const SizedBox(height: 16),

            // Current Role Checkbox
            CheckboxListTile(
              value: _isCurrentRole,
              onChanged: (val) => setState(() {
                _isCurrentRole = val!;
                if (_isCurrentRole) {
                  _endMonth = null;
                  _endYear = null;
                }
              }),
              title: Text('I am currently working in this role',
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
                      _MonthYearPicker(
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
                if (!_isCurrentRole)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End Date',
                            style: AppTextStyles.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        _MonthYearPicker(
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

            // Location
            CustomTextField(
              label: 'Location',
              hint: 'e.g. San Francisco, CA',
              controller: _locationController,
            ),
            const SizedBox(height: 16),

            // Location Type
            Text('Location Type',
                style: AppTextStyles.bodyMedium
                    .copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<LocationType>(
                  value: _locationType,
                  isExpanded: true,
                  items: LocationType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(_locationTypeLabel(type)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _locationType = val!),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label: 'Description',
              hint: 'Describe your responsibilities and achievements',
              controller: _descriptionController,
              maxLines: 5,
              maxLength: 2000,
            ),
            const SizedBox(height: 16),

            // Profile Headline
            CustomTextField(
              label: 'Profile Headline',
              hint: 'Appears below your name',
              controller: _headlineController,
            ),
            const SizedBox(height: 24),

            // Verify Experience Section
            Text('Request Verification', style: AppTextStyles.h3),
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
                          label: 'Colleague',
                          isSelected: _selectedVerificationTab == 0,
                          onTap: () =>
                              setState(() => _selectedVerificationTab = 0),
                        ),
                      ),
                      Expanded(
                        child: _VerificationTab(
                          label: 'HR Email',
                          isSelected: _selectedVerificationTab == 1,
                          onTap: () =>
                              setState(() => _selectedVerificationTab = 1),
                        ),
                      ),
                      Expanded(
                        child: _VerificationTab(
                          label: 'Document',
                          isSelected: _selectedVerificationTab == 2,
                          onTap: () =>
                              setState(() => _selectedVerificationTab = 2),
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
        return _ColleagueVerification(
          nameController: _colleagueNameController,
          emailController: _colleagueEmailController,
        );
      case 1:
        return _HREmailVerification(emailController: _hrEmailController);
      case 2:
        return _DocumentVerification();
      default:
        return const SizedBox.shrink();
    }
  }

  String _employmentTypeLabel(EmploymentType type) {
    switch (type) {
      case EmploymentType.fullTime:
        return 'Full-time';
      case EmploymentType.partTime:
        return 'Part-time';
      case EmploymentType.selfEmployed:
        return 'Self-employed';
      case EmploymentType.freelance:
        return 'Freelance';
      case EmploymentType.internship:
        return 'Internship';
      case EmploymentType.trainee:
        return 'Trainee';
    }
  }

  String _locationTypeLabel(LocationType type) {
    switch (type) {
      case LocationType.onSite:
        return 'On-site';
      case LocationType.hybrid:
        return 'Hybrid';
      case LocationType.remote:
        return 'Remote';
    }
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
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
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

class _ColleagueVerification extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;

  const _ColleagueVerification({
    required this.nameController,
    required this.emailController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('COLLEAGUE FULL NAME', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(hint: 'Enter full name', controller: nameController),
        const SizedBox(height: 16),
        Text('PROFESSIONAL EMAIL ADDRESS', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(
          hint: 'email@company.com',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        Text(
          'We will send a verification request to your colleague.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

class _HREmailVerification extends StatelessWidget {
  final TextEditingController emailController;

  const _HREmailVerification({required this.emailController});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('HR/COMPANY EMAIL', style: AppTextStyles.label),
        const SizedBox(height: 8),
        CustomTextField(
          hint: 'hr@company.com',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        Text(
          'Official company HR email for verification.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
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
                  'Upload Offer Letter/Paystub',
                  style: AppTextStyles.bodyMedium
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'PDF, JPG or PNG (max. 5MB)',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
