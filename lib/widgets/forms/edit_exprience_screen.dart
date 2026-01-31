import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/experience_model.dart';
import '../../models/user_model.dart';
import '../../providers/experience_provider.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../utils/colors.dart';
import '../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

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
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();
  final _skillsController = TextEditingController();

  late String _employmentType;
  late String _locationType;
  late String? _startMonth;
  late String? _startYear;
  late String? _endMonth;
  late String? _endYear;
  late bool _currentlyWorking;
  late List<String> _skills;

  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.experience.title);
    _companyController = TextEditingController(text: widget.experience.company);
    _locationController =
        TextEditingController(text: widget.experience.location ?? '');
    _descriptionController =
        TextEditingController(text: widget.experience.description ?? '');

    _employmentType = widget.experience.employmentType ?? 'Full-time';
    _locationType = widget.experience.locationType ?? 'On-site';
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
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _messageController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final titleError =
        Validators.validateRequired(_titleController.text, 'Job Title');
    final companyError =
        Validators.validateRequired(_companyController.text, 'Company');
    final descriptionError =
        Validators.validateRequired(_descriptionController.text, 'Description');

    String? dateError;
    if (_startMonth == null || _startYear == null) {
      dateError = 'Start Date is required';
    } else if (!_currentlyWorking && (_endMonth == null || _endYear == null)) {
      dateError = 'End Date is required';
    }

    if (titleError != null ||
        companyError != null ||
        descriptionError != null ||
        dateError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                titleError ?? companyError ?? dateError ?? descriptionError!)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Upload the document if selected
      String? mediaUrl = widget.experience
          .logo; // Keep existing if not changed, note: 'logo' field used for media in model usually? Or 'media' list.
      // Checking model usage in AddExperienceForm: mediaUrl assigned to both media list and logo.
      if (_selectedDocument != null) {
        final newUrl = await UploadService().uploadFile(_selectedDocument!);
        if (newUrl.isNotEmpty) {
          mediaUrl = newUrl;
        } else {
          throw Exception('Failed to upload document');
        }
      }

      final updatedExperience = ExperienceModel(
        id: widget.experience.id,
        userId: widget.experience.userId,
        title: _titleController.text,
        employmentType: _employmentType,
        company: _companyController.text,
        location: _locationController.text.isNotEmpty
            ? _locationController.text
            : null,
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
        media: mediaUrl != null
            ? [mediaUrl]
            : widget.experience.media, // Update media list if new file
        logo: mediaUrl ?? widget.experience.logo, // Update logo if new file
        verificationStatus: widget.experience.verificationStatus,
        isVisible: widget.experience.isVisible,
        createdAt: widget.experience.createdAt,
        updatedAt: DateTime.now(),
      );

      await ref
          .read(experienceListProvider.notifier)
          .updateExperience(updatedExperience);

      // Handle Verification Request
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': updatedExperience.id,
            'itemType': 'experience',
            'verifierId': _selectedVerifierUser!.id,
            'message': _messageController.text,
            'documentUrl': mediaUrl,
          });
        }
      } else if (_selectedVerificationTab == 1) {
        if (_verifierNameController.text.isNotEmpty &&
            _verifierEmailController.text.isNotEmpty &&
            _messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': updatedExperience.id,
            'itemType': 'experience',
            'verifierName': _verifierNameController.text,
            'verifierEmail': _verifierEmailController.text,
            'message': _messageController.text,
            'documentUrl': mediaUrl,
          });
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Experience updated successfully!'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _deleteExperience() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Delete Experience?',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        content: const Text('This action cannot be undone.',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(experienceListProvider.notifier)
                  .deleteExperience(widget.experience.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Experience deleted'),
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
    return AuroraFormContainer(
      title: 'Edit Experience',
      onSave: _saveChanges,
      onCancel: () => Navigator.pop(context),
      isLoading: _isLoading,
      children: [
        AuroraTextField(
          label: 'Job Title*',
          hint: 'Ex: Senior Product Designer',
          controller: _titleController,
          icon: Icons.work_outline_rounded,
        ),
        const SizedBox(height: 20),
        AuroraDropdown(
          label: 'Employment Type',
          value: _employmentType,
          items: const [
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
        AuroraTextField(
          label: 'Company*',
          hint: 'Ex: Google',
          controller: _companyController,
          icon: Icons.apartment_rounded,
        ),
        const SizedBox(height: 25),
        AuroraCheckbox(
          value: _currentlyWorking,
          label: 'I am currently working in this role',
          onChanged: (val) => setState(() {
            _currentlyWorking = val!;
            if (_currentlyWorking) {
              _endMonth = null;
              _endYear = null;
            }
          }),
        ),
        const SizedBox(height: 30),
        AuroraSection(
          title: 'Duration',
          icon: Icons.calendar_month_rounded,
          child: Column(
            children: [
              AuroraDatePicker(
                label: 'Start Date*',
                month: _startMonth,
                year: _startYear,
                onMonthChanged: (val) => setState(() => _startMonth = val),
                onYearChanged: (val) => setState(() => _startYear = val),
              ),
              if (!_currentlyWorking) ...[
                const SizedBox(height: 20),
                AuroraDatePicker(
                  label: 'End Date*',
                  month: _endMonth,
                  year: _endYear,
                  onMonthChanged: (val) => setState(() => _endMonth = val),
                  onYearChanged: (val) => setState(() => _endYear = val),
                  isEndDate: true,
                  startMonth: _startMonth,
                  startYear: _startYear,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 30),
        AuroraTextField(
          label: 'Location',
          hint: 'Ex: London, UK',
          controller: _locationController,
          icon: Icons.location_on_rounded,
        ),
        const SizedBox(height: 20),
        AuroraDropdown(
          label: 'Location Type',
          value: _locationType,
          items: const ['On-site', 'Hybrid', 'Remote'],
          onChanged: (val) => setState(() => _locationType = val!),
          icon: Icons.place_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Description*',
          hint: 'Share your key achievements...',
          controller: _descriptionController,
          maxLines: 5,
          icon: Icons.description_rounded,
        ),
        const SizedBox(height: 30),
        _buildSkillsSection(),
        const SizedBox(height: 30),
        AuroraSection(
          title: 'Verification',
          icon: Icons.verified_rounded,
          child: AuroraVerificationWidget(
            selectedTab: _selectedVerificationTab,
            onTabChanged: (val) =>
                setState(() => _selectedVerificationTab = val),
            onUserSelected: (user) =>
                setState(() => _selectedVerifierUser = user),
            nameController: _verifierNameController,
            emailController: _verifierEmailController,
            messageController: _messageController,
          ),
        ),
        const SizedBox(height: 30),
        AuroraSection(
          title: 'Documents',
          icon: Icons.upload_file_rounded,
          child: DocumentUpload(
            onFileSelected: (file) => setState(() => _selectedDocument = file),
          ),
        ),
        const SizedBox(height: 40),
        Center(
          child: TextButton.icon(
            onPressed: _deleteExperience,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Delete Experience',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsSection() {
    return AuroraSection(
      title: 'Skills Used',
      icon: Icons.psychology_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_skills.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills
                  .map((skill) => Chip(
                        label: Text(skill),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () => setState(() => _skills.remove(skill)),
                        backgroundColor:
                            Theme.of(context).cardColor.withOpacity(0.5),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: AuroraTextField(
                  label: '',
                  hint: 'Add skill',
                  controller: _skillsController,
                  icon: Icons.add,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _addSkill(_skillsController.text),
                style: IconButton.styleFrom(
                  backgroundColor:
                      Theme.of(context).primaryColor.withOpacity(0.1),
                  padding: const EdgeInsets.all(12),
                ),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addSkill(String skill) {
    if (skill.isNotEmpty && !_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
        _skillsController.clear();
      });
    }
  }
}
