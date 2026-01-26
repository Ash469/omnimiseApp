import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/colors.dart';

import './company_view_widget.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../widgets/proof_certificate_widget.dart';
import '../../services/verification_service.dart';

import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/project_model.dart';
import '../../models/post_model.dart';
import '../../providers/user_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../models/connection_story_model.dart';
import '../../providers/posts_provider.dart';
import '../../providers/experience_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/education_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/highlights/highlights_screen.dart';
import '../../widgets/forms/add_education_screen.dart';
import '../../widgets/forms/add_experience_screen.dart';
import '../../widgets/forms/add_project_screen.dart';
import '../../widgets/portfolio_skeleton.dart';
import '../../widgets/cards_widget.dart';

class MyPortfolioScreen extends ConsumerStatefulWidget {
  final String? roleSlug;
  final int? initialIndex;

  const MyPortfolioScreen({
    super.key,
    this.roleSlug,
    this.initialIndex,
  });

  @override
  ConsumerState<MyPortfolioScreen> createState() => _MyPortfolioScreenState();
}

class _MyPortfolioScreenState extends ConsumerState<MyPortfolioScreen> {
  int _selectedTab = 0; // 0=POSTS, 1=EXPERIENCE, 2=PROJECTS, 3=EDUCATION
  String? _activeRoleSlug;

  @override
  void initState() {
    super.initState();
    _activeRoleSlug = widget.roleSlug;
  }

