import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dummy_data.dart';
import '../models/organization_model.dart';
import '../models/verification_request_model.dart';
import '../providers/organization_provider.dart';
import '../providers/verification_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import 'my_portfolio_screen.dart';
import 'search_screen.dart';
import 'verification_screen.dart';
import 'verification_detail_screen.dart';
import 'public_org_profile_screen.dart';
import '../services/organization_service.dart';
import '../widgets/custom_app_bar.dart';

class OrganizationProfileScreen extends ConsumerStatefulWidget {
  final String? orgId;
  const OrganizationProfileScreen({this.orgId});

  @override
  ConsumerState<OrganizationProfileScreen> createState() =>
      _OrganizationProfileScreenState();
}

class _OrganizationProfileScreenState
    extends ConsumerState<OrganizationProfileScreen> {
  final int _currentIndex = 4; // Organization tab selected in bottom nav

  @override
  Widget build(BuildContext context) {
    if (widget.orgId != null) {
      final orgAsync = ref.watch(organizationByIdProvider(widget.orgId!));
      return orgAsync.when(
        data: (org) => _buildProfile(org),
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (err, stack) =>
            Scaffold(body: Center(child: Text('Error: $err'))),
      );
    }

    // Fallback if no orgId
    return const Scaffold(body: Center(child: Text('Organization not found')));
  }

  Widget _buildProfile(OrganizationModel org) {
    final role = ref.watch(userRoleInOrgProvider(org.id));
    final isAdmin = role == 'admin' || role == 'super_admin';
    final tabCount = isAdmin ? 5 : 4;

    return DefaultTabController(
      key: ValueKey('org_tabs_${org.id}_$tabCount'),
      length: tabCount,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(
          title: org.name,
          showBackButton: true,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PublicOrgProfileScreen(orgId: org.id),
                  ),
                );
              },
              child: const Text('PUBLIC VIEW',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Header (Website Style) - keeping it for now as it contains logo and other info
              _buildDashboardHeader(org),

              // Tab Bar
              Container(
                color: Colors.white,
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  labelStyle: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: [
                    const Tab(text: 'POSTS'),
                    const Tab(text: 'MEMBERS'),
                    const Tab(text: 'PROJECTS'),
                    const Tab(text: 'VERIFICATIONS'),
                    if (isAdmin) const Tab(text: 'SETTINGS'),
                  ],
                ),
              ),

              // Tab Content
              Expanded(
                child: TabBarView(
                  children: [
                    _buildPostsTab(org),
                    _buildMembersTab(org.id),
                    _buildProjectsTab(),
                    _buildVerificationsTab(org.id),
                    if (isAdmin) _buildSettingsTab(org),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == _currentIndex) return;
            switch (index) {
              case 0:
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MyPortfolioScreen()));
                break;
              case 1:
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()));
                break;
              case 2:
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const VerificationScreen()));
                break;
              case 3:
                // Navigate to normal profile
                Navigator.popUntil(context, (route) => route.isFirst);
                break;
              case 4:
                // Already here
                break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildDashboardHeader(OrganizationModel org) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
            ),
            child: org.logo != null && org.logo!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(org.logo!, fit: BoxFit.cover),
                  )
                : const Icon(Icons.business,
                    color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 16),

          // Title & Slug & Role
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  org.name,
                  style: AppTextStyles.h2.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '@${org.slug}',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'SUPER ADMIN',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Public View Button
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PublicOrgProfileScreen(orgId: org.id),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              side: const BorderSide(color: AppColors.divider),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Row(
              children: [
                Text('Public View',
                    style: AppTextStyles.bodySmall
                        .copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                const Icon(Icons.open_in_new, size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsTab(OrganizationModel org) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: OrganizationDummyData.posts.length,
      itemBuilder: (context, index) {
        final post = OrganizationDummyData.posts[index];
        return _PostCard(org: org, post: post);
      },
    );
  }

  Widget _buildMembersTab(String orgId) {
    final membersAsync = ref.watch(organizationMembersProvider(orgId));

    return membersAsync.when(
      data: (members) {
        final superAdmins =
            members.where((m) => m.role == 'super_admin').toList();
        final admins = members.where((m) => m.role == 'admin').toList();
        final verifiers = members.where((m) => m.role == 'verifier').toList();

        final allAdmins = [...superAdmins, ...admins];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (allAdmins.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Administrators', style: AppTextStyles.h3),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Manage',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: allAdmins.length,
                  itemBuilder: (context, index) {
                    final member = allAdmins[index];
                    final user = member.user;
                    if (user == null) return const SizedBox.shrink();

                    return Container(
                      width: 90,
                      margin: const EdgeInsets.only(right: 12),
                      child: Column(
                        children: [
                          _CircularAvatar(
                            imageUrl: user.avatarUrl,
                            borderColor: member.role == 'super_admin'
                                ? AppColors.primary
                                : Colors.transparent,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            user.name,
                            style: AppTextStyles.caption
                                .copyWith(fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            member.role == 'super_admin'
                                ? 'Super Admin'
                                : 'Admin',
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 9,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Verifiers', style: AppTextStyles.h3),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppColors.primary),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (verifiers.isEmpty)
              const _EmptyStatePlaceholder(
                icon: Icons.verified_user_outlined,
                text: 'No verifiers added yet',
              )
            else
              ...verifiers.map((member) {
                final user = member.user;
                if (user == null) return const SizedBox.shrink();
                return _VerifierTile(user: user, role: member.role);
              }),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildProjectsTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Active Projects', style: AppTextStyles.h3),
            IconButton(
              icon: const Icon(Icons.arrow_forward, color: AppColors.primary),
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...OrganizationDummyData.activeProjects.map((project) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (project.imageUrl != null)
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(project.imageUrl!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              project.title,
                              style: AppTextStyles.h3,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              project.status,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        project.description,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ...project.contributorAvatars.take(2).map((avatar) {
                            return Container(
                              margin: const EdgeInsets.only(right: 4),
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                                image: DecorationImage(
                                  image: NetworkImage(avatar),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          }),
                          if (project.additionalContributors > 0)
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.background,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '+${project.additionalContributors}',
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Text(
                            'contributors',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildVerificationsTab(String orgId) {
    final requestsAsync = ref.watch(orgVerificationRequestsProvider(orgId));

    return requestsAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(
            child: _EmptyStatePlaceholder(
              icon: Icons.fact_check_outlined,
              text: 'No verification requests pending',
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return _OrgVerificationCard(
              request: request,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VerificationDetailScreen(
                      request: request,
                      isOrgView: true,
                    ),
                  ),
                );
                // Refresh queue after returning
                ref.invalidate(orgVerificationRequestsProvider(orgId));
              },
              onApprove: () async {
                await ref
                    .read(verificationProvider.notifier)
                    .approveRequest(request.id);
                ref.invalidate(orgVerificationRequestsProvider(orgId));
              },
              onDeny: () async {
                await ref
                    .read(verificationProvider.notifier)
                    .denyRequest(request.id);
                ref.invalidate(orgVerificationRequestsProvider(orgId));
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildSettingsTab(OrganizationModel org) {
    return _SettingsTabContent(org: org);
  }
}

class _SettingsTabContent extends ConsumerStatefulWidget {
  final OrganizationModel org;
  const _SettingsTabContent({required this.org});

  @override
  ConsumerState<_SettingsTabContent> createState() =>
      _SettingsTabContentState();
}

class _SettingsTabContentState extends ConsumerState<_SettingsTabContent> {
  late TextEditingController _nameController;
  late TextEditingController _slugController;
  late TextEditingController _websiteController;
  late TextEditingController _taglineController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.org.name);
    _slugController = TextEditingController(text: widget.org.slug);
    _websiteController = TextEditingController(text: widget.org.website);
    _taglineController = TextEditingController(text: widget.org.tagline);
    _descriptionController =
        TextEditingController(text: widget.org.description);
    _locationController = TextEditingController(text: widget.org.location);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _websiteController.dispose();
    _taglineController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);
    try {
      await OrganizationService().updateOrganization(
        widget.org.id,
        {
          'name': _nameController.text,
          'slug': _slugController.text,
          'website': _websiteController.text,
          'tagline': _taglineController.text,
          'description': _descriptionController.text,
          'location': _locationController.text,
        },
      );

      // Refresh the organization data in the provider
      ref.invalidate(organizationByIdProvider(widget.org.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Organization updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildTextField('Organization Name', _nameController),
        _buildTextField('Slug (@username)', _slugController),
        _buildTextField('Website', _websiteController),
        _buildTextField('Tagline', _taglineController),
        _buildTextField('Description', _descriptionController, maxLines: 5),
        _buildTextField('Location', _locationController),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : Text('Save Changes', style: AppTextStyles.button),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _CircularAvatar extends StatelessWidget {
  final String? imageUrl;
  final Color borderColor;

  const _CircularAvatar({
    this.imageUrl,
    this.borderColor = Colors.transparent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
        color: AppColors.background,
      ),
      child: ClipOval(
        child: (imageUrl != null && imageUrl!.startsWith('http'))
            ? Image.network(imageUrl!, fit: BoxFit.cover)
            : const Icon(Icons.person, color: AppColors.primary),
      ),
    );
  }
}

class _VerifierTile extends StatelessWidget {
  final dynamic user;
  final String role;

  const _VerifierTile({required this.user, required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage:
                (user.avatarUrl != null && user.avatarUrl!.startsWith('http'))
                    ? NetworkImage(user.avatarUrl!)
                    : null,
            child:
                (user.avatarUrl == null || !user.avatarUrl!.startsWith('http'))
                    ? const Icon(Icons.person)
                    : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600)),
                Text(user.email,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              role.toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrgVerificationCard extends StatelessWidget {
  final VerificationRequestModel request;
  final VoidCallback onTap;
  final VoidCallback onApprove;
  final VoidCallback onDeny;

  const _OrgVerificationCard({
    required this.request,
    required this.onTap,
    required this.onApprove,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: request.requesterAvatar != null
                      ? NetworkImage(request.requesterAvatar!)
                      : null,
                  child: request.requesterAvatar == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.requesterName ?? 'Unknown',
                        style: AppTextStyles.bodyMedium
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        request.getTimeAgo(),
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    request.itemType.toString().split('.').last.toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.message,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      size: 16, color: AppColors.iconGray),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text('Approve', style: AppTextStyles.button),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDeny,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(
                      'Deny',
                      style: AppTextStyles.button
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStatePlaceholder extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EmptyStatePlaceholder({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 48, color: AppColors.iconGray.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            text,
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final OrganizationModel org;
  final OrgPost post;

  const _PostCard({required this.org, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.background,
                  backgroundImage: org.logo != null && org.logo!.isNotEmpty
                      ? NetworkImage(org.logo!)
                      : null,
                  child: org.logo == null || org.logo!.isEmpty
                      ? const Icon(Icons.business,
                          size: 18, color: AppColors.primary)
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(org.name,
                        style: AppTextStyles.bodyMedium
                            .copyWith(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Text(
                          '${post.timeAgo} • ',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const Icon(Icons.public,
                            size: 12, color: AppColors.iconGray),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Post Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(post.content, style: AppTextStyles.bodyMedium),
          ),

          // Post Image
          if (post.imageUrl != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  post.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),

          // Post Footer (Engagement)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                _EngagementItem(
                    icon: Icons.thumb_up_alt_outlined, count: post.likes),
                const SizedBox(width: 16),
                _EngagementItem(
                    icon: Icons.chat_bubble_outline, count: post.comments),
                const Spacer(),
                const Icon(Icons.share_outlined,
                    size: 20, color: AppColors.iconGray),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
        ],
      ),
    );
  }
}

class _EngagementItem extends StatelessWidget {
  final IconData icon;
  final String count;

  const _EngagementItem({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.iconGray),
        const SizedBox(width: 4),
        Text(
          count,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
