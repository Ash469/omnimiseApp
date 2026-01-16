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
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/profile/education_card.dart';
import '../widgets/profile/profile_header.dart';
import '../widgets/profile/project_card.dart';
import '../widgets/profile/role_portfolio_card.dart';
import '../widgets/profile/experience_card.dart';
import 'manage_portfolio_screen.dart';
import 'sync_profiles_screen.dart';
import 'add_education_screen.dart';
import 'add_experience_screen.dart';
import 'add_project_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int _currentIndex = 2; // Profile tab selected by default
  int selectedIndex = 0; // first selected by default

  @override
  Widget build(BuildContext context) {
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
                  title: Row(
                    children: [
                      Icon(
                        Icons.post_add, // choose any icon you like
                        size: 20,    // adjust size as needed
                        color: AppColors.primary, // choose color
                      ),
                      const SizedBox(width: 8), // spacing between icon and text
                      const Text('ROLE PORTFOLIOS'),
                    ],
                  ),
                  actionText: 'MANAGE',
                  onActionPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManagePortfoliosScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: portfolios.length + 1, // +1 for Add New
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {

                    /// ADD NEW CARD
                    if (index == portfolios.length) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ManagePortfoliosScreen(),
                            ),
                          );
                        },
                        child: Container(
                          width: 150,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.lightGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Add New',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    /// ROLE CARD
                    return RolePortfolioCard(
                      portfolio: portfolios[index],
                      isSelected: index == selectedIndex,
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

                // Experience Section
                _SectionHeader(
                  title: Row(
                    children: [
                      Icon(
                        Icons.shopping_bag, // choose any icon you like
                        size: 20,    // adjust size as needed
                        color: AppColors.primary, // choose color
                      ),
                      const SizedBox(width: 8), // spacing between icon and text
                      const Text('EXPERINENCE'),
                    ],
                  ),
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
                ...experiences.map((exp) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ExperienceCard(experience: exp),
                )),
                const SizedBox(height: 24),

                // Selected Projects Section
                _SectionHeader(
                  title: Row(
                    children: [
                      Icon(
                        Icons.dashboard, // choose any icon you like
                        size: 20,    // adjust size as needed
                        color: AppColors.primary, // choose color
                      ),
                      const SizedBox(width: 8), // spacing between icon and text
                      const Text('SELECTED PROJECTS'),
                    ],
                  ),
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
                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: projects.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: 280,
                        child: ProjectCard(project: projects[index]),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Integrations Section
                _SectionHeader(
                  title: Row(
                    children: [
                      Icon(
                        Icons.integration_instructions_outlined, // choose any icon you like
                        size: 20,    // adjust size as needed
                        color: AppColors.primary, // choose color
                      ),
                      const SizedBox(width: 8), // spacing between icon and text
                      const Text('INTEGRATIONS'),
                    ],
                  ),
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
                    isLive: integration.status == IntegrationStatus.connected,
                  ),
                )),
                const SizedBox(height: 24),

                // Education Section
                _SectionHeader(
                  title: Row(
                    children: [
                      Icon(
                        Icons.cast_for_education, // choose any icon you like
                        size: 20,    // adjust size as needed
                        color: AppColors.primary, // choose color
                      ),
                      const SizedBox(width: 8), // spacing between icon and text
                      const Text('EDUCATION'),
                    ],
                  ),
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
                ...education.map((edu) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: EducationCard(education: edu),
                )),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          NavItem(icon: Icons.home, label: 'Profile', onTap: () {
            // optional extra action for this tab
            print("Profile tapped");
          }),
          NavItem(icon: Icons.search_rounded, label: 'Search', onTap: () {
            // optional extra action for this tab
            print("Search tapped");
          }),
          NavItem(icon: Icons.perm_identity, label: 'Profile', onTap: () {
            // optional extra action for this tab
            print("Profile tapped");
          }),
          NavItem(icon: Icons.business, label: 'Org', onTap: () {
            // optional extra action for this tab
            print("Organization tapped");
          }),
        ],
      ),
    );
  }
}


