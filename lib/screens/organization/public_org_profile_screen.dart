import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/organization_model.dart';
import '../../providers/organization_provider.dart';
import '../../utils/colors.dart';
import 'organization_profile_screen.dart';
import '../../services/organization_service.dart';
import '../../widgets/posts/add_post_dialog.dart';
import '../../models/post_model.dart';
import '../../providers/posts_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/qr_modal.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PublicOrgProfileScreen extends ConsumerStatefulWidget {
  final String orgId;
  const PublicOrgProfileScreen({super.key, required this.orgId});

  @override
  ConsumerState<PublicOrgProfileScreen> createState() =>
      _PublicOrgProfileScreenState();
}

class _PublicOrgProfileScreenState extends ConsumerState<PublicOrgProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orgAsync = ref.watch(organizationByIdProvider(widget.orgId));
    final role = ref.watch(userRoleInOrgProvider(widget.orgId));
    final isAdmin =
        role == 'admin' || role == 'super_admin' || role == 'verifier';

    return orgAsync.when(
      data: (org) => _buildScaffold(org, isAdmin),
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.Green),
        ),
      ),
      error: (err, stack) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text('Error: $err', style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScaffold(OrganizationModel org, bool isAdmin) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 280,
              floating: false,
              pinned: true,
              stretch: true,
              backgroundColor: AppColors.background,
              leading: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.qr_code_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () {
                      showDialog(
                        context: context,
                        barrierColor: Colors.black.withOpacity(0.8),
                        builder: (context) => QRModal(
                          profileLink: 'https://omnimise.com/org/${org.slug}',
                          name: org.name,
                          subtitle: org.type.toUpperCase(),
                          avatarUrl: org.logo,
                          isOrganization: true,
                        ),
                      );
                    },
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [
                  StretchMode.zoomBackground,
                  StretchMode.blurBackground,
                ],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Banner Image / Gradient
                    Container(
                      decoration: const BoxDecoration(
                        color: AppColors.holoGradient,
                      ),
                    ),
                    // Glassy Overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppColors.background.withOpacity(0.8),
                            AppColors.background,
                          ],
                        ),
                      ),
                    ),
                    // Org Info in Banner
                    Positioned(
                      bottom: 30,
                      left: 20,
                      right: 20,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Logo in Banner
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColors.background, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: org.logo != null && org.logo!.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: org.logo!,
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) =>
                                          Container(
                                        color: AppColors.textPrimary,
                                        child: const Icon(Icons.business,
                                            size: 50, color: Colors.black),
                                      ),
                                      placeholder: (context, url) =>
                                          Container(color: Colors.white10),
                                    )
                                  : Container(
                                      color: AppColors.textPrimary,
                                      child: const Icon(Icons.business,
                                          size: 50, color: Colors.black),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  org.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.Green.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: AppColors.Green.withOpacity(
                                                0.5)),
                                      ),
                                      child: Text(
                                        org.type.toUpperCase(),
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.Green,
                                        ),
                                      ),
                                    ),
                                    if (org.kycStatus == 'approved') ...[
                                      const SizedBox(width: 8),
                                      const Icon(Icons.verified,
                                          color: AppColors.Green, size: 16),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _buildActionSection(org, isAdmin),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                Container(
                  color: AppColors.background,
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: AppColors.Green,
                    indicatorSize: TabBarIndicatorSize.label,
                    indicatorWeight: 3,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white.withOpacity(0.5),
                    labelStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.bold, fontSize: 14),
                    tabs: const [
                      Tab(text: 'POSTS'),
                      Tab(text: 'MEMBERS'),
                      Tab(text: 'ABOUT'),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: Container(
          color: AppColors.background,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPostsTab(org, isAdmin),
              _buildMembersTab(org),
              _buildAboutTab(org),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionSection(OrganizationModel org, bool isAdmin) {
    final followStatusAsync = ref.watch(orgFollowStatusProvider(org.id));
    final isFollowing = followStatusAsync.value?['isFollowing'] ?? false;
    final isFollowLoading = followStatusAsync.isLoading;
    final postsAsync = ref.watch(orgPostsProvider(org.slug));
    final membersAsync = ref.watch(organizationMembersProvider(org.id));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: isAdmin
                    ? _buildPremiumButton(
                        label: 'MANAGE PAGE',
                        icon: Icons.settings_outlined,
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => OrganizationProfileScreen(
                                      orgId: org.id)));
                        },
                        gradient: AppColors.neonGradient,
                      )
                    : _buildPremiumButton(
                        label: isFollowing ? 'FOLLOWING' : 'FOLLOW',
                        icon: isFollowing
                            ? Icons.check_circle_outline
                            : Icons.add_circle_outline,
                        onPressed: isFollowLoading
                            ? () {}
                            : () async {
                                try {
                                  await OrganizationService()
                                      .toggleFollow(org.id);
                                  ref.invalidate(
                                      orgFollowStatusProvider(org.id));
                                  ref.invalidate(
                                      organizationByIdProvider(org.id));
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Error: $e')),
                                  );
                                }
                              },
                        gradient: isFollowing ? null : AppColors.neonGradient,
                        isLoading: isFollowLoading,
                        isOutlined: isFollowing,
                      ),
              ),
              // const SizedBox(width: 12),
              // _buildIconAction(Icons.mail_outline_rounded, () {}),
            ],
          ),
          // const SizedBox(height: 24),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceAround,
          //   children: [
          //     _buildStatItem('${org.followersCount}', 'FOLLOWERS'),
          //     _buildStatDivider(),
          //    // _buildStatItem('${org.postsCount}', 'POSTS'),
          //    // _buildStatItem('12', 'POSTS'), // Placeholder
          //     _buildStatDivider(),
          //     _buildStatItem('${org.membersCount}', 'MEMBERS'),
          //    // _buildStatItem('45', 'MEMBERS'), // Placeholder
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildPremiumButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    List<Color>? gradient,
    bool isLoading = false,
    bool isOutlined = false,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.black, // ✅ black background
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white, // ✅ white border
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: Colors.white, size: 20), // ✅ white
                      const SizedBox(width: 10),
                      Text(
                        label,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white, // ✅ white text
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconAction(IconData icon, VoidCallback onTap) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: Colors.white.withOpacity(0.5),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 24,
      width: 1,
      color: Colors.white.withOpacity(0.1),
    );
  }

  Widget _buildPostsTab(OrganizationModel org, bool isAdmin) {
    final postsAsync = ref.watch(orgPostsProvider(org.slug));

    return RefreshIndicator(
      onRefresh: () async => ref.refresh(orgPostsProvider(org.slug)),
      backgroundColor: AppColors.background,
      color: AppColors.Green,
      child: postsAsync.when(
        data: (posts) {
          return CustomScrollView(
            slivers: [
              if (isAdmin)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: InkWell(
                      onTap: () async {
                        final result = await showDialog<bool>(
                          context: context,
                          builder: (context) => AddPostDialog(orgId: org.id),
                        );
                        if (result == true) {
                          ref.invalidate(orgPostsProvider(org.slug));
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.Green.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                  Icons.add_photo_alternate_rounded,
                                  size: 20,
                                  color: AppColors.Green),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Share an update for ${org.name}',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (posts.isEmpty && !isAdmin)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome,
                            size: 64, color: Colors.white.withOpacity(0.1)),
                        const SizedBox(height: 16),
                        Text(
                          'No updates yet',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(top: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return _PublicPostCard(org: org, post: posts[index]);
                      },
                      childCount: posts.length,
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.Green)),
        error: (err, stack) => Center(
          child:
              Text('Error: $err', style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildMembersTab(OrganizationModel org) {
    final membersAsync = ref.watch(organizationMembersProvider(org.id));

    return membersAsync.when(
      data: (members) {
        if (members.isEmpty) {
          return Center(
            child: Text('No members found',
                style: TextStyle(color: Colors.white.withOpacity(0.5))),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: members.length,
          itemBuilder: (context, index) {
            final member = members[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.Green.withOpacity(0.3), width: 2),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: CircleAvatar(
                      backgroundColor: AppColors.background,
                      backgroundImage: member.user?.avatarUrl != null
                          ? CachedNetworkImageProvider(member.user!.avatarUrl!)
                          : null,
                      child: member.user?.avatarUrl == null
                          ? Text(
                              member.user?.name[0].toUpperCase() ?? 'U',
                              style: const TextStyle(color: Colors.white),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.user?.name ?? 'Unknown User',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          member.role.toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: AppColors.Green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      color: Colors.white.withOpacity(0.2)),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.Green)),
      error: (err, stack) => Center(
        child: Text('Error: $err', style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildAboutTab(OrganizationModel org) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (org.description != null) ...[
          Text(
            'DESCRIPTION',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.Green,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            org.description!,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: Colors.white.withOpacity(0.7),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 32),
        ],
        _buildInfoGrid(org),
        const SizedBox(height: 32),
        // Text(
        //   'ORGANIZATION DETAILS',
        //   style: GoogleFonts.inter(
        //     fontSize: 12,
        //     fontWeight: FontWeight.bold,
        //     color: AppColors.Green,
        //   ),
        // ),
        // const SizedBox(height: 16),
        // // _buildDetailCard(org),
      ],
    );
  }

  Widget _buildInfoGrid(OrganizationModel org) {
    // Create a list of info items that have valid data
    final List<Widget> infoItems = [];

    // Add location only if it exists and is not empty
    if (org.location != null && org.location!.isNotEmpty) {
      infoItems.add(_buildInfoItem(
          Icons.location_on_outlined, 'LOCATION', org.location!));
    }

    // Add industry only if it exists and is not empty
    if (org.industry != null && org.industry!.isNotEmpty) {
      infoItems.add(_buildInfoItem(
          Icons.business_center_outlined, 'INDUSTRY', org.industry!));
    }
    // Add contact only if it exists and is not "Hidden"
    if (org.email != null && org.email!.isNotEmpty) {
      infoItems
          .add(_buildInfoItem(Icons.email_outlined, 'CONTACT', org.email!));
    }

    // Add website only if it exists and is not empty
    if (org.website != null && org.website!.isNotEmpty) {
      infoItems.add(_buildInfoItem(
        Icons.public_outlined,
        'WEBSITE',
        'Available',
        onTap: () async {
          final uri = Uri.parse(org.website!);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          }
        },
      ));
    }

    // If no info items, return empty container
    if (infoItems.isEmpty) {
      return const SizedBox.shrink();
    }

    // Return grid with only the valid items
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 2.5,
      children: infoItems,
    );
  }

  // Widget _buildInfoGrid(OrganizationModel org) {
  //   return GridView.count(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     crossAxisCount: 2,
  //     mainAxisSpacing: 16,
  //     crossAxisSpacing: 16,
  //     childAspectRatio: 2.5,
  //     children: [
  //       _buildInfoItem(
  //           Icons.location_on_outlined, 'LOCATION', org.location ?? 'Global'),
  //       _buildInfoItem(Icons.business_center_outlined, 'INDUSTRY',
  //           org.industry ?? 'General'),
  //       _buildInfoItem(Icons.email_outlined, 'CONTACT', org.email ?? 'Hidden'),
  //       _buildInfoItem(
  //         Icons.public_outlined,
  //         'WEBSITE',
  //         org.website != null ? 'Available' : 'None',
  //         onTap: org.website != null
  //             ? () async {
  //                 final uri = Uri.parse(org.website!);
  //                 if (await canLaunchUrl(uri)) {
  //                   await launchUrl(uri);
  //                 }
  //               }
  //             : null,
  //       ),
  //     ],
  //   );
  // }

  Widget _buildInfoItem(IconData icon, String label, String value,
      {VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.Green, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.inter(
                          fontSize: 8, color: Colors.white.withOpacity(0.4)),
                    ),
                    Text(
                      value,
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          color: onTap != null ? AppColors.Green : Colors.white,
                          fontWeight: onTap != null
                              ? FontWeight.bold
                              : FontWeight.normal),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(OrganizationModel org) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          _buildDetailRow('Founded', '2023'), // Placeholder
          const Divider(color: Colors.white10, height: 24),
          _buildDetailRow('Org Size', '10-50'),
          const Divider(color: Colors.white10, height: 24),
          _buildDetailRow('Type', org.type.toUpperCase()),
          const Divider(color: Colors.white10, height: 24),
          // _buildDetailRow(
          //     'Status', org.kycStatus == 'approved' ? 'Verified' : 'Standard'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(color: Colors.white.withOpacity(0.5))),
        Text(value,
            style: GoogleFonts.inter(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _PublicPostCard extends StatelessWidget {
  final OrganizationModel org;
  final PostModel post;

  const _PublicPostCard({required this.org, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.Green.withOpacity(0.3)),
                  ),
                  child: ClipOval(
                    child: org.logo != null && org.logo!.isNotEmpty
                        ? Image.network(org.logo!, fit: BoxFit.cover)
                        : const Icon(Icons.business,
                            color: AppColors.Green, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        org.name,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Posted 2 hours ago', // Placeholder
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.more_horiz,
                      color: Colors.white.withOpacity(0.3)),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                post.content,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
            Container(
              height: 250,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: NetworkImage(post.imageUrl!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 12),
          // Padding(
          //   padding: const EdgeInsets.all(16),
          //   child: Row(
          //     children: [
          //       _buildPostAction(
          //           Icons.favorite_border_rounded, '${post.likes}'),
          //       const SizedBox(width: 24),
          //       _buildPostAction(
          //           Icons.chat_bubble_outline_rounded, '${post.comments}'),
          //       const Spacer(),
          //       Icon(Icons.bookmark_border_rounded,
          //           color: Colors.white.withOpacity(0.3)),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildPostAction(IconData icon, String count) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.4), size: 20),
        const SizedBox(width: 6),
        Text(
          count,
          style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.4), fontSize: 13),
        ),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._child);

  final Widget _child;

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return _child;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
