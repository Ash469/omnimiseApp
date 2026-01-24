import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/colors.dart';
import '../../utils/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_providers.dart';
import '../../providers/theme_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isDark = ref.watch(themeProvider);
    final currentIndex = ref.watch(navigationProvider);

    final bgColor =  AppColors.darkBackground;

    return Drawer(
      backgroundColor: bgColor,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.zero,
            decoration: BoxDecoration(
              // gradient: LinearGradient(
              //   colors: [
              //     AppColors.primary,
              //     AppColors.primary.withOpacity(0.8),
              //   ],
              // ),
              color: AppColors.glassDark
            ),
            child: SafeArea(
              bottom: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white24,
                            backgroundImage: currentUser?.avatarUrl != null
                                ? NetworkImage(currentUser!.avatarUrl!)
                                : null,
                            child: currentUser?.avatarUrl == null
                                ? Text(
                                    (currentUser?.name ?? '?')[0].toUpperCase(),
                                    style: const TextStyle(
                                        fontSize: 24,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentUser?.name ?? 'Anonymous',
                                style: GoogleFonts.lobsterTwo(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '@${currentUser?.username ?? 'user'}',
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // const SizedBox(height: 25),
                    // // Search Bar in Drawer
                    // GestureDetector(
                    //   onTap: () {
                    //     AppRouter.closeDrawerAndPush(
                    //       context,
                    //       AppRouter.searchScreen,
                    //     );
                    //   },
                    //   child: Container(
                    //     padding: const EdgeInsets.symmetric(
                    //         horizontal: 16, vertical: 12),
                    //     decoration: BoxDecoration(
                    //       color: Colors.white24,
                    //       borderRadius: BorderRadius.circular(15),
                    //     ),
                    //     child: Row(
                    //       children: [
                    //         const Icon(Icons.search_rounded,
                    //             color: Colors.white, size: 20),
                    //         const SizedBox(width: 10),
                    //         Text(
                    //           'Search people, orgs...',
                    //           style: GoogleFonts.inter(
                    //             color: Colors.white70,
                    //             fontSize: 14,
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),

          const Divider(
            color: Colors.white54, // simple light line
            thickness: 1,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildDrawerItem(
                  context,
                  ref: ref,
                  icon: Icons.home_rounded,
                  title: 'Home',
                  index: 0,
                  currentIndex: currentIndex,
                  isDark: isDark,
                ),
                _buildActionItem(
                  context,
                  ref: ref,
                  icon: Icons.search_rounded,
                  title: 'Search',
                  index: 1,
                  currentIndex: currentIndex,
                  color: Colors.white70,
                  screen: AppRouter.searchScreen,
                ),

                _buildDrawerItem(
                  context,
                  ref: ref,
                  icon: Icons.person_rounded,
                  title: 'Portfolio',
                  index: 2,
                  currentIndex: currentIndex,
                  isDark: isDark,
                ),
                _buildDrawerItem(
                  context,
                  ref: ref,
                  icon: Icons.verified_user_outlined,
                  title: 'Verification',
                  index: 3,
                  currentIndex: currentIndex,
                  isDark: isDark,
                ),
                _buildActionItem(
                  context,
                  ref: ref,
                  icon: Icons.people_alt_rounded,
                  title: 'My Network',
                  index: 4,
                  currentIndex: currentIndex,
                  color: Colors.white70,
                  screen: AppRouter.networkScreen,
                ),

                _buildDrawerItem(
                  context,
                  ref: ref,
                  icon: Icons.movie_edit,
                  title: 'Edit Profile',
                  index: 5,
                  currentIndex: currentIndex,
                  isDark: isDark,
                ),
                _buildActionItem(
                  context,
                  ref: ref,
                  icon: Icons.business_rounded,
                  title: 'My Pages',
                  index: 6,
                  currentIndex: currentIndex,
                  color: Colors.white70,
                  screen: AppRouter.organizationScreen,
                ),

                _buildActionItem(
                  context,
                  ref: ref,
                  icon: Icons.add_business_rounded,
                  title: 'Create a Page',
                  index: 7,
                  color: Colors.white70,
                  currentIndex: currentIndex,
                  screen: AppRouter.createPageScreen,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Divider(),
                ),
                ListTile(
                  onTap: () => ref.read(authProvider.notifier).signOut(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
                  leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                  title: Text(
                    'Logout',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Padding(
          //   padding: const EdgeInsets.all(20),
          //   child: Row(
          //     children: [
          //       const Icon(Icons.wb_sunny_rounded,
          //           size: 18, color: Colors.grey),
          //       const SizedBox(width: 10),
          //       Text(
          //         'Dark Mode',
          //         style: GoogleFonts.inter(
          //           fontSize: 14,
          //           color: Colors.grey,
          //           fontWeight: FontWeight.w500,
          //         ),
          //       ),
          //       const Spacer(),
          //       Switch.adaptive(
          //         value: isDark,
          //         onChanged: (val) =>
          //             ref.read(themeProvider.notifier).state = val,
          //         activeColor: AppColors.primary,
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required WidgetRef ref,
    required IconData icon,
    required String title,
    required int index,
    required int currentIndex,
    required bool isDark,
  }) {
    final isSelected = index == currentIndex;

    return ListTile(
      onTap: () {
        // Check if we're on a pushed screen (not at the first route)
        final canPop = Navigator.canPop(context);

        if (canPop) {
          // We're on a pushed screen (like Organization), need to pop back to MainWrapperScreen
          AppRouter.closeDrawerAndNavigateToTab(
            context,
            (newIndex) =>
                ref.read(navigationProvider.notifier).state = newIndex,
            index,
          );
        } else {
          // We're already on MainWrapperScreen, just close drawer and update state
          Navigator.pop(context); // Close drawer
          ref.read(navigationProvider.notifier).state = index;
        }
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
      leading: Icon(
        icon,
        color: isSelected ? AppColors.accent : Colors.grey,
        size: 24,
      ),
      title: Text(
        title,
        style: GoogleFonts.merriweather(
          fontSize: 15,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? AppColors.accent
              : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? Container(
              width: 5,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(5),
              ),
            )
          : null,
    );
  }


  Widget _buildActionItem(
      BuildContext context, {
        required WidgetRef ref,
        required IconData icon,
        required String title,
        required Color color,
        required int index,
        required int currentIndex,
        required Widget screen,
      }) {
    final isSelected = index == currentIndex;

    return ListTile(
      onTap: () {
        ref.read(navigationProvider.notifier).state = index;
        AppRouter.closeDrawerAndPush(context, screen);
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
      leading: Icon(
        icon,
        color: isSelected ? AppColors.accent : Colors.grey,
        size: 24,
      ),
      title: Text(
        title,
        style: GoogleFonts.merriweather(
          fontSize: 15,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? AppColors.accent
              : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? Container(
        width: 5,
        height: 20,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(5),
        ),
      )
          : null,
    );
  }




// Widget _buildActionItem({
  //   required IconData icon,
  //   required String title,
  //   required Color color,
  //   required VoidCallback onTap,
  // }) {
  //   return ListTile(
  //     onTap: onTap,
  //     contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
  //     leading: Icon(icon, color: color, size: 24),
  //     title: Text(
  //       title,
  //       style: GoogleFonts.inter(
  //         fontSize: 15,
  //         fontWeight: FontWeight.w600,
  //         color: color,
  //       ),
  //     ),
  //   );
  // }
}