class _SectionHeader extends StatelessWidget {
  final Widget title; // change from String to Widget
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
        title, // now a widget, can include icon + text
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
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/integration_model.dart';
// import '../providers/education_provider.dart';
// import '../providers/experience_provider.dart';
// import '../providers/integration_provider.dart';
// import '../providers/project_provider.dart';
// import '../providers/user_provider.dart';
// import '../utils/colors.dart';
// import '../utils/text_styles.dart';
// import '../providers/portfolio_provider.dart';
// import '../widgets/profile/education_card.dart';
// import '../widgets/profile/profile_header.dart';
// import '../widgets/profile/project_card.dart';
// import '../widgets/profile/role_portfolio_card.dart';
// import '../widgets/profile/experience_card.dart';
// import '../widgets/common/custom_button.dart';
// import 'sync_profiles_screen.dart';
// import 'add_education_screen.dart';
// import 'add_experience_screen.dart';
// import 'add_project_screen.dart';
//
// class ProfileScreen extends ConsumerWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final user = ref.watch(currentUserProvider);
//     final portfolios = ref.watch(portfolioListProvider);
//     final experiences = ref.watch(experienceListProvider);
//     final projects = ref.watch(projectListProvider);
//     final integrations = ref.watch(integrationListProvider);
//     final education = ref.watch(educationListProvider);
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Profile Header
//                 ProfileHeader(user: user),
//                 const SizedBox(height: 24),
//
//                 // Role Portfolios Section
//                 _SectionHeader(
//                   title: 'ROLE PORTFOLIOS',
//                   actionText: 'MANAGE',
//                   onActionPressed: () {},
//                 ),
//                 const SizedBox(height: 12),
//                 SizedBox(
//                   height: 140,
//                   child: ListView.separated(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: portfolios.length,
//                     separatorBuilder: (_, __) => const SizedBox(width: 12),
//                     itemBuilder: (context, index) {
//                       return RolePortfolioCard(portfolio: portfolios[index]);
//                     },
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Experience Section
//                 _SectionHeader(
//                   title: 'EXPERIENCE',
//                   actionText: '+ ADD',
//                   onActionPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const AddExperienceScreen(),
//                       ),
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 12),
//                 ...experiences
//                     .map(
//                       (exp) => Padding(
//                         padding: const EdgeInsets.only(bottom: 12),
//                         child: ExperienceCard(experience: exp),
//                       ),
//                     )
//                     .toList(),
//                 const SizedBox(height: 24),
//
//                 // Selected Projects Section
//                 _SectionHeader(
//                   title: 'SELECTED PROJECTS',
//                   actionText: '+ ADD',
//                   onActionPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const AddProjectScreen(),
//                       ),
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 12),
//                 // ...projects
//                 //     .map(
//                 //       (proj) => Padding(
//                 //         padding: const EdgeInsets.only(bottom: 12),
//                 //         child: ProjectCard(project: proj),
//                 //       ),
//                 //     )
//                 //     .toList(),
//                 SizedBox(
//                   height: 220,
//                   child: ListView.separated(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: projects.length,
//                     separatorBuilder: (_, __) => const SizedBox(width: 12),
//                     itemBuilder: (context, index) {
//                       return SizedBox(
//                         width: 280,
//                         child: ProjectCard(project: projects[index]),
//                       );
//                     },
//                   ),
//                 ),
//
//                 const SizedBox(height: 24),
//
//                 // Integrations Section
//                 _SectionHeader(
//                   title: 'INTEGRATIONS',
//                   actionText: '+ ADD',
//                   onActionPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const SyncProfilesScreen(),
//                       ),
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 12),
//                 ...integrations.take(3).map((integration) => Padding(
//                       padding: const EdgeInsets.only(bottom: 8),
//                       child: _IntegrationRow(
//                         name: integration.name,
//                         isLive:
//                             integration.status == IntegrationStatus.connected,
//                       ),
//                     )),
//                 const SizedBox(height: 24),
//
//                 // Education Section
//                 _SectionHeader(
//                   title: 'EDUCATION',
//                   actionText: '+ ADD',
//                   onActionPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const AddEducationScreen(),
//                       ),
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 12),
//                 // _EducationCard(
//                 //   degree: 'BFA Communication Design',
//                 //   institution: 'Rhode Island School of Design',
//                 //   status: 'PENDING VERIFICATION',
//                 // ),
//                 ...education
//                     .map(
//                       (edu) => Padding(
//                         padding: const EdgeInsets.only(bottom: 12),
//                         child: EducationCard(education: edu),
//                       ),
//                     )
//                     .toList(),
//                 const SizedBox(height: 80),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _SectionHeader extends StatelessWidget {
//   final String title;
//   final String actionText;
//   final VoidCallback? onActionPressed;
//
//   const _SectionHeader({
//     required this.title,
//     required this.actionText,
//     this.onActionPressed,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(title, style: AppTextStyles.label),
//         GestureDetector(
//           onTap: onActionPressed,
//           child: Text(
//             actionText,
//             style: AppTextStyles.label.copyWith(color: AppColors.primary),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
//
// class _IntegrationRow extends StatelessWidget {
//   final String name;
//   final bool isLive;
//
//   const _IntegrationRow({
//     required this.name,
//     required this.isLive,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: AppColors.lightGreen,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(Icons.code, size: 20, color: AppColors.primary),
//           ),
//           const SizedBox(width: 12),
//           Expanded(child: Text(name, style: AppTextStyles.bodyMedium)),
//           if (isLive)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               decoration: BoxDecoration(
//                 color: AppColors.lightGreen,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     width: 6,
//                     height: 6,
//                     decoration: const BoxDecoration(
//                       color: AppColors.primary,
//                       shape: BoxShape.circle,
//                     ),
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     'LIVE',
//                     style: AppTextStyles.caption.copyWith(
//                       color: AppColors.primary,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           else
//             Text('CONNECT',
//                 style: AppTextStyles.bodySmall
//                     .copyWith(color: AppColors.textTertiary)),
//         ],
//       ),
//     );
//   }
// }
