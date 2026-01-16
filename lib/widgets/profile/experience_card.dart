import 'package:flutter/material.dart';
import '../../models/experience_model.dart';
import '../../screens/edit_exprience_screen.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class ExperienceCard extends StatefulWidget {
  final ExperienceModel experience;

  const ExperienceCard({super.key, required this.experience});

  @override
  State<ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<ExperienceCard> {
  bool isVisible = true; // default ON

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
            builder: (_) => EditExperienceScreen(experience: widget.experience),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.business, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.experience.title,
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.experience.company,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDateRange(),
                    style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary, fontSize: 11),
                  ),
                  if (widget.experience.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.experience.description!,
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'VERIFIED',
                      style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() {
                      isVisible = !isVisible;
                    });
                  },
                  icon: Icon(
                    isVisible ? Icons.remove_red_eye_outlined : Icons.visibility_off_outlined,
                    color: isVisible ? AppColors.primary : AppColors.iconGray,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 2),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditExperienceScreen(experience: widget.experience),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.iconGray),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
