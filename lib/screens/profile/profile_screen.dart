import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/providers/certification_provider.dart';
import '../../models/integration_model.dart';
import '../../models/portfolio_model.dart';
import '../../providers/achievement_provider.dart';
import '../../providers/education_provider.dart';
import '../../providers/experience_provider.dart';
import '../../providers/integration_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../utils/colors.dart';
import '../../utils/input_formatters.dart';
import '../../providers/portfolio_provider.dart';
import '../../widgets/forms/add_achievement_screen.dart';
import '../../widgets/forms/add_certification_screen.dart';
import '../../widgets/profile_screen/achievement_card.dart';
import '../../widgets/profile_screen/add_custom_link_bottom_sheet.dart';
import '../../widgets/profile_screen/certification_card.dart';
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
import '../../widgets/common/item_detail_dialog.dart';
import '../../widgets/portfolio_skeleton.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int selectedIndex = 0;
  bool _isFirstLoad = true;
  bool get isDarkMode => ref.watch(themeProvider);
  bool _showAllExperience = false;
  bool _showAllEducation = false;
  bool _showAllAchievement = false;
  bool _showAllCertification = false;
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _languageController = TextEditingController();
  List<String> _languages = [];
  String? _location;

  // ✅ ADD initState TO LOAD USER DATA
  @override
  void initState() {
    super.initState();
    // Initialize from user data after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Trigger a fresh fetch from the server
      ref.read(authProvider.notifier).refreshUser();

      final user = ref.read(currentUserProvider);
      if (user != null) {
        setState(() {
          _location = user.location;
          _locationController.text = user.location ?? '';
          _languages = List.from(user.languages ?? []);
        });
      }
    });
  }

  // ✅ ADD dispose TO CLEAN UP CONTROLLERS
  @override
  void dispose() {
    _locationController.dispose();
    _languageController.dispose();
    super.dispose();
  }

  // ✅ ADD: Language management methods
  void _addLanguage() {
    final language = _languageController.text.trim();
    if (language.isNotEmpty && !_languages.contains(language)) {
      setState(() {
        _languages.add(language);
        _languageController.clear();
      });
      _updateProfile();
    }
  }

  void _removeLanguage(String language) {
    setState(() {
      _languages.remove(language);
    });
    _updateProfile();
  }

  // ✅ ADD: Location update method
  void _updateLocation() {
    final location = _locationController.text.trim();
    if (location.isNotEmpty) {
      setState(() {
        _location = location;
      });
      _updateProfile();
    }
  }

  // ✅ ADD: API call to update profile
  Future<void> _updateProfile() async {
    try {
      await UserService().updateProfile(
        location: _location,
        languages: _languages.isNotEmpty ? _languages : null,
      );

      // Refresh user data
      await ref.read(authProvider.notifier).refreshUser();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showItemDetails(dynamic item) {
    showDialog(
      context: context,
      builder: (context) => ItemDetailDialog(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to user changes to sync local state with server data
    ref.listen(currentUserProvider, (previous, next) {
      if (next != null) {
        final newLocation = next.location;
        final newLanguages = next.languages ?? [];

        // Check if data is actually different to avoid unnecessary rebuilds/cursor jumps
        bool locationChanged = _location != newLocation;
        // Simple length check + content check for languages could be better, but list equals is expensive.
        // Since this happens on explicit refresh, overwriting is acceptable behavior as per plan.

        if (locationChanged ||
            _languages.length != newLanguages.length ||
            !Set.from(_languages).containsAll(newLanguages)) {
          setState(() {
            _location = newLocation;
            // Only update controller if text is different to prevent cursor jumping if user is typing (though unlikely to happen simultaneously with background refresh)
            if (_locationController.text != (newLocation ?? '')) {
              _locationController.text = newLocation ?? '';
            }
            _languages = List.from(newLanguages);
          });
        }
      }
    });

    final user = ref.watch(currentUserProvider);

    const Color kMidnight = Color(0xFF0A0F1C);
    const Color kLime = Color(0xFFDFFF00);

    if (user == null) {
      return const Scaffold(
        backgroundColor: kMidnight,
        body: Center(child: CircularProgressIndicator(color: kLime)),
      );
    }
    final portfolios = ref.watch(portfolioListProvider);

    // Automatically select the default role on first load
    if (_isFirstLoad && portfolios.isNotEmpty) {
      final defaultIdx =
          portfolios.indexWhere((p) => p.id == user.defaultRoleId);
      if (defaultIdx != -1) {
        selectedIndex = defaultIdx;
      }
      _isFirstLoad = false;
    }
    final experiences = ref.watch(experienceListProvider);
    final achievement = ref.watch(achievementListProvider);
    final certification = ref.watch(certificationListProvider);
    final projects = ref.watch(projectListProvider);
    final integrations = ref.watch(integrationListProvider);
    final education = ref.watch(educationListProvider);
    final displayExperiences =
        _showAllExperience ? experiences : experiences.take(2).toList();
    final displayAchievement =
        _showAllAchievement ? achievement : achievement.take(2).toList();
    final displayCertification =
        _showAllCertification ? certification : certification.take(2).toList();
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
      } else if (type == 'certification') {
        return selectedPortfolio.certificationIds.contains(id);
      } else if (type == 'achievement') {
        return selectedPortfolio.achievementIds.contains(id);
      } else if (type == 'education') {
        return selectedPortfolio.educationIds.contains(id);
      } else if (type == 'hiddenSocials') {
        // For socials, it's a blacklist: if it's NOT in hiddenSocials, it's visible (active)
        return !selectedPortfolio.hiddenSocials.contains(id);
      } else if (type == 'activeCustomLinkIds') {
        return selectedPortfolio.activeCustomLinkIds.contains(id);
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

    if (portfolios.isEmpty) {
      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            children: [
              ProfileHeader(user: user),
              const SizedBox(height: 32),
              PortfolioSkeleton(
                centerWidget: _buildAddButton(
                  context,
                  label: 'Create Your First Role',
                  color: kLime,
                  onTap: () => _showAddPortfolioDialog(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      key: UniqueKey(), // Force rebuild to pick up card changes
      onRefresh: () async {
        try {
          await Future.wait<void>(
            [
              ref.read(authProvider.notifier).refreshUser(),
              ref.read(portfolioListProvider.notifier).fetchPortfolios(),
              ref.read(experienceListProvider.notifier).fetchExperiences(),
              ref.read(projectListProvider.notifier).fetchProjects(),
              ref.read(educationListProvider.notifier).fetchEducations(),
              ref.read(achievementListProvider.notifier).fetchAchievements(),
              ref
                  .read(certificationListProvider.notifier)
                  .fetchCertifications(),
            ],
          );

          // Sync integration state with fresh user data
          final currentUser = ref.read(currentUserProvider);
          if (currentUser != null) {
            ref
                .read(integrationListProvider.notifier)
                .syncWithUser(currentUser);
          }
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
              const SizedBox(height: 24),

              // Roles Section
              _SectionHeader(
                title: 'NAVIGATE ROLES',
                icon: Icons.auto_awesome_rounded,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 130,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  itemCount: portfolios.length + 1,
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
                      },
                      onTap: () => setState(() => selectedIndex = index),
                      onEdit: () =>
                          _showAddPortfolioDialog(portfolio: portfolios[index]),
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),

              // Experience Section
              _SectionHeader(
                title: 'EXPERIENCE',
                icon: Icons.work_rounded,
                color: Colors.white,
                action: _buildAddButton(
                  context,
                  label: 'Add New',
                  color: kLime,
                  onTap: () {
                    _showAuroraDialog(
                      context,
                      child: AddExperienceForm(
                          onCancel: () => Navigator.pop(context)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ...displayExperiences.map((exp) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ExperienceCard(
                      experience: exp,
                      isInPortfolio: isItemInPortfolio(exp.id, 'experience'),
                      onVisibilityToggle: () =>
                          toggleItem(exp.id, 'experience'),
                      onTap: () => _showItemDetails(exp),
                    ),
                  )),
              if (experiences.length > 2)
                _buildViewMoreButton(
                  label:
                      _showAllExperience ? "View Less" : "View All Experience",
                  onTap: () =>
                      setState(() => _showAllExperience = !_showAllExperience),
                  isExpanded: _showAllExperience,
                  color: Colors.white70,
                ),
              const SizedBox(height: 30),

              // Projects Section
              _SectionHeader(
                title: 'KEY PROJECTS',
                icon: Icons.rocket_launch_rounded,
                color: Colors.white,
                action: _buildAddButton(
                  context,
                  label: 'Add New',
                  color: kLime,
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
                        onTap: () => _showItemDetails(projects[index]),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),

              // Education Section
              _SectionHeader(
                title: 'EDUCATION',
                icon: Icons.school_rounded,
                color: Colors.white,
                action: _buildAddButton(
                  context,
                  label: 'Add New',
                  color: kLime,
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
                      onVisibilityToggle: () => toggleItem(edu.id, 'education'),
                      onTap: () => _showItemDetails(edu),
                    ),
                  )),
              if (education.length > 2)
                _buildViewMoreButton(
                  label: _showAllEducation ? "View Less" : "View All Education",
                  onTap: () =>
                      setState(() => _showAllEducation = !_showAllEducation),
                  isExpanded: _showAllEducation,
                  color: Colors.white70,
                ),
              const SizedBox(height: 30),

              // Achievements Section
              _SectionHeader(
                title: 'ACHIEVEMENTS',
                icon: Icons.emoji_events_rounded,
                color: Colors.white,
                action: _buildAddButton(
                  context,
                  label: 'Add New',
                  color: kLime,
                  onTap: () {
                    _showAuroraDialog(
                      context,
                      child: AddAchievementForm(
                          onCancel: () => Navigator.pop(context)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ...displayAchievement.map((achievement) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AchievementCard(
                      achievement: achievement,
                      isInPortfolio:
                          isItemInPortfolio(achievement.id, 'achievement'),
                      onVisibilityToggle: () =>
                          toggleItem(achievement.id, 'achievement'),
                      onTap: () => _showItemDetails(achievement),
                    ),
                  )),
              if (achievement.length > 2)
                _buildViewMoreButton(
                  label: _showAllAchievement
                      ? "View Less"
                      : "View All Achievements",
                  onTap: () => setState(
                      () => _showAllAchievement = !_showAllAchievement),
                  isExpanded: _showAllAchievement,
                  color: Colors.white70,
                ),
              const SizedBox(height: 30),

              // Certifications Section
              _SectionHeader(
                title: 'CERTIFICATIONS',
                icon: Icons.workspace_premium_outlined,
                color: Colors.white,
                action: _buildAddButton(
                  context,
                  label: 'Add New',
                  color: kLime,
                  onTap: () {
                    _showAuroraDialog(
                      context,
                      child: AddCertificationForm(
                          onCancel: () => Navigator.pop(context)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ...displayCertification.map((certification) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: CertificationCard(
                      certification: certification,
                      isInPortfolio:
                          isItemInPortfolio(certification.id, 'certification'),
                      onVisibilityToggle: () =>
                          toggleItem(certification.id, 'certification'),
                      onTap: () => _showItemDetails(certification),
                    ),
                  )),
              if (certification.length > 2)
                _buildViewMoreButton(
                  label: _showAllCertification
                      ? "View Less"
                      : "View All Achievements",
                  onTap: () => setState(
                      () => _showAllCertification = !_showAllCertification),
                  isExpanded: _showAllCertification,
                  color: Colors.white70,
                ),
              const SizedBox(height: 20),

              // Location Section
              AuroraSection(
                title: 'Location',
                icon: Icons.location_on_rounded,
                child: Row(
                  children: [
                    Expanded(
                      child: AuroraTextField(
                        label: '',
                        hint: 'City, Country',
                        controller: _locationController,
                        icon: Icons.place_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _updateLocation,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFFF00).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFDFFF00).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'Update',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFDFFF00),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

// Languages Section
              const SizedBox(height: 30),
              AuroraSection(
                title: 'Languages',
                icon: Icons.language_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Add new language input
                    Row(
                      children: [
                        Expanded(
                          child: AuroraTextField(
                            label: '',
                            hint: 'Add a language...',
                            controller: _languageController,
                            icon: Icons.add_rounded,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _addLanguage,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDFFF00).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      const Color(0xFFDFFF00).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Add',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFDFFF00),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Display existing languages
                    if (_languages.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _languages
                            .map((language) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDFFF00)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFDFFF00)
                                          .withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        language,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () => _removeLanguage(language),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 16,
                                          color: Colors.white.withOpacity(0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: Column(
                  children: [
                    Text(
                      'CONNECTED APPS',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white38,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Wrap this section in Consumer to watch user changes
                    Consumer(
                      builder: (context, ref, child) {
                        final currentUser = ref.watch(currentUserProvider);

                        return Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 24,
                          runSpacing: 16,
                          children: [
                            ...integrations.map((integration) {
                              final providerId = integration.id.toLowerCase();

                              // Get the full URL from socialLinks
                              String? fullUrl;
                              if (currentUser?.socialLinks != null) {
                                final linksMap =
                                    currentUser!.socialLinks!.toJson();
                                fullUrl = linksMap[providerId] as String?;

                                // Clean up the URL if it exists
                                if (fullUrl != null && fullUrl.isNotEmpty) {
                                  fullUrl = fullUrl.trim();
                                }
                              }

                              // Determine if this integration is live
                              final bool isConnected = integration.status ==
                                      IntegrationStatus.connected ||
                                  (fullUrl != null && fullUrl.isNotEmpty);

                              return IntegrationIcon(
                                name: integration.name,
                                isLive: isConnected,
                                displayId:
                                    fullUrl, // Pass full URL as displayId
                                customUrl:
                                    null, // Don't use customUrl for regular integrations
                                isInPortfolio: isItemInPortfolio(
                                    providerId, 'hiddenSocials'),
                                onVisibilityToggle: isConnected
                                    ? () =>
                                        toggleItem(providerId, 'hiddenSocials')
                                    : null,
                              );
                            }),

                            // Display custom links from user.customLinks
                            if (currentUser?.customLinks != null)
                              ...currentUser!.customLinks!
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final customLink = entry.value;
                                // Assuming we use name or index as ID if real ID is missing
                                final linkId = customLink.name;

                                return IntegrationIcon(
                                  name: customLink.name,
                                  isLive: true,
                                  displayId: null,
                                  customUrl: customLink.url,
                                  isInPortfolio: isItemInPortfolio(
                                      linkId, 'activeCustomLinkIds'),
                                  onVisibilityToggle: () =>
                                      toggleItem(linkId, 'activeCustomLinkIds'),
                                );
                              }),

                            // Add Custom Link Button
                            _buildAddCustomLinkButton(),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddCustomLinkButton() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const AddCustomLinkBottomSheet(),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.background.withOpacity(0.15),
              border: Border.all(
                color: const Color(0xFFDFFF00).withOpacity(0.5),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.add_rounded,
              size: 28,
              color: Color(0xFFDFFF00),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddPortfolioButton() {
    return GestureDetector(
      onTap: _showAddPortfolioDialog,
      child: DottedBorder(
        options: const RoundedRectDottedBorderOptions(
          radius: Radius.circular(24),
          color: Colors.white30,
          strokeWidth: 1.5,
          dashPattern: [6, 4],
        ),
        child: Container(
          width: 110,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.02),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add_rounded,
                    color: Colors.white60, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                'ADD ROLE',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white60,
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
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: color,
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

          if (descController.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Summary is required')),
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
                description: descController.text.trim(),
              );
              await notifier.updatePortfolio(updated);
            } else {
              await notifier.addPortfolio(
                nameController.text.trim(),
                description: descController.text.trim(),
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
            label: 'Summary *',
            hint: 'Briefly describe this professional role',
            controller: descController,
            maxLines: 3,
            icon: Icons.notes_rounded,
            inputFormatters: [
              WordLimitFormatter(50),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context,
      {required String label,
      required VoidCallback onTap,
      required Color color}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, color: color, size: 18),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuroraSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const AuroraSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(
              title.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? action;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.icon,
    this.action,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
        const Spacer(),
        if (action != null) action!,
      ],
    );
  }
}
