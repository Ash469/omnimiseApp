import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class ProfileHeader extends StatelessWidget {
  final UserModel user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Avatar
        Stack(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: user.avatarUrl != null
                  ? NetworkImage(user.avatarUrl!)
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
        // Save/View Button
        Row(
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.visibility_outlined, color: AppColors.textSecondary),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bookmark_border, color: Colors.white, size: 18),
                  const SizedBox(width: 4),
                  Text('Save', style: AppTextStyles.button.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}