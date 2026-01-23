import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/project_model.dart';
import '../../models/post_model.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/posts_provider.dart';
import '../../providers/experience_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/education_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../widgets/highlights/highlights_screen.dart';
import '../../widgets/portfolio_shared_widgets.dart';
import '../../widgets/posts/full_screen_image_viewer.dart';
import '../../widgets/forms/add_education_screen.dart';
import '../../widgets/forms/add_experience_screen.dart';
import '../../widgets/forms/add_project_screen.dart';

class MyPortfolioScreen extends ConsumerStatefulWidget {
  final String? roleSlug;
  final int? initialIndex;

  const MyPortfolioScreen({
    Key? key,
    this.roleSlug,
    this.initialIndex,
  }) : super(key: key);

  @override
  ConsumerState<MyPortfolioScreen> createState() => _MyPortfolioScreenState();
}

class _MyPortfolioScreenState extends ConsumerState<MyPortfolioScreen> {
  int _selectedTab = 0; // 0=EXPERIENCE, 1=PROJECTS, 2=EDUCATION, 3=POSTS
  String? _activeRoleSlug;
  bool _showAllExperience = false;
  bool _showAllEducation = false;

  @override
  void initState() {
    super.initState();
    _activeRoleSlug = widget.roleSlug;
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isSocialViewSelected = ref.watch(viewModeProvider);
    final isDarkMode = ref.watch(themeProvider);

    if (currentUser == null) {
      return Scaffold(
        backgroundColor:
            isDarkMode ? const Color(0xFF121212) : AppColors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final portfolios = ref.watch(portfolioListProvider);
    final allExperiences = ref.watch(experienceListProvider);
    final allProjects = ref.watch(projectListProvider);
    final allEducation = ref.watch(educationListProvider);

    if (portfolios.isEmpty) {
      return Scaffold(
        backgroundColor:
            isDarkMode ? const Color(0xFF121212) : AppColors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final activePortfolio = _activeRoleSlug != null
        ? portfolios.firstWhere((p) => p.slug == _activeRoleSlug,
            orElse: () => portfolios.firstWhere(
                (p) => p.id == currentUser.defaultRoleId,
                orElse: () => portfolios.first))
        : portfolios.firstWhere((p) => p.id == currentUser.defaultRoleId,
            orElse: () => portfolios.first);

    final filteredExperience = allExperiences
        .where((exp) => activePortfolio.experienceIds.contains(exp.id))
        .toList();
    final filteredProjects = allProjects
        .where((proj) => activePortfolio.projectIds.contains(proj.id))
        .toList();
    final filteredEducation = allEducation
        .where((edu) => activePortfolio.educationIds.contains(edu.id))
        .toList();

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          ref.read(authProvider.notifier).refreshUser(),
          ref.read(portfolioListProvider.notifier).fetchPortfolios(),
          ref.read(experienceListProvider.notifier).fetchExperiences(),
          ref.read(projectListProvider.notifier).fetchProjects(),
          ref.read(educationListProvider.notifier).fetchEducations(),
        ]);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 110),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildViewToggle(isDarkMode),
            ),
            const SizedBox(height: 15),
            isSocialViewSelected
                ? _buildSocialView(
                    context,
                    currentUser,
                    filteredExperience,
                    filteredProjects,
                    filteredEducation,
                    isDarkMode,
                    activePortfolio.title,
                    activePortfolio.description ?? "",
                  )
                : _buildCompanyView(
                    context,
                    currentUser,
                    filteredExperience,
                    filteredProjects,
                    filteredEducation,
                    isDarkMode,
                    activePortfolio.title,
                    activePortfolio.description ?? "",
                  ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildViewToggle(bool isDarkMode) {
    final isSocialView = ref.watch(viewModeProvider);

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[50],
        borderRadius: BorderRadius.circular(25),
        boxShadow: isDarkMode
            ? []
            : [
                BoxShadow(
                  color: Colors.grey[300]!,
                  offset: const Offset(6, 6),
                  blurRadius: 12,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-6, -6),
                  blurRadius: 12,
                ),
              ],
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: isSocialView
                      ? LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.8),
                          ],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isSocialView && !isDarkMode
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(2, 2),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 20,
                      color: isSocialView
                          ? Colors.white
                          : (isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Social',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight:
                            isSocialView ? FontWeight.w700 : FontWeight.w500,
                        color: isSocialView
                            ? Colors.white
                            : (isDarkMode
                                ? Colors.grey[400]
                                : Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = false,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: !isSocialView
                      ? const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF5A52D5)],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: !isSocialView && !isDarkMode
                      ? [
                          BoxShadow(
                            color: const Color(0xFF6C63FF).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(2, 2),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.business_center_rounded,
                      size: 20,
                      color: !isSocialView
                          ? Colors.white
                          : (isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Company',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight:
                            !isSocialView ? FontWeight.w700 : FontWeight.w500,
                        color: !isSocialView
                            ? Colors.white
                            : (isDarkMode
                                ? Colors.grey[400]
                                : Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialView(
    BuildContext context,
    UserModel user,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    List<EducationModel> educations,
    bool isDarkMode,
    String roleTitle,
    String roleDescription,
  ) {
    return Column(
      children: [
        const SizedBox(height: 10),
        _buildProfileCard(
            context, user, isDarkMode, roleTitle, roleDescription),
        const SizedBox(height: 20),
        _buildCategoryIcons(educations, experiences, projects, isDarkMode),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Divider(
              color: isDarkMode ? Colors.grey[800] : const Color(0x71ACA8A8)),
        ),
        _buildTabBar(isDarkMode),
        const SizedBox(height: 16),
        _buildTabContent(educations, experiences, projects, isDarkMode),
      ],
    );
  }

  Widget _buildCompanyView(
    BuildContext context,
    UserModel user,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    List<EducationModel> educations,
    bool isDarkMode,
    String roleTitle,
    String roleDescription,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PortfolioSharedWidgets.buildCompactHeader(
            user, roleTitle, roleDescription, isDarkMode),
        PortfolioSharedWidgets.buildCompactActionButtons(
            () {}, () {}, isDarkMode),
        const SizedBox(height: 24),
        _buildSectionDivider(isDarkMode),
        _buildProfessionalExperience(experiences, isDarkMode),
        _buildSectionDivider(isDarkMode),
        _buildProfessionalProjects(projects, isDarkMode),
        _buildSectionDivider(isDarkMode),
        _buildProfessionalEducation(educations, isDarkMode),
      ],
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    UserModel user,
    bool isDarkMode,
    String roleTitle,
    String roleDescription,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey[300]!,
                  offset: const Offset(10, 10),
                  blurRadius: 20,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-10, -10),
                  blurRadius: 20,
                ),
              ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => _showFullScreenImage(context,
                    user.avatarUrl ?? 'https://i.pravatar.cc/300?img=5'),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withOpacity(0.7),
                      ],
                    ),
                    boxShadow: isDarkMode
                        ? []
                        : [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: NetworkImage(
                            (user.avatarUrl != null &&
                                    user.avatarUrl!.isNotEmpty)
                                ? user.avatarUrl!
                                : 'https://i.pravatar.cc/300?img=5',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: isDarkMode
                                  ? Colors.white
                                  : const Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF00D9FF), Color(0xFF0095FF)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${user.username}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.2),
                            AppColors.primary.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        roleTitle,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (roleDescription.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              roleDescription,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDarkMode
                    ? Colors.grey[400]
                    : const Color(0xFF1A1A1A).withOpacity(0.7),
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryIcons(
    List<EducationModel> educations,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    bool isDarkMode,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildCategoryIcon(
                Icons.school,
                'Education',
                isDarkMode,
                () => _showHighlights(
                    context, 'Education', educations, Icons.school)),
            _buildCategoryIcon(
                Icons.work_outline,
                'Experience',
                isDarkMode,
                () => _showHighlights(
                    context, 'Experience', experiences, Icons.work_outline)),
            _buildCategoryIcon(
                Icons.person_pin_outlined,
                'Projects',
                isDarkMode,
                () => _showHighlights(
                    context, 'Projects', projects, Icons.person_pin_outlined)),
            _buildCategoryIcon(
                Icons.public,
                'Coding',
                isDarkMode,
                () => _showHighlights(
                    context, 'Publications', projects, Icons.public)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(
    IconData icon,
    String label,
    bool isDarkMode,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
                shape: BoxShape.circle,
                boxShadow: isDarkMode
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.grey[300]!,
                          offset: const Offset(6, 6),
                          blurRadius: 12,
                        ),
                        const BoxShadow(
                          color: Colors.white,
                          offset: Offset(-6, -6),
                          blurRadius: 12,
                        ),
                      ],
              ),
              child: Icon(
                icon,
                color: isDarkMode ? Colors.white : AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTab(Icons.work_outline, 'EXPERIENCE', 0, isDarkMode),
          _buildTab(Icons.perm_contact_cal_sharp, 'PROJECTS', 1, isDarkMode),
          _buildTab(Icons.school, 'EDUCATION', 2, isDarkMode),
          _buildTab(Icons.dynamic_feed_rounded, 'POSTS', 3, isDarkMode),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String label, int index, bool isDarkMode) {
    final isActive = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Column(
        children: [
          Icon(
            icon,
            color: isActive
                ? AppColors.primary
                : (isDarkMode ? Colors.grey[600] : AppColors.textSecondary),
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? AppColors.primary
                  : (isDarkMode ? Colors.grey[600] : AppColors.textSecondary),
            ),
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 2,
              width: 20,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }

  Widget _buildTabContent(
    List<EducationModel> educations,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    bool isDarkMode,
  ) {
    if (_selectedTab == 0) {
      return Column(
        children: experiences
            .map((exp) => _buildItemCard(
                  context,
                  exp.title,
                  exp.company,
                  exp.location ?? 'Remote',
                  exp.startYear ?? "N/A",
                  exp.currentlyWorking ? "Present" : exp.endYear,
                  exp.description ?? "",
                  Icons.work_outline,
                  isDarkMode,
                ))
            .toList(),
      );
    } else if (_selectedTab == 1) {
      return Column(
        children: projects
            .map((proj) => _buildItemCard(
                  context,
                  proj.title,
                  proj.url ?? 'No Link',
                  'Project',
                  proj.startYear ?? "N/A",
                  proj.currentlyWorking ? "Present" : proj.endYear,
                  proj.description ?? "",
                  Icons.rocket_launch_outlined,
                  isDarkMode,
                ))
            .toList(),
      );
    } else if (_selectedTab == 2) {
      return Column(
        children: educations
            .map((edu) => _buildItemCard(
                  context,
                  edu.degree ?? 'Degree',
                  edu.school,
                  'Education',
                  edu.startYear ?? "N/A",
                  edu.endYear ?? "N/A",
                  edu.description ?? "",
                  Icons.school_outlined,
                  isDarkMode,
                ))
            .toList(),
      );
    } else {
      final currentUser = ref.watch(currentUserProvider);
      final activePortfolioId = ref
          .watch(portfolioListProvider)
          .firstWhere(
            (p) => p.slug == _activeRoleSlug,
            orElse: () => ref.watch(portfolioListProvider).firstWhere(
                  (p) => p.id == currentUser?.defaultRoleId,
                  orElse: () => ref.watch(portfolioListProvider).first,
                ),
          )
          .id;

      final postsAsync = ref.watch(portfolioPostsProvider((
        identifier: currentUser?.username ?? '',
        roleId: activePortfolioId,
      )));

      return postsAsync.when(
        data: (posts) => posts.isEmpty
            ? Center(
                child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text('No posts for this role yet.',
                    style: GoogleFonts.inter(
                        color:
                            isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              ))
            : Column(
                children: posts
                    .map((post) => _buildSocialPostCard(post, isDarkMode))
                    .toList(),
              ),
        loading: () => const Center(
            child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        )),
        error: (err, _) => Center(child: Text('Error: $err')),
      );
    }
  }

  Widget _buildSocialPostCard(PostModel post, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDarkMode ? Colors.grey[800]! : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: post.authorAvatar != null
                    ? NetworkImage(post.authorAvatar!)
                    : null,
                child:
                    post.authorAvatar == null ? const Icon(Icons.person) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color:
                            isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                      ),
                    ),
                    Text(
                      post.authorType,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDarkMode ? Colors.grey[500] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post.content,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[300] : const Color(0xFF1A1A1A),
              height: 1.5,
            ),
          ),
          if (post.imageUrl != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(post.imageUrl!, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.favorite_border,
                  size: 20,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
              const SizedBox(width: 4),
              Text('${post.likes}',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              const SizedBox(width: 16),
              Icon(Icons.chat_bubble_outline,
                  size: 20,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
              const SizedBox(width: 4),
              Text('${post.comments}',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(
    BuildContext context,
    String title,
    String subtitle,
    String location,
    String? start,
    String? end,
    String description,
    IconData icon,
    bool isDarkMode,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.grey[800]! : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color:
                            isDarkMode ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDarkMode
                            ? Colors.grey[400]
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (start != null) ...[
            const SizedBox(height: 8),
            Text(
              "$start - $end | $location",
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDarkMode ? Colors.grey[500] : AppColors.textTertiary,
              ),
            ),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDarkMode ? Colors.grey[400] : AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionDivider(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Divider(
        color: isDarkMode
            ? Colors.grey[800]
            : const Color(0xFF128C7E).withOpacity(0.15),
        thickness: 1.5,
      ),
    );
  }

  Widget _buildProfessionalExperience(
      List<ExperienceModel> experiences, bool isDarkMode) {
    final displayExperiences =
        _showAllExperience ? experiences : experiences.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00D9FF), Color(0xFF0095FF)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "Professional Experience",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _addExperience,
                icon: const Icon(Icons.add_circle_outline_rounded,
                    color: AppColors.primary),
                tooltip: 'Add Experience',
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ...displayExperiences.map((exp) =>
            PortfolioSharedWidgets.buildExperienceCard(exp, isDarkMode)),
        if (experiences.length > 2)
          GestureDetector(
            onTap: () =>
                setState(() => _showAllExperience = !_showAllExperience),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _showAllExperience ? "View Less" : "View More",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _showAllExperience
                        ? Icons.keyboard_double_arrow_up
                        : Icons.keyboard_double_arrow_down,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfessionalProjects(
      List<ProjectModel> projects, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B9D), Color(0xFFC06C84)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "Key Projects",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _addProject,
                icon: const Icon(Icons.add_circle_outline_rounded,
                    color: AppColors.primary),
                tooltip: 'Add Project',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              return PortfolioSharedWidgets.buildProjectCard(
                  projects[index], isDarkMode);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProfessionalEducation(
      List<EducationModel> educations, bool isDarkMode) {
    final displayEducations =
        _showAllEducation ? educations : educations.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9D50BB), Color(0xFF6E48AA)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "Academic Credentials",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _addEducation,
                icon: const Icon(Icons.add_circle_outline_rounded,
                    color: AppColors.primary),
                tooltip: 'Add Education',
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ...displayEducations.map((edu) =>
            PortfolioSharedWidgets.buildEducationCard(edu, isDarkMode)),
        if (educations.length > 2)
          GestureDetector(
            onTap: () => setState(() => _showAllEducation = !_showAllEducation),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _showAllEducation ? "View Less" : "View More",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _showAllEducation
                        ? Icons.keyboard_double_arrow_up
                        : Icons.keyboard_double_arrow_down,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _showHighlights(BuildContext context, String category,
      List<dynamic> items, IconData icon) {
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No $category items to show')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HighlightsScreen(
          category: category,
          items: items,
          categoryIcon: icon,
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenImageViewer(imageUrl: imageUrl),
      ),
    );
  }

  void _showAuroraDialog(BuildContext context, {required Widget child}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation1, animation2) => child,
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: anim1,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
    );
  }

  void _addExperience() {
    _showAuroraDialog(
      context,
      child: AddExperienceForm(
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  void _addProject() {
    _showAuroraDialog(
      context,
      child: AddProjectForm(
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  void _addEducation() {
    _showAuroraDialog(
      context,
      child: AddEducationForm(
        onCancel: () => Navigator.pop(context),
      ),
    );
  }
}
