import 'package:flutter/material.dart';
import '../../models/project_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback? onTap;

  const ProjectCard({
    super.key,
    required this.project,
    this.onTap,
  });

  String _formatDateRange() {
    if (project.startYear == null) return '';

    final startYear = project.startYear.toString();
    if (project.isCurrentlyWorking) {
      return '$startYear – Present';
    }
    final endYear = project.endYear?.toString() ?? '';
    return endYear.isNotEmpty ? '$startYear – $endYear' : startYear;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: project.portfolioHighlight
              ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 2)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Project Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.folder_open, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                // Project Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              project.name,
                              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (project.portfolioHighlight)
                            const Icon(Icons.star, color: AppColors.primary, size: 20),
                        ],
                      ),
                      if (_formatDateRange().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          _formatDateRange(),
                          style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ],
                  ),
                ),
                // Edit Icon
                IconButton(
                  onPressed: onTap,
                  icon: const Icon(Icons.edit_outlined, color: AppColors.iconGray, size: 20),
                ),
              ],
            ),
            if (project.description != null) ...[
              const SizedBox(height: 12),
              Text(
                project.description!,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (project.techStack.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: project.techStack.take(3).map((tech) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tech,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            if (project.projectUrl != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.link, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      project.projectUrl!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}