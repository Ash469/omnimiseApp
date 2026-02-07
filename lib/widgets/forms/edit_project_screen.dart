import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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
  final _urlInputController = TextEditingController(); // For adding URLs
  final _customProjectTypeController = TextEditingController();

  late String? _startMonth;
  late String? _startYear;
  late String? _endMonth;
  late String? _endYear;
  late bool _currentlyWorking;
  late List<String> _skills;
  late List<String> _contributors;
  late List<String> _urls; // New
  late String _projectType; // New

  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  File? _selectedDocument;
  bool _isLoading = false;

  // Project type options
  final List<String> _projectTypes = [
    'Personal',
    'Research',
    'Corporate',
    'Academic',
    'Open Source',
    'Hackathon',
    'Other',
  ];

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
    _urls = List.from(widget.project.urls); // New
    _projectType = widget.project.projectType; // New

    // Load custom project type if exists
    if (_projectType == 'Other' && widget.project.customProjectType != null) {
      _customProjectTypeController.text = widget.project.customProjectType!;
    }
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
    _urlInputController.dispose();
    _customProjectTypeController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final titleError =
    Validators.validateRequired(_titleController.text, 'Project Name');
    final descriptionError =
    Validators.validateRequired(_descriptionController.text, 'Description');

    final urlError = _urlController.text.isNotEmpty
        ? Validators.validateUrl(_urlController.text)
        : null;

    String? dateError;
    if (_startMonth == null || _startYear == null) {
      dateError = 'Start Date is required';
    }

    // Validate custom project type if "Other" is selected
    String? projectTypeError;
    if (_projectType == 'Other' && _customProjectTypeController.text.trim().isEmpty) {
      projectTypeError = 'Please specify project type';
    }

    if (titleError != null ||
        descriptionError != null ||
        urlError != null ||
        dateError != null ||
        projectTypeError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
            Text(titleError ?? descriptionError ?? urlError ?? dateError ?? projectTypeError!)),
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
        urls: _urls, // New
        projectType: _projectType, // New
        customProjectType: _projectType == 'Other'
            ? _customProjectTypeController.text.trim()
            : null, // New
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

  void _addUrl(String url) {
    final urlError = Validators.validateUrl(url);
    if (urlError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(urlError)),
      );
      return;
    }

    if (url.isNotEmpty && !_urls.contains(url)) {
      setState(() {
        _urls.add(url);
        _urlInputController.clear();
      });
    }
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
          label: 'Project Name*',
          hint: 'Ex: E-commerce App',
          controller: _titleController,
          icon: Icons.rocket_launch_rounded,
        ),

        const SizedBox(height: 20),

        // PROJECT TYPE SECTION
        AuroraSection(
          title: 'Project Type',
          icon: Icons.category_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: _projectType,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.accent),
                  ),
                ),
                dropdownColor: AppColors.background,
                style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                items: _projectTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _projectType = value!;
                    if (_projectType != 'Other') {
                      _customProjectTypeController.clear();
                    }
                  });
                },
              ),
              if (_projectType == 'Other') ...[
                const SizedBox(height: 12),
                AuroraTextField(
                  label: 'Specify Project Type*',
                  hint: 'Ex: Freelance, Client Work',
                  controller: _customProjectTypeController,
                  icon: Icons.edit_rounded,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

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

        AuroraTextField(
          label: 'Contributors',
          hint: 'Add connections (comma separated)',
          controller: _contributorsController,
          icon: Icons.people_outline_rounded,
        ),

        const SizedBox(height: 20),

        AuroraTextField(
          label: 'Associated With',
          hint: 'Ex: Stripe Hackathon',
          controller: _associatedWithController,
          icon: Icons.business_rounded,
        ),

        const SizedBox(height: 30),

        // PROJECT LINKS SECTION
        AuroraSection(
          title: 'Project Links (${_urls.length}/3)',
          icon: Icons.link_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AuroraTextField(
                      label: '',
                      hint: 'https://example.com',
                      controller: _urlInputController,
                      icon: Icons.link,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: _urls.length >= 3
                          ? Colors.grey.withOpacity(0.3)
                          : AppColors.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: _urls.length >= 3
                          ? null
                          : () => _addUrl(_urlInputController.text),
                      icon: Icon(
                        Icons.add_rounded,
                        color: _urls.length >= 3 ? Colors.grey : AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
              if (_urls.isNotEmpty) ...[
                const SizedBox(height: 16),
                ..._urls.asMap().entries.map((entry) {
                  final index = entry.key;
                  final url = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.link_rounded,
                          size: 18,
                          color: AppColors.accent,
                        ),
                        title: Text(
                          url,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            setState(() => _urls.removeAt(index));
                          },
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        AuroraTextField(
          label: 'Description*',
          hint: 'Describe what you built...',
          controller: _descriptionController,
          maxLines: 5,
          icon: Icons.description_rounded,
        ),

        const SizedBox(height: 30),

        _buildTechStackSection(),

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

  Widget _buildTechStackSection() {
    return AuroraSection(
      title: 'Tech Stack / Skills',
      icon: Icons.code_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AuroraTextField(
                  label: '',
                  hint: 'Add skill',
                  controller: _techController,
                  icon: Icons.add,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _addTech(_techController.text),
                style: IconButton.styleFrom(
                  backgroundColor:
                  Theme.of(context).primaryColor.withOpacity(0.1),
                  padding: const EdgeInsets.all(12),
                ),
                icon: const Icon(Icons.add_rounded),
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