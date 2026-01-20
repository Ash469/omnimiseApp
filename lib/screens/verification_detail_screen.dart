import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/verification_request_model.dart';
import '../providers/verification_provider.dart';
import '../providers/user_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/custom_app_bar.dart';

class VerificationDetailScreen extends ConsumerStatefulWidget {
  final VerificationRequestModel request;
  final bool isOrgView;

  const VerificationDetailScreen({
    Key? key,
    required this.request,
    this.isOrgView = false,
  }) : super(key: key);

  @override
  ConsumerState<VerificationDetailScreen> createState() =>
      _VerificationDetailScreenState();
}

class _VerificationDetailScreenState
    extends ConsumerState<VerificationDetailScreen> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final bool isOutgoing = widget.request.requesterId == currentUser?.id;
    final bool isPending = widget.request.status == VerificationStatus.pending;

    // Show actions if it's an incoming request OR we are viewing from an organization dashboard
    final bool showActions = (widget.isOrgView || !isOutgoing) && isPending;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
          title: 'Verification Request', showBackButton: true),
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
                        backgroundImage: widget.request.requesterAvatar != null
                            ? NetworkImage(widget.request.requesterAvatar!)
                            : null,
                        child: widget.request.requesterAvatar == null
                            ? Text(
                                (widget.request.requesterName ?? 'U')[0]
                                    .toUpperCase(),
                                style: AppTextStyles.h1.copyWith(
                                    color: AppColors.primary, fontSize: 36),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.request.status ==
                                    VerificationStatus.approved
                                ? AppColors.verified
                                : AppColors.pending,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.request.status == VerificationStatus.approved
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
                  Text(widget.request.requesterName ?? 'Unknown',
                      style: AppTextStyles.h2),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color:
                          (widget.request.status == VerificationStatus.approved
                                  ? AppColors.verified
                                  : AppColors.pending)
                              .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '● ${widget.request.status.toString().split('.').last.toUpperCase()} VERIFICATION',
                      style: AppTextStyles.bodySmall.copyWith(
                        color:
                            widget.request.status == VerificationStatus.approved
                                ? AppColors.verified
                                : AppColors.pending,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.request.getDisplaySubtitle(),
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isOutgoing && !widget.isOrgView
                        ? 'You have requested ${widget.request.verifierNamePopulated ?? widget.request.verifierName ?? "the verifier"} to verify your ${widget.request.itemType.toString().split('.').last} at ${widget.request.getDisplaySubtitle()}.'
                        : '${widget.request.requesterName ?? 'User'} has requested ${widget.isOrgView ? "your organization" : "you"} to verify their ${widget.request.itemType.toString().split('.').last} at ${widget.request.getDisplaySubtitle()}.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _DetailItem(label: 'Item', value: widget.request.getDisplayTitle()),
            _DetailItem(
                label: 'Type',
                value: widget.request.itemType
                    .toString()
                    .split('.')
                    .last
                    .toUpperCase()),
            _DetailItem(label: 'Message', value: widget.request.message),
            if (widget.request.documentUrl != null)
              _DetailItem(
                  label: 'Document',
                  value: 'View Proof',
                  isLink: true,
                  url: widget.request.documentUrl!),
            const SizedBox(height: 24),
            if (showActions) ...[
              Container(
                padding: const EdgeInsets.all(16),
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
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText:
                            'Write a brief professional note to accompany your verification...',
                        hintStyle: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textTertiary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.divider),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.divider),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    await ref
                        .read(verificationProvider.notifier)
                        .approveRequest(widget.request.id,
                            remarks: _noteController.text);
                    if (mounted) Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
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
                      const Icon(Icons.check_circle,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text('Confirm & Verify', style: AppTextStyles.button),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () async {
                    await ref.read(verificationProvider.notifier).denyRequest(
                        widget.request.id,
                        remarks: _noteController.text);
                    if (mounted) Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.divider),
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
            ] else if (isOutgoing && isPending && !widget.isOrgView) ...[
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () async {
                    await ref
                        .read(verificationProvider.notifier)
                        .cancelOutgoingRequest(widget.request.id);
                    if (mounted) Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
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
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shield_outlined,
                    size: 16, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(
                  'SECURED BY ProfessionalNet',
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
