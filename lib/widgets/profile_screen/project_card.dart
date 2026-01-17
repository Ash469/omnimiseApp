import '../../models/project_model.dart';
import '../../screens/edit_project_screen.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'package:flutter/material.dart';

class ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final bool isSelected;

  const ProjectCard({super.key,
    required this.project,
    this.isSelected = false,});

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool isVisible = true;

  String _formatDateRange() {
    if (widget.project.startYear == null) return '';
    final start = widget.project.startYear.toString();
    if (widget.project.isCurrentlyWorking) return '$start — Present';
    final end = widget.project.endYear?.toString() ?? '';
    return end.isNotEmpty ? '$start — $end' : start;
  }

  void _openEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProjectScreen(project: widget.project),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openEdit(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.isSelected
                ? AppColors.primary
                : AppColors.border.withOpacity(0.4),
            width: widget.isSelected ? 2 : 1,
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

                /// VERIFIED
                if (widget.project.portfolioHighlight)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'VERIFIED',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                /// Eye Icon
                Positioned(
                  top: 4,
                  right: 10,
                  child: IconButton(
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
                    widget.project.name,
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
