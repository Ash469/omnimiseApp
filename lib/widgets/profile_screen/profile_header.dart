import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../cards_widget.dart';
import '../../providers/auth_provider.dart';
import 'edit_profile_dialog.dart';

class ProfileHeader extends ConsumerWidget {
  final UserModel user;

  const ProfileHeader({super.key, required this.user});

  Future<void> _pickAndUploadImage(BuildContext context, WidgetRef ref) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      try {
        final croppedFile = await ImageCropper().cropImage(
          sourcePath: image.path,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Edit Photo',
              toolbarColor: const Color(0xFF0A0F1C),
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true,
              hideBottomControls: false,
              backgroundColor: const Color(0xFF0A0F1C),
              activeControlsWidgetColor: const Color(0xFFDFFF00),
            ),
            IOSUiSettings(
              title: 'Edit Photo',
              aspectRatioLockEnabled: true,
              resetAspectRatioEnabled: false,
              aspectRatioPickerButtonHidden: true,
            ),
          ],
        );

        if (croppedFile != null) {
          // Show loading indicator or toast could be added here
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Uploading image...')),
          );

          final String url =
              await ApiService().uploadAvatar(File(croppedFile.path));

          await ApiService().updateMe({'avatarUrl': url});

          // Refresh the user provider to update UI
          await ref.read(authProvider.notifier).refreshUser();

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully!')),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar with online indicator
          GestureDetector(
            onTap: () => _pickAndUploadImage(context, ref),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Stack(
                children: [
                  GenZAvatar(
                    imageUrl: user.avatarUrl,
                    initials: user.name.substring(0, 1).toUpperCase(),
                    size: 64,
                    showBorder: false,
                    showOnlineIndicator: true,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 12, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Edit Icon Row
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.name,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _openEditProfile(context, ref),
                      child: Container(
                        padding: const EdgeInsets.all(6),

                        child: const Icon(
                          Icons.edit,
                          size: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(width: 25),

                    // Resume Button
                    if (user.showResume == true)
                      GestureDetector(
                        onTap: () async {
                          final url = Uri.parse("http://10.80.233.52:3000/resume/${user.username}");

                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Could not open resume link")),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white24),
                            color: Colors.white.withOpacity(0.04),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.description_outlined, size: 12, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                "Resume",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),


                const SizedBox(height: 8),

                // Username
                Row(
                  children: [
                    const Icon(Icons.alternate_email, size: 12, color: Colors.white54),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        user.username,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // Location
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 12, color: Colors.white54),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        user.location ?? "No location",
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // Phone Number
                Row(
                  children: [
                    const Icon(Icons.phone, size: 12, color: Colors.white54),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        user.phoneNumber ?? "No phone",
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Expanded(
          //   child: GestureDetector(
          //     onTap: () => _openEditProfile(context, ref),
          //     child: Column(
          //       crossAxisAlignment: CrossAxisAlignment.start,
          //       children: [
          //         Row(
          //           children: [
          //             Flexible(
          //               child: Text(
          //                 user.username,
          //                 style: GoogleFonts.inter(
          //                   fontSize: 20,
          //                   fontWeight: FontWeight.w800,
          //                   color: Colors.white,
          //                 ),
          //               ),
          //             ),
          //           ],
          //         ),
          //         const SizedBox(height: 4),
          //         Text(
          //           user.name,
          //           style: GoogleFonts.inter(
          //             fontSize: 14,
          //             fontWeight: FontWeight.w600,
          //             color: Colors.white70,
          //           ),
          //         ),
          //         const SizedBox(height: 2),
          //         Text(
          //           user.email,
          //           style: GoogleFonts.inter(
          //             fontSize: 12,
          //             fontWeight: FontWeight.w500,
          //             color: Colors.white54,
          //           ),
          //           overflow: TextOverflow.ellipsis,
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
  void _openEditProfile(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (_) => EditProfileDialog(user: user),
    );
  }
}
