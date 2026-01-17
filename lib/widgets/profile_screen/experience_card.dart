import '../../models/experience_model.dart';
import '../../screens/edit_exprience_screen.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'package:flutter/material.dart';

class ExperienceCard extends StatefulWidget {
  final ExperienceModel experience;

  const ExperienceCard({super.key, required this.experience});

  @override
  State<ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<ExperienceCard> {
  bool isVisible = true;

  String _formatDateRange() {
    final startYear = widget.experience.startYear.toString();
    if (widget.experience.isCurrentRole) {
      return '$startYear — Present';
    }
    final endYear = widget.experience.endYear?.toString() ?? '';
    return '$startYear — $endYear';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                EditExperienceScreen(experience: widget.experience),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Left Business Icon
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withOpacity(0.5)),
              ),
              child: const Icon(
                Icons.business,
                size: 22,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 12),

            /// Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Title + Verified + Actions
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      /// Title
                      Flexible(
                        child: Text(
                          widget.experience.title,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      /// VERIFIED
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'VERIFIED',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ),

                      const SizedBox(width: 1),

                      /// Eye
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() => isVisible = !isVisible);
                        },
                        icon: Icon(
                          isVisible
                              ? Icons.remove_red_eye_outlined
                              : Icons.visibility_off_outlined,
                          size: 18,
                          color: isVisible
                              ? AppColors.primary
                              : AppColors.iconGray,
                        ),
                      ),

                      /// Edit
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditExperienceScreen(
                                  experience: widget.experience),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppColors.iconGray,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  /// Company
                  Text(
                    widget.experience.company,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),

                  /// Date
                  Text(
                    _formatDateRange(),
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                  ),

                  /// Description
                  if (widget.experience.description != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      widget.experience.description!,
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
