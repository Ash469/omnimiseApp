import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/education_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/education_provider.dart';
import '../../../services/api_service.dart';
import '../../../services/upload_service.dart';
import '../../../utils/colors.dart';
import '../../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

class EditEducationScreen extends ConsumerStatefulWidget {
  final EducationModel education;

  const EditEducationScreen({super.key, required this.education});

  @override
  ConsumerState<EditEducationScreen> createState() =>
      _EditEducationScreenState();
}

class _EditEducationScreenState extends ConsumerState<EditEducationScreen> {
  late TextEditingController _schoolController;
  late TextEditingController _degreeController;
  late TextEditingController _fieldController;
  late TextEditingController _gradeController;
  late TextEditingController _activitiesController;
  late TextEditingController _descriptionController;
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();

  late String? _startMonth;
  late String? _startYear;
  late String? _endMonth;
  late String? _endYear;

  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _schoolController = TextEditingController(text: widget.education.school);
    _degreeController =
        TextEditingController(text: widget.education.degree ?? '');
    _fieldController =
        TextEditingController(text: widget.education.fieldOfStudy ?? '');
    _gradeController =
        TextEditingController(text: widget.education.grade ?? '');
    _activitiesController =
        TextEditingController(text: widget.education.activities ?? '');
    _descriptionController =
        TextEditingController(text: widget.education.description ?? '');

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
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final schoolError =
        Validators.validateRequired(_schoolController.text, 'School name');

    if (schoolError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(schoolError)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Upload file if selected
      String? mediaUrl = widget.education
          .logo; // Keep existing. Note: EducationModel uses 'logo' or 'media' list.
      // Checking usage: In AddEducationForm, usually logo is used for the image.
      if (_selectedDocument != null) {
        final newUrl = await UploadService().uploadFile(_selectedDocument!);
        if (newUrl.isNotEmpty) {
          mediaUrl = newUrl;
        } else {
          throw Exception('Failed to upload document');
        }
      }

      final updatedEducation = EducationModel(
        id: widget.education.id,
        userId: widget.education.userId,
        school: _schoolController.text,
        degree:
            _degreeController.text.isNotEmpty ? _degreeController.text : null,
        fieldOfStudy:
            _fieldController.text.isNotEmpty ? _fieldController.text : null,
        grade: _gradeController.text.isNotEmpty ? _gradeController.text : null,
        startMonth: _startMonth,
        startYear: _startYear ?? DateTime.now().year.toString(),
        endMonth: _endMonth,
        endYear: _endYear,
        activities: _activitiesController.text.isNotEmpty
            ? _activitiesController.text
            : null,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        skills: widget.education.skills,
        media: mediaUrl != null
            ? [mediaUrl]
            : widget.education.media, // Update media list
        roleTag: widget.education.roleTag,
        verificationStatus: widget.education.verificationStatus,
        isVisible: widget.education.isVisible,
        logo: mediaUrl ?? widget.education.logo, // Update logo
        createdAt: widget.education.createdAt,
        updatedAt: DateTime.now(),
      );

      await ref
          .read(educationListProvider.notifier)
          .updateEducation(updatedEducation);

      // Handle Verification Request
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': updatedEducation.id,
            'itemType': 'education',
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
            'itemId': updatedEducation.id,
            'itemType': 'education',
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
            content: Text('Education updated successfully!'),
            backgroundColor: AppColors.accent,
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

  void _deleteEducation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Delete Education?',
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
                  .read(educationListProvider.notifier)
                  .deleteEducation(widget.education.id);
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
    return AuroraFormContainer(
      title: 'Edit Education',
      onSave: _saveChanges,
      onCancel: () => Navigator.pop(context),
      isLoading: _isLoading,
      children: [
        AuroraTextField(
          label: 'School/University Name',
          hint: 'Enter school name',
          controller: _schoolController,
          icon: Icons.school_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Degree',
          hint: 'e.g. Bachelor\'s',
          controller: _degreeController,
          icon: Icons.workspace_premium_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Field of Study',
          hint: 'e.g. Computer Science',
          controller: _fieldController,
          icon: Icons.book_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Grade',
          hint: 'GPA or Percentage',
          controller: _gradeController,
          icon: Icons.grade_rounded,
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
              const SizedBox(height: 20),
              AuroraDatePicker(
                label: 'End Date (or expected)',
                month: _endMonth,
                year: _endYear,
                onMonthChanged: (val) => setState(() => _endMonth = val),
                onYearChanged: (val) => setState(() => _endYear = val),
                isEndDate: true,
                startMonth: _startMonth,
                startYear: _startYear,
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        AuroraTextField(
          label: 'Activities and Societies',
          hint: 'Clubs, events, etc.',
          controller: _activitiesController,
          maxLines: 3,
          icon: Icons.local_activity_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Description',
          hint: 'Additional details',
          controller: _descriptionController,
          maxLines: 5,
          icon: Icons.description_rounded,
        ),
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
            onPressed: _deleteEducation,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Delete Education',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}
