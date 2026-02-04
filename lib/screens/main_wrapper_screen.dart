import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/feed_provider.dart';
import '../providers/service_providers.dart';

import 'feed/feed_screen.dart';
import 'verification/verification_screen.dart';
import 'portfolio/my_portfolio_screen.dart';
import 'profile/profile_screen.dart';

import '../widgets/common/custom_bottom_nav_bar.dart';
import '../widgets/common/app_drawer.dart';
import '../widgets/posts/add_post_dialog.dart';

import '../services/notification_service.dart';
import '../screens/inbox/inbox_screen.dart';

class MainWrapperScreen extends ConsumerWidget {
  const MainWrapperScreen({Key? key}) : super(key: key);

  static int _homeTapCount = 0;
  static DateTime? _lastTapTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F1C), // kMidnight
        elevation: 0,
        centerTitle: true,
        title: currentIndex == 0
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/playstore2.png',
                    height: 28,
                    width: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'OMNIMISE',
                    style: GoogleFonts.robotoSlab(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              )
            : Text(
                _getTitle(currentIndex),
                style: GoogleFonts.robotoSlab(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: NotificationService().unreadCount,
            builder: (context, count, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded,
                        color: Colors.white, size: 24),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const InboxScreen()),
                      );
                    },
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          count > 9 ? '9+' : '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      drawer: const AppDrawer(),
      body: SafeArea(child: _getScreen(currentIndex)),
      // bottomNavigationBar: CustomBottomNavBar(
      //   currentIndex: currentIndex,
      //   onTap: (index) {
      //     // Handle center add button separately
      //     if (index == 4) {
      //       // Show add post dialog
      //       showDialog(
      //         context: context,
      //         builder: (context) => const AddPostDialog(),
      //       );
      //     } else {
      //       // Update navigation state for other tabs
      //       ref.read(navigationProvider.notifier).state = index;
      //     }
      //   },
      // ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          // CENTER BUTTON
          if (index == 4) {
            showDialog(
              context: context,
              builder: (_) => const AddPostDialog(),
            );
            return;
          }

          // HOME TAB LOGIC
          if (index == 0 && currentIndex == 0) {
            final now = DateTime.now();

            if (_lastTapTime == null ||
                now.difference(_lastTapTime!) > const Duration(seconds: 2)) {
              _homeTapCount = 0;
            }

            _homeTapCount++;
            _lastTapTime = now;

            final controller =
            ref.read(feedScrollControllerProvider);

            if (_homeTapCount == 1) {
              // 🔼 Scroll to top
              controller.animateTo(
                0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
              );
            } else if (_homeTapCount >= 2) {
              // 🔄 Refresh feed
              ref.invalidate(globalFeedProvider);
              _homeTapCount = 0;
            }

            return;
          }

          // NORMAL NAVIGATION
          ref.read(navigationProvider.notifier).state = index;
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
