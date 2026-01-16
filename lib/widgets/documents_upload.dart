import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';

class DocumentUpload extends StatelessWidget {
  const DocumentUpload({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, // ✅ FULL WIDTH
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          radius: const Radius.circular(16),
          color: AppColors.primary.withOpacity(0.4),
          strokeWidth: 1.5,
          dashPattern: const [6, 4],
        ),
        child: Container(
          width: double.infinity, // ✅ IMPORTANT
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.15),
                ),
                child: const Icon(
                  Icons.cloud_upload_outlined,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Upload Degree/Transcript',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'PDF, JPG or PNG (max. 5MB)',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
