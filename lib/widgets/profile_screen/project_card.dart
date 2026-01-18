import '../../models/project_model.dart';
import '../../screens/edit_project_screen.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../widgets/common/proof_dialog.dart';
import 'package:flutter/material.dart';

class ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final bool isSelected;
  final bool? isInPortfolio;
  final VoidCallback? onVisibilityToggle;

  const ProjectCard({
    super.key,
    required this.project,
    this.isSelected = false,
    this.isInPortfolio,
    this.onVisibilityToggle,
  });

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  late bool isVisible;

  @override
  void initState() {
    super.initState();
    isVisible = widget.project.isVisible;
  }

  @override
  void didUpdateWidget(ProjectCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.project.isVisible != oldWidget.project.isVisible) {
      isVisible = widget.project.isVisible;
    }
  }

  String _formatDateRange() {
    if (widget.project.startYear == null) return '';
    final start = widget.project.startYear!;
    if (widget.project.currentlyWorking) return '$start — Present';
    final end = widget.project.endYear ?? '';
    return end.isNotEmpty ? '$start — $end' : start;
  }

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isInPortfolio ?? isVisible;

    return Material(
      elevation: isActive ? 8 : 0, // Increased elevation for 3D effect
      shadowColor:
          isActive ? AppColors.primary.withOpacity(0.3) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive || widget.isSelected
                ? const Color(0xFF00E676)
                : AppColors.border.withOpacity(0.4),
            width: isActive || widget.isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Image / Preview Area
            Stack(
              children: [
                Container(
                  height: 130,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.Green.withOpacity(0.4),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.layers_outlined,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                /// Dynamic Verification Status
                Positioned(
                  top: 10,
                  left: 10,
                  child: (widget.project.verificationStatus.toLowerCase() ==
                              'approved' ||
                          widget.project.verificationStatus.toLowerCase() ==
                              'verified')
                      ? GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => ProofDialog(
                                itemId: widget.project.id,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.project.verificationStatus.toUpperCase(),
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.project.verificationStatus.toUpperCase(),
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.black87,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ),

                /// Absolute Icons at Top Right
                Positioned(
                  top: 4,
                  right: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// Eye Icon
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: widget.onVisibilityToggle ??
                            () async {
                              setState(() => isVisible = !isVisible);
                              try {
                                await ApiService().updateProject(
                                    widget.project.id,
                                    {'isVisible': isVisible});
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
                      const SizedBox(width: 4),

                      /// Edit Icon
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditProjectScreen(project: widget.project),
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

            /// Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.project.title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (_formatDateRange().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _formatDateRange(),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                  if (widget.project.description != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      widget.project.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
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
