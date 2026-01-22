import 'package:flutter/material.dart';
import '../screens/feed/feed_screen.dart';
import '../screens/verification/verification_screen.dart';
import '../screens/portfolio/my_portfolio_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/network/search_screen.dart';
import '../screens/network/network_screen.dart';
import '../screens/organization/organization_screen.dart';
import '../screens/organization/create_page_options_screen.dart';

/// Centralized router for managing all app navigation
///
/// Navigation Architecture:
/// - Bottom nav items (Home, Verify, Portfolio, Profile) use state updates only
/// - Other screens (Search, Network, Organization) are pushed onto the navigation stack
/// - MainWrapperScreen remains persistent at the bottom of the stack
class AppRouter {
  /// Navigate to a new screen (pushes onto stack)
  static void navigateTo(
    BuildContext context,
    Widget screen,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  /// Close drawer and push a new screen onto the stack
  static void closeDrawerAndPush(
    BuildContext context,
    Widget screen,
  ) {
    Navigator.pop(context); // Close drawer
    navigateTo(context, screen);
  }

  /// Pop back to MainWrapperScreen and update navigation to a specific tab
  /// Use this when navigating from a pushed screen (like Organization) to a bottom nav screen
  static void popToMainAndNavigate(
    BuildContext context,
    Function(int) updateNavigation,
    int targetIndex,
  ) {
    // Pop until we're back at MainWrapperScreen (the first route)
    Navigator.popUntil(context, (route) => route.isFirst);
    // Update the navigation state
    updateNavigation(targetIndex);
  }

  /// Close drawer and navigate to a bottom nav screen
  /// Use this from drawer when on a pushed screen
  static void closeDrawerAndNavigateToTab(
    BuildContext context,
    Function(int) updateNavigation,
    int targetIndex,
  ) {
    Navigator.pop(context); // Close drawer
    popToMainAndNavigate(context, updateNavigation, targetIndex);
  }

  // Bottom Nav Screens
  static Widget get feedScreen => const FeedScreen();
  static Widget get verificationScreen => const VerificationScreen();
  static Widget get portfolioScreen => const MyPortfolioScreen();
  static Widget get profileScreen => const ProfileScreen();

  // Other Screens
  static Widget get searchScreen => const SearchScreen();
  static Widget get networkScreen => const NetworkScreen();
  static Widget get organizationScreen => const OrganizationScreen();
  static Widget get createPageScreen => const CreatePageOptionsScreen();
}
