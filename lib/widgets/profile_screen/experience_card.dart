import 'package:flutter/material.dart';
import '../../models/experience_model.dart';
import '../../screens/edit_exprience_screen.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../widgets/common/proof_dialog.dart';

class ExperienceCard extends StatefulWidget {
  final ExperienceModel experience;
  final bool? isInPortfolio;
  final VoidCallback? onVisibilityToggle;

  const ExperienceCard({
    super.key,
    required this.experience,
    this.isInPortfolio,
    this.onVisibilityToggle,
  });

  @override
  State<ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<ExperienceCard> {
  late bool isVisible;

  @override
  void initState() {
    super.initState();
    isVisible = widget.experience.isVisible;
  }

  @override
  void didUpdateWidget(ExperienceCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.experience.isVisible != oldWidget.experience.isVisible) {
      isVisible = widget.experience.isVisible;
    }
  }

  String _formatDateRange() {
    final startYear = widget.experience.startYear.toString();
    if (widget.experience.currentlyWorking) {
      return '$startYear — Present';
    }
    final endYear = widget.experience.endYear?.toString() ?? '';
    return '$startYear — $endYear';
  }

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isInPortfolio ?? isVisible;

    return Material(
      elevation: isActive ? 8 : 0, // Increased elevation for 3D effect
      shadowColor:
          isActive ? AppColors.primary.withOpacity(0.3) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: isActive ? Colors.white : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? const Color(0xFF00E676)
                : AppColors.border.withOpacity(0.5),
            width: isActive ? 1.5 : 1.0,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(13),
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
                        /// Title + Verified
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    right: 60), // Space for icons
                                child: Text(
                                  widget.experience.title,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),

                        /// Dynamic Verification Status
                        if (widget.experience.verificationStatus
                                    .toLowerCase() ==
                                'approved' ||
                            widget.experience.verificationStatus
                                    .toLowerCase() ==
                                'verified')
                          GestureDetector(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => ProofDialog(
                                  itemId: widget.experience.id,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.lightGreen,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    widget.experience.verificationStatus
                                        .toUpperCase(),
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.info_outline,
                                      size: 10, color: AppColors.primary),
                                ],
                              ),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              widget.experience.verificationStatus
                                  .toUpperCase(),
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ),

                        const SizedBox(height: 6),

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
                            style:
                                AppTextStyles.bodySmall.copyWith(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// Absolute Icon Positioning
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  /// Eye
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: widget.onVisibilityToggle ??
                        () async {
                          setState(() => isVisible = !isVisible);
                          try {
                            await ApiService().updateExperience(
                                widget.experience.id, {'isVisible': isVisible});
                          } catch (e) {
                            setState(() => isVisible = !isVisible);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Failed to update visibility: $e')),
                              );
                            }
                          }
                        },
                    icon: Icon(
                      (widget.isInPortfolio ?? isVisible)
                          ? Icons.remove_red_eye_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: (widget.isInPortfolio ?? isVisible)
                          ? const Color(0xFF00E676)
                          : AppColors.iconGray,
                    ),
                  ),
                  const SizedBox(width: 8),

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
                      size: 20,
                      color: AppColors.iconGray,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
