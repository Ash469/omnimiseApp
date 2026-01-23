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
import '../main_wrapper_screen.dart';
import '../../widgets/common/custom_bottom_nav_bar.dart';
import './company_view_widget.dart';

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

class _PublicPortfolioScreenState extends ConsumerState<PublicPortfolioScreen> {
  int _currentIndex = 1;
  int _selectedTab = 0; // 0=POSTS, 1=EXPERIENCE, 2=PROJECTS, 3=EDUCATION
  String? _activeRoleSlug;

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
                    orElse: () => portfolios.first)
                : portfolios.first);

        final roleTitle = activePortfolio?.title ?? "Professional";
        final roleDescription = data.portfolioData.roleDescription ?? "";

        return Scaffold(
          backgroundColor: kMidnight,
          body: SafeArea(
            bottom: false,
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
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: _buildViewToggle(kMidnight, kLime),
                    ),
                    isSocialViewSelected
                        ? _buildSocialView(
                            context,
                            user,
                            experiences,
                            projects,
                            educations,
                            kMidnight,
                            kLime,
                            kPurple,
                            roleTitle,
                            roleDescription,
                            activePortfolio?.id ?? "",
                          )
                        : CompanyView(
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
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: CustomBottomNavBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              if (index == 4) return;
              ref.read(navigationProvider.notifier).state = index;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const MainWrapperScreen()),
                (route) => false,
              );
            },
          ),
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
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSocialView ? kLime : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 18,
                      color: isSocialView ? kMidnight : Colors.white70,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Social',
                      style: GoogleFonts.merriweather(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isSocialView ? kMidnight : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = false,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !isSocialView ? kLime : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.business_center_rounded,
                      size: 18,
                      color: !isSocialView ? kMidnight : Colors.white70,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Professional',
                      style: GoogleFonts.merriweather(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: !isSocialView ? kMidnight : Colors.white70,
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
    Color kMidnight,
    Color kLime,
    Color kPurple,
    String roleTitle,
    String roleDescription,
    String roleId,
  ) {
    return Column(
      children: [
        _buildProfileCard(context, user, kMidnight, kLime, kPurple, roleTitle,
            roleDescription),
        _buildCategoryIcons(kMidnight, kLime, kPurple),
        _buildTabBar(kMidnight, kLime),
        _buildTabContent(user, experiences, projects, educations, kMidnight,
            kLime, kPurple, roleId),
      ],
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    UserModel user,
    Color kMidnight,
    Color kLime,
    Color kPurple,
    String roleTitle,
    String roleDescription,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: kLime, width: 2),
                ),
                padding: const EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: NetworkImage(
                        (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                            ? user.avatarUrl!
                            : 'https://i.pravatar.cc/300?img=5',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white70, size: 16),
                          onPressed: () => Navigator.maybePop(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            user.name,
                            style: GoogleFonts.merriweather(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '@${user.username}',
                      style: GoogleFonts.merriweather(
                        fontSize: 14,
                        color: kLime.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: kPurple.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: kPurple.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        roleTitle.toUpperCase(),
                        style: GoogleFonts.spaceMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _buildFollowAction(user.id, kLime, kMidnight),
            ],
          ),
          if (roleDescription.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              roleDescription,
              style: GoogleFonts.merriweather(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.6,
              ),
            ),
          ],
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: followState.isFollowing
                  ? kLime
                  : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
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
                : Icon(
                    followState.isFollowing
                        ? Icons.check
                        : Icons.person_add_rounded,
                    color: followState.isFollowing ? kMidnight : kLime,
                    size: 18),
          ),
        );
      },
    );
  }

  Widget _buildCategoryIcons(Color kMidnight, Color kLime, Color kPurple) {
    return Container(
      height: 100,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildCategoryIcon(Icons.school_rounded, 'Education', kMidnight,
              kLime, kPurple, () => setState(() => _selectedTab = 3)),
          _buildCategoryIcon(Icons.work_rounded, 'Experience', kMidnight, kLime,
              kPurple, () => setState(() => _selectedTab = 1)),
          _buildCategoryIcon(Icons.rocket_launch_rounded, 'Projects', kMidnight,
              kLime, kPurple, () => setState(() => _selectedTab = 2)),
          _buildCategoryIcon(Icons.public, 'Highlights', kMidnight, kLime,
              kPurple, () => setState(() => _selectedTab = 0)),
        ],
      ),
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label, Color kMidnight,
      Color kLime, Color kPurple, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [kPurple, kLime],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: BoxDecoration(
                  color: kMidnight,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.spaceMono(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.8),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(Color kMidnight, Color kLime) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTab(Icons.auto_awesome_rounded, 'Posts', 0, kMidnight, kLime),
          _buildTab(Icons.work_rounded, 'Exp', 1, kMidnight, kLime),
          _buildTab(
              Icons.rocket_launch_rounded, 'Projects', 2, kMidnight, kLime),
          _buildTab(Icons.school_rounded, 'Edu', 3, kMidnight, kLime),
        ],
      ),
    );
  }

  Widget _buildTab(
      IconData icon, String label, int index, Color kMidnight, Color kLime) {
    final isActive = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? kLime : Colors.transparent),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: isActive ? kLime : Colors.white38, size: 18),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.spaceMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isActive ? kLime : Colors.white38,
                ),
              ),
            ],
          ),
        ),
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
    if (_selectedTab == 0) {
      final postsAsync = ref.watch(portfolioPostsProvider(
          (identifier: widget.username, roleId: roleId)));
      return postsAsync.when(
        data: (posts) => posts.isEmpty
            ? Center(
                child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text('No posts for this role yet.',
                        style:
                            GoogleFonts.merriweather(color: Colors.white38))))
            : Column(
                children: posts
                    .map((post) => _buildSocialPostCard(post, kLime))
                    .toList()),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
            child: Text('Error: $err',
                style: const TextStyle(color: Colors.white))),
      );
    } else if (_selectedTab == 1) {
      return Column(
          children: experiences
              .map((exp) => _buildItemCard(
                  exp.title,
                  exp.company,
                  exp.location ?? 'Remote',
                  exp.startYear,
                  exp.currentlyWorking ? 'Present' : exp.endYear,
                  exp.description ?? "",
                  Icons.work_outline,
                  kMidnight,
                  kLime,
                  kPurple))
              .toList());
    } else if (_selectedTab == 2) {
      return Column(
          children: projects
              .map((proj) => _buildItemCard(
                  proj.title,
                  proj.url ?? 'No Link',
                  'Project',
                  proj.startYear,
                  proj.currentlyWorking ? 'Present' : proj.endYear,
                  proj.description ?? "",
                  Icons.rocket_launch_outlined,
                  kMidnight,
                  kLime,
                  kPurple))
              .toList());
    } else {
      return Column(
          children: educations
              .map((edu) => _buildItemCard(
                  edu.degree ?? 'Degree',
                  edu.school,
                  'Education',
                  edu.startYear,
                  edu.endYear,
                  edu.description ?? "",
                  Icons.school_outlined,
                  kMidnight,
                  kLime,
                  kPurple))
              .toList());
    }
  }

  Widget _buildSocialPostCard(PostModel post, Color kLime) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(post.content,
                style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.5)),
          ),
          if (post.imageUrl != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(post.imageUrl!,
                    fit: BoxFit.cover, width: double.infinity, height: 200),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildItemCard(
    String title,
    String subtitle,
    String location,
    String? start,
    String? end,
    String description,
    IconData icon,
    Color kMidnight,
    Color kLime,
    Color kPurple, {
    String? imageUrl,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kLime.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kLime.withValues(alpha: 0.3)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            width: 24,
                            height: 24,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Icon(icon, color: kLime, size: 24),
                          )
                        : Icon(icon, color: kLime, size: 24),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: GoogleFonts.merriweather(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(subtitle,
                          style: GoogleFonts.merriweather(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: kLime.withValues(alpha: 0.9))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (start != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 13, color: Colors.white60),
                  const SizedBox(width: 8),
                  Text("$start - $end",
                      style: GoogleFonts.spaceMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70)),
                  const SizedBox(width: 8),
                  const Text("|", style: TextStyle(color: Colors.white12)),
                  const SizedBox(width: 8),
                  const Icon(Icons.location_on_rounded,
                      size: 13, color: Colors.white60),
                  const SizedBox(width: 4),
                  Text(location,
                      style: GoogleFonts.spaceMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70)),
                ],
              ),
            ),
          if (description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Text(description,
                  style: GoogleFonts.merriweather(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.6),
                      height: 1.5)),
            ),
        ],
      ),
    );
  }
}
