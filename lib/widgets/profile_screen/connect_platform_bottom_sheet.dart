import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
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
        const SnackBar(content: Text('Please enter a handle or URL')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Extract username from URL if a full URL is provided
      String normalizedValue = value;

      // If it's a URL, extract the username/handle
      if (value.toLowerCase().startsWith('https')) {
        // Remove trailing slash
        String cleanUrl =
            value.endsWith('/') ? value.substring(0, value.length - 1) : value;

        // Extract the last part of the URL path as the username
        final parts = cleanUrl.split('/');
        if (parts.isNotEmpty) {
          normalizedValue = parts.last;
        }
      }

      // Use dot notation as per the integration guide
      final updateData = {
        'socialLinks.${widget.platform.toLowerCase()}': normalizedValue,
      };

      await ref.read(authProvider.notifier).refreshUser(); // Just in case
      // Note: In a real scenario, we might want a specific method in AuthNotifier
      // but for now we'll assume updateMe in ApiService/UserService handles it
      // Since AuthNotifier doesn't have updateMe, we'll use the one from ApiService via a provider or similar.
      // Looking at AuthNotifier, it only has refreshUser, signIn, etc.
      // But ApiService().updateMe is available.

      // Wait, let's see how updateMe is used in ProfileHeader.
      // await ApiService().updateMe({'avatarUrl': url});
      // await ref.read(authProvider.notifier).refreshUser();

      // I'll use ApiService directly as it's a singleton (based on view_file result)

      final UserService _userService = UserService();
      await _userService.updateMe(updateData);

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
            'Enter your ${widget.platform} username or profile URL',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white54),
          ),
          const SizedBox(height: 24),
          CustomTextField(
            label: 'Handle / URL',
            hint:
                'e.g. username or https://${widget.platform.toLowerCase()}.com/username',
            controller: _controller,
            icon: Icons.link_rounded,
            keyboardType: TextInputType.text,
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
