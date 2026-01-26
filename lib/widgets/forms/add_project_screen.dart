import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../providers/project_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/project_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/upload_service.dart';
import '../../utils/colors.dart';
import '../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';
import '../projects/import_project_sheet.dart';

class AddProjectForm extends ConsumerStatefulWidget {
  final VoidCallback onCancel;
  final Function(ProjectModel)? onSaved;

  const AddProjectForm({
    super.key,
    required this.onCancel,
    this.onSaved,
  });

  @override
  ConsumerState<AddProjectForm> createState() => _AddProjectFormState();
}

class _AddProjectFormState extends ConsumerState<AddProjectForm> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _urlController = TextEditingController();
  final _verifierNameController = TextEditingController();
  final _verifierEmailController = TextEditingController();
  final _messageController = TextEditingController();
  final _techController = TextEditingController();
  final _associatedWithController = TextEditingController();
  final _contributorsController = TextEditingController();

  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  bool _currentlyWorking = false;
  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  final List<String> _techStack = [];
  final List<String> _contributors = [];
  File? _selectedDocument;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _messageController.dispose();
    _techController.dispose();
    _associatedWithController.dispose();
    _contributorsController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final titleError =
        Validators.validateRequired(_titleController.text, 'Project title');
    if (titleError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(titleError)),
      );
      return;
    }

    // if (_selectedDocument == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //         content: Text('Please upload a screenshot or project document')),
    //   );
    //   return;
    // }

    setState(() => _isLoading = true);

    try {
      // 1. Upload the file (if selected)
      String? mediaUrl;
      if (_selectedDocument != null) {
        mediaUrl = await UploadService().uploadFile(_selectedDocument!);
        if (mediaUrl.isEmpty) {
          throw Exception('Failed to upload document');
        }
      }

      final project = ProjectModel(
        id: const Uuid().v4(),
        userId: user.id,
        title: _titleController.text,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
        url: _urlController.text.isNotEmpty ? _urlController.text : null,
        currentlyWorking: _currentlyWorking,
        startMonth: _startMonth,
        startYear: _startYear,
        endMonth: _endMonth,
        endYear: _endYear,
        skills: _techStack,
        contributors: _contributors,
        associatedWith: _associatedWithController.text.isNotEmpty
            ? _associatedWithController.text
            : null,
        image: mediaUrl,
        media: mediaUrl != null ? [mediaUrl] : [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final savedProj =
          await ref.read(projectListProvider.notifier).addProject(project);

      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isEmpty) {
          throw Exception('Please enter a message for the verifier');
        }
        await ApiService().createVerificationRequest({
          'itemId': savedProj.id,
          'itemType': 'projects',
          'verifierId': _selectedVerifierUser!.id,
          'message': _messageController.text,
          'documentUrl': mediaUrl,
        });
      } else if (_selectedVerificationTab == 1) {
        if (_verifierNameController.text.isEmpty ||
            _verifierEmailController.text.isEmpty) {
          // Should technically be handled by UI validation before saving, but adding check here
          // Actually, let's catch this before the try block if possible, but for now inside is safer
          // to prevent bad requests.
          throw Exception('Please enter Verifier Name and Email');
        }
        if (_messageController.text.isEmpty) {
          throw Exception('Please enter a message for the verifier');
        }
        await ApiService().createVerificationRequest({
          'itemId': savedProj.id,
          'itemType': 'projects',
          'verifierName': _verifierNameController.text,
          'verifierEmail': _verifierEmailController.text,
          'message': _messageController.text,
          'documentUrl': mediaUrl,
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Project saved and verification requested')),
        );
        widget.onSaved?.call(savedProj);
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

  void _showImportSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ImportProjectSheet(),
    );

    if (result != null) {
      setState(() {
        _titleController.text = result['title'] ?? '';
        _descriptionController.text = result['description'] ?? '';
        _urlController.text = result['url'] ?? '';

        // Handle skills (GitHub)
        if (result['skills'] != null) {
          final List skills = result['skills'];
          for (var skill in skills) {
            if (!_techStack.contains(skill.toString())) {
              _techStack.add(skill.toString());
            }
          }
        }

        // if (result['image'] != null && result['image'].toString().isNotEmpty) {
        //   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        //       content: Text(
        //           "Project details imported! Please upload a screenshot if needed.")));
        // }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuroraFormContainer(
      title: 'Add Project',
      onSave: _saveProject,
      onCancel: widget.onCancel,
      isLoading: _isLoading,
      children: [
        // Import Button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _showImportSheet,
            icon: const Icon(Icons.cloud_download_rounded, size: 16),
            label: Text("Import",
                style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
            ),
          ),
        ),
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
                    color: AppColors.textPrimary, // typed text color
                    fontSize: 14,
                  ),
                  cursorColor: AppColors.textPrimary, // 👈 cursor fix
                  decoration: const InputDecoration(
                    hintText: 'Add contributor name',
                    hintStyle: TextStyle(
                      color: AppColors.textTertiary, // 👈 hint text color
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
            children: _techStack
                .map((tech) => Chip(
                      label: Text(tech),
                      onDeleted: () => setState(() => _techStack.remove(tech)),
                      deleteIconColor: Colors.red,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  void _addTech(String tech) {
    if (tech.isNotEmpty && !_techStack.contains(tech)) {
      setState(() {
        _techStack.add(tech);
        _techController.clear();
      });
    }
  }
}