  @override
  Widget build(BuildContext context) {
    const Color kMidnight = Color(0xFF0A0F1C);
    const Color kLime = Color(0xFFDFFF00);
    // const Color kPurple = Color(0xFFA020F0); // Reducing purple usage for "calm" look

    final currentUser = ref.watch(currentUserProvider);
    final isSocialViewSelected = ref.watch(viewModeProvider);

    if (currentUser == null) {
      return const Scaffold(
        backgroundColor: kMidnight,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: PortfolioSkeleton(),
            ),
          ),
        ),
      );
    }
    final portfolios = ref.watch(portfolioListProvider);
    final allExperiences = ref.watch(experienceListProvider);
    final allProjects = ref.watch(projectListProvider);
    final allEducation = ref.watch(educationListProvider);
    if (portfolios.isEmpty) {
      return Scaffold(
        backgroundColor: kMidnight,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: PortfolioSkeleton(
                centerWidget: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: kLime,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'No Roles Found',
                    style: GoogleFonts.inter(
                      color: kMidnight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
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

    return Scaffold(
      backgroundColor: kMidnight,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: kMidnight,
          backgroundColor: Colors.white,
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
                const SizedBox(height: 10),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: _buildViewToggle(kMidnight, kLime),
                ),
                if (isSocialViewSelected)
                  _buildSocialHeader(context, currentUser, kMidnight, kLime,
                      activePortfolio.title, activePortfolio.description ?? ""),
                const SizedBox(height: 20),
                isSocialViewSelected
                    ? _buildSocialView(
                        context,
                        currentUser,
                        filteredExperience,
                        filteredProjects,
                        filteredEducation,
                        kMidnight,
                        kLime,
                        activePortfolio.id,
                      )
                    : CompanyView(
                        user: currentUser,
                        experiences: filteredExperience,
                        projects: filteredProjects,
                        educations: filteredEducation,
                        isDarkMode:
                            true, // Force dark mode for theme consistency
                        roleTitle: activePortfolio.title,
                        roleDescription: activePortfolio.description ?? "",
                        onAddExperience: _addExperience,
                        onAddProject: _addProject,
                        onAddEducation: _addEducation,
                      ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Simplified Toggle - clean text or minimal slider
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

  Widget _buildSocialView(
    BuildContext context,
    UserModel user,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    List<EducationModel> educations,
    Color kMidnight,
    Color kLime,
    String roleId,
  ) {
    return Column(
      children: [
        _buildCategoryIcons(
            educations, experiences, projects, kMidnight, kLime),
        const SizedBox(height: 16),
        _buildTabBar(Colors.white, Colors.white38),
        _buildTabContent(educations, experiences, projects, kMidnight, kLime,
            AppColors.accent, roleId),
      ],
    );
  }

  // A cleaner, Instagram-style profile header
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
        crossAxisAlignment: CrossAxisAlignment.center, // Centering text
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border:
                  Border.all(color: Colors.white.withOpacity(0.1), width: 1),
            ),
            padding: const EdgeInsets.all(4),
            child: GenZAvatar(
              imageUrl: user.avatarUrl,
              initials: user.name.substring(0, 1).toUpperCase(),
              size: 80,
              showBorder: false,
            ),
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
          // Removed Toggle from here as it is moved up
        ],
      ),
    );
  }

  Widget _buildCategoryIcons(
    List<EducationModel> educations,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    Color kMidnight,
    Color kLime,
  ) {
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
                () => _showHighlights(
                    context, 'Education', educations, Icons.school_rounded)),
            _buildCategoryIcon(
                Icons.work_outline,
                'Experience',
                kMidnight,
                kLime,
                () => _showHighlights(
                    context, 'Experience', experiences, Icons.work_rounded)),
            _buildCategoryIcon(
                Icons.rocket_launch_outlined,
                'Projects',
                kMidnight,
                kLime,
                () => _showHighlights(context, 'Projects', projects,
                    Icons.rocket_launch_rounded)),
            _buildCategoryIcon(
                Icons.link_rounded, // Changed to Link icon
                'Connections', // Changed label
                kMidnight,
                kLime, () {
              final user = ref.read(currentUserProvider);
              if (user == null || user.socialLinks == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No connections added')),
                );
                return;
              }
              final links = user.socialLinks!;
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
                    context, 'Connections', stories, Icons.link_rounded);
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
              width: 60, // Slight increase for better touch target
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
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            // Allow scrolling if needed
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _simpleTab('POSTS', 0, activeColor, inactiveColor),
                const SizedBox(width: 16),
                _simpleTab('EXPERIENCE', 1, activeColor, inactiveColor),
                const SizedBox(width: 16),
                _simpleTab('PROJECTS', 2, activeColor, inactiveColor),
                const SizedBox(width: 16),
                _simpleTab('EDUCATION', 3, activeColor, inactiveColor),
                const SizedBox(width: 16),
                _simpleTab(
                    'CONNECTIONS', 4, activeColor, inactiveColor), // Added Tab
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Divider(
          height: 1,
          thickness: 0.6,
          color: Colors.white.withOpacity(0.08),
        ),
      ],
    );
  }

  Widget _simpleTab(
    String title,
    int index,
    Color activeColor,
    Color inactiveColor,
  ) {
    final isSelected = _selectedTab == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: GoogleFonts.merriweather(
              fontSize: 13,
              letterSpacing: 0.8,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? activeColor : inactiveColor,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            height: 2,
            width: isSelected ? 22 : 0,
            decoration: BoxDecoration(
              color: activeColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(
    List<EducationModel> educations,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    Color kMidnight,
    Color kLime,
    Color kPurple,
    String roleId,
  ) {
    if (_selectedTab == 0) {
      // ... Posts view (unchanged)
      final currentUser = ref.watch(currentUserProvider);

      final postsAsync = ref.watch(portfolioPostsProvider((
        identifier: currentUser?.username ?? '',
        roleId: roleId,
      )));

      return postsAsync.when(
        data: (posts) => posts.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'No posts for this role yet.',
                    style: GoogleFonts.merriweather(color: Colors.white38),
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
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
              ),
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(32.0),
            // child: CircularProgressIndicator(color: kLime),
          ),
        ),
        error: (err, _) => Center(
          child: Text(
            'Error: $err',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    } else if (_selectedTab == 1) {
      // EXPERIENCE GRID
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75, // Adjust for card height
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
        ),
      );
    } else if (_selectedTab == 2) {
      // PROJECTS GRID
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
              image:
                  proj.image ?? (proj.media.isNotEmpty ? proj.media[0] : null),
              fallbackIcon: Icons.rocket_launch_outlined,
              verificationStatus: proj.verificationStatus,
              start: proj.startYear,
              end: proj.currentlyWorking ? "Present" : proj.endYear,
              onTap: () => _showDetailPopup(context, proj, 'Project'),
            );
          },
        ),
      );
    } else if (_selectedTab == 3) {
      // EDUCATION GRID
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
        ),
      );
    } else {
      // CONNECTIONS TAB (unchanged logic, just re-included to keep flow)
      final user = ref.watch(currentUserProvider);
      if (user == null || user.socialLinks == null) {
        return Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
                child: Text('No connections added yet.',
                    style: GoogleFonts.inter(color: Colors.white38))));
      }

      final links = user.socialLinks!;
      final hasAnyLink = (links.github?.isNotEmpty ?? false) ||
          (links.linkedin?.isNotEmpty ?? false) ||
          (links.twitter?.isNotEmpty ?? false) ||
          (links.website?.isNotEmpty ?? false) ||
          (links.dribbble?.isNotEmpty ?? false) ||
          (links.leetcode?.isNotEmpty ?? false) ||
          (links.codeforces?.isNotEmpty ?? false) ||
          (links.hackerrank?.isNotEmpty ?? false) ||
          (user.customLinks != null && user.customLinks!.isNotEmpty);

      if (!hasAnyLink) {
        return Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
                child: Text('No connections added yet.',
                    style: GoogleFonts.inter(color: Colors.white38))));
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
            ...[
              'github',
              'linkedin',
              'twitter',
              'website',
              'dribbble',
              'leetcode',
              'codeforces',
              'hackerrank'
            ].map((platform) {
              final url = links.getFullUrl(platform);
              if (url == null) return const SizedBox.shrink();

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

              return _buildConnectionItem(
                platform[0].toUpperCase() + platform.substring(1),
                url,
                icon,
                kLime,
              );
            }),
            if (user.customLinks != null)
              ...user.customLinks!.map((cl) => _buildConnectionItem(
                  cl.name, cl.url, Icons.link_rounded, kLime)),
          ],
        ),
      );
    }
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
        faIcon = Icons.language; // Keep standard icon for generic website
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
            Icon(Icons.arrow_outward_rounded, color: Colors.white54, size: 18),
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
                    const SizedBox(height: 4),
                    Text(
                      "${post.likes} Likes",
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostStat(IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color.withOpacity(0.7)),
        const SizedBox(width: 6),
        // Text(
        //   style: GoogleFonts.merriweather(
        //     fontSize: 13,
        //     fontWeight: FontWeight.w600,
        //     color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        //   ),
        // ),
      ],
    );
  }

  Future<void> _showProof(String itemId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator()),
      );

      // Fetch proof

      final verificationService =
          VerificationService(); // Use service if available or direct call
      // Since VerificationService is what I saw earlier, let's use it or ApiClient based on imports
      // The user snippet used apiClient.getProof(item.id).
      // I will use VerificationService().getVerificationProof(itemId) if I added that method,
      // otherwise I'll use dio directly or the method I verified earlier.
      // I checked verification_service.dart and it has getVerificationProof(itemId).

      final record = await verificationService.getVerificationProof(itemId);

      if (mounted) {
        Navigator.pop(context); // Close loading
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (c) => ProofCertificateWidget(record: record),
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

  // Grid Card for Experience/Education (2 per row)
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
                  // Header Image
                  SizedBox(
                    height: 200,
                    child: ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      child: _buildDetailImage(item),
                    ),
                  ),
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

                        // Contributors
                        if (_getItemContributors(item).isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            "Contributors",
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
                            children:
                                _getItemContributors(item).map((contributor) {
                              return Chip(
                                label: Text(contributor),
                                backgroundColor: Colors.white.withOpacity(0.05),
                                labelStyle: GoogleFonts.inter(
                                    fontSize: 12, color: Colors.white),
                                visualDensity: VisualDensity.compact,
                              );
                            }).toList(),
                          )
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

  Widget _buildDetailImage(dynamic item) {
    String? imageUrl;
    if (item is ProjectModel) {
      imageUrl = item.image ?? (item.media.isNotEmpty ? item.media[0] : null);
    } else if (item is ExperienceModel) {
      imageUrl = item.media.isNotEmpty ? item.media[0] : item.logo;
    } else if (item is EducationModel) {
      imageUrl = item.media.isNotEmpty ? item.media[0] : item.logo;
    } else if (item is PostModel) {
      imageUrl = item.imageUrl;
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.white.withOpacity(0.05),
          child: const Icon(Icons.image_not_supported, color: Colors.white24),
        ),
      );
    }
    return Container(
      color: Colors.white.withOpacity(0.05),
      child: const Icon(Icons.image, size: 48, color: Colors.white24),
    );
  }

  String _getItemTitle(dynamic item) {
    if (item is ProjectModel) return item.title;
    if (item is ExperienceModel) return item.title;
    if (item is EducationModel) return item.degree ?? 'Degree';
    if (item is PostModel) return "Post";
    return '';
  }

  String _getItemSubtitle(dynamic item) {
    if (item is ProjectModel) return "Project";
    if (item is ExperienceModel) return item.company;
    if (item is EducationModel) return item.school;
    if (item is PostModel) return "${item.likes} Likes";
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

  List<String> _getItemContributors(dynamic item) {
    if (item is ProjectModel) return item.contributors;
    return [];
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
      List<dynamic> items, IconData icon) {
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No $category items to show')),
      );
      return;
    }
    final currentUser = ref.read(currentUserProvider);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HighlightsScreen(
          category: category,
          items: items,
          categoryIcon: icon,
          userName: currentUser?.name ?? 'User',
          userAvatar: currentUser?.avatarUrl,
        ),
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
