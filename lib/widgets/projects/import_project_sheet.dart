import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImportProjectSheet extends StatefulWidget {
  const ImportProjectSheet({super.key});

  @override
  State<ImportProjectSheet> createState() => _ImportProjectSheetState();
}

class _ImportProjectSheetState extends State<ImportProjectSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  List<dynamic> _githubRepos = [];
  List<dynamic> _dribbbleShots = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _githubRepos = await _apiService.fetchGithubRepos();
    } catch (e) {
      print("Error fetching initial data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchDribbble() async {
    if (_dribbbleShots.isNotEmpty) return;
    try {
      final shots = await _apiService.fetchDribbbleShots();
      if (mounted) setState(() => _dribbbleShots = shots);
    } catch (e) {
      print("Error fetching dribbble: $e");
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onProjectSelected(Map<String, dynamic> projectData) {
    Navigator.pop(context, projectData);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.background, // Match app background
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            'Import from...',
            style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            onTap: (index) {
              if (index == 1) _fetchDribbble();
            },
            tabs: [
              Tab(
                icon: const Icon(FontAwesomeIcons.github),
                text: 'GitHub',
              ),
              Tab(
                icon: const Icon(FontAwesomeIcons.dribbble),
                text: 'Dribbble',
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildGithubList(),
                _buildDribbbleList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGithubList() {
    if (_isLoading && _githubRepos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_githubRepos.isEmpty) {
      return Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(FontAwesomeIcons.github, size: 48, color: Colors.grey[700]),
          const SizedBox(height: 16),
          const Text("No repositories found or not connected.",
              style: TextStyle(color: AppColors.textSecondary)),
          TextButton(onPressed: _fetchData, child: const Text("Retry"))
        ],
      ));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _githubRepos.length,
      separatorBuilder: (_, __) => const Divider(color: AppColors.divider),
      itemBuilder: (context, index) {
        final repo = _githubRepos[index];
        return ListTile(
          leading: const Icon(Icons.code, color: AppColors.primary),
          title: Text(repo['name'] ?? 'Unknown',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textPrimary)),
          subtitle: Text(
            repo['description'] ?? 'No description',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
          trailing: const Icon(Icons.arrow_forward_ios,
              size: 14, color: AppColors.textTertiary),
          onTap: () {
            // Convert to project model format
            final projectData = {
              'title': repo['name'],
              'description': repo['description'],
              'url': repo['html_url'],
              'skills': repo['language'] != null ? [repo['language']] : [],
              'source': 'github',
            };
            _onProjectSelected(projectData);
          },
        );
      },
    );
  }

  Widget _buildDribbbleList() {
    if (_dribbbleShots.isEmpty && _isLoading == false) {
      return const Center(
          child: Text("No shots found or not connected.",
              style: TextStyle(color: AppColors.textSecondary)));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _dribbbleShots.length,
      separatorBuilder: (_, __) => const Divider(color: AppColors.divider),
      itemBuilder: (context, index) {
        final shot = _dribbbleShots[index];
        final image = shot['images']?['normal'] ?? shot['images']?['hidpi'];

        return ListTile(
          leading: image != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: CachedNetworkImage(
                      imageUrl: image,
                      width: 50,
                      height: 40,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: Colors.white10),
                      errorWidget: (_, __, ___) => const Icon(Icons.error)))
              : const Icon(Icons.image, color: AppColors.primary),
          title: Text(shot['title'] ?? 'Unknown',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textPrimary)),
          subtitle: Text(
            (shot['description'] ?? '').replaceAll(RegExp(r'<[^>]*>'), ''),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
          trailing: const Icon(Icons.arrow_forward_ios,
              size: 14, color: AppColors.textTertiary),
          onTap: () {
            final projectData = {
              'title': shot['title'],
              'description': (shot['description'] ?? '')
                  .replaceAll(RegExp(r'<[^>]*>'), ''),
              'url': shot['html_url'],
              'image': image,
              'source': 'dribbble',
            };
            _onProjectSelected(projectData);
          },
        );
      },
    );
  }
}
