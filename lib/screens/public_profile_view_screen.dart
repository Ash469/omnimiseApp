import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise_app/screens/profile_screen.dart';
import 'package:omnimise_app/screens/search_screen.dart';
import 'package:omnimise_app/widgets/profile_screen/project_card.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';
import '../models/experience_model.dart';
import '../models/education_model.dart';
import '../models/project_model.dart';
import '../providers/user_provider.dart';
import '../data/dummy_data.dart';
import '../utils/colors.dart';
import '../widgets/chat_screen.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/highlights/highlights_screen.dart';
import '../widgets/month_year_picker.dart';
import '../widgets/posts/full_screen_image_viewer.dart';
import '../widgets/posts/post_detail_screen.dart';
import '../widgets/public_profile/view_toggle.dart';

class PublicProfileViewScreen extends ConsumerStatefulWidget {
  const PublicProfileViewScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PublicProfileViewScreen> createState() =>
      _PublicProfileViewScreenState();
}

class _PublicProfileViewScreenState
    extends ConsumerState<PublicProfileViewScreen> {
  int _currentIndex = 0;
  int _selectedTab = 0; // 0=POSTS, 1=EXPERIENCE, 2=PROJECTS, 3=EDUCATION
  late TabController _tabController;


  // @override
  // void initState() {
  //   super.initState();
  //   _tabController = TabController(length: 4, vsync: this);
  // }
  //
  // @override
  // void dispose() {
  //   _tabController.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isSocialViewSelected = ref.watch(viewModeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(user.username),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 2),
                    _buildProfileCard(context, user, isSocialViewSelected),
                    const SizedBox(height: 8),
                    if (!isSocialViewSelected) ViewToggle(),
                    if (!isSocialViewSelected) const SizedBox(height: 10),
                    if (!isSocialViewSelected) _buildCategoryIcons(),
                    if (isSocialViewSelected) const SizedBox(height: 5),
                    if (isSocialViewSelected) _buildCategoryIcons(),
                    Divider(color: Color(0x71ACA8A8)),
                    const SizedBox(height: 5),
                    _buildTabBar(),
                    const SizedBox(height: 16),
                    _buildTabContent(),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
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
                MaterialPageRoute(
                  builder: (_) => const PublicProfileViewScreen(),
                ),
              );
              break;

            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const SearchScreen(),
                ),
              );
              break;

            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
              break;

            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
              break;
          }
        },
      ),
    );
  }

  Widget _buildTopBar(String username) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(username,
                  style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(width: 1),
              const Icon(Icons.check_circle,
                  color: AppColors.primary, size: 20),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(5)),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.menu, color: AppColors.textPrimary, size: 28),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(
      BuildContext context, UserModel user, bool showMessage) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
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
                onTap: () => _showFullScreenImage(
                    context, 'https://i.pravatar.cc/300?img=5'),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 3),
                    image: const DecorationImage(
                        image: NetworkImage('https://i.pravatar.cc/300?img=5'),
                        fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            user.fullName,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(user.title ?? 'no title',
                        style: GoogleFonts.inter(
                            fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (!showMessage)
                GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SimpleChatScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.chat,
                        color: AppColors.primary, size: 20),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(user.bio ?? 'No bio',
              style: GoogleFonts.inter(
                  fontSize: 14, color: AppColors.textPrimary, height: 1.5)),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(user.portfolioUrl ?? 'No portfolioUrl',
                style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  // Widget _buildViewToggle(BuildContext context, WidgetRef ref) {
  //   final isSocialView = ref.watch(viewModeProvider);
  //
  //   return Container(
  //     margin: const EdgeInsets.symmetric(horizontal: 16),
  //     padding: const EdgeInsets.all(4),
  //     decoration: BoxDecoration(
  //       color: AppColors.lightGreen,
  //       borderRadius: BorderRadius.circular(50),
  //     ),
  //     child: Row(
  //       children: [
  //         /// SOCIAL VIEW
  //         Expanded(
  //           child: GestureDetector(
  //             onTap: () {
  //               ref.read(viewModeProvider.notifier).state = true;
  //             },
  //             child: Container(
  //               padding: const EdgeInsets.symmetric(vertical: 14),
  //               decoration: BoxDecoration(
  //                 color: isSocialView
  //                     ? AppColors.primaryDark
  //                     : Colors.transparent,
  //                 borderRadius: BorderRadius.circular(50),
  //               ),
  //               child: Text(
  //                 'Social View',
  //                 textAlign: TextAlign.center,
  //                 style: GoogleFonts.inter(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: isSocialView
  //                       ? Colors.white
  //                       : AppColors.primaryDark,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //
  //         /// COMPANY VIEW
  //         Expanded(
  //           child: GestureDetector(
  //             onTap: () {
  //               ScaffoldMessenger.of(context).showSnackBar(
  //                 const SnackBar(
  //                   content: Text('Company View coming soon 🚀'),
  //                   duration: Duration(seconds: 2),
  //                 ),
  //               );
  //             },
  //             child: Container(
  //               padding: const EdgeInsets.symmetric(vertical: 14),
  //               decoration: BoxDecoration(
  //                 color: !isSocialView
  //                     ? AppColors.primaryDark
  //                     : Colors.transparent,
  //                 borderRadius: BorderRadius.circular(50),
  //               ),
  //               child: Text(
  //                 'Company View',
  //                 textAlign: TextAlign.center,
  //                 style: GoogleFonts.inter(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                   color: !isSocialView
  //                       ? Colors.white
  //                       : AppColors.primaryDark,
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildCategoryIcons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildCategoryIcon(Icons.school, 'Education',
                    () => _showHighlights(context, 'Education')),
            _buildCategoryIcon(Icons.work_outline, 'Experience',
                    () => _showHighlights(context, 'Experience')),
            _buildCategoryIcon(Icons.person_pin_outlined, 'Projects',
                    () => _showHighlights(context, 'Projects')),
            _buildCategoryIcon(Icons.star_border, 'Skills',
                    () => _showHighlights(context, 'Skills')),
            _buildCategoryIcon(Icons.workspace_premium_outlined, 'Certs',
                    () => _showHighlights(context, 'Certs')),
            _buildCategoryIcon(Icons.public, 'Pub',
                    () => _showHighlights(context, 'Publications')),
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
          _buildTab(Icons.grid_view, 'POSTS', 0),
          _buildTab(Icons.work_outline, 'EXPERIENCE', 1),
          _buildTab(Icons.perm_contact_cal_sharp, 'PROJECTS', 2),
          _buildTab(Icons.school, 'EDUCATION', 3),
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

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildPortfolioGrid();
      case 1:
        return _buildExperienceTab();
      case 2:
        return _buildProjectsTab();
      case 3:
        return _buildEducationTab();
      default:
        return _buildPortfolioGrid();
    }
  }

  Widget _buildPortfolioGrid() {
    final posts = DummyData().dummyPosts;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return GestureDetector(
            onTap: () => _showPostDetail(context, index),
            child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.cardBackground),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(post.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: AppColors.lightGreen)),
                    if (index % 3 == 2)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.check_circle,
                              color: AppColors.primary, size: 16),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildExperienceTab() {
    final experiences = DummyData.experiences;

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
    final duration = '${getMonthName(exp.startMonth)} ${exp.startYear} -'
        ' ${exp.isCurrentRole ? 'Present' : '${getMonthName(exp.endMonth)} ${exp.endYear}'}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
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
            child: const Icon(
              Icons.work_outline,
              color: AppColors.primary,
              size: 24,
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

  Widget _buildProjectsTab() {
    final projects = DummyData.projects;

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
        children: projects.map((project) => _buildProjectCard(project)).toList(),
      ),
    );
  }

  Widget _buildProjectCard(ProjectModel project) {
    final duration = project.startYear != null
        ? '${getMonthName(project.startMonth)} ${project.startYear} - ${project.isCurrentlyWorking ? 'Present' : '${getMonthName(project.endMonth)} ${project.endYear}'}'
        : 'Ongoing';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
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
                child: const Icon(
                  Icons.code,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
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
          if (project.techStack.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: project.techStack.map((tech) {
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
          if (project.projectUrl != null) ...[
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
                    project.projectUrl!,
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

  Widget _buildEducationTab() {
    final educations = DummyData.educations;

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
    final duration = '${getMonthName(edu.startMonth)} ${edu.startYear} - ${edu.endMonth != null ? '${getMonthName(edu.endMonth)} ${edu.endYear}' : 'Present'}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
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
            child: const Icon(
              Icons.school,
              color: AppColors.primary,
              size: 24,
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



  void _showHighlights(BuildContext context, String category) {
    List<dynamic> items = [];
    IconData categoryIcon = Icons.school;

    switch (category) {
      case 'Education':
        items = DummyData.educations;
        categoryIcon = Icons.school;
        break;
      case 'Experience':
        items = DummyData.experiences;
        categoryIcon = Icons.work_outline;
        break;
      case 'Skills':
        items = DummyData.skills;
        DummyData.currentUser.bio != null ? [DummyData.currentUser] : [];
        categoryIcon = Icons.star_border;
        break;
      case 'Projects':
        items = DummyData.projects;
        categoryIcon = Icons.code;
        break;
      case 'Certs':
        items = DummyData.certifications;
        categoryIcon = Icons.workspace_premium_outlined;
        break;
      case 'Publications':
      case 'Pub':
        items = DummyData.publications;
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

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HighlightsScreen(
          category: category,
          items: items,
          categoryIcon: categoryIcon,
        ),
      ),
    );
  }

  void _showPostDetail(BuildContext context, int index) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => PostDetailScreen(
                initialIndex: index, posts: DummyData().dummyPosts)));
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => FullScreenImageViewer(imageUrl: imageUrl)));
  }
}