import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../providers/followers_provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../portfolio/public_portfolio_screen.dart';
import '../organization/public_org_profile_screen.dart';

class NetworkScreen extends ConsumerStatefulWidget {
  const NetworkScreen({super.key});

  @override
  ConsumerState<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends ConsumerState<NetworkScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final followers = ref.watch(followersListProvider(user.id));
    final following = ref.watch(followingListProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: const CustomAppBar(
        title: 'NETWORK',
        showBackButton: false,
        showDrawer: true,
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              indicatorColor: AppColors.accent,
              labelColor: AppColors.accent,
              unselectedLabelColor: Colors.grey[400],
              tabs: [
                Tab(
                  child: followers.when(
                    data: (data) => Text('Followers (${data.length})'),
                    loading: () => const Text('Followers'),
                    error: (_, __) => const Text('Followers'),
                  ),
                ),
                Tab(
                  child: following.when(
                    data: (data) => Text('Following (${data.length})'),
                    loading: () => const Text('Following'),
                    error: (_, __) => const Text('Following'),
                  ),
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildUserList(ref, followers, user.id, true),
                  _buildUserList(ref, following, user.id, false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList(
    WidgetRef ref,
    AsyncValue<List<UserModel>> userList,
    String userId,
    bool isFollowers,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        if (isFollowers) {
          ref.invalidate(followersListProvider(userId));
        } else {
          ref.invalidate(followingListProvider(userId));
        }
      },
      child: userList.when(
        data: (users) {
          if (users.isEmpty) {
            return ListView(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                Center(
                  child: Text(
                    'No users yet',
                    style: GoogleFonts.inter(
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ],
            );
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userItem = users[index];

              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(2.5), // border thickness
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: AppColors.textPrimary),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.black, // inner background
                    backgroundImage: userItem.avatarUrl != null &&
                            userItem.avatarUrl!.isNotEmpty
                        ? NetworkImage(userItem.avatarUrl!)
                        : null,
                    child: userItem.avatarUrl == null ||
                            userItem.avatarUrl!.isEmpty
                        ? Text(
                            userItem.name.isNotEmpty
                                ? userItem.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                ),
                // title: Text(
                //   userItem.name.isNotEmpty ? userItem.name : 'Unknown',
                // ),
                // subtitle: Text(userItem.email ?? 'No email'),

                title: Text(
                  userItem.name.isNotEmpty ? userItem.name : 'Unknown',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '@${userItem.username}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey.shade400,
                  ),
                ),

                onTap: () {
                  if (userItem.type == 'organization') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PublicOrgProfileScreen(orgId: userItem.id),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PublicPortfolioScreen(
                          username: userItem.username.isNotEmpty
                              ? userItem.username
                              : userItem.id,
                          initialIndex: 1,
                        ),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) {
          return ListView(
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.3),
              Center(
                child: Text('Error: $error'),
              ),
            ],
          );
        },
      ),
    );
  }
}
