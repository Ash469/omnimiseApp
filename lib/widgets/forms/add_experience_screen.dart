import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../providers/experience_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/experience_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';

import '../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

class AddExperienceForm extends ConsumerStatefulWidget {
  final VoidCallback onCancel;
  final Function(ExperienceModel)? onSaved;

  const AddExperienceForm({
    super.key,
    required this.onCancel,
    this.onSaved,
  });

  @override
  ConsumerState<AddExperienceForm> createState() => _AddExperienceFormState();
}

class _AddExperienceFormState extends ConsumerState<AddExperienceForm> {
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();
  final _skillsController = TextEditingController();

  String _employmentType = 'Full-time';
  String _locationType = 'On-site';
  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  bool _isCurrentRole = false;
  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  final List<String> _skills = [];
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _saveExperience() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final titleError =
        Validators.validateRequired(_titleController.text, 'Job Title');
    final companyError =
        Validators.validateRequired(_companyController.text, 'Company');
    final descriptionError =
        Validators.validateRequired(_descriptionController.text, 'Description');

    String? dateError;
    if (_startMonth == null || _startYear == null) {
      dateError = 'Start Date is required';
    } else if (!_isCurrentRole && (_endMonth == null || _endYear == null)) {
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
      // 1. Upload the document first (if selected)
      String? mediaUrl;
      if (_selectedDocument != null) {
        mediaUrl = await UploadService().uploadFile(_selectedDocument!);
        if (mediaUrl.isEmpty) {
          throw Exception('Failed to upload document');
        }
      }

      final experience = ExperienceModel(
        id: const Uuid().v4(),
        userId: user.id,
        title: _titleController.text,
        employmentType: _employmentType,
        company: _companyController.text,
        location: _locationController.text.isNotEmpty
            ? _locationController.text
            : null,
        locationType: _locationType,
        currentlyWorking: _isCurrentRole,
        startMonth: _startMonth,
        startYear: _startYear ?? DateTime.now().year.toString(),
        endMonth: _endMonth,
        endYear: _endYear,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        media: mediaUrl != null ? [mediaUrl] : [],
        logo: mediaUrl,
        skills: _skills,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final savedExp = await ref
          .read(experienceListProvider.notifier)
          .addExperience(experience);

      bool verificationRequested = false;

      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': savedExp.id,
            'itemType': 'experience',
            'verifierId': _selectedVerifierUser!.id,
            'message': _messageController.text,
            'documentUrl': mediaUrl,
          });
          verificationRequested = true;
        }
      } else if (_selectedVerificationTab == 1) {
        if (_verifierNameController.text.isNotEmpty &&
            _verifierEmailController.text.isNotEmpty &&
            _messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': savedExp.id,
            'itemType': 'experience',
            'verifierName': _verifierNameController.text,
            'verifierEmail': _verifierEmailController.text,
            'message': _messageController.text,
            'documentUrl': mediaUrl,
          });
          verificationRequested = true;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(verificationRequested
                  ? 'Experience saved and verification requested'
                  : 'Experience saved successfully')),
        );
        widget.onSaved?.call(savedExp);
        widget.onCancel();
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

  @override
  Widget build(BuildContext context) {
    return AuroraFormContainer(
      title: 'Add Experience',
      onSave: _saveExperience,
      onCancel: widget.onCancel,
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
          value: _isCurrentRole,
          label: 'I am currently working in this role',
          onChanged: (val) => setState(() {
            _isCurrentRole = val!;
            if (_isCurrentRole) {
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
              if (!_isCurrentRole) ...[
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
