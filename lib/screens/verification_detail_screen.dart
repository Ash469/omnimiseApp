import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/verification_request_model.dart';
import '../providers/verification_provider.dart';
import '../providers/user_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/colors.dart';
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
    final isDark = ref.watch(themeProvider);
    final bool isOutgoing = widget.request.requesterId == currentUser?.id;
    final bool isPending = widget.request.status == VerificationStatus.pending;

    final bool showActions = (widget.isOrgView || !isOutgoing) && isPending;

    final bgColor = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE8EBF0);
    final cardColor = isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0);
    final textColor = isDark ? Colors.grey.shade100 : Colors.grey.shade900;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade700;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: CustomAppBar(
        title: 'Verification Request',
        showBackButton: true,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
              size: 22,
            ),
            onPressed: () {
              ref.read(themeProvider.notifier).state = !isDark;
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Card
            Neumorphic(
              style: NeumorphicStyle(
                depth: isDark ? 5 : 8,
                intensity: isDark ? 0.5 : 0.7,
                surfaceIntensity: 0.2,
                boxShape:
                NeumorphicBoxShape.roundRect(BorderRadius.circular(22)),
                color: cardColor,
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Neumorphic(
                        style: NeumorphicStyle(
                          depth: isDark ? 5 : 8,
                          intensity: isDark ? 0.5 : 0.7,
                          surfaceIntensity: 0.15,
                          boxShape: const NeumorphicBoxShape.circle(),
                          color: cardColor,
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.transparent,
                          backgroundImage: widget.request.requesterAvatar != null
                              ? NetworkImage(widget.request.requesterAvatar!)
                              : null,
                          child: widget.request.requesterAvatar == null
                              ? Text(
                            (widget.request.requesterName ?? 'U')[0]
                                .toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 35,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Neumorphic(
                          style: NeumorphicStyle(
                            depth: 4,
                            intensity: 0.7,
                            boxShape: const NeumorphicBoxShape.circle(),
                            color: widget.request.status ==
                                VerificationStatus.approved
                                ? const Color(0xFF10B981)
                                : const Color(0xFFFBBF24),
                          ),
                          padding: const EdgeInsets.all(7),
                          child: Icon(
                            widget.request.status == VerificationStatus.approved
                                ? Icons.verified_rounded
                                : Icons.schedule_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.request.requesterName ?? 'Unknown',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Neumorphic(
                    style: NeumorphicStyle(
                      depth: -2,
                      intensity: isDark ? 0.4 : 0.6,
                      boxShape: NeumorphicBoxShape.roundRect(
                          BorderRadius.circular(12)),
                      color:
                      (widget.request.status == VerificationStatus.approved
                          ? const Color(0xFF10B981)
                          : const Color(0xFFFBBF24))
                          .withOpacity(0.15),
                    ),
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.request.status ==
                                VerificationStatus.approved
                                ? const Color(0xFF10B981)
                                : const Color(0xFFFBBF24),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.request.status.toString().split('.').last.toUpperCase()} VERIFICATION',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: widget.request.status ==
                                VerificationStatus.approved
                                ? const Color(0xFF10B981)
                                : const Color(0xFFFBBF24),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.request.getDisplaySubtitle(),
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: isDark
                          ? Colors.grey.shade800.withOpacity(0.3)
                          : Colors.grey.shade200.withOpacity(0.5),
                    ),
                    child: Text(
                      isOutgoing && !widget.isOrgView
                          ? 'You have requested ${widget.request.verifierNamePopulated ?? widget.request.verifierName ?? "the verifier"} to verify your ${widget.request.itemType.toString().split('.').last} at ${widget.request.getDisplaySubtitle()}.'
                          : '${widget.request.requesterName ?? 'User'} has requested ${widget.isOrgView ? "your organization" : "you"} to verify their ${widget.request.itemType.toString().split('.').last} at ${widget.request.getDisplaySubtitle()}.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: subtextColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // Details
            _DetailItem(
              label: 'Item',
              value: widget.request.getDisplayTitle(),
              isDark: isDark,
            ),
            _DetailItem(
              label: 'Type',
              value: widget.request.itemType
                  .toString()
                  .split('.')
                  .last
                  .toUpperCase(),
              isDark: isDark,
            ),
            _DetailItem(
              label: 'Message',
              value: widget.request.message,
              isDark: isDark,
            ),
            if (widget.request.documentUrl != null)
              _DetailItem(
                label: 'Document',
                value: 'View Proof',
                isLink: true,
                url: widget.request.documentUrl!,
                isDark: isDark,
              ),
            const SizedBox(height: 15),

            // Actions Section
            if (showActions) ...[
              Neumorphic(
                style: NeumorphicStyle(
                  depth: isDark ? 4 : 6,
                  intensity: isDark ? 0.5 : 0.7,
                  surfaceIntensity: 0.2,
                  boxShape:
                  NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
                  color: cardColor,
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add a note (optional)',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Neumorphic(
                      style: NeumorphicStyle(
                        depth: isDark ? -2 : -4,
                        intensity: isDark ? 0.4 : 0.6,
                        surfaceIntensity: 0.1,
                        boxShape: NeumorphicBoxShape.roundRect(
                            BorderRadius.circular(14)),
                        color: cardColor,
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: TextField(
                        controller: _noteController,
                        maxLines: 4,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                        ),
                        decoration: InputDecoration(
                          hintText:
                          'Write a brief professional note to accompany your verification...',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: NeumorphicButton(
                  onPressed: () async {
                    await ref
                        .read(verificationProvider.notifier)
                        .approveRequest(
                      widget.request.id,
                      remarks: _noteController.text,
                    );
                    if (mounted) Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Verification approved successfully',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: const Color(0xFF10B981),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  style: NeumorphicStyle(
                    depth: 5,
                    intensity: 0.7,
                    boxShape: NeumorphicBoxShape.roundRect(
                        BorderRadius.circular(16)),
                    color: AppColors.primary,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Confirm & Verify',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: NeumorphicButton(
                  onPressed: () async {
                    await ref.read(verificationProvider.notifier).denyRequest(
                        widget.request.id,
                        remarks: _noteController.text);
                    if (mounted) Navigator.pop(context);
                  },
                  style: NeumorphicStyle(
                    depth: 5,
                    intensity: isDark ? 0.5 : 0.7,
                    boxShape: NeumorphicBoxShape.roundRect(
                        BorderRadius.circular(16)),
                    color: cardColor,
                  ),
                  child: Text(
                    'Decline Request',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                  ),
                ),
              ),
            ] else if (isOutgoing && isPending && !widget.isOrgView) ...[
              SizedBox(
                width: double.infinity,
                height: 58,
                child: NeumorphicButton(
                  onPressed: () async {
                    await ref
                        .read(verificationProvider.notifier)
                        .cancelOutgoingRequest(widget.request.id);
                    if (mounted) Navigator.pop(context);
                  },
                  style: NeumorphicStyle(
                    depth: 5,
                    intensity: isDark ? 0.5 : 0.7,
                    boxShape: NeumorphicBoxShape.roundRect(
                      BorderRadius.circular(16),
                    ),
                    color: cardColor,
                  ),
                  child: Center( // ✅ THIS IS REQUIRED
                    child: Text(
                      'Cancel Request',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
                ),
                const SizedBox(width: 6),
                Text(
                  'SECURED BY PROFESSIONALNET',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
                  ),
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
  final bool isDark;

  const _DetailItem({
    required this.label,
    required this.value,
    this.isLink = false,
    this.url,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0);
    final textColor = isDark ? Colors.grey.shade200 : Colors.grey.shade800;

    return Neumorphic(
      margin: const EdgeInsets.only(bottom: 14),
      style: NeumorphicStyle(
        depth: isDark ? 4 : 5,
        intensity: isDark ? 0.5 : 0.7,
        surfaceIntensity: 0.2,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
        color: cardColor,
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: isLink
                ? GestureDetector(
              onTap: () {
                // Handle opening URL (e.g. using url_launcher)
              },
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            )
                : Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}




// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../models/verification_request_model.dart';
// import '../providers/verification_provider.dart';
// import '../providers/user_provider.dart';
// import '../utils/colors.dart';
// import '../utils/text_styles.dart';
// import '../widgets/custom_app_bar.dart';
//
// class VerificationDetailScreen extends ConsumerStatefulWidget {
//   final VerificationRequestModel request;
//   final bool isOrgView;
//
//   const VerificationDetailScreen({
//     Key? key,
//     required this.request,
//     this.isOrgView = false,
//   }) : super(key: key);
//
//   @override
//   ConsumerState<VerificationDetailScreen> createState() =>
//       _VerificationDetailScreenState();
// }
//
// class _VerificationDetailScreenState
//     extends ConsumerState<VerificationDetailScreen> {
//   final TextEditingController _noteController = TextEditingController();
//
//   @override
//   void dispose() {
//     _noteController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final currentUser = ref.watch(currentUserProvider);
//     final bool isOutgoing = widget.request.requesterId == currentUser?.id;
//     final bool isPending = widget.request.status == VerificationStatus.pending;
//
//     // Show actions if it's an incoming request OR we are viewing from an organization dashboard
//     final bool showActions = (widget.isOrgView || !isOutgoing) && isPending;
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: const CustomAppBar(
//           title: 'Verification Request', showBackButton: true),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Column(
//                 children: [
//                   Stack(
//                     children: [
//                       CircleAvatar(
//                         radius: 60,
//                         backgroundColor: AppColors.lightGreen,
//                         backgroundImage: widget.request.requesterAvatar != null
//                             ? NetworkImage(widget.request.requesterAvatar!)
//                             : null,
//                         child: widget.request.requesterAvatar == null
//                             ? Text(
//                                 (widget.request.requesterName ?? 'U')[0]
//                                     .toUpperCase(),
//                                 style: AppTextStyles.h1.copyWith(
//                                     color: AppColors.primary, fontSize: 36),
//                               )
//                             : null,
//                       ),
//                       Positioned(
//                         bottom: 0,
//                         right: 0,
//                         child: Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: widget.request.status ==
//                                     VerificationStatus.approved
//                                 ? AppColors.verified
//                                 : AppColors.pending,
//                             shape: BoxShape.circle,
//                           ),
//                           child: Icon(
//                             widget.request.status == VerificationStatus.approved
//                                 ? Icons.verified
//                                 : Icons.hourglass_empty,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 16),
//                   Text(widget.request.requesterName ?? 'Unknown',
//                       style: AppTextStyles.h2),
//                   const SizedBox(height: 8),
//                   Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                     decoration: BoxDecoration(
//                       color:
//                           (widget.request.status == VerificationStatus.approved
//                                   ? AppColors.verified
//                                   : AppColors.pending)
//                               .withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Text(
//                       '● ${widget.request.status.toString().split('.').last.toUpperCase()} VERIFICATION',
//                       style: AppTextStyles.bodySmall.copyWith(
//                         color:
//                             widget.request.status == VerificationStatus.approved
//                                 ? AppColors.verified
//                                 : AppColors.pending,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     widget.request.getDisplaySubtitle(),
//                     style: AppTextStyles.bodyLarge
//                         .copyWith(color: AppColors.primary),
//                   ),
//                   const SizedBox(height: 24),
//                   Text(
//                     isOutgoing && !widget.isOrgView
//                         ? 'You have requested ${widget.request.verifierNamePopulated ?? widget.request.verifierName ?? "the verifier"} to verify your ${widget.request.itemType.toString().split('.').last} at ${widget.request.getDisplaySubtitle()}.'
//                         : '${widget.request.requesterName ?? 'User'} has requested ${widget.isOrgView ? "your organization" : "you"} to verify their ${widget.request.itemType.toString().split('.').last} at ${widget.request.getDisplaySubtitle()}.',
//                     textAlign: TextAlign.center,
//                     style: AppTextStyles.bodyMedium,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             _DetailItem(label: 'Item', value: widget.request.getDisplayTitle()),
//             _DetailItem(
//                 label: 'Type',
//                 value: widget.request.itemType
//                     .toString()
//                     .split('.')
//                     .last
//                     .toUpperCase()),
//             _DetailItem(label: 'Message', value: widget.request.message),
//             if (widget.request.documentUrl != null)
//               _DetailItem(
//                   label: 'Document',
//                   value: 'View Proof',
//                   isLink: true,
//                   url: widget.request.documentUrl!),
//             const SizedBox(height: 24),
//             if (showActions) ...[
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('Add a note (optional)',
//                         style: AppTextStyles.bodyMedium
//                             .copyWith(fontWeight: FontWeight.w600)),
//                     const SizedBox(height: 12),
//                     TextField(
//                       controller: _noteController,
//                       maxLines: 4,
//                       decoration: InputDecoration(
//                         hintText:
//                             'Write a brief professional note to accompany your verification...',
//                         hintStyle: AppTextStyles.bodySmall
//                             .copyWith(color: AppColors.textTertiary),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide:
//                               const BorderSide(color: AppColors.divider),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide:
//                               const BorderSide(color: AppColors.divider),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: () async {
//                     await ref
//                         .read(verificationProvider.notifier)
//                         .approveRequest(widget.request.id,
//                             remarks: _noteController.text);
//                     if (mounted) Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('Verification approved successfully'),
//                         backgroundColor: AppColors.success,
//                       ),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.primary,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16)),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Icon(Icons.check_circle,
//                           color: Colors.white, size: 20),
//                       const SizedBox(width: 8),
//                       Text('Confirm & Verify', style: AppTextStyles.button),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: OutlinedButton(
//                   onPressed: () async {
//                     await ref.read(verificationProvider.notifier).denyRequest(
//                         widget.request.id,
//                         remarks: _noteController.text);
//                     if (mounted) Navigator.pop(context);
//                   },
//                   style: OutlinedButton.styleFrom(
//                     side: const BorderSide(color: AppColors.divider),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16)),
//                   ),
//                   child: Text(
//                     'Decline Request',
//                     style: AppTextStyles.button
//                         .copyWith(color: AppColors.textSecondary),
//                   ),
//                 ),
//               ),
//             ] else if (isOutgoing && isPending && !widget.isOrgView) ...[
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: OutlinedButton(
//                   onPressed: () async {
//                     await ref
//                         .read(verificationProvider.notifier)
//                         .cancelOutgoingRequest(widget.request.id);
//                     if (mounted) Navigator.pop(context);
//                   },
//                   style: OutlinedButton.styleFrom(
//                     side: const BorderSide(color: AppColors.error),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16)),
//                   ),
//                   child: Text(
//                     'Cancel Request',
//                     style:
//                         AppTextStyles.button.copyWith(color: AppColors.error),
//                   ),
//                 ),
//               ),
//             ],
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.shield_outlined,
//                     size: 16, color: AppColors.textTertiary),
//                 const SizedBox(width: 4),
//                 Text(
//                   'SECURED BY ProfessionalNet',
//                   style: AppTextStyles.caption
//                       .copyWith(color: AppColors.textTertiary),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _DetailItem extends StatelessWidget {
//   final String label;
//   final String value;
//   final bool isLink;
//   final String? url;
//
//   const _DetailItem({
//     required this.label,
//     required this.value,
//     this.isLink = false,
//     this.url,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 120,
//             child: Text(
//               label,
//               style: AppTextStyles.bodyMedium.copyWith(
//                 color: AppColors.primary,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: isLink
//                 ? InkWell(
//                     onTap: () {
//                       // Handle opening URL (e.g. using url_launcher)
//                     },
//                     child: Text(
//                       value,
//                       style: AppTextStyles.bodyMedium.copyWith(
//                         color: Colors.blue,
//                         decoration: TextDecoration.underline,
//                       ),
//                     ),
//                   )
//                 : Text(value, style: AppTextStyles.bodyMedium),
//           ),
//         ],
//       ),
//     );
//   }
// }
