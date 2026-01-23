import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../providers/project_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/project_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../utils/validators.dart';
import '../documents_upload.dart';
import 'form_components.dart';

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
  final _techController = TextEditingController();

  String? _startMonth;
  String? _startYear;
  String? _endMonth;
  String? _endYear;
  bool _currentlyWorking = false;
  int _selectedVerificationTab = 0;
  UserModel? _selectedVerifierUser;
  final List<String> _techStack = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _verifierNameController.dispose();
    _verifierEmailController.dispose();
    _techController.dispose();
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

    setState(() => _isLoading = true);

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
      image: null,
      media: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final savedProj =
          await ref.read(projectListProvider.notifier).addProject(project);

      if (_selectedVerificationTab == 0 && _selectedVerifierUser != null) {
        await ApiService().createVerificationRequest({
          'itemId': savedProj.id,
          'itemType': 'projects',
          'verifierId': _selectedVerifierUser!.id,
          'message': 'Please verify my project: ${_titleController.text}',
        });
      } else if (_selectedVerificationTab == 1 &&
          _verifierEmailController.text.isNotEmpty) {
        await ApiService().createVerificationRequest({
          'itemId': savedProj.id,
          'itemType': 'projects',
          'verifierName': _verifierNameController.text,
          'verifierEmail': _verifierEmailController.text,
          'message': 'Please verify my project: ${_titleController.text}',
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

  @override
  Widget build(BuildContext context) {
    return AuroraFormContainer(
      title: 'Add Project',
      onSave: _saveProject,
      onCancel: widget.onCancel,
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
          label: 'Project Link',
          hint: 'https://github.com/project',
          controller: _urlController,
          icon: Icons.link_rounded,
        ),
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
          ),
        ),
        const SizedBox(height: 30),
        const AuroraSection(
          title: 'Documents',
          icon: Icons.upload_file_rounded,
          child: DocumentUpload(),
        ),
      ],
    );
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
                  decoration: const InputDecoration(
                    hintText: 'Add tech (e.g. Flutter)',
                    border: InputBorder.none,
                  ),
                  onSubmitted: _addTech,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Colors.teal),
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
