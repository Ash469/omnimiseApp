import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import './company_view_widget.dart';
import '../../models/user_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/project_model.dart';
import '../../models/post_model.dart';
import '../../providers/user_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/posts_provider.dart';
import '../../providers/experience_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/education_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/highlights/highlights_screen.dart';
import '../../widgets/forms/add_education_screen.dart';
import '../../widgets/forms/add_experience_screen.dart';
import '../../widgets/forms/add_project_screen.dart';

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
    const Color kPurple = Color(0xFFA020F0);

    final currentUser = ref.watch(currentUserProvider);
    final isSocialViewSelected = ref.watch(viewModeProvider);

    if (currentUser == null) {
      return const Scaffold(
        backgroundColor: kMidnight,
        body: Center(
          child: CircularProgressIndicator(color: kLime),
        ),
      );
    }
    final portfolios = ref.watch(portfolioListProvider);
    final allExperiences = ref.watch(experienceListProvider);
    final allProjects = ref.watch(projectListProvider);
    final allEducation = ref.watch(educationListProvider);
    if (portfolios.isEmpty) {
      return const Scaffold(
        backgroundColor: kMidnight,
        body: Center(
          child: CircularProgressIndicator(color: kLime),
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
          backgroundColor: kLime,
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
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: _buildViewToggle(kMidnight, kLime, kPurple),
                ),
                isSocialViewSelected
                    ? _buildSocialView(
                        context,
                        currentUser,
                        filteredExperience,
                        filteredProjects,
                        filteredEducation,
                        kMidnight,
                        kLime,
                        kPurple,
                        activePortfolio.title,
                        activePortfolio.description ?? "",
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
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewToggle(Color kMidnight, Color kLime, Color kPurple) {
    final isSocialView = ref.watch(viewModeProvider);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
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
  ) {
    return Column(
      children: [
        _buildProfileCard(context, user, kMidnight, kLime, kPurple, roleTitle,
            roleDescription),
        _buildCategoryIcons(
            educations, experiences, projects, kMidnight, kLime, kPurple),
        _buildTabBar(kMidnight, kLime, kPurple),
        _buildTabContent(
            educations, experiences, projects, kMidnight, kLime, kPurple),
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
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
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
                    Text(
                      user.name,
                      style: GoogleFonts.merriweather(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '@${user.username}',
                      style: GoogleFonts.merriweather(
                        fontSize: 14,
                        color: kLime.withOpacity(0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: kPurple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kPurple.withOpacity(0.4)),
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
            ],
          ),
          if (roleDescription.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              roleDescription,
              style: GoogleFonts.merriweather(
                fontSize: 14,
                color: Colors.white.withOpacity(0.7),
                height: 1.6,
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
    Color kMidnight,
    Color kLime,
    Color kPurple,
  ) {
    return Container(
      height: 100,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildCategoryIcon(
              Icons.school_rounded,
              'Education',
              kMidnight,
              kLime,
              kPurple,
              () => _showHighlights(
                  context, 'Education', educations, Icons.school_rounded)),
          _buildCategoryIcon(
              Icons.work_rounded,
              'Experience',
              kMidnight,
              kLime,
              kPurple,
              () => _showHighlights(
                  context, 'Experience', experiences, Icons.work_rounded)),
          _buildCategoryIcon(
              Icons.rocket_launch_rounded,
              'Projects',
              kMidnight,
              kLime,
              kPurple,
              () => _showHighlights(
                  context, 'Projects', projects, Icons.rocket_launch_rounded)),
          _buildCategoryIcon(
              Icons.public,
              'Highlights',
              kMidnight,
              kLime,
              kPurple,
              () => _showHighlights(
                  context, 'Highlights', projects, Icons.public_rounded)),
        ],
      ),
    );
  }

  Widget _buildCategoryIcon(
    IconData icon,
    String label,
    Color kMidnight,
    Color kLime,
    Color kPurple,
    VoidCallback onTap,
  ) {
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
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.spaceMono(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.8),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(Color kMidnight, Color kLime, Color kPurple) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTab(Icons.auto_awesome_rounded, 'Posts', 0, kMidnight, kLime,
              kPurple),
          _buildTab(Icons.work_rounded, 'Exp', 1, kMidnight, kLime, kPurple),
          _buildTab(Icons.rocket_launch_rounded, 'Projects', 2, kMidnight,
              kLime, kPurple),
          _buildTab(Icons.school_rounded, 'Edu', 3, kMidnight, kLime, kPurple),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String label, int index, Color kMidnight,
      Color kLime, Color kPurple) {
    final isActive = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color:
                isActive ? Colors.white.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? kLime : Colors.transparent),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isActive ? kLime : Colors.white38,
                size: 18,
              ),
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
    List<EducationModel> educations,
    List<ExperienceModel> experiences,
    List<ProjectModel> projects,
    Color kMidnight,
    Color kLime,
    Color kPurple,
  ) {
    if (_selectedTab == 0) {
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
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'No posts for this role yet.',
                    style: GoogleFonts.merriweather(color: Colors.white38),
                  ),
                ),
              )
            : Column(
                children: posts
                    .map((post) =>
                        _buildSocialPostCard(post, kMidnight, kLime, kPurple))
                    .toList(),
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
                  kMidnight,
                  kLime,
                  kPurple,
                  imageUrl: exp.media.isNotEmpty ? exp.media[0] : exp.logo,
                ))
            .toList(),
      );
    } else if (_selectedTab == 2) {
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
                  kMidnight,
                  kLime,
                  kPurple,
                  imageUrl: proj.media.isNotEmpty ? proj.media[0] : proj.image,
                ))
            .toList(),
      );
    } else {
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
                  kMidnight,
                  kLime,
                  kPurple,
                  imageUrl: edu.media.isNotEmpty ? edu.media[0] : edu.logo,
                ))
            .toList(),
      );
    }
  }

  Widget _buildSocialPostCard(
      PostModel post, Color kMidnight, Color kLime, Color kPurple) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // Padding(
          //   padding: const EdgeInsets.all(6),
          //   child: Row(
          //     children: [
          //       Container(
          //         decoration: const BoxDecoration(
          //           shape: BoxShape.circle,
          //           gradient: LinearGradient(
          //             colors: AppColors.animatedGradient1,
          //           ),
          //         ),
          //         padding: const EdgeInsets.all(2),
          //         child: CircleAvatar(
          //           radius: 18,
          //           backgroundColor:
          //               isDarkMode ? AppColors.darkCard : Colors.white,
          //           backgroundImage: post.authorAvatar != null
          //               ? NetworkImage(post.authorAvatar!)
          //               : null,
          //           child: post.authorAvatar == null
          //               ? Text(
          //                   post.authorName.isNotEmpty
          //                       ? post.authorName[0].toUpperCase()
          //                       : '?',
          //                   style: GoogleFonts.merriweather(
          //                     fontWeight: FontWeight.bold,
          //                     color: AppColors.primary,
          //                     fontSize: 14,
          //                   ),
          //                 )
          //               : null,
          //         ),
          //       ),
          //       const SizedBox(width: 12),
          //       Expanded(
          //         child: Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             Text(
          //               post.authorName,
          //               style: GoogleFonts.merriweather(
          //                 fontSize: 15,
          //                 fontWeight: FontWeight.w700,
          //                 color:
          //                     isDarkMode ? Colors.white : AppColors.textPrimary,
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              post.content,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
                height: 1.5,
              ),
            ),
          ),
          if (post.imageUrl != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  post.imageUrl!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 200,
                ),
              ),
            ),
          ],
          // Padding(
          //   padding: const EdgeInsets.all(16),
          //   child: Row(
          //     children: [
          //       _buildPostStat(Icons.favorite_rounded, isDarkMode, AppColors.error),
          //     ],
          //   ),
          // ),
        ],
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

  Widget _buildItemCard(
    BuildContext context,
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
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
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
                    color: kLime.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kLime.withOpacity(0.3)),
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
                      Text(
                        title,
                        style: GoogleFonts.merriweather(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.merriweather(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: kLime.withOpacity(0.9),
                        ),
                      ),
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
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded,
                      size: 13, color: Colors.white60),
                  const SizedBox(width: 8),
                  Text(
                    "$start - $end",
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text("|", style: TextStyle(color: Colors.white12)),
                  const SizedBox(width: 8),
                  Icon(Icons.location_on_rounded,
                      size: 13, color: Colors.white60),
                  const SizedBox(width: 4),
                  Text(
                    location,
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          if (description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Text(
                description,
                style: GoogleFonts.merriweather(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.6),
                  height: 1.5,
                ),
              ),
            ),
        ],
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
