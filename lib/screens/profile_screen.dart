import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/integration_model.dart';
import '../providers/education_provider.dart';
import '../providers/experience_provider.dart';
import '../providers/integration_provider.dart';
import '../providers/project_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../providers/portfolio_provider.dart';
import '../widgets/profile/education_card.dart';
import '../widgets/profile/profile_header.dart';
import '../widgets/profile/role_portfolio_card.dart';
import '../widgets/profile/experience_card.dart';
import '../widgets/common/custom_button.dart';
import 'sync_profiles_screen.dart';
import 'add_education_screen.dart';
import 'add_experience_screen.dart';
import 'add_project_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final portfolios = ref.watch(portfolioListProvider);
    final experiences = ref.watch(experienceListProvider);
    final projects = ref.watch(projectListProvider);
    final integrations = ref.watch(integrationListProvider);
    final education = ref.watch(educationListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Header
                ProfileHeader(user: user),
                const SizedBox(height: 24),

                // Role Portfolios Section
                _SectionHeader(
                  title: 'ROLE PORTFOLIOS',
                  actionText: 'MANAGE',
                  onActionPressed: () {},
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: portfolios.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      return RolePortfolioCard(portfolio: portfolios[index]);
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Experience Section
                _SectionHeader(
                  title: 'EXPERIENCE',
                  actionText: '+ ADD',
                  onActionPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddExperienceScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                ...experiences
                    .map(
                      (exp) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ExperienceCard(experience: exp),
                      ),
                    )
                    .toList(),
                const SizedBox(height: 24),

                // Selected Projects Section
                _SectionHeader(
                  title: 'SELECTED PROJECTS',
                  actionText: '+ ADD',
                  onActionPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddProjectScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                ...projects
                    .map(
                      (proj) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ProjectCard(
                            title: proj.name,
                            description: proj.description ?? '',
                            isVerified: true),
                      ),
                    )
                    .toList(),
                const SizedBox(height: 24),

                // Integrations Section
                _SectionHeader(
                  title: 'INTEGRATIONS',
                  actionText: '+ ADD',
                  onActionPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SyncProfilesScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                ...integrations.take(3).map((integration) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _IntegrationRow(
                        name: integration.name,
                        isLive:
                            integration.status == IntegrationStatus.connected,
                      ),
                    )),
                const SizedBox(height: 24),

                // Education Section
                _SectionHeader(
                  title: 'EDUCATION',
                  actionText: '+ ADD',
                  onActionPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddEducationScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                // _EducationCard(
                //   degree: 'BFA Communication Design',
                //   institution: 'Rhode Island School of Design',
                //   status: 'PENDING VERIFICATION',
                // ),
                ...education
                    .map(
                      (edu) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: EducationCard(education: edu),
                      ),
                    )
                    .toList(),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionText;
  final VoidCallback? onActionPressed;

  const _SectionHeader({
    required this.title,
    required this.actionText,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.label),
        GestureDetector(
          onTap: onActionPressed,
          child: Text(
            actionText,
            style: AppTextStyles.label.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isVerified;

  const _ProjectCard({
    required this.title,
    required this.description,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.layers, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: AppTextStyles.h3),
                    if (isVerified) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'VERIFIED',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.visibility_outlined, color: AppColors.iconGray),
        ],
      ),
    );
  }
}

class _IntegrationRow extends StatelessWidget {
  final String name;
  final bool isLive;

  const _IntegrationRow({
    required this.name,
    required this.isLive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.code, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name, style: AppTextStyles.bodyMedium)),
          if (isLive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'LIVE',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            Text('CONNECT',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}


//
// class _EducationCard extends StatelessWidget {
//   final String degree;
//   final String institution;
//   final String status;
//
//   const _EducationCard({
//     required this.degree,
//     required this.institution,
//     required this.status,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 60,
//             height: 60,
//             decoration: BoxDecoration(
//               color: const Color(0xFFFFF4E6),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(Icons.school, color: Color(0xFFFF9800)),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(degree, style: AppTextStyles.h3),
//                 const SizedBox(height: 4),
//                 Text(institution,
//                     style: AppTextStyles.bodySmall
//                         .copyWith(color: AppColors.primary)),
//                 const SizedBox(height: 4),
//                 Text(status,
//                     style: AppTextStyles.caption
//                         .copyWith(color: AppColors.pending)),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
