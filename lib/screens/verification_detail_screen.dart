import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/verification_request_model.dart';
import '../providers/verification_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';

class VerificationDetailScreen extends ConsumerWidget {
  final VerificationRequestModel request;

  const VerificationDetailScreen({Key? key, required this.request})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final bool isOutgoing = request.requesterId == currentUser?.id;
    final bool isPending = request.status == VerificationStatus.pending;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Verification Request', style: AppTextStyles.h3),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: AppColors.lightGreen,
                        backgroundImage: request.requesterAvatar != null
                            ? NetworkImage(request.requesterAvatar!)
                            : null,
                        child: request.requesterAvatar == null
                            ? Text(
                                (request.requesterName ?? 'U')[0].toUpperCase(),
                                style: AppTextStyles.h1.copyWith(
                                    color: AppColors.primary, fontSize: 36),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: request.status == VerificationStatus.approved
                                ? AppColors.verified
                                : AppColors.pending,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            request.status == VerificationStatus.approved
                                ? Icons.verified
                                : Icons.hourglass_empty,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(request.requesterName ?? 'Unknown',
                      style: AppTextStyles.h2),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (request.status == VerificationStatus.approved
                              ? AppColors.verified
                              : AppColors.pending)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '● ${request.status.toString().split('.').last.toUpperCase()} VERIFICATION',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: request.status == VerificationStatus.approved
                            ? AppColors.verified
                            : AppColors.pending,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    request.getDisplaySubtitle(),
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: AppColors.primary),
                  ),
                  SizedBox(height: 24),
                  Text(
                    isOutgoing
                        ? 'You have requested ${request.verifierNamePopulated ?? request.verifierName ?? "the verifier"} to verify your ${request.itemType.toString().split('.').last} at ${request.getDisplaySubtitle()}.'
                        : '${request.requesterName ?? 'User'} has requested you to verify their ${request.itemType.toString().split('.').last} at ${request.getDisplaySubtitle()}.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            _DetailItem(label: 'Item', value: request.getDisplayTitle()),
            _DetailItem(
                label: 'Type',
                value:
                    request.itemType.toString().split('.').last.toUpperCase()),
            _DetailItem(label: 'Message', value: request.message),
            if (request.documentUrl != null)
              _DetailItem(
                  label: 'Document',
                  value: 'View Proof',
                  isLink: true,
                  url: request.documentUrl!),
            SizedBox(height: 24),
            if (!isOutgoing && isPending) ...[
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Add a note (optional)',
                        style: AppTextStyles.bodyMedium
                            .copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 12),
                    TextField(
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText:
                            'Write a brief professional note to accompany your verification...',
                        hintStyle: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textTertiary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.divider),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.divider),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    ref
                        .read(verificationProvider.notifier)
                        .approveRequest(request.id);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Verification approved successfully'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Confirm & Verify', style: AppTextStyles.button),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {
                    ref
                        .read(verificationProvider.notifier)
                        .denyRequest(request.id);
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.divider),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    'Decline Request',
                    style: AppTextStyles.button
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ] else if (isOutgoing && isPending) ...[
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () {
                    ref
                        .read(verificationProvider.notifier)
                        .cancelOutgoingRequest(request.id);
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.error),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    'Cancel Request',
                    style:
                        AppTextStyles.button.copyWith(color: AppColors.error),
                  ),
                ),
              ),
            ],
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shield_outlined,
                    size: 16, color: AppColors.textTertiary),
                SizedBox(width: 4),
                Text(
                  'SECURED BY PROFESSIONALNET',
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isLink;
  final String? url;

  const _DetailItem({
    required this.label,
    required this.value,
    this.isLink = false,
    this.url,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: isLink
                ? InkWell(
                    onTap: () {
                      // Handle opening URL (e.g. using url_launcher)
                    },
                    child: Text(
                      value,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                : Text(value, style: AppTextStyles.bodyMedium),
          ),
        ],
      ),
    );
  }
}
