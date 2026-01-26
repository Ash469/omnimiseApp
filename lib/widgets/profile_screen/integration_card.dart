import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../providers/integration_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import 'connect_platform_bottom_sheet.dart';

class IntegrationIcon extends ConsumerWidget {
  final String name;
  final bool isLive;
  final String? displayId;

  const IntegrationIcon({
    super.key,
    required this.name,
    required this.isLive,
    this.displayId,
  });

  IconData _getIcon() {
    switch (name.toLowerCase()) {
      case 'github':
        return FontAwesomeIcons.github;
      case 'linkedin':
        return FontAwesomeIcons.linkedinIn;
      case 'dribbble':
        return FontAwesomeIcons.dribbble;
      case 'leetcode':
        return Icons
            .terminal_rounded; // FontAwesome leetcode may not be available in older versions
      case 'codeforces':
        return Icons.bar_chart_rounded;
      case 'hackerrank':
        return FontAwesomeIcons.hackerrank;
      case 'twitter':
      case 'x':
        return FontAwesomeIcons.xTwitter;
      default:
        return Icons.link_rounded;
    }
  }

  Color _getActiveColor() {
    // Brand-like colors or bright accents for connected state
    switch (name.toLowerCase()) {
      case 'github':
        return Colors.white;
      case 'linkedin':
        return const Color(0xFF0077B5);
      case 'dribbble':
        return const Color(0xFFEA4C89);
      case 'leetcode':
        return const Color(0xFFFFA116);
      case 'codeforces':
        return const Color(0xFF1F8ACB);
      case 'hackerrank':
        return const Color(0xFF00EA64);
      default:
        return const Color(0xFFDFFF00);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeColor = _getActiveColor();

    return GestureDetector(
      onTap: () async {
        if (isLive) return; // Already connected

        final providerId = name.toLowerCase();

        // Check if it's an OAuth platform or a manual link platform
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
          // Show bottom sheet for manual/self-declaration links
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
                child: Icon(
                  _getIcon(),
                  size: 28, // Increased size
                  color: isLive ? activeColor : Colors.white24,
                ),
              ),
              if (isLive && displayId != null && displayId!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  displayId!,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ] else if (isLive) ...[
                const SizedBox(height: 8),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                      color: activeColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: activeColor.withOpacity(0.5),
                          blurRadius: 4,
                        )
                      ]),
                ),
              ]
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
        final providerId = name.toLowerCase();

        // Use dot notation to clear the specific social link
        await userService.updateMe({
          'socialLinks.$providerId': "",
        });

        // Refresh user state
        await ref.read(authProvider.notifier).refreshUser();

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
