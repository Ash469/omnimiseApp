import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/achievement_model.dart';
import '../../providers/achievement_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

class AddAchievementForm extends ConsumerStatefulWidget {
  final VoidCallback onCancel;
  final Function(AchievementModel)? onSaved;

  const AddAchievementForm({
    super.key,
    required this.onCancel,
    this.onSaved,
  });

  @override
  ConsumerState<AddAchievementForm> createState() => _AddAchievementFormState();
}

class _AddAchievementFormState extends ConsumerState<AddAchievementForm> {
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  final _urlController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();

  String? _issueMonth;
  String? _issueYear;

  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _saveAchievement() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final titleError =
        Validators.validateRequired(_titleController.text, 'Achievement title');
    final issuerError =
        Validators.validateRequired(_issuerController.text, 'Issuer');
    final descriptionError =
        Validators.validateRequired(_descriptionController.text, 'Description');

    String? dateError;
    if (_issueMonth == null || _issueYear == null) {
      dateError = 'Issue Date is required';
    }

    if (titleError != null ||
        issuerError != null ||
        descriptionError != null ||
        dateError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                titleError ?? issuerError ?? dateError ?? descriptionError!)),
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

      final achievement = AchievementModel(
        id: const Uuid().v4(),
        userId: user.id,
        title: _titleController.text,
        issuer: _issuerController.text,
        issueMonth: _issueMonth,
        issueYear: _issueYear,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        url: _urlController.text.isNotEmpty ? _urlController.text : null,
        media: mediaUrl != null ? [mediaUrl] : [],
        createdAt: DateTime.now(),
      );

      final savedAchievement = await ref
          .read(achievementListProvider.notifier)
          .addAchievement(achievement);

      // Trigger verification if verifier is selected
      bool verificationRequested = false;

      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': savedAchievement.id,
            'itemType': 'achievement',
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
            'itemId': savedAchievement.id,
            'itemType': 'achievement',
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
                  ? 'Achievement saved and verification requested'
                  : 'Achievement saved successfully')),
        );
        widget.onSaved?.call(savedAchievement);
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
      title: 'Add Achievement',
      onSave: _saveAchievement,
      onCancel: widget.onCancel,
      isLoading: _isLoading,
      children: [
        // Basic Info
        AuroraTextField(
          label: 'Achievement Title*',
          hint: 'Ex: Best Paper Award',
          controller: _titleController,
          icon: Icons.emoji_events_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Issuer / Organization*',
          hint: 'Ex: IEEE Conference',
          controller: _issuerController,
          icon: Icons.business_rounded,
        ),
        const SizedBox(height: 30),

        // Issue Date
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
        const SizedBox(height: 30),

        // Additional Info
        AuroraTextField(
          label: 'URL (Optional)',
          hint: 'Ex: https://',
          controller: _urlController,
          icon: Icons.link_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Description*',
          hint: 'Briefly describe this achievement...',
          controller: _descriptionController,
          maxLines: 4,
          icon: Icons.description_rounded,
        ),
        const SizedBox(height: 30),

        // Verification
        AuroraSection(
          title: 'Verify Achievement',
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
