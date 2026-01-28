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

  const IntegrationIcon({
    super.key,
    required this.name,
    required this.isLive,
    this.displayId,
    this.customUrl,
  });

  Future<void> _launchUrl(String platform, String? handle) async {
    if (handle == null || handle.isEmpty) return;

    String url = '';

    // Priority 1: Use customUrl if provided (for custom links)
    if (customUrl != null && customUrl!.isNotEmpty) {
      url = customUrl!;
    }
    // Priority 2: Use handle directly (which should be the full URL from socialLinks)
    else if (handle.isNotEmpty) {
      url = handle;
    }

    // Ensure URL has proper protocol
    if (url.isNotEmpty && !url.toLowerCase().startsWith('http://') && !url.toLowerCase().startsWith('https://')) {
      url = 'https://$url';
    }

    // Fix any case issues in the protocol
    if (url.toLowerCase().startsWith('https://')) {
      url = 'https://' + url.substring(8);
    } else if (url.toLowerCase().startsWith('http://')) {
      url = 'http://' + url.substring(7);
    }

    debugPrint('🔗 Attempting to launch URL: $url');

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
                child: Icon(
                  _getIcon(),
                  size: 28,
                  color: isLive ? activeColor : Colors.white24,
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





// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../providers/integration_provider.dart';
// import '../../providers/auth_provider.dart';
// import '../../services/user_service.dart';
// import 'connect_platform_bottom_sheet.dart';
//
// class IntegrationIcon extends ConsumerWidget {
//   final String name;
//   final bool isLive;
//   final String? displayId;
//   final String? customUrl; // New parameter for custom links
//
//   const IntegrationIcon({
//     super.key,
//     required this.name,
//     required this.isLive,
//     this.displayId,
//     this.customUrl,
//   });
//
//   Future<void> _launchUrl(String platform, String? handle) async {
//     if (handle == null || handle.isEmpty) return;
//
//     String url;
//
//     // If customUrl is provided, use it directly
//     if (customUrl != null && customUrl!.isNotEmpty) {
//       url = customUrl!;
//       // Ensure URL has protocol
//       if (!url.startsWith('http://') && !url.startsWith('https://')) {
//         url = 'https://$url';
//       }
//     } else {
//       // For manual connections, handle should already be the full URL
//       // Check if it's already a full URL
//       if (handle.startsWith('http://') || handle.startsWith('https://')) {
//         url = handle;
//       } else {
//         // Build URL based on platform
//         switch (platform.toLowerCase()) {
//           case 'github':
//             url = 'https://github.com/$handle';
//             break;
//           case 'linkedin':
//             url = 'https://linkedin.com/in/$handle';
//             break;
//           case 'dribbble':
//             url = 'https://dribbble.com/$handle';
//             break;
//           case 'leetcode':
//             url = 'https://leetcode.com/$handle';
//             break;
//           case 'codeforces':
//             url = 'https://codeforces.com/profile/$handle';
//             break;
//           case 'hackerrank':
//             url = 'https://hackerrank.com/$handle';
//             break;
//           case 'facebook':
//             url = 'https://facebook.com/$handle';
//             break;
//           case 'behance':
//             url = 'https://behance.net/$handle';
//             break;
//           default:
//             url = handle;
//             if (!url.startsWith('http://') && !url.startsWith('https://')) {
//               url = 'https://$url';
//             }
//         }
//       }
//     }
//
//     try {
//       final Uri uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri, mode: LaunchMode.externalApplication);
//       } else {
//         debugPrint('Could not launch $url');
//       }
//     } catch (e) {
//       debugPrint('Error launching URL: $e');
//     }
//   }
//
//   IconData _getIcon() {
//     switch (name.toLowerCase()) {
//       case 'github':
//         return FontAwesomeIcons.github;
//       case 'linkedin':
//         return FontAwesomeIcons.linkedinIn;
//       case 'dribbble':
//         return FontAwesomeIcons.dribbble;
//       case 'leetcode':
//         return Icons
//             .terminal_rounded; // FontAwesome leetcode may not be available in older versions
//       case 'codeforces':
//         return Icons.bar_chart_rounded;
//       case 'hackerrank':
//         return FontAwesomeIcons.hackerrank;
//       case 'twitter':
//       case 'x':
//         return FontAwesomeIcons.xTwitter;
//       case 'facebook':
//         return FontAwesomeIcons.facebook;
//       case 'behance':
//         return FontAwesomeIcons.behance;
//       case 'resume':
//         return Icons.description_rounded; // Document icon for resume
//       default:
//         return Icons.link_rounded;
//     }
//   }
//
//   Color _getActiveColor() {
//     // Brand-like colors or bright accents for connected state
//     switch (name.toLowerCase()) {
//       case 'github':
//         return Colors.white;
//       case 'linkedin':
//         return const Color(0xFF0077B5);
//       case 'dribbble':
//         return const Color(0xFFEA4C89);
//       case 'leetcode':
//         return const Color(0xFFFFA116);
//       case 'codeforces':
//         return const Color(0xFF1F8ACB);
//       case 'hackerrank':
//         return const Color(0xFF00EA64);
//       case 'facebook':
//         return const Color(0xFF1877F2);
//       case 'behance':
//         return const Color(0xFF1769FF);
//       case 'resume':
//         return const Color(0xFFDFFF00);
//       default:
//         return const Color(0xFFDFFF00);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final activeColor = _getActiveColor();
//
//     return GestureDetector(
//       onTap: () async {
//         // If already connected, launch the URL
//         if (isLive) {
//           // For custom links or manual connections, use customUrl
//           // For regular platforms, use displayId
//           final urlToLaunch = customUrl ?? displayId;
//           await _launchUrl(name, urlToLaunch);
//           return;
//         }
//
//         // Otherwise, show connection flow
//         final providerId = name.toLowerCase();
//
//         // Check if it's an OAuth platform or a manual link platform
//         final isOAuth = providerId == 'github' || providerId == 'dribbble';
//
//         if (isOAuth) {
//           try {
//             await ref
//                 .read(integrationListProvider.notifier)
//                 .connectIntegration(providerId);
//           } catch (e) {
//             if (context.mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text('Connection failed: $e')),
//               );
//             }
//           }
//         } else {
//           // Show bottom sheet for manual/self-declaration links
//           if (context.mounted) {
//             showModalBottomSheet(
//               context: context,
//               isScrollControlled: true,
//               backgroundColor: Colors.transparent,
//               builder: (context) => ConnectPlatformBottomSheet(
//                 platform: name,
//               ),
//             );
//           }
//         }
//       },
//       child: Stack(
//         clipBehavior: Clip.none,
//         children: [
//           Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: isLive
//                       ? activeColor.withOpacity(0.15)
//                       : Colors.white.withOpacity(0.05),
//                   border: Border.all(
//                     color: isLive
//                         ? activeColor.withOpacity(0.5)
//                         : Colors.white.withOpacity(0.1),
//                     width: 1.5,
//                   ),
//                   boxShadow: isLive
//                       ? [
//                     BoxShadow(
//                       color: activeColor.withOpacity(0.2),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     )
//                   ]
//                       : [],
//                 ),
//                 child: Icon(
//                   _getIcon(),
//                   size: 28,
//                   color: isLive ? activeColor : Colors.white24,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               SizedBox(
//                 width: 60,
//                 child: Text(
//                   name,
//                   textAlign: TextAlign.center,
//                   style: GoogleFonts.inter(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w500,
//                     color: isLive ? Colors.white70 : Colors.white38,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                 ),
//               ),
//             ],
//           ),
//           if (isLive)
//             Positioned(
//               top: -4,
//               right: -4,
//               child: GestureDetector(
//                 onTap: () => _handleDisconnect(context, ref),
//                 child: Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(
//                     color: Colors.black,
//                     shape: BoxShape.circle,
//                     border: Border.all(color: Colors.white24, width: 1),
//                   ),
//                   child: const Icon(
//                     Icons.close_rounded,
//                     size: 10,
//                     color: Colors.white70,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _handleDisconnect(BuildContext context, WidgetRef ref) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: const Color(0xFF0A0F1C),
//         title: Text('Disconnect $name?',
//             style: GoogleFonts.inter(
//                 color: Colors.white, fontWeight: FontWeight.bold)),
//         content: Text('This will remove the connection from your profile.',
//             style: GoogleFonts.inter(color: Colors.white70)),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child:
//             Text('Cancel', style: GoogleFonts.inter(color: Colors.white38)),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: Text('Disconnect',
//                 style: GoogleFonts.inter(color: Colors.redAccent)),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed == true) {
//       try {
//         final userService = UserService();
//         final user = ref.read(currentUserProvider);
//
//         // Check if it's a custom link
//         if (customUrl != null && user?.customLinks != null) {
//           // Remove from customLinks
//           final updatedLinks = user!.customLinks!
//               .where((link) => link.name != name)
//               .map((link) => {'name': link.name, 'url': link.url})
//               .toList();
//
//           await userService.updateMe({
//             'customLinks': updatedLinks,
//           });
//         } else {
//           // Use dot notation to clear the specific social link
//           final providerId = name.toLowerCase();
//           await userService.updateMe({
//             'socialLinks.$providerId': "",
//           });
//         }
//
//         // Refresh user state
//         await ref.read(authProvider.notifier).refreshUser();
//
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('$name disconnected successfully')),
//           );
//         }
//       } catch (e) {
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Failed to disconnect: $e')),
//           );
//         }
//       }
//     }
//   }
// }
