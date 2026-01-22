import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/organization_model.dart';
import '../../providers/organization_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'organization_profile_screen.dart';
import '../../services/organization_service.dart';
import '../../widgets/posts/add_post_dialog.dart';
import '../../models/post_model.dart';
import '../../providers/posts_provider.dart';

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
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Error: $err'))),
    );
  }

  Widget _buildScaffold(OrganizationModel org, bool isAdmin) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 0,
              floating: true,
              pinned: true,
              backgroundColor: Colors.white,
              elevation: innerBoxIsScrolled ? 2 : 0,
              leading: IconButton(
                icon:
                    const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
              title: innerBoxIsScrolled
                  ? Text(org.name, style: AppTextStyles.h3)
                  : null,
              centerTitle: true,
            ),
            SliverToBoxAdapter(
              child: _buildHeader(org, isAdmin),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.primary,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorSize: TabBarIndicatorSize.label,
                  tabs: const [
                    Tab(text: 'Posts'),
                    Tab(text: 'Members'),
                    Tab(text: 'About'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildPostsTab(org, isAdmin),
            _buildMembersTab(org),
            _buildAboutTab(org),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(OrganizationModel org, bool isAdmin) {
    final followStatusAsync = ref.watch(orgFollowStatusProvider(org.id));
    final isFollowing = followStatusAsync.value?['isFollowing'] ?? false;
    final isFollowLoading = followStatusAsync.isLoading;

    return Column(
      children: [
        const SizedBox(height: 32),
        // Circle Logo
        Center(
          child: Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipOval(
              child: org.logo != null && org.logo!.isNotEmpty
                  ? Image.network(org.logo!, fit: BoxFit.cover)
                  : Container(
                      color: AppColors.background,
                      child: const Icon(Icons.business,
                          size: 60, color: AppColors.primary),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Name
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            org.name,
            style: AppTextStyles.h1.copyWith(
                fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.5),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        // Type | Followers
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              org.type.toLowerCase(),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Text('|',
                style: TextStyle(
                    color: AppColors.divider, fontWeight: FontWeight.w300)),
            const SizedBox(width: 8),
            Text(
              '${org.followersCount} Followers',
              style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Manage or Follow button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: isAdmin
                ? ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  OrganizationProfileScreen(orgId: org.id)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.Green, // Vibrant Green #00E676
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28)),
                      elevation: 4,
                      shadowColor: AppColors.Green.withValues(alpha: 0.4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.settings_outlined,
                            color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Text('Manage Page',
                            style: AppTextStyles.button
                                .copyWith(color: Colors.white, fontSize: 16)),
                      ],
                    ),
                  )
                : OutlinedButton(
                    onPressed: isFollowLoading
                        ? null
                        : () async {
                            try {
                              await OrganizationService().toggleFollow(org.id);
                              ref.invalidate(orgFollowStatusProvider(org.id));
                              // Also reload org to update follower count if backend updates it
                              ref.invalidate(organizationByIdProvider(org.id));
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          },
                    style: OutlinedButton.styleFrom(
                      backgroundColor:
                          isFollowing ? AppColors.primary : Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28)),
                      side:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    child: isFollowLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(isFollowing ? 'Following' : 'Follow',
                            style: AppTextStyles.button.copyWith(
                                color: isFollowing
                                    ? Colors.white
                                    : AppColors.primary,
                                fontSize: 16)),
                  ),
          ),
        ),
        const SizedBox(height: 40),
        // Description
        if (org.description != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              org.description!,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary.withValues(alpha: 0.8),
                height: 1.6,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 32),
        // Website Link
        if (org.website != null && org.website!.isNotEmpty)
          InkWell(
            onTap: () {},
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.public,
                    size: 20, color: AppColors.textSecondary),
                const SizedBox(width: 10),
                Text(
                  org.website!
                      .replaceAll('https://', '')
                      .replaceAll('http://', '')
                      .replaceAll('www.', ''),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primary.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildPostsTab(OrganizationModel org, bool isAdmin) {
    final postsAsync = ref.watch(orgPostsProvider(org.slug));

    return RefreshIndicator(
      onRefresh: () async => ref.refresh(orgPostsProvider(org.slug)),
      child: postsAsync.when(
        data: (posts) {
          return CustomScrollView(
            slivers: [
              if (isAdmin)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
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
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.1),
                              child: const Icon(Icons.add_photo_alternate,
                                  size: 18, color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Write something for ${org.name}...',
                              style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.7)),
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
                        Icon(Icons.post_add,
                            size: 64,
                            color: Colors.grey.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text('No posts yet', style: AppTextStyles.h3),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return _PublicPostCard(org: org, post: posts[index]);
                    },
                    childCount: posts.length,
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildMembersTab(OrganizationModel org) {
    final membersAsync = ref.watch(organizationMembersProvider(org.id));

    return membersAsync.when(
      data: (members) {
        if (members.isEmpty) {
          return const Center(child: Text('No members found'));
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: member.user?.avatarUrl != null
                        ? NetworkImage(member.user!.avatarUrl!)
                        : null,
                    child: member.user?.avatarUrl == null
                        ? Text(member.user?.name[0].toUpperCase() ?? 'U')
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.user?.name ?? 'Unknown User',
                          style: AppTextStyles.bodyLarge
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          member.role.toUpperCase(),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildAboutTab(OrganizationModel org) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _buildInfoTile(Icons.info_outline, 'About',
            org.description ?? 'No description provided.'),
        _buildInfoTile(
            Icons.location_on_outlined, 'Location', org.location ?? 'Global'),
        _buildInfoTile(Icons.business_center_outlined, 'Industry',
            org.industry ?? 'Not specified'),
        _buildInfoTile(Icons.email_outlined, 'Contact',
            org.email ?? 'contact@${org.slug}.com'),
        if (org.tagline != null)
          _buildInfoTile(Icons.bookmark_border, 'Tagline', org.tagline!),
        const SizedBox(height: 24),
        Text('Organization Details', style: AppTextStyles.h3),
        const SizedBox(height: 16),
        _buildDetailRow('Founded', '2023'), // Placeholder date
        _buildDetailRow('Size', '10-50 employees'), // Placeholder size
        _buildDetailRow('Type', org.type.toUpperCase()),
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(value, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          Text(value,
              style: AppTextStyles.bodyMedium
                  .copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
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
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                  radius: 18,
                  backgroundImage: org.logo != null && org.logo!.isNotEmpty
                      ? NetworkImage(org.logo!)
                      : null,
                  child: org.logo == null || org.logo!.isEmpty
                      ? const Icon(Icons.business,
                          size: 18, color: AppColors.primary)
                      : null),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(org.name,
                      style: AppTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.bold)),
                  Text(post.createdAt.toString().split(' ')[0],
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(post.content, style: AppTextStyles.bodyMedium),
          if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                post.imageUrl!,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.thumb_up_alt_outlined,
                  size: 18, color: AppColors.iconGray),
              const SizedBox(width: 6),
              Text(post.likes.toString(), style: AppTextStyles.caption),
              const SizedBox(width: 16),
              Icon(Icons.chat_bubble_outline,
                  size: 18, color: AppColors.iconGray),
              const SizedBox(width: 6),
              Text(post.comments.toString(), style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
