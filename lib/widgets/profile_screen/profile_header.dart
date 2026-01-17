
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../screens/public_profile_view_screen.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class ProfileHeader extends StatelessWidget {
  final UserModel user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Avatar - Clickable
        GestureDetector(
          onTap: () {
            // Navigate to full profile or profile settings
            Navigator.pushNamed(context, '/profile-settings');
          },
          child: Stack(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: user.avatarUrl != null
                    ? NetworkImage('https://i.pravatar.cc/50?img=5')
                    : null,
                backgroundColor: AppColors.primary,
                child: user.avatarUrl == null
                    ? Text(
                  user.fullName.substring(0, 1).toUpperCase(),
                  style: AppTextStyles.h2.copyWith(color: Colors.white),
                )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // User Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(user.username, style: AppTextStyles.h2),
                  const SizedBox(width: 4),
                  const Icon(Icons.verified, color: AppColors.primary, size: 20),
                ],
              ),
              Text(
                'Product Designer',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              Text(
                'Senior Designer • NYC',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        // View Public Profile & Save Button
        Row(
          children: [
            // Eye Icon - View Public Profile
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PublicProfileViewScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.remove_red_eye_outlined, color: AppColors.textSecondary),
            ),
            // Save Button
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile saved successfully!'),
                    backgroundColor: AppColors.success,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.save, color: Colors.white, size: 18),
                    const SizedBox(width: 4),
                    Text('Save', style: AppTextStyles.button.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}


