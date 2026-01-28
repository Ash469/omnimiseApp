import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../common/custom_text_field.dart';
import '../../services/user_service.dart';

class AddCustomLinkBottomSheet extends ConsumerStatefulWidget {
  const AddCustomLinkBottomSheet({super.key});

  @override
  ConsumerState<AddCustomLinkBottomSheet> createState() =>
      _AddCustomLinkBottomSheetState();
}

class _AddCustomLinkBottomSheetState
    extends ConsumerState<AddCustomLinkBottomSheet> {
  late TextEditingController _labelController;
  late TextEditingController _urlController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController();
    _urlController = TextEditingController();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final label = _labelController.text.trim();
    final url = _urlController.text.trim();

    if (label.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a label')),
      );
      return;
    }

    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a URL')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('User not found');
      }

      // Get existing custom links
      final customLinks = user.customLinks ?? [];

      print('DEBUG: Existing custom links: ${customLinks.map((l) => l.toJson()).toList()}');

      // Add new link
      final newLink = {
        'name': label,
        'url': url,
      };

      final updatedLinks = [
        ...customLinks.map((link) => {'name': link.name, 'url': link.url}),
        newLink,
      ];

      print('DEBUG: Updated links to save: $updatedLinks');

      // Update user
      final userService = UserService();
      await userService.updateMe({
        'customLinks': updatedLinks,
      });

      await ref.read(authProvider.notifier).refreshUser();

      // Verify the update
      final updatedUser = ref.read(currentUserProvider);
      print('DEBUG: Custom links after refresh: ${updatedUser?.customLinks?.map((l) => l.toJson()).toList()}');

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Custom link added successfully!')),
        );
      }
    } catch (e) {
      print('DEBUG ERROR: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add link: $e')),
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
                'Add Custom Link',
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
            'Add a custom label and URL for any platform',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white54),
          ),
          const SizedBox(height: 24),
          CustomTextField(
            label: 'Label',
            hint: 'e.g. Portfolio, YouTube, Medium',
            controller: _labelController,
            icon: Icons.label_rounded,
            keyboardType: TextInputType.text,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'URL',
            hint: 'e.g. https://example.com/profile',
            controller: _urlController,
            icon: Icons.link_rounded,
            keyboardType: TextInputType.url,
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
                'Add Link',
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