import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/integration_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import 'connect_platform_bottom_sheet.dart';

class IntegrationIcon extends ConsumerWidget {
  final String name;
  final bool isLive;
  final String? displayId;
  final String? customUrl;
  final bool? isInPortfolio;
  final VoidCallback? onVisibilityToggle;

  const IntegrationIcon({
    super.key,
    required this.name,
    required this.isLive,
    this.displayId,
    this.customUrl,
    this.isInPortfolio,
    this.onVisibilityToggle,
  });

  Future<void> _launchUrl(String platform, String? handle) async {
    if (handle == null || handle.isEmpty) return;

    String url = '';

    // Priority 1: Use customUrl if provided (for custom links)
    if (customUrl != null && customUrl!.isNotEmpty) {
      url = customUrl!;
    }
    // Priority 2: Build full URL from username
    else if (handle.isNotEmpty) {
      // Check if handle is already a full URL
      if (handle.toLowerCase().startsWith('http://') ||
          handle.toLowerCase().startsWith('https://')) {
        url = handle;
      } else {
        // Build full URL from username
        url = _buildFullUrl(platform.toLowerCase(), handle);
      }
    }

    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        debugPrint('✅ Successfully launched: $url');
      } else {
        debugPrint('❌ Could not launch $url');
      }
    } catch (e) {
      debugPrint('❌ Error launching URL: $e');
    }
  }

// Add this new helper method
  String _buildFullUrl(String platform, String username) {
    switch (platform) {
      case 'github':
        return 'https://github.com/$username';
      case 'linkedin':
        return 'https://linkedin.com/in/$username';
      case 'twitter':
      case 'x':
        return 'https://x.com/$username';
      case 'dribbble':
        return 'https://dribbble.com/$username';
      case 'leetcode':
        return 'https://leetcode.com/$username';
      case 'codeforces':
        return 'https://codeforces.com/profile/$username';
      case 'hackerrank':
        return 'https://hackerrank.com/$username';
      case 'instagram':
        return 'https://instagram.com/$username';
      case 'facebook':
        return 'https://facebook.com/$username';
      case 'behance':
        return 'https://behance.com/$username';
      case 'resume':
        return username; // Resume might be a direct URL
      default:
        // If unknown platform, check if it's already a URL
        if (username.toLowerCase().startsWith('http')) {
          return username;
        }
        return 'https://$username';
    }
  }

  IconData _getIcon() {
    switch (name.toLowerCase()) {
      case 'github':
        return FontAwesomeIcons.github;
      case 'linkedin':
        return FontAwesomeIcons.linkedinIn;
      case 'dribbble':
        return FontAwesomeIcons.dribbble;
      case 'instagram':
        return FontAwesomeIcons.instagram;
      case 'leetcode':
        return Icons.terminal_rounded;
      case 'codeforces':
        return Icons.bar_chart_rounded;
      case 'hackerrank':
        return FontAwesomeIcons.hackerrank;
      case 'twitter':
      case 'x':
        return FontAwesomeIcons.xTwitter;
      case 'facebook':
        return FontAwesomeIcons.facebook;
      case 'behance':
        return FontAwesomeIcons.behance;
      case 'resume':
        return Icons.description_rounded;
      default:
        return Icons.link_rounded;
    }
  }

  Color _getActiveColor() {
    switch (name.toLowerCase()) {
      case 'github':
        return Colors.white;
      case 'linkedin':
        return const Color(0xFF0077B5);
      case 'dribbble':
        return const Color(0xFFEA4C89);
      case 'instagram':
        return const Color(0xFFEA4C89);
      case 'leetcode':
        return const Color(0xFFFFA116);
      case 'codeforces':
        return const Color(0xFF1F8ACB);
      case 'hackerrank':
        return const Color(0xFF00EA64);
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'behance':
        return const Color(0xFF1769FF);
      case 'resume':
        return const Color(0xFFDFFF00);
      default:
        return const Color(0xFFDFFF00);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeColor = _getActiveColor();

    return GestureDetector(
      onTap: () async {
        // If already connected, launch the URL
        if (isLive) {
          final urlToLaunch = customUrl ?? displayId;
          debugPrint('🎯 Clicked on $name, URL: $urlToLaunch');
          await _launchUrl(name, urlToLaunch);
          return;
        }

        // Otherwise, show connection flow
        final providerId = name.toLowerCase();
        final isOAuth = providerId == 'github' || providerId == 'dribbble';

        if (isOAuth) {
          try {
            await ref
                .read(integrationListProvider.notifier)
                .connectIntegration(providerId);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Connection failed: $e')),
              );
            }
          }
        } else {
          if (context.mounted) {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => ConnectPlatformBottomSheet(
                platform: name,
              ),
            );
          }
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLive
                      ? activeColor.withOpacity(0.15)
                      : Colors.white.withOpacity(0.05),
                  border: Border.all(
                    color: isLive
                        ? activeColor.withOpacity(0.5)
                        : Colors.white.withOpacity(0.1),
                    width: 1.5,
                  ),
                  boxShadow: isLive
                      ? [
                    BoxShadow(
                      color: activeColor.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                      : [],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      _getIcon(),
                      size: 28,
                      color: isLive
                          ? (isInPortfolio ?? true)
<<<<<<< HEAD
                              ? activeColor
                              : activeColor.withOpacity(0.2)
=======
                          ? activeColor
                          : activeColor.withOpacity(0.2)
>>>>>>> c664b9c2abcfd0854aeaf8a4cf7a428b56215fd3
                          : Colors.white24,
                    ),
                    if (isLive && onVisibilityToggle != null)
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onVisibilityToggle,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 50,
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (isInPortfolio ?? true)
                                  ? Colors.transparent
                                  : Colors.black.withOpacity(0.4),
                            ),
                            child: Icon(
                              (isInPortfolio ?? true)
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              size: 20,
                              color: (isInPortfolio ?? true)
                                  ? Colors.white.withOpacity(0.1) // Subtle hint
                                  : const Color(0xFFDFFF00),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 60,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isLive ? Colors.white70 : Colors.white38,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          if (isLive)
            Positioned(
              top: -4,
              right: -4,
              child: GestureDetector(
                onTap: () => _handleDisconnect(context, ref),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24, width: 1),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 10,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleDisconnect(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0A0F1C),
        title: Text('Disconnect $name?',
            style: GoogleFonts.inter(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('This will remove the connection from your profile.',
            style: GoogleFonts.inter(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
            Text('Cancel', style: GoogleFonts.inter(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Disconnect',
                style: GoogleFonts.inter(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final userService = UserService();
        final user = ref.read(currentUserProvider);

        if (customUrl != null && user?.customLinks != null) {
          final updatedLinks = user!.customLinks!
              .where((link) => link.name != name)
              .map((link) => {'name': link.name, 'url': link.url})
              .toList();

          await userService.updateMe({
            'customLinks': updatedLinks,
          });
        } else {
          final providerId = name.toLowerCase();
          await userService.updateMe({
            'socialLinks.$providerId': "",
          });
        }

        await ref.read(authProvider.notifier).refreshUser();

        // Also update the local integration state
        final providerId = name.toLowerCase();
        ref
            .read(integrationListProvider.notifier)
            .disconnectIntegration(providerId);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$name disconnected successfully')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to disconnect: $e')),
          );
        }
      }
    }
  }
}