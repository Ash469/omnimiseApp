// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:omnimise/screens/portfolio/my_portfolio_screen.dart';
// import 'package:omnimise/screens/profile/profile_screen.dart';
// import '../../models/achievement_model.dart';
// import '../../models/certification_model.dart';
// import '../../models/user_model.dart';
// import '../../models/experience_model.dart';
// import '../../models/education_model.dart';
// import '../../models/project_model.dart';
// import '../../providers/achievement_provider.dart';
// import '../../providers/certification_provider.dart';
// import '../../providers/education_provider.dart';
// import '../../providers/experience_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/portfolio/my_portfolio_screen.dart';
import 'package:omnimise/screens/profile/profile_screen.dart';
import '../../models/achievement_model.dart';
import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/project_model.dart';
import '../../providers/achievement_provider.dart';
import '../../providers/education_provider.dart';
import '../../providers/experience_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/user_provider.dart';
import 'package:omnimise/screens/verification/verification_screen.dart';
import 'package:omnimise/screens/organization/organization_screen.dart';
import 'package:omnimise/screens/network/search_screen.dart';
import '../../utils/colors.dart';
import '../../widgets/common/custom_bottom_nav_bar.dart';
import '../../widgets/highlights/highlights_screen.dart';
import '../../services/follow_service.dart';
import '../../widgets/posts/full_screen_image_viewer.dart';
import '../../widgets/public_profile/view_toggle.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_app_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';

final List<String> _dummySkills = [
  'Flutter',
  'Dart',
  'Firebase',
  'UI/UX Design',
  'Mobile App Development',
  'Git',
  'Agile',
  'Figma'
];

final List<String> _dummyCerts = [
  'Google Associate Android Developer',
  'AWS Certified Cloud Practitioner'
];

final List<String> _dummyPubs = [
  'Optimizing Flutter Performance (Medium)',
  'State Management in 2024 (Dev.to)'
];

class PublicProfileViewScreen extends ConsumerStatefulWidget {
  final String? userId; // If null, shows current user
  const PublicProfileViewScreen({Key? key, this.userId}) : super(key: key);

  @override
  ConsumerState<PublicProfileViewScreen> createState() =>
      _PublicProfileViewScreenState();
}

