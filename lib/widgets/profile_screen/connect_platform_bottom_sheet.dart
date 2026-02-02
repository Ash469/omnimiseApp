import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/integration_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../common/custom_text_field.dart';
import '../../services/user_service.dart';

class ConnectPlatformBottomSheet extends ConsumerStatefulWidget {
  final String platform;
  final String? initialValue;

  const ConnectPlatformBottomSheet({
    super.key,
    required this.platform,
    this.initialValue,
  });

  @override
  ConsumerState<ConnectPlatformBottomSheet> createState() =>
      _ConnectPlatformBottomSheetState();
}

class _ConnectPlatformBottomSheetState
    extends ConsumerState<ConnectPlatformBottomSheet> {
  late TextEditingController _controller;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a username')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Extract username from URL if user pasted full URL
      String username = _extractUsername(value, widget.platform.toLowerCase());

      final updateData = {
        'socialLinks.${widget.platform.toLowerCase()}': username,
      };

      final UserService _userService = UserService();
      await _userService.updateMe(updateData);

      ref.read(integrationListProvider.notifier).updateManualConnection(
        widget.platform.toLowerCase(),
        username,
      );

      await ref.read(authProvider.notifier).refreshUser();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${widget.platform} updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

// Add this helper method
  String _extractUsername(String input, String platform) {
    // Remove trailing slash
    String cleaned = input.trim();
    if (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }

    // If it's already just a username (no http/https), return as-is
    if (!cleaned.toLowerCase().contains('http://') &&
        !cleaned.toLowerCase().contains('https://') &&
        !cleaned.contains('/')) {
      return cleaned;
    }

    // Extract username from URL
    try {
      final uri = Uri.parse(cleaned);
      final pathSegments = uri.pathSegments;

      if (pathSegments.isNotEmpty) {
        // For platforms like codeforces that have /profile/ in path
        if (platform == 'codeforces' && pathSegments.contains('profile')) {
          final profileIndex = pathSegments.indexOf('profile');
          if (profileIndex + 1 < pathSegments.length) {
            return pathSegments[profileIndex + 1];
          }
        }
        // For other platforms, just get the last segment
        return pathSegments.last;
      }
    } catch (e) {
      // If parsing fails, try simple split
      final parts = cleaned.split('/');
      if (parts.isNotEmpty) {
        return parts.last;
      }
    }

    return cleaned;
  }


  String _getBaseUrl(String platform) {
    switch (platform) {
      case 'github':
        return 'github.com/';
      case 'linkedin':
        return 'linkedin.com/in/';
      case 'twitter':
      case 'x':
        return 'x.com/';
      case 'dribbble':
        return 'dribbble.com/';
      case 'leetcode':
        return 'leetcode.com/';
      case 'codeforces':
        return 'codeforces.com/profile/';
      case 'hackerrank':
        return 'hackerrank.com/';
      case 'instagram':
        return 'instagram.com/';
      case 'facebook':
        return 'facebook.com/';
      case 'behance':
        return 'behance.com/';
      default:
        return '';
    }
  }

  // Future<void> _handleSave() async {
  //   final value = _controller.text.trim();
  //   if (value.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Please enter a handle or URL')),
  //     );
  //     return;
  //   }
  //
  //   setState(() => _isLoading = true);
  //
  //   try {
  //     // Save the value as-is (don't normalize)
  //     final updateData = {
  //       'socialLinks.${widget.platform.toLowerCase()}': value,
  //     };
  //
  //     final UserService _userService = UserService();
  //     await _userService.updateMe(updateData);
  //
  //     // Notify the integration provider about the update
  //     ref.read(integrationListProvider.notifier).updateManualConnection(
  //           widget.platform.toLowerCase(),
  //           value,
  //         );
  //
  //     await ref.read(authProvider.notifier).refreshUser();
  //
  //     if (mounted) {
  //       Navigator.pop(context);
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('${widget.platform} updated successfully!')),
  //       );
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Failed to update: $e')),
  //       );
  //     }
  //   } finally {
  //     if (mounted) setState(() => _isLoading = false);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
        top: 32,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Connect ${widget.platform}',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your ${widget.platform} username',  // Changed from "full profile URL"
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white54),
          ),
//           const SizedBox(height: 24),
// // Add base URL display
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.05),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Colors.white.withOpacity(0.1)),
//             ),
//             child: Row(
//               children: [
//                 Icon(Icons.link_rounded, size: 16, color: Colors.white38),
//                 const SizedBox(width: 8),
//                 Text(
//                   _getBaseUrl(widget.platform.toLowerCase()),
//                   style: AppTextStyles.bodySmall.copyWith(color: Colors.white38),
//                 ),
//               ],
//             ),
//           ),
          const SizedBox(height: 24),
// Combined URL + Username input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label
                // Row(
                //   children: [
                //     Icon(Icons.person_rounded, size: 16, color: Colors.white38),
                //     const SizedBox(width: 8),
                //     Text(
                //       'Username',
                //       style: GoogleFonts.inter(
                //         fontSize: 12,
                //         fontWeight: FontWeight.w600,
                //         color: Colors.white54,
                //       ),
                //     ),
                //   ],
                // ),
               // const SizedBox(height: 12),
                // Base URL + TextField in same row
                Row(
                  children: [
                    // Left side - Base URL
                    Text(
                      _getBaseUrl(widget.platform.toLowerCase()),
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.white38,
                      ),
                    ),
                    // Right side - Username input
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        keyboardType: TextInputType.text,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        decoration: InputDecoration(
                          hintText: 'username',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 15,
                            color: Colors.white24,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.black,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Save Connection',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
