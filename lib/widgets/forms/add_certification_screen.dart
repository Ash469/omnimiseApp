import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/certification_model.dart';
import '../../providers/certification_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

class AddCertificationForm extends ConsumerStatefulWidget {
  final VoidCallback onCancel;
  final Function(CertificationModel)? onSaved;

  const AddCertificationForm({
    super.key,
    required this.onCancel,
    this.onSaved,
  });

  @override
  ConsumerState<AddCertificationForm> createState() =>
      _AddCertificationFormState();
}

class _AddCertificationFormState extends ConsumerState<AddCertificationForm> {
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  final _urlController = TextEditingController();
  final _credentialIdController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();

  String? _issueMonth;
  String? _issueYear;
  String? _expirationMonth;
  String? _expirationYear;
  bool _doesNotExpire = false;

  // Skills
  final _skillController = TextEditingController();
  final List<String> _skills = [];

  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _urlController.dispose();
    _credentialIdController.dispose();
    _descriptionController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _messageController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  void _addSkill() {
    final skill = _skillController.text.trim();
    if (skill.isNotEmpty && !_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
        _skillController.clear();
      });
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  Future<void> _saveCertification() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final titleError =
    Validators.validateRequired(_titleController.text, 'Certification title');
    final issuerError =
    Validators.validateRequired(_issuerController.text, 'Issuer');
    final urlError =
    Validators.validateRequired(_urlController.text, 'Credential URL');

    String? dateError;
    if (_issueMonth == null || _issueYear == null) {
      dateError = 'Issue Date is required';
    }

    if (!_doesNotExpire && (_expirationMonth == null || _expirationYear == null)) {
      dateError = 'Expiration Date is required (or check "Does Not Expire")';
    }

    if (titleError != null ||
        issuerError != null ||
        urlError != null ||
        dateError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                titleError ?? issuerError ?? urlError ?? dateError!)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // First, upload the document (if selected)
      String? mediaUrl;
      if (_selectedDocument != null) {
        mediaUrl = await UploadService().uploadFile(_selectedDocument!);
        if (mediaUrl.isEmpty) {
          throw Exception('Failed to upload Media');
        }
      }

      final certification = CertificationModel(
        id: const Uuid().v4(),
        userId: user.id,
        title: _titleController.text,
        issuer: _issuerController.text,
        issueMonth: _issueMonth,
        issueYear: _issueYear,
        expirationMonth: _doesNotExpire ? null : _expirationMonth,
        expirationYear: _doesNotExpire ? null : _expirationYear,
        doesNotExpire: _doesNotExpire,
        credentialId: _credentialIdController.text.isNotEmpty
            ? _credentialIdController.text
            : null,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        url: _urlController.text,
        media: mediaUrl != null ? [mediaUrl] : [],
        skills: _skills,
        createdAt: DateTime.now(),
      );

      final savedCertification = await ref
          .read(certificationListProvider.notifier)
          .addCertification(certification);

      // Trigger verification if verifier is selected
      bool verificationRequested = false;

      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': savedCertification.id,
            'itemType': 'certification',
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
            'itemId': savedCertification.id,
            'itemType': 'certification',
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
                  ? 'Certification saved and verification requested'
                  : 'Certification saved successfully')),
        );
        widget.onSaved?.call(savedCertification);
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
      title: 'Add Certification',
      onSave: _saveCertification,
      onCancel: widget.onCancel,
      isLoading: _isLoading,
      children: [
        // Basic Info
        AuroraTextField(
          label: 'Certification Title*',
          hint: 'Ex: AWS Certified Solutions Architect',
          controller: _titleController,
          icon: Icons.workspace_premium_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Issuing Organization*',
          hint: 'Ex: Amazon Web Services',
          controller: _issuerController,
          icon: Icons.business_rounded,
        ),
        const SizedBox(height: 30),

        // Dates
        AuroraSection(
          title: 'Issue Date',
          icon: Icons.calendar_month_rounded,
          child: AuroraDatePicker(
            label: 'When was it issued?*',
            month: _issueMonth,
            year: _issueYear,
            onMonthChanged: (val) => setState(() => _issueMonth = val),
            onYearChanged: (val) => setState(() => _issueYear = val),
          ),
        ),
        const SizedBox(height: 20),

        // Does Not Expire Checkbox
        CheckboxListTile(
          title: const Text('This certification does not expire',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          value: _doesNotExpire,
          onChanged: (val) => setState(() => _doesNotExpire = val ?? false),
          activeColor: const Color(0xFFDFFF00),
          checkColor: Colors.black,
        ),
        const SizedBox(height: 10),

        if (!_doesNotExpire)
          AuroraSection(
            title: 'Expiration Date',
            icon: Icons.event_busy_rounded,
            child: AuroraDatePicker(
              label: 'When does it expire?',
              month: _expirationMonth,
              year: _expirationYear,
              onMonthChanged: (val) => setState(() => _expirationMonth = val),
              onYearChanged: (val) => setState(() => _expirationYear = val),
            ),
          ),
        const SizedBox(height: 30),

        // Credential Info
        AuroraTextField(
          label: 'Credential ID',
          hint: 'Ex: ABC123456',
          controller: _credentialIdController,
          icon: Icons.badge_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Credential URL*',
          hint: 'Ex: https://credentials.example.com/verify',
          controller: _urlController,
          icon: Icons.link_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Description',
          hint: 'Briefly describe this certification...',
          controller: _descriptionController,
          maxLines: 4,
          icon: Icons.description_rounded,
        ),
        const SizedBox(height: 30),

        // Skills
        AuroraSection(
          title: 'Skills Demonstrated',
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
                    onDeleted: () => _removeSkill(skill),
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
                      controller: _skillController,
                      icon: Icons.add,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _addSkill,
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
        ),
        const SizedBox(height: 30),

        // Verification
        AuroraSection(
          title: 'Verify Certification',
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
          title: 'Media',
          icon: Icons.upload_file_rounded,
          child: DocumentUpload(
            onFileSelected: (file) => setState(() => _selectedDocument = file),
          ),
        ),
      ],
    );
  }
}