class _PublicProfileViewScreenState
    extends ConsumerState<PublicProfileViewScreen> {
  int _currentIndex = 0;
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: user.username,
        showBackButton: true,
      ),
      body: _buildBody(context),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;
          setState(() => _currentIndex = index);
          // Navigation logic...
          if (index == 0)
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const MyPortfolioScreen()));
          if (index == 1)
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const SearchScreen()));
          if (index == 2)
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const VerificationScreen()));
          if (index == 3)
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()));
          if (index == 4)
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const OrganizationScreen()));
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final targetUserId = widget.userId;
    final isViewingOther =
        targetUserId != null && targetUserId != currentUser?.id;

    UserModel? displayUser;
    if (isViewingOther) {
      final userAsync = ref.watch(userByIdProvider(targetUserId));
      if (userAsync.isLoading)
        return const Center(child: CircularProgressIndicator());
      displayUser = userAsync.value;
    } else {
      displayUser = currentUser;
    }

    if (displayUser == null) return const Center(child: Text("User not found"));

    final isSocialViewSelected = ref.watch(viewModeProvider);
    final educations = ref.watch(educationListProvider);
    final experiences = ref.watch(experienceListProvider);
    final projects = ref.watch(projectListProvider);
    final achievements = ref.watch(achievementListProvider);

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 10),
          _buildProfileCard(
              context, displayUser, !isViewingOther, isViewingOther),
          const SizedBox(height: 8),
          if (!isSocialViewSelected) ViewToggle(),
          if (!isSocialViewSelected) const SizedBox(height: 10),
          if (!isSocialViewSelected)
            _buildCategoryIcons(
                educations, experiences, projects, achievements),
          if (isSocialViewSelected) const SizedBox(height: 5),
          if (isSocialViewSelected)
            _buildCategoryIcons(
                educations, experiences, projects, achievements),
          Divider(color: Color(0x71ACA8A8)),
          const SizedBox(height: 5),
          _buildTabBar(),
          const SizedBox(height: 16),
          _buildTabContent(educations, experiences, projects, achievements),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, UserModel user,
      bool showMessage, bool isViewingOther) {
    final followStatusAsync =
    isViewingOther ? ref.watch(userFollowStatusProvider(user.id)) : null;
    final isFollowing = followStatusAsync?.value?['isFollowing'] ?? false;
    final isFollowLoading = followStatusAsync?.isLoading ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () =>
                    _showFullScreenImage(context, user.avatarUrl ?? ''),
                child: Container(
                  width: 80,
                  height: 80,
                  padding: const EdgeInsets.all(2.5), // border thickness
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.accent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    image: (user.avatarUrl != null &&
                        user.avatarUrl!.isNotEmpty)
                        ? DecorationImage(
                        image: CachedNetworkImageProvider(user.avatarUrl!),
                        fit: BoxFit.cover)
                        : null,
                  ),
                  child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                      ? Center(
                    child: Text(
                      user.name.isNotEmpty
                          ? user.name[0].toUpperCase()
                          : '?',
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  )
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ... name ...
                    if (isViewingOther)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: isFollowLoading
                                ? null
                                : () async {
                              try {
                                await FollowService()
                                    .toggleFollow(user.id, 'User');
                                ref.invalidate(
                                    userFollowStatusProvider(user.id));
                              } catch (e) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(
                                    content: Text('Error: $e')));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: isFollowing
                                    ? Colors.white
                                    : AppColors.primary,
                                foregroundColor: isFollowing
                                    ? AppColors.primary
                                    : Colors.white,
                                side: BorderSide(color: AppColors.primary),
                                padding:
                                const EdgeInsets.symmetric(horizontal: 16)),
                            child: isFollowLoading
                                ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2))
                                : Text(isFollowing ? 'Following' : 'Follow',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // ... chat icon ...
            ],
          ),
          const SizedBox(height: 10),
          // Note: bio and portfolioUrl fields removed from UserModel
          // Backend doesn't have these fields anymore
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildCategoryIcons(
      List<EducationModel> educations,
      List<ExperienceModel> experiences,
      List<ProjectModel> projects,
      List<AchievementModel> achievements) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildCategoryIcon(
                Icons.school,
                'Education',
                    () => _showHighlights(context, 'Education', educations,
                    experiences, projects, achievements)),
            _buildCategoryIcon(
                Icons.work_outline,
                'Experience',
                    () => _showHighlights(context, 'Experience', educations,
                    experiences, projects, achievements)),
            _buildCategoryIcon(
                Icons.emoji_events,
                'Achievements',
                () => _showHighlights(context, 'Achievements', educations,
                    experiences, projects, achievements)),
            _buildCategoryIcon(
                Icons.person_pin_outlined,
                'Projects',
                    () => _showHighlights(context, 'Projects', educations,
                    experiences, projects, achievements)),
            _buildCategoryIcon(
                Icons.star_border,
                'Skills',
                    () => _showHighlights(context, 'Skills', educations,
                    experiences, projects, achievements)),
            _buildCategoryIcon(
                Icons.workspace_premium_outlined,
                'Certs',
                    () => _showHighlights(context, 'Certs', educations, experiences,
                    projects, achievements)),
            _buildCategoryIcon(
                Icons.public,
                'Pub',
                    () => _showHighlights(context, 'Publications', educations,
                    experiences, projects, achievements)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8), // 👈 spacing added
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 3),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTab(Icons.work_outline, 'EXPERIENCE', 0),
          _buildTab(Icons.perm_contact_cal_sharp, 'PROJECTS', 1),
          _buildTab(Icons.school, 'EDUCATION', 2),
          _buildTab(Icons.emoji_events, 'ACHIEVEMENTS', 3),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String label, int index) {
    final isActive = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Column(
        children: [
          Icon(icon,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
              size: 24),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color:
                  isActive ? AppColors.primary : AppColors.textSecondary)),
          if (isActive)
            Container(
                margin: const EdgeInsets.only(top: 4),
                height: 2,
                width: 40,
                color: AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildTabContent(
      List<EducationModel> educations,
      List<ExperienceModel> experiences,
      List<ProjectModel> projects,
      List<AchievementModel> achievements) {
    switch (_selectedTab) {
      case 0:
        return _buildExperienceTab(experiences);
      case 1:
        return _buildProjectsTab(projects);
      case 2:
        return _buildEducationTab(educations);
      case 3:
        return _buildAchievementsTab(achievements);
      default:
        return _buildExperienceTab(experiences);
    }
  }

  Widget _buildAchievementsTab(List<AchievementModel> achievements) {
    if (achievements.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No achievements added yet',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: achievements
            .map((achievement) => _buildAchievementCard(achievement))
            .toList(),
      ),
    );
  }

  Widget _buildAchievementCard(AchievementModel achievement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: achievement.media.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: achievement.media[0],
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const Icon(
                        Icons.emoji_events,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      placeholder: (_, __) => Container(color: Colors.white10),
                    )
                  : const Icon(
                      Icons.emoji_events,
                      color: AppColors.primary,
                      size: 24,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.issuer,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${achievement.issueMonth ?? ''} ${achievement.issueYear ?? ''}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (achievement.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    achievement.description!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ],
                if (achievement.url != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {
                      // Open URL
                    },
                    child: Row(
                      children: [
                        const Icon(
                          Icons.link,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            achievement.url!,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceTab(List<ExperienceModel> experiences) {
    if (experiences.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No experience added yet',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: experiences.map((exp) => _buildExperienceCard(exp)).toList(),
      ),
    );
  }

  Widget _buildExperienceCard(ExperienceModel exp) {
    final duration = '${exp.startMonth ?? ''} ${exp.startYear ?? ''} -'
        ' ${exp.currentlyWorking ? 'Present' : '${exp.endMonth ?? ''} ${exp.endYear ?? ''}'}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: (exp.media.isNotEmpty || exp.logo != null)
                  ? CachedNetworkImage(
                imageUrl: exp.media.isNotEmpty ? exp.media[0] : exp.logo!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const Icon(
                  Icons.work_outline,
                  color: AppColors.primary,
                  size: 24,
                ),
                placeholder: (_, __) => Container(color: Colors.white10),
              )
                  : const Icon(
                Icons.work_outline,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exp.title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  exp.company,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  duration,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (exp.location != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${exp.location} • ${exp.locationType.toString().split('.').last}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (exp.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    exp.description!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ],
                if (exp.skills.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: exp.skills.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          skill,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectsTab(List<ProjectModel> projects) {
    if (projects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No projects added yet',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children:
        projects.map((project) => _buildProjectCard(project)).toList(),
      ),
    );
  }

  Widget _buildProjectCard(ProjectModel project) {
    final duration = project.startYear != null
        ? '${project.startMonth ?? ''} ${project.startYear!} - ${project.currentlyWorking ? 'Present' : '${project.endMonth ?? ''} ${project.endYear ?? ''}'}'
        : 'Ongoing';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: (project.media.isNotEmpty || project.image != null)
                      ? CachedNetworkImage(
                    imageUrl: project.media.isNotEmpty
                        ? project.media[0]
                        : project.image!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.code,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    placeholder: (_, __) =>
                        Container(color: Colors.white10),
                  )
                      : const Icon(
                    Icons.code,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      duration,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (project.description != null) ...[
            const SizedBox(height: 12),
            Text(
              project.description!,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ],
          if (project.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: project.skills.map((tech) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    tech,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryDark,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (project.url != null) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                // Open URL
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.link,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    project.url!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEducationTab(List<EducationModel> educations) {
    if (educations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No education added yet',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: educations.map((edu) => _buildEducationCard(edu)).toList(),
      ),
    );
  }

  Widget _buildEducationCard(EducationModel edu) {
    final duration =
        '${edu.startMonth ?? ''} ${edu.startYear ?? ''} - ${edu.endMonth != null ? '${edu.endMonth ?? ''} ${edu.endYear ?? ''}' : 'Present'}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: (edu.media.isNotEmpty || edu.logo != null)
                  ? CachedNetworkImage(
                imageUrl: edu.media.isNotEmpty ? edu.media[0] : edu.logo!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const Icon(
                  Icons.school,
                  color: AppColors.primary,
                  size: 24,
                ),
                placeholder: (_, __) => Container(color: Colors.white10),
              )
                  : const Icon(
                Icons.school,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  edu.school,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (edu.degree != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    edu.degree!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
                if (edu.fieldOfStudy != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    edu.fieldOfStudy!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  duration,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (edu.grade != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Grade: ${edu.grade}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],
                if (edu.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    edu.description!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ],
                if (edu.skills.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: edu.skills.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          skill,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showHighlights(
      BuildContext context,
      String category,
      List<EducationModel> educations,
      List<ExperienceModel> experiences,
      List<ProjectModel> projects,
      List<AchievementModel> achievements) {
    List<dynamic> items = [];
    IconData categoryIcon = Icons.school;

    switch (category) {
      case 'Education':
        items = educations;
        categoryIcon = Icons.school;
        break;
      case 'Experience':
        items = experiences;
        categoryIcon = Icons.work_outline;
        break;
      case 'Achievement':
        items = achievements;
        categoryIcon = Icons.emoji_events;
        break;
      case 'Skills':
        items = _dummySkills; // Skills not migrated
        categoryIcon = Icons.star_border;
        break;
      case 'Projects':
        items = projects;
        categoryIcon = Icons.code;
        break;
      case 'Certs':
        items = _dummyCerts; // Certs not migrated
        categoryIcon = Icons.workspace_premium_outlined;
        break;
      case 'Publications':
      case 'Pub':
        items = _dummyPubs; // Pubs not migrated
        categoryIcon = Icons.public;
        break;
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No $category data available'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    final targetUserId = widget.userId;
    final isViewingOther =
        targetUserId != null && targetUserId != currentUser?.id;

    UserModel? displayUser;
    if (isViewingOther) {
      displayUser = ref.read(userByIdProvider(targetUserId!)).value;
    } else {
      displayUser = currentUser;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HighlightsScreen(
          category: category,
          items: items,
          categoryIcon: categoryIcon,
          userName: displayUser?.name ?? 'User',
          userAvatar: displayUser?.avatarUrl,
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => FullScreenImageViewer(imageUrl: imageUrl)));
  }
}





// import '../../providers/project_provider.dart';
// import '../../providers/user_provider.dart';
// import 'package:omnimise/screens/verification/verification_screen.dart';
// import 'package:omnimise/screens/organization/organization_screen.dart';
// import 'package:omnimise/screens/network/search_screen.dart';
// import '../../utils/colors.dart';
// import '../../widgets/common/custom_bottom_nav_bar.dart';
// import '../../widgets/highlights/highlights_screen.dart';
// import '../../services/follow_service.dart';
// import '../../widgets/posts/full_screen_image_viewer.dart';
// import '../../widgets/public_profile/view_toggle.dart';
// import '../../providers/auth_provider.dart';
// import '../../widgets/common/custom_app_bar.dart';
// import 'package:cached_network_image/cached_network_image.dart';
//
// final List<String> _dummySkills = [
//   'Flutter',
//   'Dart',
//   'Firebase',
//   'UI/UX Design',
//   'Mobile App Development',
//   'Git',
//   'Agile',
//   'Figma'
// ];
//
// final List<String> _dummyCerts = [
//   'Google Associate Android Developer',
//   'AWS Certified Cloud Practitioner'
// ];
//
// final List<String> _dummyPubs = [
//   'Optimizing Flutter Performance (Medium)',
//   'State Management in 2024 (Dev.to)'
// ];
//
// class PublicProfileViewScreen extends ConsumerStatefulWidget {
//   final String? userId; // If null, shows current user
//   const PublicProfileViewScreen({Key? key, this.userId}) : super(key: key);
//
//   @override
//   ConsumerState<PublicProfileViewScreen> createState() =>
//       _PublicProfileViewScreenState();
// }
//
// class _PublicProfileViewScreenState
//     extends ConsumerState<PublicProfileViewScreen> {
//   int _currentIndex = 0;
//   int _selectedTab = 0;
//
//   @override
//   Widget build(BuildContext context) {
//     final user = ref.watch(currentUserProvider);
//
//     if (user == null) {
//       return const Scaffold(
//         backgroundColor: AppColors.background,
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: CustomAppBar(
//         title: user.username,
//         showBackButton: true,
//       ),
//       body: _buildBody(context),
//       bottomNavigationBar: CustomBottomNavBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           if (index == _currentIndex) return;
//           setState(() => _currentIndex = index);
//           // Navigation logic...
//           if (index == 0)
//             Navigator.pushReplacement(context,
//                 MaterialPageRoute(builder: (_) => const MyPortfolioScreen()));
//           if (index == 1)
//             Navigator.pushReplacement(context,
//                 MaterialPageRoute(builder: (_) => const SearchScreen()));
//           if (index == 2)
//             Navigator.pushReplacement(context,
//                 MaterialPageRoute(builder: (_) => const VerificationScreen()));
//           if (index == 3)
//             Navigator.pushReplacement(context,
//                 MaterialPageRoute(builder: (_) => const ProfileScreen()));
//           if (index == 4)
//             Navigator.pushReplacement(context,
//                 MaterialPageRoute(builder: (_) => const OrganizationScreen()));
//         },
//       ),
//     );
//   }
//
//   Widget _buildBody(BuildContext context) {
//     final currentUser = ref.watch(currentUserProvider);
//     final targetUserId = widget.userId;
//     final isViewingOther =
//         targetUserId != null && targetUserId != currentUser?.id;
//
//     UserModel? displayUser;
//     if (isViewingOther) {
//       final userAsync = ref.watch(userByIdProvider(targetUserId));
//       if (userAsync.isLoading)
//         return const Center(child: CircularProgressIndicator());
//       displayUser = userAsync.value;
//     } else {
//       displayUser = currentUser;
//     }
//
//     if (displayUser == null) return const Center(child: Text("User not found"));
//
//     final isSocialViewSelected = ref.watch(viewModeProvider);
//     final educations = ref.watch(educationListProvider);
//     final experiences = ref.watch(experienceListProvider);
//     final projects = ref.watch(projectListProvider);
//     final achievements = ref.watch(achievementListProvider);
//     final certifications = ref.watch(certificationListProvider);
//
//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           const SizedBox(height: 10),
//           _buildProfileCard(
//               context, displayUser, !isViewingOther, isViewingOther),
//           const SizedBox(height: 8),
//           if (!isSocialViewSelected) ViewToggle(),
//           if (!isSocialViewSelected) const SizedBox(height: 10),
//           if (!isSocialViewSelected)
//             _buildCategoryIcons(educations, experiences, projects, achievements, certifications),
//           if (isSocialViewSelected) const SizedBox(height: 5),
//           if (isSocialViewSelected)
//             _buildCategoryIcons(educations, experiences, projects, achievements, certifications),
//           Divider(color: Color(0x71ACA8A8)),
//           const SizedBox(height: 5),
//           _buildTabBar(),
//           const SizedBox(height: 16),
//           _buildTabContent(educations, experiences, projects, achievements, certifications),
//           const SizedBox(height: 60),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildProfileCard(BuildContext context, UserModel user,
//       bool showMessage, bool isViewingOther) {
//     final followStatusAsync =
//         isViewingOther ? ref.watch(userFollowStatusProvider(user.id)) : null;
//     final isFollowing = followStatusAsync?.value?['isFollowing'] ?? false;
//     final isFollowLoading = followStatusAsync?.isLoading ?? false;
//
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 6),
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: Colors.grey.withValues(alpha: 0.5),
//         ),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withValues(alpha: 0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2))
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               GestureDetector(
//                 onTap: () =>
//                     _showFullScreenImage(context, user.avatarUrl ?? ''),
//                 child: Container(
//                   width: 80,
//                   height: 80,
//                   padding: const EdgeInsets.all(2.5), // border thickness
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     gradient: const LinearGradient(
//                       colors: [AppColors.primary, AppColors.accent],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     image: (user.avatarUrl != null &&
//                             user.avatarUrl!.isNotEmpty)
//                         ? DecorationImage(
//                             image: CachedNetworkImageProvider(user.avatarUrl!),
//                             fit: BoxFit.cover)
//                         : null,
//                   ),
//                   child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
//                       ? Center(
//                           child: Text(
//                             user.name.isNotEmpty
//                                 ? user.name[0].toUpperCase()
//                                 : '?',
//                             style: GoogleFonts.inter(
//                               fontSize: 32,
//                               fontWeight: FontWeight.w700,
//                               color: Colors.white,
//                             ),
//                           ),
//                         )
//                       : null,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // ... name ...
//                     if (isViewingOther)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 8.0),
//                         child: SizedBox(
//                           height: 32,
//                           child: ElevatedButton(
//                             onPressed: isFollowLoading
//                                 ? null
//                                 : () async {
//                                     try {
//                                       await FollowService()
//                                           .toggleFollow(user.id, 'User');
//                                       ref.invalidate(
//                                           userFollowStatusProvider(user.id));
//                                     } catch (e) {
//                                       ScaffoldMessenger.of(context)
//                                           .showSnackBar(SnackBar(
//                                               content: Text('Error: $e')));
//                                     }
//                                   },
//                             style: ElevatedButton.styleFrom(
//                                 backgroundColor: isFollowing
//                                     ? Colors.white
//                                     : AppColors.primary,
//                                 foregroundColor: isFollowing
//                                     ? AppColors.primary
//                                     : Colors.white,
//                                 side: BorderSide(color: AppColors.primary),
//                                 padding:
//                                     const EdgeInsets.symmetric(horizontal: 16)),
//                             child: isFollowLoading
//                                 ? const SizedBox(
//                                     width: 16,
//                                     height: 16,
//                                     child: CircularProgressIndicator(
//                                         strokeWidth: 2))
//                                 : Text(isFollowing ? 'Following' : 'Follow',
//                                     style: TextStyle(
//                                         fontSize: 12,
//                                         fontWeight: FontWeight.bold)),
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               // ... chat icon ...
//             ],
//           ),
//           const SizedBox(height: 10),
//           // Note: bio and portfolioUrl fields removed from UserModel
//           // Backend doesn't have these fields anymore
//           const SizedBox(height: 6),
//         ],
//       ),
//     );
//   }
//
//
//   Widget _buildCategoryIcons(
//       List<EducationModel> educations,
//       List<ExperienceModel> experiences,
//       List<ProjectModel> projects,
//   List<AchievementModel> achievements,
//   List<CertificationModel> certifications)
//   {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 8),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: Row(
//           children: [
//             _buildCategoryIcon(
//                 Icons.school,
//                 'Education',
//                 () => _showHighlights(
//                     context, 'Education', educations,
//                     experiences, projects, achievements, certifications)),
//             _buildCategoryIcon(
//                 Icons.work_outline,
//                 'Experience',
//                 () => _showHighlights(
//                     context, 'Experience', educations,
//                     experiences, projects, achievements, certifications)),
//             _buildCategoryIcon(
//                 Icons.emoji_events,
//                 'Achievements',
//                     () => _showHighlights(context, 'Achievements', educations,
//                     experiences, projects, achievements, certifications)),
//             _buildCategoryIcon(
//                 Icons.workspace_premium_outlined,
//                 'Certifications',
//                     () => _showHighlights(context, 'Certifications', educations,
//                     experiences, projects, achievements, certifications)),
//             _buildCategoryIcon(
//                 Icons.person_pin_outlined,
//                 'Projects',
//                 () => _showHighlights(
//                     context, 'Projects', educations,
//                     experiences, projects, achievements, certifications)),
//             _buildCategoryIcon(
//                 Icons.star_border,
//                 'Skills',
//                 () => _showHighlights(
//                     context, 'Skills', educations,
//                     experiences, projects, achievements, certifications)),
//             _buildCategoryIcon(
//                 Icons.public,
//                 'Pub',
//                 () => _showHighlights(context, 'Publications', educations,
//                     experiences, projects, achievements, certifications)),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCategoryIcon(IconData icon, String label, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 8), // 👈 spacing added
//         child: Column(
//           children: [
//             Container(
//               width: 70,
//               height: 70,
//               decoration: BoxDecoration(
//                 color: AppColors.lightGreen,
//                 shape: BoxShape.circle,
//                 border: Border.all(color: AppColors.border, width: 3),
//               ),
//               child: Icon(icon, color: AppColors.primary, size: 24),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               label,
//               style: GoogleFonts.inter(
//                 fontSize: 11,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.textSecondary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTabBar() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: [
//           _buildTab(Icons.work_outline, 'EXPERIENCE', 0),
//           _buildTab(Icons.perm_contact_cal_sharp, 'PROJECTS', 1),
//           _buildTab(Icons.school, 'EDUCATION', 2),
//           _buildTab(Icons.emoji_events, 'ACHIEVEMENT', 3),
//           _buildTab(Icons.workspace_premium_outlined , 'CERTIFICATION', 4),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTab(IconData icon, String label, int index) {
//     final isActive = _selectedTab == index;
//     return GestureDetector(
//       onTap: () => setState(() => _selectedTab = index),
//       child: Column(
//         children: [
//           Icon(icon,
//               color: isActive ? AppColors.primary : AppColors.textSecondary,
//               size: 24),
//           const SizedBox(height: 4),
//           Text(label,
//               style: GoogleFonts.inter(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w600,
//                   color:
//                       isActive ? AppColors.primary : AppColors.textSecondary)),
//           if (isActive)
//             Container(
//                 margin: const EdgeInsets.only(top: 4),
//                 height: 2,
//                 width: 40,
//                 color: AppColors.primary),
//         ],
//       ),
//     );
//   }
//
//
//
//   Widget _buildTabContent(
//       List<EducationModel> educations,
//       List<ExperienceModel> experiences,
//       List<ProjectModel> projects,
//       List<AchievementModel> achievements,
//       List<CertificationModel> certifications) {
//     switch (_selectedTab) {
//       case 0:
//         return _buildExperienceTab(experiences);
//       case 1:
//         return _buildProjectsTab(projects);
//       case 2:
//         return _buildEducationTab(educations);
//       case 3:
//         return _buildAchievementsTab(achievements);
//       case 4:
//         return _buildCertificationsTab(certifications);
//       default:
//         return _buildExperienceTab(experiences);
//     }
//   }
//
//   Widget _buildAchievementsTab(List<AchievementModel> achievements) {
//     if (achievements.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(32),
//           child: Text(
//             'No achievements added yet',
//             style: GoogleFonts.inter(
//               fontSize: 16,
//               color: AppColors.textSecondary,
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children: achievements.map((achievement) => _buildAchievementCard(achievement)).toList(),
//       ),
//     );
//   }
//
//   Widget _buildAchievementCard(AchievementModel achievement) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 48,
//             height: 48,
//             decoration: BoxDecoration(
//               color: AppColors.lightGreen,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: achievement.media.isNotEmpty
//                   ? CachedNetworkImage(
//                 imageUrl: achievement.media[0],
//                 fit: BoxFit.cover,
//                 errorWidget: (_, __, ___) => const Icon(
//                   Icons.emoji_events,
//                   color: AppColors.primary,
//                   size: 24,
//                 ),
//                 placeholder: (_, __) => Container(color: Colors.white10),
//               )
//                   : const Icon(
//                 Icons.emoji_events,
//                 color: AppColors.primary,
//                 size: 24,
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   achievement.title,
//                   style: GoogleFonts.inter(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   achievement.issuer,
//                   style: GoogleFonts.inter(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   '${achievement.issueMonth ?? ''} ${achievement.issueYear ?? ''}',
//                   style: GoogleFonts.inter(
//                     fontSize: 12,
//                     color: AppColors.textSecondary,
//                   ),
//                 ),
//                 if (achievement.description != null) ...[
//                   const SizedBox(height: 8),
//                   Text(
//                     achievement.description!,
//                     style: GoogleFonts.inter(
//                       fontSize: 13,
//                       color: AppColors.textPrimary,
//                       height: 1.4,
//                     ),
//                   ),
//                 ],
//                 if (achievement.url != null) ...[
//                   const SizedBox(height: 12),
//                   GestureDetector(
//                     onTap: () {
//                       // Open URL
//                     },
//                     child: Row(
//                       children: [
//                         const Icon(
//                           Icons.link,
//                           size: 16,
//                           color: AppColors.primary,
//                         ),
//                         const SizedBox(width: 4),
//                         Expanded(
//                           child: Text(
//                             achievement.url!,
//                             style: GoogleFonts.inter(
//                               fontSize: 13,
//                               color: AppColors.primary,
//                               fontWeight: FontWeight.w500,
//                             ),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildExperienceTab(List<ExperienceModel> experiences) {
//     if (experiences.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(32),
//           child: Text(
//             'No experience added yet',
//             style: GoogleFonts.inter(
//               fontSize: 16,
//               color: AppColors.textSecondary,
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children: experiences.map((exp) => _buildExperienceCard(exp)).toList(),
//       ),
//     );
//   }
//
//   Widget _buildExperienceCard(ExperienceModel exp) {
//     final duration = '${exp.startMonth ?? ''} ${exp.startYear ?? ''} -'
//         ' ${exp.currentlyWorking ? 'Present' : '${exp.endMonth ?? ''} ${exp.endYear ?? ''}'}';
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 48,
//             height: 48,
//             decoration: BoxDecoration(
//               color: AppColors.lightGreen,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: (exp.media.isNotEmpty || exp.logo != null)
//                   ? CachedNetworkImage(
//                       imageUrl: exp.media.isNotEmpty ? exp.media[0] : exp.logo!,
//                       fit: BoxFit.cover,
//                       errorWidget: (_, __, ___) => const Icon(
//                         Icons.work_outline,
//                         color: AppColors.primary,
//                         size: 24,
//                       ),
//                       placeholder: (_, __) => Container(color: Colors.white10),
//                     )
//                   : const Icon(
//                       Icons.work_outline,
//                       color: AppColors.primary,
//                       size: 24,
//                     ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   exp.title,
//                   style: GoogleFonts.inter(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   exp.company,
//                   style: GoogleFonts.inter(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(width: 2),
//                 Text(
//                   duration,
//                   style: GoogleFonts.inter(
//                     fontSize: 12,
//                     color: AppColors.textSecondary,
//                   ),
//                 ),
//                 if (exp.location != null) ...[
//                   const SizedBox(height: 2),
//                   Text(
//                     '${exp.location} • ${exp.locationType.toString().split('.').last}',
//                     style: GoogleFonts.inter(
//                       fontSize: 12,
//                       color: AppColors.textSecondary,
//                     ),
//                   ),
//                 ],
//                 if (exp.description != null) ...[
//                   const SizedBox(height: 8),
//                   Text(
//                     exp.description!,
//                     style: GoogleFonts.inter(
//                       fontSize: 13,
//                       color: AppColors.textPrimary,
//                       height: 1.4,
//                     ),
//                   ),
//                 ],
//                 if (exp.skills.isNotEmpty) ...[
//                   const SizedBox(height: 8),
//                   Wrap(
//                     spacing: 6,
//                     runSpacing: 6,
//                     children: exp.skills.map((skill) {
//                       return Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.lightGreen,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Text(
//                           skill,
//                           style: GoogleFonts.inter(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w500,
//                             color: AppColors.primaryDark,
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildProjectsTab(List<ProjectModel> projects) {
//     if (projects.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(32),
//           child: Text(
//             'No projects added yet',
//             style: GoogleFonts.inter(
//               fontSize: 16,
//               color: AppColors.textSecondary,
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children:
//             projects.map((project) => _buildProjectCard(project)).toList(),
//       ),
//     );
//   }
//
//   Widget _buildProjectCard(ProjectModel project) {
//     final duration = project.startYear != null
//         ? '${project.startMonth ?? ''} ${project.startYear!} - ${project.currentlyWorking ? 'Present' : '${project.endMonth ?? ''} ${project.endYear ?? ''}'}'
//         : 'Ongoing';
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: AppColors.lightGreen,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(8),
//                   child: (project.media.isNotEmpty || project.image != null)
//                       ? CachedNetworkImage(
//                           imageUrl: project.media.isNotEmpty
//                               ? project.media[0]
//                               : project.image!,
//                           fit: BoxFit.cover,
//                           errorWidget: (_, __, ___) => const Icon(
//                             Icons.code,
//                             color: AppColors.primary,
//                             size: 24,
//                           ),
//                           placeholder: (_, __) =>
//                               Container(color: Colors.white10),
//                         )
//                       : const Icon(
//                           Icons.code,
//                           color: AppColors.primary,
//                           size: 24,
//                         ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       project.title,
//                       style: GoogleFonts.inter(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       duration,
//                       style: GoogleFonts.inter(
//                         fontSize: 12,
//                         color: AppColors.textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           if (project.description != null) ...[
//             const SizedBox(height: 12),
//             Text(
//               project.description!,
//               style: GoogleFonts.inter(
//                 fontSize: 13,
//                 color: AppColors.textPrimary,
//                 height: 1.4,
//               ),
//             ),
//           ],
//           if (project.skills.isNotEmpty) ...[
//             const SizedBox(height: 12),
//             Wrap(
//               spacing: 6,
//               runSpacing: 6,
//               children: project.skills.map((tech) {
//                 return Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.lightGreen,
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                   child: Text(
//                     tech,
//                     style: GoogleFonts.inter(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.primaryDark,
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ],
//           if (project.url != null) ...[
//             const SizedBox(height: 12),
//             GestureDetector(
//               onTap: () {
//                 // Open URL
//               },
//               child: Row(
//                 children: [
//                   const Icon(
//                     Icons.link,
//                     size: 16,
//                     color: AppColors.primary,
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     project.url!,
//                     style: GoogleFonts.inter(
//                       fontSize: 13,
//                       color: AppColors.primary,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEducationTab(List<EducationModel> educations) {
//     if (educations.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(32),
//           child: Text(
//             'No education added yet',
//             style: GoogleFonts.inter(
//               fontSize: 16,
//               color: AppColors.textSecondary,
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children: educations.map((edu) => _buildEducationCard(edu)).toList(),
//       ),
//     );
//   }
//
//   Widget _buildEducationCard(EducationModel edu) {
//     final duration =
//         '${edu.startMonth ?? ''} ${edu.startYear ?? ''} - ${edu.endMonth != null ? '${edu.endMonth ?? ''} ${edu.endYear ?? ''}' : 'Present'}';
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 48,
//             height: 48,
//             decoration: BoxDecoration(
//               color: AppColors.lightGreen,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: (edu.media.isNotEmpty || edu.logo != null)
//                   ? CachedNetworkImage(
//                       imageUrl: edu.media.isNotEmpty ? edu.media[0] : edu.logo!,
//                       fit: BoxFit.cover,
//                       errorWidget: (_, __, ___) => const Icon(
//                         Icons.school,
//                         color: AppColors.primary,
//                         size: 24,
//                       ),
//                       placeholder: (_, __) => Container(color: Colors.white10),
//                     )
//                   : const Icon(
//                       Icons.school,
//                       color: AppColors.primary,
//                       size: 24,
//                     ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   edu.school,
//                   style: GoogleFonts.inter(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 if (edu.degree != null) ...[
//                   const SizedBox(height: 4),
//                   Text(
//                     edu.degree!,
//                     style: GoogleFonts.inter(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ],
//                 if (edu.fieldOfStudy != null) ...[
//                   const SizedBox(height: 2),
//                   Text(
//                     edu.fieldOfStudy!,
//                     style: GoogleFonts.inter(
//                       fontSize: 13,
//                       color: AppColors.textSecondary,
//                     ),
//                   ),
//                 ],
//                 const SizedBox(height: 2),
//                 Text(
//                   duration,
//                   style: GoogleFonts.inter(
//                     fontSize: 12,
//                     color: AppColors.textSecondary,
//                   ),
//                 ),
//                 if (edu.grade != null) ...[
//                   const SizedBox(height: 6),
//                   Text(
//                     'Grade: ${edu.grade}',
//                     style: GoogleFonts.inter(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.primary,
//                     ),
//                   ),
//                 ],
//                 if (edu.description != null) ...[
//                   const SizedBox(height: 8),
//                   Text(
//                     edu.description!,
//                     style: GoogleFonts.inter(
//                       fontSize: 13,
//                       color: AppColors.textPrimary,
//                       height: 1.4,
//                     ),
//                   ),
//                 ],
//                 if (edu.skills.isNotEmpty) ...[
//                   const SizedBox(height: 8),
//                   Wrap(
//                     spacing: 6,
//                     runSpacing: 6,
//                     children: edu.skills.map((skill) {
//                       return Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.lightGreen,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Text(
//                           skill,
//                           style: GoogleFonts.inter(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w500,
//                             color: AppColors.primaryDark,
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showHighlights(
//       BuildContext context,
//       String category,
//       List<EducationModel> educations,
//       List<ExperienceModel> experiences,
//       List<ProjectModel> projects,
//   List<CertificationModel> certifications,
//       List<AchievementModel> achievements) {
//     List<dynamic> items = [];
//     IconData categoryIcon = Icons.school;
//
//     switch (category) {
//       case 'Education':
//         items = educations;
//         categoryIcon = Icons.school;
//         break;
//       case 'Experience':
//         items = experiences;
//         categoryIcon = Icons.work_outline;
//         break;
//       case 'Achievement':
//         items = achievements;
//         categoryIcon = Icons.emoji_events;
//         break;
//       case 'Skills':
//         items = _dummySkills; // Skills not migrated
//         categoryIcon = Icons.star_border;
//         break;
//       case 'Projects':
//         items = projects;
//         categoryIcon = Icons.code;
//         break;
//       case 'Certification':
//         items = certifications; // Certs not migrated
//         categoryIcon = Icons.workspace_premium_outlined;
//         break;
//       case 'Publications':
//       case 'Pub':
//         items = _dummyPubs; // Pubs not migrated
//         categoryIcon = Icons.public;
//         break;
//     }
//
//     if (items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('No $category data available'),
//           duration: const Duration(seconds: 2),
//         ),
//       );
//       return;
//     }
//
//     final currentUser = ref.read(currentUserProvider);
//     final targetUserId = widget.userId;
//     final isViewingOther =
//         targetUserId != null && targetUserId != currentUser?.id;
//
//     UserModel? displayUser;
//     if (isViewingOther) {
//       displayUser = ref.read(userByIdProvider(targetUserId!)).value;
//     } else {
//       displayUser = currentUser;
//     }
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => HighlightsScreen(
//           category: category,
//           items: items,
//           categoryIcon: categoryIcon,
//           userName: displayUser?.name ?? 'User',
//           userAvatar: displayUser?.avatarUrl,
//         ),
//       ),
//     );
//   }
//
//   void _showFullScreenImage(BuildContext context, String imageUrl) {
//     Navigator.push(
//         context,
//         MaterialPageRoute(
//             builder: (_) => FullScreenImageViewer(imageUrl: imageUrl)));
//   }
// }
