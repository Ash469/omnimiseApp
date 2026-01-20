import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/my_portfolio_screen.dart';
import 'package:omnimise/screens/profile_screen.dart';
import '../models/user_model.dart';
import '../models/experience_model.dart';
import '../models/education_model.dart';
import '../models/project_model.dart';
import '../providers/education_provider.dart';
import '../providers/experience_provider.dart';
import '../providers/project_provider.dart';
import '../providers/user_provider.dart';
import 'package:omnimise/screens/verification_screen.dart';
import 'package:omnimise/screens/organization_screen.dart';
import 'package:omnimise/screens/search_screen.dart';
import '../utils/colors.dart';
import '../widgets/chat_screen.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/highlights/highlights_screen.dart';

import '../widgets/posts/full_screen_image_viewer.dart';
import '../widgets/public_profile/view_toggle.dart';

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
  const PublicProfileViewScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PublicProfileViewScreen> createState() =>
      _PublicProfileViewScreenState();
}

class _PublicProfileViewScreenState
    extends ConsumerState<PublicProfileViewScreen> {
  int _currentIndex = 0;
  int _selectedTab = 0; // 0=POSTS, 1=EXPERIENCE, 2=PROJECTS, 3=EDUCATION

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
    final experiences = ref.watch(experienceListProvider);
    final projects = ref.watch(projectListProvider);
    final educations = ref.watch(educationListProvider);

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
                    if (!isSocialViewSelected)
                      _buildCategoryIcons(educations, experiences, projects),
                    if (isSocialViewSelected) const SizedBox(height: 5),
                    if (isSocialViewSelected)
                      _buildCategoryIcons(educations, experiences, projects),
                    Divider(color: Color(0x71ACA8A8)),
                    const SizedBox(height: 5),
                    _buildTabBar(),
                    const SizedBox(height: 16),
                    _buildTabContent(educations, experiences, projects),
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
                  builder: (_) => const MyPortfolioScreen(),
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
                  builder: (_) => const VerificationScreen(),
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

            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const OrganizationScreen(),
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
                            user.name,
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
                    // Note: title and bio fields removed from UserModel
                    // Backend doesn't have these fields anymore
                  ],
                ),
              ),
              if (!showMessage)
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SimpleChatScreen(
                        receiverId: user.id, // pass the actual user ID
                        receiverName: user.name, // pass the actual user name
                      ),
                    ),
                  ),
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
          // Note: bio and portfolioUrl fields removed from UserModel
          // Backend doesn't have these fields anymore
          const SizedBox(height: 6),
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

  Widget _buildCategoryIcons(List<EducationModel> educations,
      List<ExperienceModel> experiences, List<ProjectModel> projects) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildCategoryIcon(
                Icons.school,
                'Education',
                () => _showHighlights(
                    context, 'Education', educations, experiences, projects)),
            _buildCategoryIcon(
                Icons.work_outline,
                'Experience',
                () => _showHighlights(
                    context, 'Experience', educations, experiences, projects)),
            _buildCategoryIcon(
                Icons.person_pin_outlined,
                'Projects',
                () => _showHighlights(
                    context, 'Projects', educations, experiences, projects)),
            _buildCategoryIcon(
                Icons.star_border,
                'Skills',
                () => _showHighlights(
                    context, 'Skills', educations, experiences, projects)),
            _buildCategoryIcon(
                Icons.workspace_premium_outlined,
                'Certs',
                () => _showHighlights(
                    context, 'Certs', educations, experiences, projects)),
            _buildCategoryIcon(
                Icons.public,
                'Pub',
                () => _showHighlights(context, 'Publications', educations,
                    experiences, projects)),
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

  Widget _buildTabContent(List<EducationModel> educations,
      List<ExperienceModel> experiences, List<ProjectModel> projects) {
    switch (_selectedTab) {
      case 0:
        return _buildExperienceTab(experiences);
      case 1:
        return _buildProjectsTab(projects);
      case 2:
        return _buildEducationTab(educations);
      default:
        return _buildExperienceTab(experiences);
    }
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

  void _showHighlights(
      BuildContext context,
      String category,
      List<EducationModel> educations,
      List<ExperienceModel> experiences,
      List<ProjectModel> projects) {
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

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => FullScreenImageViewer(imageUrl: imageUrl)));
  }
}
