import 'package:flutter/material.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class IntegrationRow extends StatelessWidget {
  final String name;
  final bool isLive;

  const IntegrationRow({
    super.key,
    required this.name,
    required this.isLive,
  });

  IconData _getIcon() {
    switch (name.toLowerCase()) {
      case 'github':
        return Icons.catching_pokemon; // closest clean GitHub-style icon
      case 'leetcode':
        return Icons.code;
      case 'codeforces':
        return Icons.bar_chart_rounded;
      default:
        return Icons.link;
    }
  }

  Color _getIconBg() {
    switch (name.toLowerCase()) {
      case 'github':
        return const Color(0xFFEFF6F6);
      case 'leetcode':
        return const Color(0xFFF4F6FB);
      case 'codeforces':
        return const Color(0xFFF4F6FB);
      default:
        return AppColors.lightGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getIconBg(),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getIcon(),
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (isLive)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'LIVE',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.border.withOpacity(0.6),
                ),
              ),
              child: Text(
                'CONNECT',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  letterSpacing: 0.6,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
