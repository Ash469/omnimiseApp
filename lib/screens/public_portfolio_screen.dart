import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/my_portfolio_screen.dart';
import 'package:omnimise/screens/profile_screen.dart';
import 'package:omnimise/screens/search_screen.dart';
import '../models/user_model.dart';
import '../models/experience_model.dart';
import '../models/education_model.dart';
import '../models/project_model.dart';
import '../providers/user_provider.dart';
import '../providers/public_profile_provider.dart';
import '../utils/colors.dart';
import '../widgets/chat_screen.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/highlights/highlights_screen.dart';
import '../widgets/posts/full_screen_image_viewer.dart';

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
  int _currentIndex = 1; // Default to Search tab
  int _selectedTab = 0; // 0=EXPERIENCE, 1=PROJECTS, 2=EDUCATION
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

        if (portfolios.isEmpty) {
          return _buildScaffold(
            context,
            user,
            experiences,
            projects,
            educations,
            isSocialViewSelected,
            "Professional",
            "",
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
          roleTitle,
          roleDescription,
        );
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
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
    String roleTitle,
    String roleDescription,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(user.name),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildViewToggle(),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: isSocialViewSelected
                  ? RefreshIndicator(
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
                              context,
                              user,
                              isSocialViewSelected,
                              roleTitle,
                              roleDescription,
                            ),
                            const SizedBox(height: 10),
                            _buildCategoryIcons(
                              educations,
                              experiences,
                              projects,
                            ),
                            const Divider(color: Color(0x71ACA8A8)),
                            const SizedBox(height: 5),
                            _buildTabBar(),
                            const SizedBox(height: 16),
                            _buildTabContent(
                              educations,
                              experiences,
                              projects,
                            ),
                            const SizedBox(height: 60),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCompanyHeader(user, roleTitle, roleDescription),
                          _buildActionButtons(user),
                          _buildVerifiedAssetsSummary(
                              experiences, projects, educations),
                          _buildSectionDivider(),
                          _buildProfessionalExperience(experiences),
                          _buildSectionDivider(),
                          _buildProfessionalProjects(projects),
                          _buildSectionDivider(),
                          _buildProfessionalEducation(educations),
                          _buildCompanyFooter(),
                          const SizedBox(height: 80),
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

  Widget _buildProfileCard(
    BuildContext context,
    UserModel user,
    bool isSocialViewSelected,
    String roleTitle,
    String roleDescription,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => _showFullScreenImage(context,
                    user.avatarUrl ?? 'https://i.pravatar.cc/300?img=5'),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 3),
                    image: DecorationImage(
                        image: NetworkImage((user.avatarUrl != null &&
                                user.avatarUrl!.isNotEmpty)
                            ? user.avatarUrl!
                            : 'https://i.pravatar.cc/300?img=5'),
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
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.chat_bubble_outline,
                              color: AppColors.primary, size: 22),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SimpleChatScreen(
                                  receiverId: user.id,
                                  receiverName: user.name,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Text(
                      '@${user.username}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      user.email,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        roleTitle,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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
            const SizedBox(height: 12),
            Text(
              roleDescription,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textPrimary.withOpacity(0.8),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildViewToggle() {
    final isSocialView = ref.watch(viewModeProvider);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = true,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSocialView ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSocialView
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    'Social View',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight:
                          isSocialView ? FontWeight.w600 : FontWeight.w500,
                      color: isSocialView
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = false,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: !isSocialView
                      ? const Color(0xFF128C7E)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: !isSocialView
                      ? [
                          BoxShadow(
                            color: const Color(0xFF128C7E).withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    'Company View',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight:
                          !isSocialView ? FontWeight.w600 : FontWeight.w500,
                      color: !isSocialView
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
                    context, 'Education', educations, Icons.school)),
            _buildCategoryIcon(
                Icons.work_outline,
                'Experience',
                () => _showHighlights(
                    context, 'Experience', experiences, Icons.work_outline)),
            _buildCategoryIcon(
                Icons.person_pin_outlined,
                'Projects',
                () => _showHighlights(
                    context, 'Projects', projects, Icons.person_pin_outlined)),
            _buildCategoryIcon(
                Icons.public,
                'Coding',
                () => _showHighlights(
                    context, 'Publications', projects, Icons.public)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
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
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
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

  Widget _buildTabContent(List<EducationModel> educations,
      List<ExperienceModel> experiences, List<ProjectModel> projects) {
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
                ))
            .toList(),
      );
    }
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
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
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
                          color: AppColors.textPrimary),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppColors.textSecondary),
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
                  fontSize: 12, color: AppColors.textTertiary),
            ),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              description,
              style: GoogleFonts.inter(
                  fontSize: 14, color: AppColors.textSecondary, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompanyHeader(
      UserModel user, String roleTitle, String roleDescription) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              image: DecorationImage(
                image: NetworkImage(
                    (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                        ? user.avatarUrl!
                        : 'https://i.pravatar.cc/300?img=5'),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "OFFICIAL PORTFOLIO",
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1B5E20),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user.name,
          style: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          roleTitle.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF128C7E),
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            roleDescription,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildActionButtons(UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SimpleChatScreen(
                      receiverId: user.id,
                      receiverName: user.name,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF128C7E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                "Connect Privately",
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.description_outlined,
                  color: Color(0xFF128C7E)),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Document Request Sent')),
                );
              },
              tooltip: "Request Documents",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedAssetsSummary(List<ExperienceModel> experiences,
      List<ProjectModel> projects, List<EducationModel> educations) {
    return Container(
      height: 100,
      margin: const EdgeInsets.only(top: 30, bottom: 20),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _buildSummaryCard(
              "Experience", "${experiences.length} Roles", Icons.work_history),
          _buildSummaryCard(
              "Projects", "${projects.length} Completed", Icons.rocket_launch),
          _buildSummaryCard("Education", "${educations.length} Degrees",
              Icons.school_rounded),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String subtitle, IconData icon) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF128C7E)),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500),
          ),
          Text(
            subtitle,
            style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF333333)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Divider(color: Color(0xFFEEEEEE), thickness: 1),
    );
  }

  Widget _buildProfessionalExperience(List<ExperienceModel> experiences) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            "Professional Experience",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
        ...experiences.map((exp) => _buildFormalItemCard(exp)),
      ],
    );
  }

  Widget _buildProfessionalProjects(List<ProjectModel> projects) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            "Key Projects",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
        ...projects.map((proj) => _buildFormalProjectCard(proj)),
      ],
    );
  }

  Widget _buildProfessionalEducation(List<EducationModel> educations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            "Academic Credentials",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ),
        ...educations.map((edu) => _buildFormalEducationCard(edu)),
      ],
    );
  }

  Widget _buildFormalItemCard(ExperienceModel exp) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  exp.title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ),
              _buildItemVerifiedBadge(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            exp.company,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF128C7E),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 14, color: Colors.grey[400]),
              const SizedBox(width: 6),
              Text(
                "${exp.startYear} - ${exp.currentlyWorking ? 'Present' : exp.endYear}",
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500]),
              ),
              const SizedBox(width: 12),
              Icon(Icons.location_on_outlined,
                  size: 14, color: Colors.grey[400]),
              const SizedBox(width: 6),
              Text(
                exp.location ?? "Remote",
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormalProjectCard(ProjectModel proj) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  proj.title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ),
              _buildItemVerifiedBadge(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            proj.description ?? "",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (proj.url != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.link, size: 16, color: Color(0xFF128C7E)),
                const SizedBox(width: 6),
                Text(
                  "View Case Study",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF128C7E),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormalEducationCard(EducationModel edu) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  edu.degree ?? "",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ),
              _buildItemVerifiedBadge(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            edu.school,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF128C7E),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.school_outlined, size: 14, color: Colors.grey[400]),
              const SizedBox(width: 6),
              Text(
                "Class of ${edu.endYear}",
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemVerifiedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8E9),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified, size: 12, color: Color(0xFF43A047)),
          const SizedBox(width: 4),
          Text(
            "VERIFIED",
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF2E7D32),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF1A1A1A),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shield_outlined,
                  color: Colors.white70, size: 20),
              const SizedBox(width: 10),
              Text(
                "AuthorityPort".toUpperCase(),
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "© 2026 Omnimise Professional Network\nSecure • Verified • Portable",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: Colors.white54,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("LEGAL",
                  style: GoogleFonts.inter(
                      color: Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
              const SizedBox(width: 20),
              Text("PRIVACY",
                  style: GoogleFonts.inter(
                      color: Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
              const SizedBox(width: 20),
              Text("HELP",
                  style: GoogleFonts.inter(
                      color: Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.primary,
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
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
