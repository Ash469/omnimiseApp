import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/portfolio/my_portfolio_screen.dart';
import 'package:omnimise/screens/profile/profile_screen.dart';
import 'package:omnimise/screens/network/search_screen.dart';
import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/project_model.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/public_profile_provider.dart';
import '../../providers/follow_provider.dart';
import '../../models/post_model.dart';
import '../../providers/posts_provider.dart';
import '../../utils/colors.dart';
import '../../widgets/common/custom_bottom_nav_bar.dart';
import '../../widgets/highlights/highlights_screen.dart';
import '../../widgets/portfolio_shared_widgets.dart';
import '../../widgets/posts/full_screen_image_viewer.dart';

class PublicPortfolioScreen extends ConsumerStatefulWidget {
  final String username;
  final String? roleSlug;
  final int? initialIndex;

  const PublicPortfolioScreen({
    Key? key,
    required this.username,
    this.roleSlug,
    this.initialIndex,
  }) : super(key: key);

  @override
  ConsumerState<PublicPortfolioScreen> createState() =>
      _PublicPortfolioScreenState();
}

class _PublicPortfolioScreenState extends ConsumerState<PublicPortfolioScreen> {
  int _currentIndex = 1;
  int _selectedTab = 0; // 0=EXPERIENCE, 1=PROJECTS, 2=EDUCATION, 3=POSTS
  String? _activeRoleSlug;
  bool _showAllExperience = false;
  bool _showAllEducation = false;

