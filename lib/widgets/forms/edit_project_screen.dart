import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/project_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/project_provider.dart';
import '../../../services/api_service.dart';
import '../../../services/upload_service.dart';
import '../../../utils/colors.dart';
import '../../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

class EditProjectScreen extends ConsumerStatefulWidget {
  final ProjectModel project;

  const EditProjectScreen({super.key, required this.project});

  @override
  ConsumerState<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends ConsumerState<EditProjectScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _urlController;
  late TextEditingController _associatedWithController;
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();
  final _techController = TextEditingController();
  final _contributorsController = TextEditingController();

  late String? _startMonth;
  late String? _startYear;
  late String? _endMonth;
  late String? _endYear;
  late bool _currentlyWorking;
  late List<String> _skills;
  late List<String> _contributors;

  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.project.title);
    _descriptionController =
        TextEditingController(text: widget.project.description ?? '');
    _urlController = TextEditingController(text: widget.project.url ?? '');
    _associatedWithController =
        TextEditingController(text: widget.project.associatedWith ?? '');

    _startMonth = widget.project.startMonth;
    _startYear = widget.project.startYear;
    _endMonth = widget.project.endMonth;
    _endYear = widget.project.endYear;
    _currentlyWorking = widget.project.currentlyWorking;
    _skills = List.from(widget.project.skills);
    _contributors = List.from(widget.project.contributors);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _associatedWithController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _messageController.dispose();
    _techController.dispose();
    _contributorsController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final titleError =
        Validators.validateRequired(_titleController.text, 'Project title');
    final urlError = _urlController.text.isNotEmpty
        ? Validators.validateUrl(_urlController.text)
        : null;

    if (titleError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(titleError)),
      );
      return;
    }

    if (urlError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(urlError)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Upload the file (if selected)
      String? mediaUrl = widget.project.image; // Keep existing if not changed
      if (_selectedDocument != null) {
        final newUrl = await UploadService().uploadFile(_selectedDocument!);
        if (newUrl.isNotEmpty) {
          mediaUrl = newUrl;
        } else {
          throw Exception('Failed to upload document');
        }
      }

      final updatedProject = ProjectModel(
        id: widget.project.id,
        userId: widget.project.userId,
        title: _titleController.text,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        url: _urlController.text.isNotEmpty ? _urlController.text : null,
        associatedWith: _associatedWithController.text.isNotEmpty
            ? _associatedWithController.text
            : null,
        skills: _skills,
        contributors: _contributors,
        currentlyWorking: _currentlyWorking,
        startMonth: _startMonth,
        startYear: _startYear,
        endMonth: _endMonth,
        endYear: _endYear,
        image: mediaUrl,
        media: mediaUrl != null ? [mediaUrl] : [],
        createdAt: widget.project.createdAt,
        updatedAt: DateTime.now(),
      );

      await ref
          .read(projectListProvider.notifier)
          .updateProject(updatedProject);

      // Handle Verification Request if data entered
      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': updatedProject.id,
            'itemType': 'projects',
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
            'itemId': updatedProject.id,
            'itemType': 'projects',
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
            content: Text('Project updated successfully!'),
            backgroundColor: Color.fromARGB(76, 162, 255, 0),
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

  void _deleteProject() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Delete Project?',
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
                  .read(projectListProvider.notifier)
                  .deleteProject(widget.project.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Project deleted'),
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
      title: 'Edit Project',
      onSave: _saveChanges,
      onCancel: () => Navigator.pop(context),
      isLoading: _isLoading,
      children: [
        AuroraTextField(
          label: 'Project Title',
          hint: 'e.g. Mobile Banking App',
          controller: _titleController,
          icon: Icons.rocket_launch_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Description',
          hint: 'What was your specific contribution?',
          controller: _descriptionController,
          maxLines: 5,
          icon: Icons.description_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Project Link (Optional)',
          hint: 'https://github.com/project',
          controller: _urlController,
          icon: Icons.link_rounded,
        ),
        const SizedBox(height: 20),
        AuroraTextField(
          label: 'Associated With (Optional)',
          hint: 'Company or College name',
          controller: _associatedWithController,
          icon: Icons.business_rounded,
        ),
        const SizedBox(height: 30),
        _buildContributorsSection(),
        const SizedBox(height: 30),
        _buildTechStackSection(),
        const SizedBox(height: 30),
        AuroraCheckbox(
          value: _currentlyWorking,
          label: 'I am currently working on this project',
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
                label: 'Start Date',
                month: _startMonth,
                year: _startYear,
                onMonthChanged: (val) => setState(() => _startMonth = val),
                onYearChanged: (val) => setState(() => _startYear = val),
              ),
              if (!_currentlyWorking) ...[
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
            onPressed: _deleteProject,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Delete Project',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildContributorsSection() {
    return AuroraSection(
      title: 'Contributors',
      icon: Icons.people_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _contributorsController,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  cursorColor: AppColors.textPrimary,
                  decoration: const InputDecoration(
                    hintText: 'Add contributor name',
                    hintStyle: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                  ),
                  onSubmitted: _addContributor,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.person_add_alt_1_rounded,
                  color: AppColors.accent,
                ),
                onPressed: () => _addContributor(_contributorsController.text),
              ),
            ],
          ),
          const Divider(),
          Wrap(
            spacing: 8,
            children: _contributors
                .map((name) => Chip(
                      label: Text(name),
                      onDeleted: () =>
                          setState(() => _contributors.remove(name)),
                      deleteIconColor: Colors.red,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  void _addContributor(String name) {
    if (name.isNotEmpty && !_contributors.contains(name)) {
      setState(() {
        _contributors.add(name);
        _contributorsController.clear();
      });
    }
  }

  Widget _buildTechStackSection() {
    return AuroraSection(
      title: 'Tech Stack',
      icon: Icons.code_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _techController,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  cursorColor: AppColors.textPrimary,
                  decoration: const InputDecoration(
                    hintText: 'Add skill (e.g. React)',
                    hintStyle: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                  ),
                  onSubmitted: _addTech,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.accent,
                ),
                onPressed: () => _addTech(_techController.text),
              ),
            ],
          ),
          const Divider(),
          Wrap(
            spacing: 8,
            children: _skills
                .map((tech) => Chip(
                      label: Text(tech),
                      onDeleted: () => setState(() => _skills.remove(tech)),
                      deleteIconColor: Colors.red,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  void _addTech(String tech) {
    if (tech.isNotEmpty && !_skills.contains(tech)) {
      setState(() {
        _skills.add(tech);
        _techController.clear();
      });
    }
  }
}
