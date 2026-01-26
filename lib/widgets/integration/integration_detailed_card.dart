import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/integration_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class IntegrationCard extends StatelessWidget {
  final IntegrationModel integration;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;

  const IntegrationCard({
    super.key,
    required this.integration,
    this.onTap,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final bool isConnected = integration.status == IntegrationStatus.connected;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isConnected
                ? AppColors.primary.withOpacity(0.3)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Integration Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color:
                    isConnected ? AppColors.lightGreen : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: _getIntegrationIcon(integration.name, isConnected),
              ),
            ),
            const SizedBox(width: 12),
            // Integration Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    integration.name,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    integration.description,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isConnected && integration.lastSynced != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.sync,
                            size: 12, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Last synced: ${_formatLastSynced(integration.lastSynced!)}',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // Status/Action Button
            if (isConnected)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'CONNECTED',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              IconButton(
                onPressed: onAdd,
                icon: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _getIntegrationIcon(String icon, bool isConnected) {
    final color = isConnected ? AppColors.primary : AppColors.iconGray;

    switch (icon.toLowerCase()) {
      case 'github':
        return Icon(Icons.code, size: 24, color: color);
      case 'leetcode':
        return Icon(Icons.terminal, size: 24, color: color);
      case 'codeforces':
        return Icon(Icons.emoji_events, size: 24, color: color);
      case 'hackerrank':
        return Icon(Icons.military_tech, size: 24, color: color);
      default:
        return Icon(Icons.integration_instructions, size: 24, color: color);
    }
  }

  String _formatLastSynced(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(date);
    }
  }
}
