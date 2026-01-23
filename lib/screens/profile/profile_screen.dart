import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/integration_model.dart';
import '../../models/portfolio_model.dart';
import '../../providers/education_provider.dart';
import '../../providers/experience_provider.dart';
import '../../providers/integration_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/profile_screen/education_card.dart';
import '../../widgets/profile_screen/experience_card.dart';
import '../../widgets/profile_screen/integration_card.dart';
import '../../widgets/profile_screen/profile_header.dart';
import '../../widgets/profile_screen/project_card.dart';
import '../../widgets/profile_screen/role_portfolio_card.dart';
import 'sync_profiles_screen.dart';
import '../../widgets/forms/add_education_screen.dart';
import '../../widgets/forms/add_experience_screen.dart';
import '../../widgets/forms/add_project_screen.dart';
import 'package:flutter/services.dart';
import '../../widgets/posts/add_post_dialog.dart';
import '../../widgets/forms/form_components.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int selectedIndex = 0;
  bool get isDarkMode => ref.watch(themeProvider);
  bool _showAllExperience = false;
  bool _showAllEducation = false;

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
    final displayExperiences =
        _showAllExperience ? experiences : experiences.take(2).toList();

    final displayEducation =
        _showAllEducation ? education : education.take(2).toList();

    // Helper to check if item is in portfolio
    final selectedPortfolio =
        portfolios.isNotEmpty && selectedIndex < portfolios.length
            ? portfolios[selectedIndex]
            : null;

    bool isItemInPortfolio(String id, String type) {
      if (selectedPortfolio == null) return true;
      if (type == 'experience') {
        return selectedPortfolio.experienceIds.contains(id);
      } else if (type == 'project') {
        return selectedPortfolio.projectIds.contains(id);
      } else if (type == 'education') {
        return selectedPortfolio.educationIds.contains(id);
      }
      return false;
    }

    Future<void> toggleItem(String id, String type) async {
      print(
          'Toggling item: $id, type: $type, selectedPortfolio: ${selectedPortfolio?.id}');
      if (selectedPortfolio == null) {
        print('Selected portfolio is null!');
        return;
      }
      try {
        await ref.read(portfolioListProvider.notifier).toggleItemInPortfolio(
              portfolioId: selectedPortfolio.id,
              itemId: id,
              type: type,
            );
      } catch (e) {
        print('Error toggling item: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update: $e')),
          );
        }
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        try {
          await Future.wait<void>(
            [
              ref.read(authProvider.notifier).refreshUser(),
              ref.read(portfolioListProvider.notifier).fetchPortfolios(),
              ref.read(experienceListProvider.notifier).fetchExperiences(),
              ref.read(projectListProvider.notifier).fetchProjects(),
              ref.read(educationListProvider.notifier).fetchEducations(),
            ],
          );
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SOCIAL', style: AppTextStyles.headers),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final result = await showDialog<bool>(
                        context: context,
                        builder: (context) => const AddPostDialog(),
                      );
                      if (result == true) {
                        // ref.invalidate(userPostsProvider);
                      }
                    },
                    icon: const Icon(Icons.add_photo_alternate_outlined,
                        size: 18, color: Colors.white),
                    label: const Text('Post',
                        style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ProfileHeader(user: user),
              const SizedBox(height: 15),

              // Role Portfolios Section
              _SectionHeader(
                title: Row(
                  children: [
                    const Icon(
                      Icons.post_add,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('ROLES', style: AppTextStyles.headers),
                  ],
                ),
                // No action button for Roles according to original code, or empty string logic
                // The original code passed actionText: '', onActionPressed: null
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: portfolios.length + 1, // +1 for Add New
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    /// ADD NEW CARD
                    if (index == portfolios.length) {
                      return InkWell(
                        onTap: () {
                          _showAddPortfolioDialog();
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
                      isDefault: user.defaultRoleId == portfolios[index].id,
                      onSetDefault: () async {
                        final notifier =
                            ref.read(portfolioListProvider.notifier);
                        await notifier
                            .setDefaultPortfolio(portfolios[index].id);
                        await ref.read(authProvider.notifier).refreshUser();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${portfolios[index].title} is now your default portfolio'),
                              backgroundColor:
                                  const Color.fromARGB(255, 35, 36, 35),
                            ),
                          );
                        }
                      },
                      onTap: () {
                        setState(() {
                          selectedIndex = index;
                        });
                      },
                      onEdit: () => _showAddPortfolioDialog(
                        portfolio: portfolios[index],
                      ),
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
                      Icons.shopping_bag,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('EXPERIENCE', style: AppTextStyles.headers),
                  ],
                ),
                action: _buildAddButton(
                  context,
                  label: 'ADD',
                  onTap: () {
                    _showAuroraDialog(
                      context,
                      child: AddExperienceForm(
                        onCancel: () => Navigator.pop(context),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              ...displayExperiences.map((exp) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ExperienceCard(
                      experience: exp,
                      isInPortfolio: isItemInPortfolio(exp.id, 'experience'),
                      onVisibilityToggle: () =>
                          toggleItem(exp.id, 'experience'),
                    ),
                  )),
              if (experiences.length > 2)
                GestureDetector(
                  onTap: () =>
                      setState(() => _showAllExperience = !_showAllExperience),
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF2D2D2D)
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _showAllExperience ? "View Less" : "View More",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          _showAllExperience
                              ? Icons.keyboard_double_arrow_up
                              : Icons.keyboard_double_arrow_down,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),

              // Selected Projects Section
              _SectionHeader(
                title: Row(
                  children: [
                    const Icon(
                      Icons.dashboard,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('SELECTED PROJECTS', style: AppTextStyles.headers),
                  ],
                ),
                action: _buildAddButton(
                  context,
                  label: 'ADD',
                  onTap: () {
                    _showAuroraDialog(
                      context,
                      child: AddProjectForm(
                        onCancel: () => Navigator.pop(context),
                      ),
                    );
                  },
                ),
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
                      child: ProjectCard(
                        project: projects[index],
                        isSelected: false,
                        isInPortfolio:
                            isItemInPortfolio(projects[index].id, 'project'),
                        onVisibilityToggle: () =>
                            toggleItem(projects[index].id, 'project'),
                      ),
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
                      Icons.integration_instructions_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('INTEGRATIONS', style: AppTextStyles.headers),
                  ],
                ),
                action: _buildAddButton(
                  context,
                  label: 'ADD',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SyncProfilesScreen(),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),
              ...integrations.take(3).map((integration) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: IntegrationRow(
                      name: integration.name,
                      isLive: integration.status == IntegrationStatus.connected,
                    ),
                  )),
              const SizedBox(height: 12),

              // Education Section
              _SectionHeader(
                title: Row(
                  children: [
                    const Icon(
                      Icons.cast_for_education,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('EDUCATION', style: AppTextStyles.headers),
                  ],
                ),
                action: _buildAddButton(
                  context,
                  label: 'ADD',
                  onTap: () {
                    _showAuroraDialog(
                      context,
                      child: AddEducationForm(
                        onCancel: () => Navigator.pop(context),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              ...displayEducation.map((edu) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: EducationCard(
                      education: edu,
                      isInPortfolio: isItemInPortfolio(edu.id, 'education'),
                      onVisibilityToggle: () => toggleItem(edu.id, 'education'),
                    ),
                  )),
              if (education.length > 2)
                GestureDetector(
                  onTap: () =>
                      setState(() => _showAllEducation = !_showAllEducation),
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF2D2D2D)
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _showAllEducation ? "View Less" : "View More",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          _showAllEducation
                              ? Icons.keyboard_double_arrow_up
                              : Icons.keyboard_double_arrow_down,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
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

  void _showAddPortfolioDialog({PortfolioModel? portfolio}) {
    final isEditing = portfolio != null;
    final nameController = TextEditingController(text: portfolio?.title ?? '');
    final slugController = TextEditingController(text: portfolio?.slug ?? '');
    final descController =
        TextEditingController(text: portfolio?.description ?? '');

    final currentUser = ref.read(currentUserProvider);
    final isDefault = isEditing && currentUser?.defaultRoleId == portfolio.id;
    bool makeDefault = isDefault;

    _showAuroraDialog(
      context,
      child: AuroraFormContainer(
        title: isEditing ? 'Edit Portfolio' : 'Add Portfolio',
        onCancel: () => Navigator.pop(context),
        onSave: () async {
          if (nameController.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Portfolio name is required')),
            );
            return;
          }

          final notifier = ref.read(portfolioListProvider.notifier);
          try {
            if (isEditing) {
              final updated = portfolio.copyWith(
                title: nameController.text.trim(),
                slug: slugController.text.trim().isNotEmpty
                    ? slugController.text.trim()
                    : null,
                description: descController.text.trim().isNotEmpty
                    ? descController.text.trim()
                    : null,
              );
              await notifier.updatePortfolio(updated);
            } else {
              await notifier.addPortfolio(
                nameController.text.trim(),
                description: descController.text.trim().isNotEmpty
                    ? descController.text.trim()
                    : null,
                slug: slugController.text.trim().isNotEmpty
                    ? slugController.text.trim()
                    : null,
              );
            }
            if (mounted) Navigator.pop(context);
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: $e')),
              );
            }
          }
        },
        children: [
          AuroraTextField(
            label: 'Portfolio Name',
            hint: 'e.g. Flutter Developer',
            controller: nameController,
            icon: Icons.work_outline_rounded,
          ),
          const SizedBox(height: 20),
          AuroraTextField(
            label: 'Slug (URL)',
            hint: 'e.g. flutter-dev',
            controller: slugController,
            icon: Icons.link_rounded,
          ),
          const SizedBox(height: 20),
          AuroraTextField(
            label: 'Description',
            hint: 'Describe this role',
            controller: descController,
            maxLines: 3,
            icon: Icons.description_rounded,
          ),
          if (isEditing) ...[
            const SizedBox(height: 30),
            AuroraCheckbox(
              value: makeDefault,
              label: 'Set as Default Portfolio',
              onChanged: isDefault ? (val) {} : (val) => makeDefault = val!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context,
      {required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.accentGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.lightAccent.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends ConsumerWidget {
  final Widget title;
  final Widget? action;

  const _SectionHeader({
    required this.title,
    this.action,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [
                          AppColors.darkCard,
                          AppColors.darkCard.withOpacity(0.5),
                        ]
                      : [
                          Colors.white,
                          Colors.grey.shade50,
                        ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isDarkMode ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 1,
                ),
              ),
              child: title,
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 12),
            action!,
          ],
        ],
      ),
    );
  }
}
