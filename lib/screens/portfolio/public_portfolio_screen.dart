import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/project_model.dart';
import '../../models/post_model.dart';
import '../../providers/public_profile_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/posts_provider.dart';
import '../../providers/follow_provider.dart';
import '../../providers/service_providers.dart';
import '../../utils/colors.dart';
import '../main_wrapper_screen.dart';
//import '../../widgets/common/custom_bottom_nav_bar.dart';
import './company_view_widget.dart';
import '../../widgets/highlights/highlights_screen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/connection_story_model.dart';
import '../../services/verification_service.dart';
import '../../widgets/proof_certificate_widget.dart';
import '../../widgets/portfolio_skeleton.dart';
import '../../widgets/qr_modal.dart';

class PublicPortfolioScreen extends ConsumerStatefulWidget {
  final String username;
  final String? roleSlug;
  final int? initialIndex;

  const PublicPortfolioScreen({
    super.key,
    required this.username,
    this.roleSlug,
    this.initialIndex,
  });

  @override
  ConsumerState<PublicPortfolioScreen> createState() =>
      _PublicPortfolioScreenState();
}

class _PublicPortfolioScreenState extends ConsumerState<PublicPortfolioScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 1;
  String? _activeRoleSlug;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _activeRoleSlug = widget.roleSlug;
    if (widget.initialIndex != null) {
      _currentIndex = widget.initialIndex!;
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color kMidnight = Color(0xFF0A0F1C);
    const Color kLime = Color(0xFFDFFF00);
    const Color kPurple = Color(0xFFA020F0);

    final publicProfileAsync = ref.watch(publicProfileDataProvider((
      identifier: widget.username,
      roleSlug: _activeRoleSlug,
    )));
    final isSocialViewSelected = ref.watch(viewModeProvider);

    return publicProfileAsync.when(
      data: (data) {
        final user = data.user;
        final experiences = data.portfolioData.experience;
        final projects = data.portfolioData.projects;
        final educations = data.portfolioData.education;
        final portfolios = data.allRoles;

        final activePortfolio = portfolios.isEmpty
            ? null
            : (_activeRoleSlug != null
                ? portfolios.firstWhere((p) => p.slug == _activeRoleSlug,
                    orElse: () => portfolios.firstWhere(
                        (p) => p.id == user.defaultRoleId,
                        orElse: () => portfolios.first))
                : portfolios.firstWhere((p) => p.id == user.defaultRoleId,
                    orElse: () => portfolios.first));

        final roleTitle = data.portfolioData.roleTitle ??
            activePortfolio?.title ??
            "Professional";
        final roleDescription = data.portfolioData.roleDescription ?? "";

        if (portfolios.isEmpty) {
          return Scaffold(
            backgroundColor: kMidnight,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                user.username,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      // Header for public view
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.white.withOpacity(0.05),
                            backgroundImage: (user.avatarUrl != null &&
                                    user.avatarUrl!.isNotEmpty)
                                ? NetworkImage(user.avatarUrl!)
                                : null,
                            child: (user.avatarUrl == null ||
                                    user.avatarUrl!.isEmpty)
                                ? Text(
                                    user.name.isNotEmpty
                                        ? user.name[0].toUpperCase()
                                        : '?',
                                    style: GoogleFonts.inter(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            user.name,
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Professional Profile",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const PortfolioSkeleton(),
                      const SizedBox(height: 10),
                      Text(
                        'This user hasn\'t set up their roles yet.',
                        style: GoogleFonts.inter(
                          color: Colors.white38,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: kMidnight,
          body: SafeArea(
            child: RefreshIndicator(
              color: kMidnight,
              backgroundColor: kLime,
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
              child: Column(
                children: [
                  Expanded(
                    child: NestedScrollView(
                      headerSliverBuilder: (context, innerBoxIsScrolled) {
                        return [
                          SliverToBoxAdapter(
                            child: Column(
                              children: [
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  child: _buildViewToggle(kMidnight, kLime),
                                ),
                                if (isSocialViewSelected)
                                  _buildSocialHeader(
                                    context,
                                    user,
                                    kMidnight,
                                    kLime,
                                    roleTitle,
                                    roleDescription,
                                  ),
                              ],
                            ),
                          ),
                          if (isSocialViewSelected)
                            SliverToBoxAdapter(
                              child: _buildCategoryIcons(
                                  user,
                                  educations,
                                  experiences,
                                  projects,
                                  kMidnight,
                                  kLime,
                                  kPurple),
                            ),
                          if (isSocialViewSelected)
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _SliverAppBarDelegate(
                                _buildTabBar(AppColors.accent, Colors.grey),
                              ),
                            ),
                        ];
                      },
                      body: isSocialViewSelected
                          ? _buildTabContent(
                              user,
                              experiences,
                              projects,
                              educations,
                              kMidnight,
                              kLime,
                              kPurple,
                              activePortfolio?.id ?? "",
                            )
                          : SingleChildScrollView(
                              child: CompanyView(
                                user: user,
                                experiences: experiences,
                                projects: projects,
                                educations: educations,
                                isDarkMode: true,
                                roleTitle: roleTitle,
                                roleDescription: roleDescription,
                                onAddExperience: () {},
                                onAddProject: () {},
                                onAddEducation: () {},
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // bottomNavigationBar: CustomBottomNavBar(
          //   currentIndex: _currentIndex,
          //   onTap: (index) {
          //     if (index == 4) return;
          //     ref.read(navigationProvider.notifier).state = index;
          //     Navigator.pushAndRemoveUntil(
          //       context,
          //       MaterialPageRoute(builder: (_) => const MainWrapperScreen()),
          //       (route) => false,
          //     );
          //   },
          // ),
        );
      },
      loading: () => const Scaffold(
        backgroundColor: kMidnight,
        body: Center(child: CircularProgressIndicator(color: kLime)),
      ),
      error: (err, stack) => Scaffold(
        backgroundColor: kMidnight,
        body: Center(
            child: Text('Error: $err',
                style: const TextStyle(color: Colors.white))),
      ),
    );
  }

  Widget _buildViewToggle(Color kMidnight, Color kLime) {
    final isSocialView = ref.watch(viewModeProvider);
    return Container(
      width: double.infinity,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSocialView
                      ? Colors.white.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Social',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight:
                        isSocialView ? FontWeight.w600 : FontWeight.w500,
                    color: isSocialView ? Colors.white : Colors.white54,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = false,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: !isSocialView
                      ? Colors.white.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Professional',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight:
                        !isSocialView ? FontWeight.w600 : FontWeight.w500,
                    color: !isSocialView ? Colors.white : Colors.white54,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialHeader(
    BuildContext context,
    UserModel user,
    Color kMidnight,
    Color kLime,
    String roleTitle,
    String roleDescription,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.1), width: 1),
                ),
                padding: const EdgeInsets.all(4),
                child: CircleAvatar(
                  backgroundColor: kMidnight,
                  backgroundImage:
                      (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                  child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                      ? Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
              ),
              // QR Badge
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      barrierColor: Colors.black.withOpacity(0.8),
                      builder: (context) => QRModal(
                        profileLink:
                            'https://omnimise.com/portfolio/${user.username}',
                        name: user.name,
                        subtitle: '@${user.username}',
                        avatarUrl: user.avatarUrl,
                        isOrganization: false,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: kLime,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: kMidnight,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.qr_code_rounded,
                      size: 16,
                      color: Color(0xFF0A0F1C),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            user.name,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          if (roleTitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                roleTitle,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
            ),
          if (roleDescription.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                roleDescription,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.8),
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFollowAction(user.id, kLime, kMidnight),
              const SizedBox(width: 12),
              // GestureDetector(
              //   onTap: () {
              //     showDialog(
              //       context: context,
              //       barrierColor: Colors.black.withOpacity(0.8),
              //       builder: (context) => QRModal(
              //         profileLink:
              //             'https://omnimise.com/portfolio/${user.username}',
              //         name: user.name,
              //         subtitle: '@${user.username}',
              //         avatarUrl: user.avatarUrl,
              //         isOrganization: false,
              //       ),
              //     );
              //   },
              //   child: Container(
              //     padding: const EdgeInsets.all(10),
              //     decoration: BoxDecoration(
              //       color: Colors.white.withValues(alpha: 0.05),
              //       borderRadius: BorderRadius.circular(10),
              //       border: Border.all(
              //         color: kLime.withValues(alpha: 0.2),
              //       ),
              //     ),
              //     child: Icon(
              //       Icons.qr_code_rounded,
              //       color: kLime,
              //       size: 20,
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFollowAction(String userId, Color kLime, Color kMidnight) {
    return Consumer(
      builder: (context, ref, _) {
        final followState =
            ref.watch(followProvider((targetId: userId, targetType: 'User')));
        return GestureDetector(
          onTap: followState.isLoading
              ? null
              : () async {
                  await ref
                      .read(
                          followProvider((targetId: userId, targetType: 'User'))
                              .notifier)
                      .toggleFollow();
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: followState.isFollowing
                  ? kLime
                  : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: followState.isFollowing
                      ? Colors.transparent
                      : kLime.withValues(alpha: 0.2)),
            ),
            child: followState.isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: followState.isFollowing ? kMidnight : kLime))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          followState.isFollowing
                              ? Icons.check
                              : Icons.person_add_rounded,
                          color: followState.isFollowing ? kMidnight : kLime,
                          size: 18),
                      const SizedBox(width: 8),
                      Text(
                        followState.isFollowing ? 'Following' : 'Follow',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: followState.isFollowing ? kMidnight : kLime,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryIcons(
      UserModel user,
      List<EducationModel> educations,
      List<ExperienceModel> experiences,
      List<ProjectModel> projects,
      Color kMidnight,
      Color kLime,
      Color kPurple) {
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 32),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildCategoryIcon(
                Icons.school_outlined,
                'Education',
                kMidnight,
                kLime,
                () => _showHighlights(context, 'Education', educations,
                    Icons.school_rounded, user)),
            _buildCategoryIcon(
                Icons.work_outline,
                'Experience',
                kMidnight,
                kLime,
                () => _showHighlights(context, 'Experience', experiences,
                    Icons.work_rounded, user)),
            _buildCategoryIcon(
                Icons.rocket_launch_outlined,
                'Projects',
                kMidnight,
                kLime,
                () => _showHighlights(context, 'Projects', projects,
                    Icons.rocket_launch_rounded, user)),
            _buildCategoryIcon(
                Icons.link_rounded, 'Connections', kMidnight, kLime, () {
              final links = user.socialLinks;
              if (links == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No connections added')),
                );
                return;
              }
              final List<ConnectionStoryModel> stories = [];
              final platforms = [
                'github',
                'linkedin',
                'twitter',
                'website',
                'dribbble',
                'leetcode',
                'codeforces',
                'hackerrank'
              ];

              for (final platform in platforms) {
                final url = links.getFullUrl(platform);
                if (url != null) {
                  stories.add(ConnectionStoryModel(
                    platform: platform[0].toUpperCase() + platform.substring(1),
                    url: url,
                  ));
                }
              }

              if (user.customLinks != null) {
                for (var cl in user.customLinks!) {
                  stories.add(ConnectionStoryModel(
                    platform: cl.name,
                    url: cl.url,
                  ));
                }
              }

              if (stories.isNotEmpty) {
                _showHighlights(
                    context, 'Connections', stories, Icons.link_rounded, user);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No connections added')),
                );
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(
    IconData icon,
    String label,
    Color kMidnight,
    Color kLime,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(Color activeColor, Color inactiveColor) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: activeColor,
              indicatorWeight: 2,
              dividerColor: Colors.transparent,
              labelColor: activeColor,
              unselectedLabelColor: inactiveColor,
              labelStyle: GoogleFonts.merriweather(
                fontSize: 13,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.merriweather(
                fontSize: 13,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'POSTS'),
                Tab(text: 'EXPERIENCE'),
                Tab(text: 'PROJECTS'),
                Tab(text: 'EDUCATION'),
                Tab(text: 'CONNECTIONS'),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 0.6,
            color: Colors.white.withOpacity(0.08),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(
    UserModel user,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    List<EducationModel> educations,
    Color kMidnight,
    Color kLime,
    Color kPurple,
    String roleId,
  ) {
    return TabBarView(
      controller: _tabController,
      children: [
        // POSTS
        _buildPostsTab(user, roleId, kMidnight, kLime, kPurple),
        // EXPERIENCE
        _buildExperienceTab(experiences),
        // PROJECTS
        _buildProjectsTab(projects),
        // EDUCATION
        _buildEducationTab(educations),
        // CONNECTIONS
        _buildConnectionsTab(user, kLime),
      ],
    );
  }

  Widget _buildPostsTab(UserModel user, String roleId, Color kMidnight,
      Color kLime, Color kPurple) {
    final postsAsync = ref.watch(portfolioPostsProvider((
      identifier: user.username,
      roleId: roleId,
    )));

    return postsAsync.when(
      data: (posts) => posts.isEmpty
          ? _buildEmptyTab('No posts for this role yet.')
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                return _buildSocialPostCard(
                    posts[index], kMidnight, kLime, kPurple);
              },
            ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
          child:
              Text('Error: $err', style: const TextStyle(color: Colors.white))),
    );
  }

  Widget _buildExperienceTab(List<ExperienceModel> experiences) {
    return experiences.isEmpty
        ? _buildEmptyTab('No experiences added.')
        : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: experiences.length,
            itemBuilder: (context, index) {
              final exp = experiences[index];
              return _buildGridCard(
                context: context,
                id: exp.id,
                title: exp.title,
                subtitle: exp.company,
                image: exp.media.isNotEmpty ? exp.media[0] : exp.logo,
                fallbackIcon: Icons.work_outline,
                verificationStatus: exp.verificationStatus,
                start: exp.startYear,
                end: exp.currentlyWorking ? "Present" : exp.endYear,
                onTap: () => _showDetailPopup(context, exp, 'Experience'),
              );
            },
          );
  }

  Widget _buildProjectsTab(List<ProjectModel> projects) {
    return projects.isEmpty
        ? _buildEmptyTab('No projects added.')
        : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final proj = projects[index];
              return _buildGridCard(
                context: context,
                id: proj.id,
                title: proj.title,
                subtitle: proj.description ?? "",
                image: proj.image ??
                    (proj.media.isNotEmpty ? proj.media[0] : null),
                fallbackIcon: Icons.rocket_launch_outlined,
                verificationStatus: proj.verificationStatus,
                start: proj.startYear,
                end: proj.currentlyWorking ? "Present" : proj.endYear,
                onTap: () => _showDetailPopup(context, proj, 'Project'),
              );
            },
          );
  }

  Widget _buildEducationTab(List<EducationModel> educations) {
    return educations.isEmpty
        ? _buildEmptyTab('No education added.')
        : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: educations.length,
            itemBuilder: (context, index) {
              final edu = educations[index];
              return _buildGridCard(
                context: context,
                id: edu.id,
                title: edu.degree ?? 'Degree',
                subtitle: edu.school,
                image: edu.media.isNotEmpty ? edu.media[0] : edu.logo,
                fallbackIcon: Icons.school_outlined,
                verificationStatus: edu.verificationStatus,
                start: edu.startYear,
                end: edu.endYear ?? "N/A",
                onTap: () => _showDetailPopup(context, edu, 'Education'),
              );
            },
          );
  }

  Widget _buildConnectionsTab(UserModel user, Color kLime) {
    if (user.socialLinks == null)
      return _buildEmptyTab('No connections added yet.');

    final links = user.socialLinks!;
    final List<Widget> items = [];
    final platforms = [
      'github',
      'linkedin',
      'twitter',
      'website',
      'dribbble',
      'leetcode',
      'codeforces',
      'hackerrank'
    ];

    for (final platform in platforms) {
      final url = links.getFullUrl(platform);
      if (url != null) {
        IconData icon;
        switch (platform) {
          case 'github':
            icon = Icons.code;
            break;
          case 'linkedin':
            icon = Icons.business;
            break;
          case 'twitter':
            icon = Icons.alternate_email;
            break;
          case 'website':
            icon = Icons.language;
            break;
          case 'dribbble':
            icon = FontAwesomeIcons.dribbble;
            break;
          case 'leetcode':
            icon = Icons.terminal_rounded;
            break;
          case 'codeforces':
            icon = Icons.bar_chart_rounded;
            break;
          case 'hackerrank':
            icon = FontAwesomeIcons.hackerrank;
            break;
          default:
            icon = Icons.link_rounded;
        }
        items.add(_buildConnectionItem(
            platform[0].toUpperCase() + platform.substring(1),
            url,
            icon,
            kLime));
      }
    }

    if (user.customLinks != null) {
      for (var cl in user.customLinks!) {
        items.add(
            _buildConnectionItem(cl.name, cl.url, Icons.link_rounded, kLime));
      }
    }

    if (items.isEmpty) return _buildEmptyTab('No connections added yet.');

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      children: items,
    );
  }

  Widget _buildEmptyTab(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Text(message, style: GoogleFonts.inter(color: Colors.white38)),
      ),
    );
  }

  Widget _buildConnectionItem(
      String platform, String url, IconData icon, Color kLime) {
    IconData faIcon;
    switch (platform.toLowerCase()) {
      case 'github':
        faIcon = FontAwesomeIcons.github;
        break;
      case 'linkedin':
        faIcon = FontAwesomeIcons.linkedin;
        break;
      case 'twitter':
      case 'x':
        faIcon = FontAwesomeIcons.xTwitter;
        break;
      case 'website':
        faIcon = Icons.language;
        break;
      default:
        faIcon = icon;
    }

    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: FaIcon(faIcon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(platform,
                      style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                  Text(
                    () {
                      String display = url;
                      if (display.endsWith('/'))
                        display = display.substring(0, display.length - 1);
                      display = display.split('/').last;
                      return display;
                    }(),
                    style:
                        GoogleFonts.inter(fontSize: 12, color: Colors.white54),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_outward_rounded,
                size: 16, color: Colors.white24),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialPostCard(
      PostModel post, Color kMidnight, Color kLime, Color kPurple) {
    return GestureDetector(
      onTap: () => _showDetailPopup(context, post, 'Post'),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full Background Image from Post
            if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
              Image.network(
                post.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _buildFallbackGridIcon(Icons.article_outlined),
              )
            else
              _buildFallbackGridIcon(Icons.article_outlined),

            // Gradient Overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.9),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Banner Content
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.merriweather(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    // const SizedBox(height: 4),
                    // Text(
                    //   "${post.likes} Likes",
                    //   style: GoogleFonts.inter(
                    //     fontSize: 10,
                    //     color: Colors.white70,
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showProof(String itemId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator()),
      );

      final verificationService = VerificationService();
      final data = await verificationService.getVerificationProof(itemId);

      if (mounted) {
        Navigator.pop(context); // Close loading
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (c) => ProofCertificateWidget(record: data),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load proof: $e')),
        );
      }
    }
  }

  Widget _buildGridCard({
    required BuildContext context,
    required String id,
    required String title,
    required String subtitle,
    required String? image,
    required IconData fallbackIcon,
    String? start,
    dynamic end,
    String verificationStatus = 'unverified',
    VoidCallback? onTap,
  }) {
    final bool isVerified = verificationStatus == 'verified';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full Background Image
            if (image != null && image.isNotEmpty)
              Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _buildFallbackGridIcon(fallbackIcon),
              )
            else
              _buildFallbackGridIcon(fallbackIcon),

            // Gradient Overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.9),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Banner Content
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.merriweather(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                    if (start != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        "$start - $end",
                        style: GoogleFonts.spaceMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white38,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Verification Badge
            if (isVerified)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.verified_user_rounded,
                      size: 14, color: Color(0xFF00FF94)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showDetailPopup(BuildContext context, dynamic item, String type) {
    bool isVerified = false;
    String? itemId;
    if (item is ExperienceModel) {
      isVerified = item.verificationStatus == 'verified';
      itemId = item.id;
    } else if (item is ProjectModel) {
      isVerified = item.verificationStatus == 'verified';
      itemId = item.id;
    } else if (item is EducationModel) {
      isVerified = item.verificationStatus == 'verified';
      itemId = item.id;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF0A0F1C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          _getItemTitle(item),
                          style: GoogleFonts.merriweather(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Date Range
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                size: 16, color: Colors.white54),
                            const SizedBox(width: 8),
                            Text(
                              _getItemDateRange(item),
                              style: GoogleFonts.spaceMono(
                                fontSize: 13,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Overview
                        if (_getItemDescription(item).isNotEmpty) ...[
                          Text(
                            "Overview",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getItemDescription(item),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.6,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],

                        // Key Skills
                        if (_getItemSkills(item).isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            "Key Skills",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _getItemSkills(item).map((skill) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  skill,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: const Color(0xFFDFFF00),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],

                        // Associated With
                        if (_getItemAssociatedWith(item) != null &&
                            _getItemAssociatedWith(item)!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            "Associated With",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getItemAssociatedWith(item)!,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],

                        // Visit Live Project Button
                        if (_getItemUrl(item) != null &&
                            _getItemUrl(item)!.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton.icon(
                              onPressed: () {
                                // _launchUrl(_getItemUrl(item)!);
                              },
                              icon: const Icon(Icons.arrow_outward_rounded,
                                  size: 16, color: Colors.black),
                              label: Text(
                                "Visit Live Project",
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFDFFF00), // Lime
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],

                        if (isVerified && itemId != null) ...[
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _showProof(itemId!),
                              icon: const Icon(Icons.verified_user_rounded,
                                  size: 18, color: Color(0xFF00FF94)),
                              label: Text("View Verification Proof",
                                  style: GoogleFonts.inter(
                                      color: const Color(0xFF00FF94))),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                side:
                                    const BorderSide(color: Color(0xFF00FF94)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getItemTitle(dynamic item) {
    if (item is ProjectModel) return item.title;
    if (item is ExperienceModel) return item.title;
    if (item is EducationModel) return item.degree ?? 'Degree';
    if (item is PostModel) return "Post";
    return '';
  }

  String _getItemDateRange(dynamic item) {
    if (item is ProjectModel) {
      return "${item.startYear} - ${item.currentlyWorking ? 'Present' : item.endYear}";
    }
    if (item is ExperienceModel) {
      return "${item.startYear} - ${item.currentlyWorking ? 'Present' : item.endYear}";
    }
    if (item is EducationModel) {
      return "${item.startYear} - ${item.endYear ?? 'N/A'}";
    }
    if (item is PostModel) {
      // Very basic date formatting
      return "${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}";
    }
    return '';
  }

  String _getItemDescription(dynamic item) {
    if (item is ProjectModel) return item.description ?? '';
    if (item is ExperienceModel) return item.description ?? '';
    if (item is PostModel) return item.content;
    return '';
  }

  List<String> _getItemSkills(dynamic item) {
    if (item is ProjectModel) return item.skills;
    if (item is ExperienceModel) return item.skills;
    return [];
  }

  String? _getItemAssociatedWith(dynamic item) {
    if (item is ProjectModel) return item.associatedWith;
    return null;
  }

  String? _getItemUrl(dynamic item) {
    if (item is ProjectModel) return item.url;
    return null;
  }

  Widget _buildFallbackGridIcon(IconData icon) {
    return Container(
      color: Colors.white.withOpacity(0.05),
      alignment: Alignment.center,
      child: Icon(icon, size: 32, color: Colors.white24),
    );
  }

  void _showHighlights(BuildContext context, String category,
      List<dynamic> items, IconData icon, UserModel user) {
    Navigator.of(context).push(PageRouteBuilder(
      opaque: false,
      pageBuilder: (_, __, ___) => HighlightsScreen(
        category: category,
        items: items,
        categoryIcon: icon,
        userName: user.name,
        userAvatar: user.avatarUrl,
      ),
    ));
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final Widget _tabBar;

  @override
  double get minExtent => 50;
  @override
  double get maxExtent => 50;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return _tabBar;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
