import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/screens/search_screen.dart';
import 'package:omnimise/screens/verification_screen.dart';
import 'package:omnimise/screens/organization_screen.dart';
import 'package:omnimise/screens/my_portfolio_screen.dart';
import '../models/integration_model.dart';
import '../models/portfolio_model.dart';
import '../providers/education_provider.dart';
import '../providers/experience_provider.dart';
import '../providers/integration_provider.dart';
import '../providers/project_provider.dart';
import '../providers/theme_provider.dart';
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
import '../widgets/custom_app_bar.dart';
import 'sync_profiles_screen.dart';
import 'add_education_screen.dart';
import 'add_experience_screen.dart';
import 'add_project_screen.dart';
import 'package:flutter/services.dart';
import '../utils/input_formatters.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int _currentIndex = 3; // Profile tab selected by default
  int selectedIndex = 0; // first selected by default
  bool get isDarkMode => ref.watch(themeProvider);
  bool _showAllExperience = false;
  bool _showAllEducation = false; // ✅ ADDED THIS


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

    return Scaffold(
      backgroundColor: isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: CustomAppBar(
        title: 'PROFILE',
        showBackButton: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyPortfolioScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.remove_red_eye_outlined,
              color: Colors.white,
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              const DrawerHeader(
                child: Center(
                  child: Text(
                    'PROFILE',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              // 🌙 Dark Mode
              ListTile(
                leading: Icon(
                  isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                title: const Text('Dark Mode'),
                trailing: Switch(
                  value: isDarkMode,
                  onChanged: (value) {
                    ref.read(themeProvider.notifier).state = value;
                  },
                ),
              ),

              const Divider(),

              // 🚪 Logout
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  Navigator.pop(context); // close drawer
                  ref.read(authProvider.notifier).signOut();
                },
              ),
            ],
          ),
        ),
      ),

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

                  // Profile Header replaced by CustomAppBar actions and a smaller profile info section if needed
                  // But the requirement is to keep the design same, so let's keep the ProfileHeader for info but remove its own app-bar like actions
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
                    height:120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: portfolios.length + 1, // +1 for Add New
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        /// ADD NEW CARD
                        if (index == portfolios.length) {
                          return InkWell(
                            onTap: () {
                              _showEditPortfolioDialog(context, null);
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
                          onEdit: () => _showEditPortfolioDialog(
                            context,
                            portfolios[index],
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
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddExperienceScreen(),
                          ),
                        );
                        if (result == true && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Experience added successfully!'),
                              backgroundColor: Color(0xFF00e676),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...displayExperiences.map((exp) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                        child: ExperienceCard(
                          experience: exp,
                          isInPortfolio:
                              isItemInPortfolio(exp.id, 'experience'),
                          onVisibilityToggle: () =>
                              toggleItem(exp.id, 'experience'),
                        ),
                      )),
                  if (experiences.length > 2)
                    GestureDetector(
                      onTap: () => setState(() => _showAllExperience = !_showAllExperience),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[100],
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
                              _showAllExperience ? Icons.keyboard_double_arrow_up : Icons.keyboard_double_arrow_down,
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
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddProjectScreen(),
                          ),
                        );
                        if (result == true && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Project added successfully!'),
                              backgroundColor: Color(0xFF00e676),
                            ),
                          );
                        }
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
                            isInPortfolio: isItemInPortfolio(
                                projects[index].id, 'project'),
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
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddEducationScreen(),
                          ),
                        );
                        if (result == true && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Education added successfully!'),
                              backgroundColor: Color(0xFF00e676),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...displayEducation.map((edu) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                        child: EducationCard(
                          education: edu,
                          isInPortfolio: isItemInPortfolio(edu.id, 'education'),
                          onVisibilityToggle: () =>
                              toggleItem(edu.id, 'education'),
                        ),
                      )),
                  if (education.length > 2)
                    GestureDetector(
                      onTap: () => setState(() => _showAllEducation = !_showAllEducation),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isDarkMode ? const Color(0xFF2D2D2D) : Colors.grey[100],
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
                              _showAllEducation ? Icons.keyboard_double_arrow_up : Icons.keyboard_double_arrow_down,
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
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;

          setState(() => _currentIndex = index);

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
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const VerificationScreen()),
              );
              break;
            case 3:
              // Already on ProfileScreen
              break;
            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const OrganizationScreen()),
              );
              break;
          }
        },
      ),
    );
  }

  void _showEditPortfolioDialog(
      BuildContext context, PortfolioModel? portfolio) {
    final isEditing = portfolio != null;
    final nameController = TextEditingController(text: portfolio?.title ?? '');
    final slugController = TextEditingController(text: portfolio?.slug ?? '');
    final descController =
    TextEditingController(text: portfolio?.description ?? '');

    final currentUser = ref.read(currentUserProvider);
    final isDefault = isEditing && currentUser?.defaultRoleId == portfolio.id;
    bool makeDefault = isDefault;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit Portfolio' : 'Add Portfolio',
                style: AppTextStyles.h3),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    inputFormatters: [CapitalizeWordsFormatter()],
                    decoration: const InputDecoration(
                      labelText: 'Portfolio Name *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: slugController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Slug (URL)',
                      border: OutlineInputBorder(),
                      hintText: 'e.g., my-portfolio',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    textCapitalization: TextCapitalization.sentences,
                    inputFormatters: [
                      CapitalizeFirstLetterFormatter(),
                      LengthLimitingTextInputFormatter(500),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    maxLength: 500,
                  ),
                  if (isEditing) ...[
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: Text('Set as Default',
                          style: AppTextStyles.bodyMedium),
                      value: makeDefault,
                      onChanged: isDefault
                          ? null
                          : (val) {
                        setState(() {
                          makeDefault = val;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  // Validate required field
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

                      if (!isDefault && makeDefault) {
                        await notifier.setDefaultPortfolio(portfolio.id);
                        await ref.read(authProvider.notifier).refreshUser();
                      }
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

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(isEditing
                                ? 'Portfolio updated successfully!'
                                : 'Portfolio created successfully!')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to save: $e')),
                      );
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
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


  // Widget _buildAddButton(BuildContext context,
  //     {required String label, required VoidCallback onTap}) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //       decoration: BoxDecoration(
  //         color: const Color(0xFF00e676), // WhatsApp/Vibrant Green
  //         borderRadius: BorderRadius.circular(20),
  //       ),
  //       child: Text(
  //         label,
  //         style: AppTextStyles.label.copyWith(
  //           color: Colors.white,
  //           fontWeight: FontWeight.bold,
  //         ),
  //       ),
  //     ),
  //   );
  // }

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
                  color: isDarkMode
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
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

