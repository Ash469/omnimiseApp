import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnimise/screens/public_profile_view_screen.dart';
import 'package:omnimise/screens/search_screen.dart';
import 'package:omnimise/screens/verification_screen.dart';
import '../models/integration_model.dart';
import '../providers/education_provider.dart';
import '../providers/experience_provider.dart';
import '../providers/integration_provider.dart';
import '../providers/project_provider.dart';
import '../providers/user_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../providers/portfolio_provider.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/profile_screen/education_card.dart';
import '../widgets/profile_screen/experience_card.dart';
import '../widgets/profile_screen/integration_card.dart';
import '../widgets/profile_screen/profile_header.dart';
import '../widgets/profile_screen/project_card.dart';
import '../widgets/profile_screen/role_portfolio_card.dart';
import 'manage_portfolio_screen.dart';
import 'organization_screen.dart';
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
  int _currentIndex = 3; // Profile tab selected by default
  int selectedIndex = 0; // first selected by default

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final portfolios = ref.watch(portfolioListProvider);
    final experiences = ref.watch(experienceListProvider);
    final projects = ref.watch(projectListProvider);
    final integrations = ref.watch(integrationListProvider);
    final education = ref.watch(educationListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            try {
              await Future.wait<void>([
                ref.read(authProvider.notifier).refreshUser(),
                ref.read(portfolioListProvider.notifier).fetchPortfolios(),
                ref.read(experienceListProvider.notifier).fetchExperiences(),
                ref.read(projectListProvider.notifier).fetchProjects(),
                ref.read(educationListProvider.notifier).fetchEducations(),
              ]);
            } catch (e) {
              print('Error refreshing profile: $e');
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                        const Icon(
                          Icons.post_add, // choose any icon you like
                          size: 20, // adjust size as needed
                          color: AppColors.primary, // choose color
                        ),
                        const SizedBox(
                            width: 8), // spacing between icon and text
                        Text('ROLE PORTFOLIOS', style: AppTextStyles.headers),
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
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: portfolios.length + 1, // +1 for Add New
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        /// ADD NEW CARD
                        if (index == portfolios.length) {
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ManagePortfoliosScreen(),
                                ),
                              );
                            },
                            child: DottedBorder(
                              options: RoundedRectDottedBorderOptions(
                                radius: const Radius.circular(16),
                                color: AppColors.primary.withOpacity(0.4),
                                strokeWidth: 1.5,
                                dashPattern: const [6, 4],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 90,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                      color: AppColors.lightGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.add,
                                      color: AppColors.primary,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    ' Add Portfolios ',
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
                  const SizedBox(height: 12),

                  // Experience Section
                  _SectionHeader(
                    title: Row(
                      children: [
                        const Icon(
                          Icons.shopping_bag, // choose any icon you like
                          size: 20, // adjust size as needed
                          color: AppColors.primary, // choose color
                        ),
                        const SizedBox(
                            width: 8), // spacing between icon and text
                        Text('EXPERINENCE', style: AppTextStyles.headers),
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
                  const SizedBox(height: 8),
                  ...experiences.map((exp) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ExperienceCard(experience: exp),
                      )),
                  const SizedBox(height: 12),

                  // Selected Projects Section
                  _SectionHeader(
                    title: Row(
                      children: [
                        const Icon(
                          Icons.dashboard, // choose any icon you like
                          size: 20, // adjust size as needed
                          color: AppColors.primary, // choose color
                        ),
                        const SizedBox(
                            width: 8), // spacing between icon and text
                        Text('SELECTED PROJECTS', style: AppTextStyles.headers),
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
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: projects.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        return SizedBox(
                          width: 260,
                          child: ProjectCard(project: projects[index]),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Integrations Section
                  _SectionHeader(
                    title: Row(
                      children: [
                        const Icon(
                          Icons
                              .integration_instructions_outlined, // choose any icon you like
                          size: 20, // adjust size as needed
                          color: AppColors.primary, // choose color
                        ),
                        const SizedBox(
                            width: 8), // spacing between icon and text
                        Text('INTEGRATIONS', style: AppTextStyles.headers),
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

                  const SizedBox(height: 8),
                  ...integrations.take(3).map((integration) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: IntegrationRow(
                          name: integration.name,
                          isLive:
                              integration.status == IntegrationStatus.connected,
                        ),
                      )),
                  const SizedBox(height: 12),

                  // Education Section
                  _SectionHeader(
                    title: Row(
                      children: [
                        const Icon(
                          Icons.cast_for_education, // choose any icon you like
                          size: 20, // adjust size as needed
                          color: AppColors.primary, // choose color
                        ),
                        const SizedBox(
                            width: 8), // spacing between icon and text
                        Text('EDUCATION', style: AppTextStyles.headers),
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
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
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
