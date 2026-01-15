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
            color: isConnected ? AppColors.primary.withOpacity(0.3) : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Integration Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isConnected ? AppColors.lightGreen : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: _getIntegrationIcon(integration.icon, isConnected),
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
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    integration.description,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isConnected && integration.lastSynced != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.sync, size: 12, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Last synced: ${_formatLastSynced(integration.lastSynced!)}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.primary),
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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






// class _IntegrationCard extends StatelessWidget {
//   final IntegrationModel integration;
//   final VoidCallback onConnect;
//   final VoidCallback onSync;
//   final VoidCallback onDisconnect;
//
//   const _IntegrationCard({
//     required this.integration,
//     required this.onConnect,
//     required this.onSync,
//     required this.onDisconnect,
//   });
//
//   IconData _getIcon() {
//     switch (integration.name) {
//       case 'GitHub':
//         return Icons.code;
//       case 'LeetCode':
//         return Icons.terminal;
//       case 'Codeforces':
//         return Icons.emoji_events;
//       case 'HackerRank':
//         return Icons.verified;
//       default:
//         return Icons.integration_instructions;
//     }
//   }
//
//   Color _getIconColor() {
//     switch (integration.name) {
//       case 'GitHub':
//         return Colors.black;
//       case 'LeetCode':
//         return const Color(0xFFFFA116);
//       case 'Codeforces':
//         return const Color(0xFF1F8ACB);
//       case 'HackerRank':
//         return const Color(0xFF00EA64);
//       default:
//         return AppColors.primary;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isConnected = integration.status == IntegrationStatus.connected;
//
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: isConnected ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 2) : null,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: _getIconColor().withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(_getIcon(), color: _getIconColor(), size: 24),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Text(integration.name, style: AppTextStyles.h3.copyWith(fontSize: 16)),
//                         if (isConnected) ...[
//                           const SizedBox(width: 8),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: AppColors.lightGreen,
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Container(
//                                   width: 6,
//                                   height: 6,
//                                   decoration: const BoxDecoration(
//                                     color: AppColors.primary,
//                                     shape: BoxShape.circle,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   'Connected',
//                                   style: AppTextStyles.caption.copyWith(
//                                     color: AppColors.primary,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       integration.description,
//                       style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//
//           if (isConnected) ...[
//             const SizedBox(height: 16),
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: AppColors.background,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('Last synced', style: AppTextStyles.caption),
//                         const SizedBox(height: 4),
//                         Text(
//                           integration.lastSynced != null
//                               ? _formatLastSynced(integration.lastSynced!)
//                               : 'Never',
//                           style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
//                         ),
//                       ],
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: onDisconnect,
//                     icon: const Icon(Icons.settings, color: AppColors.iconGray),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
//             SizedBox(
//               width: double.infinity,
//               child: OutlinedButton.icon(
//                 onPressed: onSync,
//                 icon: const Icon(Icons.sync, size: 18),
//                 label: const Text('Sync Now'),
//                 style: OutlinedButton.styleFrom(
//                   foregroundColor: AppColors.primary,
//                   side: const BorderSide(color: AppColors.primary),
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 ),
//               ),
//             ),
//           ] else ...[
//             const SizedBox(height: 16),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: onConnect,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.primary,
//                   foregroundColor: Colors.white,
//                   elevation: 0,
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 ),
//                 child: Text('Connect Account', style: AppTextStyles.button),
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   String _formatLastSynced(DateTime dateTime) {
//     final now = DateTime.now();
//     final difference = now.difference(dateTime);
//
//     if (difference.inMinutes < 60) {
//       return 'Today, ${DateFormat('h:mm a').format(dateTime)}';
//     } else if (difference.inHours < 24) {
//       return 'Today, ${DateFormat('h:mm a').format(dateTime)}';
//     } else {
//       return DateFormat('MMM d, h:mm a').format(dateTime);
//     }
//   }
// }