  @override
  void initState() {
    super.initState();
    _activeRoleSlug = widget.roleSlug;
    if (widget.initialIndex != null) {
      _currentIndex = widget.initialIndex!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final publicProfileAsync = ref.watch(publicProfileDataProvider((
      identifier: widget.username,
      roleSlug: _activeRoleSlug,
    )));
    final isSocialViewSelected = ref.watch(viewModeProvider);
    final isDarkMode = ref.watch(themeProvider);

    return publicProfileAsync.when(
      data: (data) {
        final user = data.user;
        final experiences = data.portfolioData.experience;
        final projects = data.portfolioData.projects;
        final educations = data.portfolioData.education;
        final portfolios = data.allRoles;

        if (portfolios.isEmpty) {
          return _buildScaffold(
            context,
            user,
            experiences,
            projects,
            educations,
            isSocialViewSelected,
            isDarkMode,
            "Professional",
            "",
            "professional", // dummy id for empty
          );
        }

        final activePortfolio = _activeRoleSlug != null
            ? portfolios.firstWhere((p) => p.slug == _activeRoleSlug,
                orElse: () => portfolios.first)
            : portfolios.first;

        final roleTitle = activePortfolio.title;
        final roleDescription = data.portfolioData.roleDescription ?? "";

        return _buildScaffold(
          context,
          user,
          experiences,
          projects,
          educations,
          isSocialViewSelected,
          isDarkMode,
          roleTitle,
          roleDescription,
          activePortfolio.id,
        );
      },
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    UserModel user,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    List<EducationModel> educations,
    bool isSocialViewSelected,
    bool isDarkMode,
    String roleTitle,
    String roleDescription,
    String roleId,
  ) {
    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF121212) : AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // HEADER
                _buildHeader(user.name, isDarkMode),

                // TOGGLE OVERLAPPING CURVE
                Positioned(
                  bottom: -22, // 👈 half outside curve
                  left: 16,
                  right: 16,
                  child: _buildViewToggle(isDarkMode),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: isSocialViewSelected
                  ? _buildSocialView(
                      context,
                      user,
                      experiences,
                      projects,
                      educations,
                      isDarkMode,
                      roleTitle,
                      roleDescription,
                      roleId)
                  : _buildCompanyView(
                      context,
                      user,
                      experiences,
                      projects,
                      educations,
                      isDarkMode,
                      roleTitle,
                      roleDescription,
                      roleId),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MyPortfolioScreen()),
              );
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
              break;
            case 2:
            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
              break;
          }
        },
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
    String roleId,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(publicProfileDataProvider((
          identifier: widget.username,
          roleSlug: _activeRoleSlug,
        )));
        await ref.read(publicProfileDataProvider((
          identifier: widget.username,
          roleSlug: _activeRoleSlug,
        )).future);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildProfileCard(
                context, user, isDarkMode, roleTitle, roleDescription),
            const SizedBox(height: 20),
            _buildCategoryIcons(educations, experiences, projects, isDarkMode),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Divider(
                  color:
                      isDarkMode ? Colors.grey[800] : const Color(0x71ACA8A8)),
            ),
            _buildTabBar(isDarkMode),
            const SizedBox(height: 16),
            _buildTabContent(
                educations, experiences, projects, isDarkMode, user.id, roleId),
            const SizedBox(height: 60),
          ],
        ),
      ),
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
    String roleId,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PortfolioSharedWidgets.buildCompactHeader(
              user, roleTitle, roleDescription, isDarkMode),
          PortfolioSharedWidgets.buildFollowButtonOnly(
            user.id,
            isDarkMode,
            ref,
          ),
          const SizedBox(height: 24),
          _buildProfessionalExperience(experiences, isDarkMode),
          _buildSectionDivider(isDarkMode),
          _buildProfessionalProjects(projects, isDarkMode),
          _buildSectionDivider(isDarkMode),
          _buildProfessionalEducation(educations, isDarkMode),
          _buildSectionDivider(isDarkMode),
          _buildTabContent(
              educations, experiences, projects, isDarkMode, user.id, roleId),
          const SizedBox(height: 80),
        ],
      ),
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
      padding: const EdgeInsets.all(24),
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
                  blurRadius: 25,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-10, -10),
                  blurRadius: 25,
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
                    borderRadius: BorderRadius.circular(25),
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
                        borderRadius: BorderRadius.circular(22),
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
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color:
                            isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${user.username}',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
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
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isDarkMode
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.grey[300]!,
                            offset: const Offset(4, 4),
                            blurRadius: 10,
                          ),
                          const BoxShadow(
                            color: Colors.white,
                            offset: Offset(-4, -4),
                            blurRadius: 10,
                          ),
                        ],
                ),
                child: Consumer(
                  builder: (context, ref, _) {
                    final followState = ref.watch(followProvider(
                      (targetId: user.id, targetType: 'User'),
                    ));

                    return GestureDetector(
                      onTap: followState.isLoading
                          ? null
                          : () async {
                              try {
                                await ref
                                    .read(followProvider(
                                      (targetId: user.id, targetType: 'User'),
                                    ).notifier)
                                    .toggleFollow();
                              } catch (e) {
                                print('Error toggling follow: $e');
                              }
                            },
                      child: Icon(
                        followState.isFollowing
                            ? Icons.check_circle_rounded
                            : Icons.person_add_rounded,
                        color: followState.isFollowing
                            ? (isDarkMode ? Colors.white : AppColors.primary)
                            : AppColors.primary,
                        size: 24,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (roleDescription.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              roleDescription,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDarkMode
                    ? Colors.grey[300]
                    : const Color(0xFF1A1A1A).withOpacity(0.8),
                height: 1.6,
              ),
            ),
          ],
        ],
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
    String userId,
    String roleId,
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
      // Posts Tab
      final postsAsync = ref.watch(portfolioPostsProvider((
        identifier: widget.username,
        roleId: roleId,
      )));

      return postsAsync.when(
        data: (posts) {
          if (posts.isEmpty) {
            return _buildEmptyState(
                "No posts published for this role.", isDarkMode);
          }
          return Column(
            children: posts
                .map((post) => _buildSocialPostCard(post, isDarkMode))
                .toList(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      );
    }
  }

  Widget _buildEmptyState(String message, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(
          message,
          style: GoogleFonts.inter(
            color: isDarkMode ? Colors.grey[600] : Colors.grey[500],
            fontSize: 14,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildSocialPostCard(PostModel post, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey[300]!,
                  offset: const Offset(8, 8),
                  blurRadius: 15,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-8, -8),
                  blurRadius: 15,
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage:
                    post.authorAvatar != null && post.authorAvatar!.isNotEmpty
                        ? NetworkImage(post.authorAvatar!)
                        : null,
                child: post.authorAvatar == null || post.authorAvatar!.isEmpty
                    ? Icon(Icons.person,
                        size: 18,
                        color: isDarkMode ? Colors.white : AppColors.primary)
                    : null,
              ),
              const SizedBox(width: 12),
              Column(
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
                    post.createdAt.toString().split(' ')[0],
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDarkMode ? Colors.grey[500] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            post.content,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[300] : const Color(0xFF1A1A1A),
              height: 1.5,
            ),
          ),
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(post.imageUrl!, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.favorite_border_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(post.likes.toString(),
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600])),
              const SizedBox(width: 16),
              Icon(Icons.chat_bubble_outline_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(post.comments.toString(),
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey[300]!,
                  offset: const Offset(8, 8),
                  blurRadius: 15,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-8, -8),
                  blurRadius: 15,
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color:
                            isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (start != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "$start - $end | $location",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[700],
                height: 1.5,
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

  Widget _buildHeader(String title, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1A1A1A) : Colors.grey[50],
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(40),
        ),
        boxShadow: isDarkMode
            ? []
            : [
                BoxShadow(
                  color: Colors.grey[300]!,
                  offset: const Offset(0, 10),
                  blurRadius: 20,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(0, -5),
                  blurRadius: 10,
                ),
              ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isDarkMode
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.grey[300]!,
                            offset: const Offset(4, 4),
                            blurRadius: 10,
                          ),
                          const BoxShadow(
                            color: Colors.white,
                            offset: Offset(-4, -4),
                            blurRadius: 10,
                          ),
                        ],
                ),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                    size: 20,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                "PUBLIC PORTFOLIO",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isDarkMode
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.grey[300]!,
                            offset: const Offset(4, 4),
                            blurRadius: 10,
                          ),
                          const BoxShadow(
                            color: Colors.white,
                            offset: Offset(-4, -4),
                            blurRadius: 10,
                          ),
                        ],
                ),
                child: GestureDetector(
                  onTap: () {
                    ref.read(themeProvider.notifier).state = !isDarkMode;
                  },
                  child: Icon(
                    isDarkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
}
