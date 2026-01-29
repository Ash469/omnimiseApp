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
import '../../utils/colors.dart';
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
        Validators.validateRequired(_titleController.text, 'Title');
    final companyError =
        Validators.validateRequired(_companyController.text, 'Company');

    if (titleError != null || companyError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(titleError ?? companyError!)),
      );
      return;
    }

    // if (_selectedDocument == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //         content: Text(
    //             'Please upload a supporting document (Payslip/Certificate)')),
    //   );
    //   return;
    // }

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
          label: 'Title',
          hint: 'e.g. Senior Product Designer',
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
          label: 'Company or Organization',
          hint: 'e.g. Stripe',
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
                label: 'Start Date',
                month: _startMonth,
                year: _startYear,
                onMonthChanged: (val) => setState(() => _startMonth = val),
                onYearChanged: (val) => setState(() => _startYear = val),
              ),
              if (!_isCurrentRole) ...[
                const SizedBox(height: 20),
                AuroraDatePicker(
                  label: 'End Date',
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
          hint: 'e.g. San Francisco, CA',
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
          label: 'Description (Optional)',
          hint: 'Describe your responsibilities and achievements',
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
      title: 'Skills',
      icon: Icons.bolt_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _skillsController,
                  style: const TextStyle(
                    color: AppColors.textPrimary, // typed text color
                    fontSize: 14,
                  ),
                  cursorColor: AppColors.textPrimary, // 👈 cursor fix
                  decoration: const InputDecoration(
                    hintText: 'Add skill (e.g. React)',
                    hintStyle: TextStyle(
                      color: AppColors.textTertiary, // 👈 hint text color
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                  ),
                  onSubmitted: _addSkill,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.accent,
                ),
                onPressed: () => _addSkill(_skillsController.text),
              ),
            ],
          ),
          const Divider(),
          Wrap(
            spacing: 8,
            children: _skills
                .map((skill) => Chip(
                      label: Text(skill),
                      onDeleted: () => setState(() => _skills.remove(skill)),
                      deleteIconColor: Colors.red,
                    ))
                .toList(),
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
