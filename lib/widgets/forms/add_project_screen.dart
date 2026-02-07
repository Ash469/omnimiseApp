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
  final _urlInputController = TextEditingController(); // For adding URLs

  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  bool _currentlyWorking = false;
  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  final List<String> _techStack = [];
  final List<String> _contributors = [];
  final List<String> _urls = []; // New: List of URLs
  String _projectType = 'Personal'; // New: Project Type
  final _customProjectTypeController = TextEditingController(); // For "Other"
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
    _urlInputController.dispose();
    _customProjectTypeController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final titleError =
    Validators.validateRequired(_titleController.text, 'Project Name');
    final descriptionError =
    Validators.validateRequired(_descriptionController.text, 'Description');

    String? dateError;
    if (_startMonth == null || _startYear == null) {
      dateError = 'Start Date is required';
    }

    // Validate custom project type if "Other" is selected
    String? projectTypeError;
    if (_projectType == 'Other' && _customProjectTypeController.text.trim().isEmpty) {
      projectTypeError = 'Please specify project type';
    }

    if (titleError != null || descriptionError != null || dateError != null || projectTypeError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(titleError ?? descriptionError ?? dateError ?? projectTypeError!)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Upload the file (if selected)
      String? mediaUrl;
      if (_selectedDocument != null) {
        mediaUrl = await UploadService().uploadFile(_selectedDocument!);
        if (mediaUrl.isEmpty) {
          throw Exception('Failed to upload Media');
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
        urls: _urls, // New: multiple URLs
        projectType: _projectType, // New
        customProjectType: _projectType == 'Other'
            ? _customProjectTypeController.text.trim()
            : null, // New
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

      bool verificationRequested = false;

      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        if (_messageController.text.isNotEmpty) {
          await ApiService().createVerificationRequest({
            'itemId': savedProj.id,
            'itemType': 'projects',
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
            'itemId': savedProj.id,
            'itemType': 'projects',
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
                  ? 'Project saved and verification requested'
                  : 'Project saved successfully')),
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
      });
    }
  }

  void _addUrl() {
    String url = _urlInputController.text.trim();

    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a URL')),
      );
      return;
    }

    // Auto-add https:// if no protocol
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    // Basic URL validation
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );

    if (!urlRegex.hasMatch(url)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid URL (e.g., github.com/username/repo)')),
      );
      return;
    }

    // Check for duplicates
    if (_urls.contains(url)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This URL is already added')),
      );
      return;
    }

    setState(() {
      _urls.add(url);
      _urlInputController.clear();
    });

    // Dismiss keyboard
    FocusScope.of(context).unfocus();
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _projectType,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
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
                ),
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
                    child: TextField(
                      controller: _urlInputController,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'https://link-1.com',
                        hintStyle: GoogleFonts.inter(
                          color: Colors.white30,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.accent,
                            width: 1.5,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.link,
                          color: Colors.white.withOpacity(0.5),
                          size: 20,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addUrl(),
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
                      onPressed: _urls.length >= 3 ? null : _addUrl,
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
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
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
                            Icons.close_rounded,
                            size: 20,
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