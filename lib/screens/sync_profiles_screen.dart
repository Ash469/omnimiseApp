import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/integration_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/integration/integration_detailed_card.dart';
import '../screens/integration_detail_screen.dart';

class SyncProfilesScreen extends ConsumerWidget {
  const SyncProfilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final integrations = ref.watch(integrationListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Sync Profiles', style: AppTextStyles.h2),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connect Coding Profiles', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text(
              'Sync your accounts to display live stats and verified contributions on your professional profile.',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: 24),

            // Integration Cards
            ...integrations.map((integration) =>
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: IntegrationCard(
                    integration: integration,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => IntegrationDetailScreen(
                            integration: integration,
                          ),
                        ),
                      );
                    },
                    onAdd: () {
                      ref.read(integrationListProvider.notifier)
                          .connectIntegration(integration.id);
                    },
                  ),
                ),
            ).toList(),

            const SizedBox(height: 20),

            // Security Note
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'SECURE & VERIFIED DATA CONNECTION',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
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

