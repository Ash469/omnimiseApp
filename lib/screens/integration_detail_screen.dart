import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/integration_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../models/integration_model.dart';
import '../providers/portfolio_provider.dart';

class IntegrationDetailScreen extends ConsumerWidget {
  final IntegrationModel integration;

  const IntegrationDetailScreen({super.key, required this.integration});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isConnected = integration.status == IntegrationStatus.connected;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(integration.name, style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Integration Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: _getIntegrationIcon(integration.icon),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(integration.name, style: AppTextStyles.h2),
                        const SizedBox(height: 4),
                        Text(
                          integration.description,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isConnected ? AppColors.lightGreen : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isConnected ? 'CONNECTED' : 'DISCONNECTED',
                      style: AppTextStyles.caption.copyWith(
                        color: isConnected ? AppColors.primary : AppColors.textTertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (isConnected) ...[
              // Sync Status
              Text('Sync Status', style: AppTextStyles.h3),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.sync, color: AppColors.primary, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Last Synced', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            integration.lastSynced != null
                                ? DateFormat('MMM dd, yyyy - hh:mm a').format(integration.lastSynced!)
                                : 'Never',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(integrationListProvider.notifier).syncIntegration(integration.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Syncing data...')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text('Sync Now', style: AppTextStyles.button.copyWith(fontSize: 12)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Stats (if available)
              if (integration.syncData != null) ...[
                Text('Statistics', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: integration.syncData!.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatKey(entry.key),
                              style: AppTextStyles.bodyMedium,
                            ),
                            Text(
                              entry.value.toString(),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ],

            // Connection Actions
            Text('Actions', style: AppTextStyles.h3),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  if (!isConnected)
                    ListTile(
                      leading: const Icon(Icons.link, color: AppColors.primary),
                      title: Text('Connect Account', style: AppTextStyles.bodyMedium),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.iconGray),
                      onTap: () {
                        ref.read(integrationListProvider.notifier).connectIntegration(integration.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${integration.name} connected successfully!')),
                        );
                        Navigator.pop(context);
                      },
                    ),
                  if (isConnected) ...[
                    ListTile(
                      leading: const Icon(Icons.settings, color: AppColors.textSecondary),
                      title: Text('Settings', style: AppTextStyles.bodyMedium),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.iconGray),
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.link_off, color: AppColors.error),
                      title: Text(
                        'Disconnect',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.iconGray),
                      onTap: () {
                        _showDisconnectDialog(context, ref);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // About Integration
            Text('About', style: AppTextStyles.h3),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This integration syncs your ${integration.name} profile data to display live stats and verified contributions on your professional profile.',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.lock, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        'SECURE & VERIFIED DATA CONNECTION',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getIntegrationIcon(String icon) {
    switch (icon.toLowerCase()) {
      case 'github':
        return const Icon(Icons.code, size: 32, color: AppColors.primary);
      case 'leetcode':
        return const Icon(Icons.terminal, size: 32, color: AppColors.primary);
      case 'codeforces':
        return const Icon(Icons.emoji_events, size: 32, color: AppColors.primary);
      case 'hackerrank':
        return const Icon(Icons.military_tech, size: 32, color: AppColors.primary);
      default:
        return const Icon(Icons.integration_instructions, size: 32, color: AppColors.primary);
    }
  }

  String _formatKey(String key) {
    return key
        .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(0)}')
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
        .join(' ')
        .trim();
  }

  void _showDisconnectDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Disconnect ${integration.name}?', style: AppTextStyles.h3),
        content: Text(
          'Your stats will no longer be displayed on your profile. You can reconnect anytime.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(integrationListProvider.notifier).disconnectIntegration(integration.id);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${integration.name} disconnected')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }
}