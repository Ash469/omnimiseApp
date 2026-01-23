import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/service_providers.dart';
import '../providers/feed_provider.dart';
import 'feed/feed_screen.dart';
import 'verification/verification_screen.dart';
import 'portfolio/my_portfolio_screen.dart';
import 'profile/profile_screen.dart';
import '../widgets/common/custom_app_bar.dart';
import '../widgets/common/custom_bottom_nav_bar.dart';
import '../widgets/common/app_drawer.dart';
import '../widgets/posts/add_post_dialog.dart';

class MainWrapperScreen extends ConsumerWidget {
  const MainWrapperScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: _getTitle(currentIndex),
        showBackButton: false,
        showDrawer: true,
        actions: currentIndex == 0
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                  onPressed: () {
                    // Trigger refresh for Feed
                    ref.invalidate(globalFeedProvider);
                  },
                ),
              ]
            : null,
      ),
      drawer: const AppDrawer(),
      body: _getScreen(currentIndex),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          // Handle center add button separately
          if (index == 4) {
            // Show add post dialog
            showDialog(
              context: context,
              builder: (context) => const AddPostDialog(),
            );
          } else {
            // Update navigation state for other tabs
            ref.read(navigationProvider.notifier).state = index;
          }
        },
      ),
    );
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return const FeedScreen();
      case 1:
        return const VerificationScreen();
      case 2:
        return const MyPortfolioScreen();
      case 3:
        return const ProfileScreen();
      default:
        return const FeedScreen();
    }
  }

  String _getTitle(int index) {
    switch (index) {
      case 0:
        return 'HOME';
      case 1:
        return 'VERIFY';
      case 2:
        return 'PORTFOLIO';
      case 3:
        return 'PROFILE';
      default:
        return 'OMNIMISE';
    }
  }
}
