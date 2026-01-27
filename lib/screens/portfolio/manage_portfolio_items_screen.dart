import 'package:flutter/material.dart';
import '../../models/portfolio_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/project_model.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class ManagePortfolioItemsScreen extends StatefulWidget {
  final PortfolioModel portfolio;

  const ManagePortfolioItemsScreen({super.key, required this.portfolio});

  @override
  State<ManagePortfolioItemsScreen> createState() =>
      _ManagePortfolioItemsScreenState();
}

class _ManagePortfolioItemsScreenState extends State<ManagePortfolioItemsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  bool isLoading = true;
  List<ExperienceModel> experiences = [];
  List<EducationModel> educations = [];
  List<ProjectModel> projects = [];

  Set<String> selectedExperienceIds = {};
  Set<String> selectedEducationIds = {};
  Set<String> selectedProjectIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    try {
      final fetchedExperiences = await _apiService.getExperiences();
      final fetchedEducations = await _apiService.getEducations();
      final fetchedProjects = await _apiService.getProjects();

      setState(() {
        experiences = fetchedExperiences;
        educations = fetchedEducations;
        projects = fetchedProjects;

        selectedExperienceIds = widget.portfolio.experienceIds.toSet();
        selectedEducationIds = widget.portfolio.educationIds.toSet();
        selectedProjectIds = widget.portfolio.projectIds.toSet();

        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading items: $e')),
        );
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _savePortfolio() async {
    setState(() => isLoading = true);
    try {
      final updatedData = {
        'experienceIds': selectedExperienceIds.toList(),
        'educationIds': selectedEducationIds.toList(),
        'projectIds': selectedProjectIds.toList(),
      };

      await _apiService.updatePortfolioRole(widget.portfolio.id, updatedData);

      if (mounted) {
        Navigator.pop(context, true); // Return true to indicate update
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Portfolio updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving portfolio: $e')),
        );
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Manage ${widget.portfolio.title} Items',
            style: AppTextStyles.h3),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        actions: [
          TextButton(
            onPressed: isLoading ? null : _savePortfolio,
            child: const Text('Save'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Experience'),
            Tab(text: 'Education'),
            Tab(text: 'Projects'),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTabSection(
                    'Experience', experiences, selectedExperienceIds,
                    (id, val) {
                  setState(() {
                    if (val == true) {
                      selectedExperienceIds.add(id);
                    } else {
                      selectedExperienceIds.remove(id);
                    }
                  });
                }),
                _buildTabSection('Education', educations, selectedEducationIds,
                    (id, val) {
                  setState(() {
                    if (val == true) {
                      selectedEducationIds.add(id);
                    } else {
                      selectedEducationIds.remove(id);
                    }
                  });
                }),
                _buildTabSection('Projects', projects, selectedProjectIds,
                    (id, val) {
                  setState(() {
                    if (val == true) {
                      selectedProjectIds.add(id);
                    } else {
                      selectedProjectIds.remove(id);
                    }
                  });
                }),
              ],
            ),
    );
  }

  Widget _buildTabSection(String title, List<dynamic> items,
      Set<String> selectedIds, Function(String, bool?) onChanged) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _buildSection(title, items, selectedIds, onChanged),
    );
  }

  Widget _buildSection(String title, List<dynamic> items,
      Set<String> selectedIds, Function(String, bool?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.h3),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Text('No $title found.',
              style:
                  AppTextStyles.bodyMedium.copyWith(color: Colors.grey[600])),
        ...items.map((item) {
          final id = item.id;
          String name = '';
          if (item is ExperienceModel) name = item.title;
          if (item is EducationModel) name = item.school;
          if (item is ProjectModel) name = item.title;

          return CheckboxListTile(
            title: Text(name),
            value: selectedIds.contains(id),
            onChanged: (val) => onChanged(id, val),
            activeColor: AppColors.primary,
            controlAffinity: ListTileControlAffinity.leading,
          );
        }).toList(),
      ],
    );
  }
}
