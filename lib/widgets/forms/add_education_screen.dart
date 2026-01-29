import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../providers/education_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/education_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

class AddEducationForm extends ConsumerStatefulWidget {
  final VoidCallback onCancel;
  final Function(EducationModel)? onSaved;

  const AddEducationForm({
    super.key,
    required this.onCancel,
    this.onSaved,
  });

  @override
  ConsumerState<AddEducationForm> createState() => _AddEducationFormState();
}

class _AddEducationFormState extends ConsumerState<AddEducationForm> {
  final _schoolController = TextEditingController();
  final _degreeController = TextEditingController();
  final _fieldController = TextEditingController();
  final _gradeController = TextEditingController();
  final _activitiesController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();

  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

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

  Future<void> _saveEducation() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final schoolError =
        Validators.validateRequired(_schoolController.text, 'School name');
    if (schoolError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(schoolError)),
      );
      return;
    }

    // if (_selectedDocument == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //         content: Text(
    //             'Please upload a supporting document (Diploma/Transcript)')),
    //   );
    //   return;
    // }

    setState(() => _isLoading = true);

    try {
      // First, upload the document (if selected)
      String? mediaUrl;
      if (_selectedDocument != null) {
        mediaUrl = await UploadService().uploadFile(_selectedDocument!);
        if (mediaUrl.isEmpty) {
          throw Exception('Failed to upload document');
        }
      }

      final education = EducationModel(
        id: const Uuid().v4(),
        userId: user.id,
        school: _schoolController.text,
        degree:
            _degreeController.text.isNotEmpty ? _degreeController.text : null,
        fieldOfStudy:
            _fieldController.text.isNotEmpty ? _fieldController.text : null,
        grade: _gradeController.text.isNotEmpty ? _gradeController.text : null,
        startMonth: _startMonth,
        startYear: _startYear,
        endMonth: _endMonth,
        endYear: _endYear,
        activities: _activitiesController.text.isNotEmpty
            ? _activitiesController.text
            : null,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        media: mediaUrl != null ? [mediaUrl] : [],
        logo: mediaUrl,
        skills: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final savedEdu = await ref
          .read(educationListProvider.notifier)
          .addEducation(education);

      // Trigger verification if verifier is selected
      bool verificationRequested = false;

      // Trigger verification if verifier is selected
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': savedEdu.id,
            'itemType': 'education',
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
            'itemId': savedEdu.id,
            'itemType': 'education',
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
                  ? 'Education saved and verification requested'
                  : 'Education saved successfully')),
        );
        widget.onSaved?.call(savedEdu);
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
      title: 'Add Education',
      onSave: _saveEducation,
      onCancel: widget.onCancel,
      isLoading: _isLoading,
      children: [
        // Basic Info
        AuroraTextField(
          label: 'School/University Name',
          hint: 'Enter school name',
          controller: _schoolController,
          icon: Icons.school_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Degree',
          hint: 'e.g. Bachelor of Science',
          controller: _degreeController,
          icon: Icons.workspace_premium_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Field of Study',
          hint: 'e.g. Computer Science',
          controller: _fieldController,
          icon: Icons.interests_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Grade/GPA',
          hint: 'e.g. 3.8/4.0',
          controller: _gradeController,
          icon: Icons.grade_rounded,
        ),
        const SizedBox(height: 30),

        // Dates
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
                label: 'Graduation Year',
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

        // Additional Info
        AuroraTextField(
          label: 'Activities and societies',
          hint: 'e.g. Debate team, Student council',
          controller: _activitiesController,
          maxLines: 3,
          icon: Icons.groups_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Description',
          hint: 'Describe your education experience',
          controller: _descriptionController,
          maxLines: 4,
          icon: Icons.description_rounded,
        ),
        const SizedBox(height: 30),

        // Verification
        AuroraSection(
          title: 'Verify Education',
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

        // Documents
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
}
