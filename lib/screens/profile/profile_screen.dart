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
      if (selectedPortfolio == null) {
        return;
      }
      try {
        await ref.read(portfolioListProvider.notifier).toggleItemInPortfolio(
              portfolioId: selectedPortfolio.id,
              itemId: id,
              type: type,
            );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update: $e')),
          );
        }
      }
    }

    return SafeArea(
      child: RefreshIndicator(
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
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileHeader(user: user),
                const SizedBox(height: 12),
                _SectionHeader(
                  title: 'NAVIGATE ROLES',
                  icon: Icons.auto_awesome_rounded,
                  isDarkMode: isDarkMode,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 130,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    itemCount: portfolios.length + 1, // +1 for Add New
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      if (index == portfolios.length) {
                        return _buildAddPortfolioButton();
                      }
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
                                    '${portfolios[index].title} is now default'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          }
                        },
                        onTap: () => setState(() => selectedIndex = index),
                        onEdit: () => _showAddPortfolioDialog(
                            portfolio: portfolios[index]),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Experience Section
                _SectionHeader(
                  title: 'EXPERIENCE',
                  icon: Icons.work_rounded,
                  isDarkMode: isDarkMode,
                  action: _buildAddButton(
                    context,
                    label: 'Add New',
                    onTap: () {
                      _showAuroraDialog(
                        context,
                        child: AddExperienceForm(
                            onCancel: () => Navigator.pop(context)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                ...displayExperiences.map((exp) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ExperienceCard(
                        experience: exp,
                        isInPortfolio: isItemInPortfolio(exp.id, 'experience'),
                        onVisibilityToggle: () =>
                            toggleItem(exp.id, 'experience'),
                      ),
                    )),
                if (experiences.length > 2)
                  _buildViewMoreButton(
                    label: _showAllExperience
                        ? "View Less"
                        : "View All Experience",
                    onTap: () => setState(
                        () => _showAllExperience = !_showAllExperience),
                    isExpanded: _showAllExperience,
                    isDarkMode: isDarkMode,
                  ),
                const SizedBox(height: 10),

                // Selected Projects Section
                _SectionHeader(
                  title: 'KEY PROJECTS',
                  icon: Icons.rocket_launch_rounded,
                  isDarkMode: isDarkMode,
                  action: _buildAddButton(
                    context,
                    label: 'Add New',
                    onTap: () {
                      _showAuroraDialog(
                        context,
                        child: AddProjectForm(
                            onCancel: () => Navigator.pop(context)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 250,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    itemCount: projects.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: 280,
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
                const SizedBox(height: 32),

                // Integrations Section
                _SectionHeader(
                  title: 'INTEGRATIONS',
                  icon: Icons.cable_rounded,
                  isDarkMode: isDarkMode,
                  action: _buildAddButton(
                    context,
                    label: 'Manage',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SyncProfilesScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDarkMode ? AppColors.darkCard : Colors.grey[50],
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey[200]!,
                    ),
                  ),
                  child: Column(
                    children: integrations
                        .take(3)
                        .map((integration) => IntegrationRow(
                              name: integration.name,
                              isLive: integration.status ==
                                  IntegrationStatus.connected,
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 32),

                // Education Section
                _SectionHeader(
                  title: 'EDUCATION',
                  icon: Icons.school_rounded,
                  isDarkMode: isDarkMode,
                  action: _buildAddButton(
                    context,
                    label: 'Add New',
                    onTap: () {
                      _showAuroraDialog(
                        context,
                        child: AddEducationForm(
                            onCancel: () => Navigator.pop(context)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                ...displayEducation.map((edu) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: EducationCard(
                        education: edu,
                        isInPortfolio: isItemInPortfolio(edu.id, 'education'),
                        onVisibilityToggle: () =>
                            toggleItem(edu.id, 'education'),
                      ),
                    )),
                if (education.length > 2)
                  _buildViewMoreButton(
                    label:
                        _showAllEducation ? "View Less" : "View All Education",
                    onTap: () =>
                        setState(() => _showAllEducation = !_showAllEducation),
                    isExpanded: _showAllEducation,
                    isDarkMode: isDarkMode,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddPortfolioButton() {
    return GestureDetector(
      onTap: _showAddPortfolioDialog,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          radius: const Radius.circular(24),
          color: AppColors.primary.withOpacity(0.4),
          strokeWidth: 1.5,
          dashPattern: const [6, 4],
        ),
        child: Container(
          width: 110,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.03),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add_rounded,
                    color: AppColors.primary, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                'ADD ROLE',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewMoreButton({
    required String label,
    required VoidCallback onTap,
    required bool isExpanded,
    required bool isDarkMode,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color:
                isDarkMode ? Colors.white.withOpacity(0.03) : Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey[200]!,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 20,
              ),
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
      barrierColor: Colors.black.withOpacity(0.6),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation1, animation2) => child,
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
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
        title: isEditing ? 'Edit Portfolio' : 'Create New Portfolio',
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
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('Error: $e')));
            }
          }
        },
        children: [
          AuroraTextField(
            label: 'Portfolio Name',
            hint: 'e.g. Senior Software Engineer',
            controller: nameController,
            icon: Icons.work_rounded,
          ),
          const SizedBox(height: 20),
          AuroraTextField(
            label: 'Slug (URL path)',
            hint: 'e.g. senior-dev',
            controller: slugController,
            icon: Icons.alternate_email_rounded,
          ),
          const SizedBox(height: 20),
          AuroraTextField(
            label: 'Summary',
            hint: 'Briefly describe this professional role',
            controller: descController,
            maxLines: 3,
            icon: Icons.notes_rounded,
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, color: AppColors.primary, size: 18),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? action;
  final bool isDarkMode;

  const _SectionHeader({
    required this.title,
    required this.icon,
    this.action,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.merriweather(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: isDarkMode ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        if (action != null) action!,
      ],
    );
  }
}
