import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';

// ==================== PROFILE SCREEN ====================
class PublicProfileViewScreen extends ConsumerWidget {
  const PublicProfileViewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    const SizedBox(height: 16),
                    _buildProfileCard(context, user, isSocialViewSelected),
                    const SizedBox(height: 20),
                    if (!isSocialViewSelected) _buildViewToggle(ref),
                    if (!isSocialViewSelected) const SizedBox(height: 24),
                    if (!isSocialViewSelected) _buildCategoryIcons(),
                    if (isSocialViewSelected) const SizedBox(height: 20),
                    if (isSocialViewSelected) _buildCircularCategories(),
                    const SizedBox(height: 20),
                    _buildTabBar(),
                    const SizedBox(height: 16),
                    _buildPortfolioGrid(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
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
              Text(
                username,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.menu, color: AppColors.textPrimary, size: 28),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, UserModel user, bool showMessage) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 3),
                  image: DecorationImage(
                    image: NetworkImage('https://i.pravatar.cc/50?img=5'),
                    fit: BoxFit.cover,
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
                        Expanded(
                          child: Text(
                            user.fullName,
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.title ?? 'no title',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!showMessage)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.chat_bubble_outline, color: AppColors.primary, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            user.bio ?? 'No bio',
            style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary, height: 1.5),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              user.portfolioUrl ?? 'No portfolioUrl',
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle(WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => ref.read(viewModeProvider.notifier).state = true,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  'Social View',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'Company View',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryIcons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildCategoryIcon(Icons.school, 'Education'),
          _buildCategoryIcon(Icons.work_outline, 'Experience'),
          _buildCategoryIcon(Icons.star_border, 'Skills'),
          _buildCategoryIcon(Icons.workspace_premium_outlined, 'Certs'),
          _buildCategoryIcon(Icons.public, 'Pub'),
        ],
      ),
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildCircularCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildCircularCategory(Icons.school, 'Education'),
          const SizedBox(width: 16),
          _buildCircularCategory(Icons.work_outline, 'Experience'),
          const SizedBox(width: 16),
          _buildCircularCategory(Icons.star_border, 'Skills'),
          const SizedBox(width: 16),
          _buildCircularCategory(Icons.workspace_premium_outlined, 'Certs'),
        ],
      ),
    );
  }

  Widget _buildCircularCategory(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 3),
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTab(Icons.grid_view, 'POSTS', true),
          _buildTab(Icons.work_outline, 'PROJECTS', false),
          _buildTab(Icons.code, 'CODING', false),
          _buildTab(Icons.emoji_events_outlined, 'AWARDS', false),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String label, bool isActive) {
    return Column(
      children: [
        Icon(icon, color: isActive ? AppColors.primary : AppColors.textSecondary, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        if (isActive)
          Container(
            margin: const EdgeInsets.only(top: 4),
            height: 2,
            width: 40,
            color: AppColors.primary,
          ),
      ],
    );
  }

  Widget _buildPortfolioGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildGridItem(const Color(0xFF1E3A3A), false)),
              const SizedBox(width: 8),
              Expanded(child: _buildGridItem(const Color(0xFF5B9B92), false)),
              const SizedBox(width: 8),
              Expanded(child: _buildGridItem(AppColors.lightGreen, true)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildGridItem(const Color(0xFF6B9B92), false)),
              const SizedBox(width: 8),
              Expanded(child: _buildGridItem(AppColors.cardBackground, true)),
              const SizedBox(width: 8),
              Expanded(child: _buildGridItem(const Color(0xFF1E4A4A), false)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildGridItem(const Color(0xFF1E3A3A), false)),
              const SizedBox(width: 8),
              Expanded(child: _buildGridItem(const Color(0xFF5B9B92), false)),
              const SizedBox(width: 8),
              Expanded(child: _buildGridItem(AppColors.lightGreen, true)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridItem(Color color, bool showIcon) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          if (showIcon)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: AppColors.primary, size: 16),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Icon(Icons.home, color: AppColors.textPrimary, size: 28),
          const Icon(Icons.search, color: AppColors.textSecondary, size: 28),
          const Icon(Icons.edit_note, color: AppColors.textSecondary, size: 28),
          const Icon(Icons.favorite_border, color: AppColors.textSecondary, size: 28),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.textPrimary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/user_model.dart';
// import '../providers/education_provider.dart';
// import '../providers/experience_provider.dart';
// import '../providers/project_provider.dart';
// import '../utils/colors.dart';
// import '../utils/text_styles.dart';
// import '../widgets/profile/education_card.dart';
// import '../widgets/profile/experience_card.dart';
// import '../widgets/profile/project_card.dart';
//
// class PublicProfileViewScreen extends ConsumerWidget {
//   final UserModel user;
//
//   const PublicProfileViewScreen({super.key, required this.user});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final experiences = ref.watch(experienceListProvider);
//     final projects = ref.watch(projectListProvider);
//     final education = ref.watch(educationListProvider);
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         backgroundColor: AppColors.background,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text('Public View', style: AppTextStyles.h2),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Public Profile Header
//             Center(
//               child: Column(
//                 children: [
//                   CircleAvatar(
//                     radius: 50,
//                     backgroundImage: user.avatarUrl != null
//                         ? NetworkImage(user.avatarUrl!)
//                         : null,
//                     backgroundColor: AppColors.primary,
//                     child: user.avatarUrl == null
//                         ? Text(
//                       user.fullName.substring(0, 1).toUpperCase(),
//                       style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 32),
//                     )
//                         : null,
//                   ),
//                   const SizedBox(height: 16),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(user.username, style: AppTextStyles.h1),
//                       const SizedBox(width: 8),
//                       const Icon(Icons.verified, color: AppColors.primary, size: 24),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Product Designer',
//                     style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
//                   ),
//                   Text(
//                     'Senior Designer • NYC',
//                     style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 32),
//
//             // Experience Section
//             Text('EXPERIENCE', style: AppTextStyles.label),
//             const SizedBox(height: 12),
//             ...experiences.map((exp) => Padding(
//               padding: const EdgeInsets.only(bottom: 12),
//               child: ExperienceCard(experience: exp),
//             )),
//             const SizedBox(height: 24),
//
//             // Projects Section
//             Text('SELECTED PROJECTS', style: AppTextStyles.label),
//             const SizedBox(height: 12),
//             ...projects.map((proj) => Padding(
//               padding: const EdgeInsets.only(bottom: 12),
//               child: ProjectCard(project: proj),
//             )),
//             const SizedBox(height: 24),
//
//             // Education Section
//             Text('EDUCATION', style: AppTextStyles.label),
//             const SizedBox(height: 12),
//             ...education.map((edu) => Padding(
//               padding: const EdgeInsets.only(bottom: 12),
//               child: EducationCard(education: edu),
//             )),
//           ],
//         ),
//       ),
//     );
//   }
// }