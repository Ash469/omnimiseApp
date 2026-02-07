import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../../../services/api_service.dart';
import '../../../services/upload_service.dart';
import '../../../utils/colors.dart';
import '../../../utils/validators.dart';
import '../../models/achievement_model.dart';
<<<<<<< HEAD
=======
import '../../providers/achievement_provider.dart';
>>>>>>> c664b9c2abcfd0854aeaf8a4cf7a428b56215fd3
import '../documents_upload.dart';
import 'form_components.dart';

class EditAchievementScreen extends ConsumerStatefulWidget {
  final AchievementModel achievement;

  const EditAchievementScreen({super.key, required this.achievement});

  @override
  ConsumerState<EditAchievementScreen> createState() =>
      _EditAchievementScreenState();
}

class _EditAchievementScreenState extends ConsumerState<EditAchievementScreen> {
  late TextEditingController _titleController;
  late TextEditingController _issuerController;
  late TextEditingController _urlController;
  late TextEditingController _descriptionController;
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();

  late String? _issueMonth;
  late String? _issueYear;

  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.achievement.title);
    _issuerController = TextEditingController(text: widget.achievement.issuer);
    _urlController = TextEditingController(text: widget.achievement.url ?? '');
    _descriptionController =
        TextEditingController(text: widget.achievement.description ?? '');

    _issueMonth = widget.achievement.issueMonth;
    _issueYear = widget.achievement.issueYear;
  }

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

  Future<void> _saveChanges() async {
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
      // 1. Upload file if selected
      String? mediaUrl;
      if (_selectedDocument != null) {
        final newUrl = await UploadService().uploadFile(_selectedDocument!);
        if (newUrl.isNotEmpty) {
          mediaUrl = newUrl;
        } else {
          throw Exception('Failed to upload Media');
        }
      }

      final updatedAchievement = AchievementModel(
        id: widget.achievement.id,
        userId: widget.achievement.userId,
        title: _titleController.text,
        issuer: _issuerController.text,
        issueMonth: _issueMonth,
        issueYear: _issueYear,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        url: _urlController.text.isNotEmpty ? _urlController.text : null,
        media: mediaUrl != null ? [mediaUrl] : widget.achievement.media,
        verificationStatus: widget.achievement.verificationStatus,
        verificationId: widget.achievement.verificationId,
        createdAt: widget.achievement.createdAt,
      );

      await ref
          .read(achievementListProvider.notifier)
          .updateAchievement(updatedAchievement);

      // Handle Verification Request
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': updatedAchievement.id,
            'itemType': 'achievement',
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
            'itemId': updatedAchievement.id,
            'itemType': 'achievement',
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
            content: Text('Achievement updated successfully!'),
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

  void _deleteAchievement() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Delete Achievement?',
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
                  .read(achievementListProvider.notifier)
                  .deleteAchievement(widget.achievement.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Achievement deleted'),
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
      title: 'Edit Achievement',
      onSave: _saveChanges,
      onCancel: () => Navigator.pop(context),
      isLoading: _isLoading,
      children: [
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
          title: 'Media',
          icon: Icons.upload_file_rounded,
          child: DocumentUpload(
            onFileSelected: (file) => setState(() => _selectedDocument = file),
          ),
        ),
        const SizedBox(height: 40),
        Center(
          child: TextButton.icon(
            onPressed: _deleteAchievement,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Delete Achievement',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}
