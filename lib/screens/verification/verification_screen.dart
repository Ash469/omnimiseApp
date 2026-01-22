import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/verification_request_model.dart';
import '../../providers/verification_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/colors.dart';
import 'verification_detail_screen.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  String _selectedTab = 'incoming';

  @override
  Widget build(BuildContext context) {
    final verificationState = ref.watch(verificationProvider);
    final isDark = ref.watch(themeProvider);
    final requests = _selectedTab == 'incoming'
        ? verificationState.incomingRequests
        : verificationState.outgoingRequests;

    final cardColor =
        isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _TabSelector(
            selectedTab: _selectedTab,
            onTabChange: (tab) => setState(() => _selectedTab = tab),
            isDark: isDark,
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                ref.read(verificationProvider.notifier).fetchRequests(),
            color: AppColors.primary,
            child: verificationState.error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading requests',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            verificationState.error ?? 'Unknown error',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref
                              .read(verificationProvider.notifier)
                              .fetchRequests(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : verificationState.isLoading && requests.isEmpty
                    ? const Center(
                        child: NeumorphicProgressIndeterminate(),
                      )
                    : requests.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Neumorphic(
                                  style: NeumorphicStyle(
                                    depth: isDark ? -4 : -8,
                                    intensity: isDark ? 0.5 : 0.7,
                                    surfaceIntensity: 0.2,
                                    boxShape: const NeumorphicBoxShape.circle(),
                                    color: cardColor,
                                  ),
                                  padding: const EdgeInsets.all(32),
                                  child: Icon(
                                    Icons.verified_user_outlined,
                                    size: 64,
                                    color: isDark
                                        ? Colors.grey.shade600
                                        : Colors.grey.shade400,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  _selectedTab == 'incoming'
                                      ? 'No incoming requests'
                                      : 'No outgoing requests',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.grey.shade300
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Pull down to refresh',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: isDark
                                        ? Colors.grey.shade500
                                        : Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            itemCount: requests.length,
                            itemBuilder: (context, index) {
                              final request = requests[index];
                              return _RequestCard(
                                request: request,
                                isOutgoing: _selectedTab == 'outgoing',
                                isDark: isDark,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => VerificationDetailScreen(
                                          request: request),
                                    ),
                                  );
                                },
                                onApprove: () => ref
                                    .read(verificationProvider.notifier)
                                    .approveRequest(request.id),
                                onDeny: () => ref
                                    .read(verificationProvider.notifier)
                                    .denyRequest(request.id),
                                onCancel: () => ref
                                    .read(verificationProvider.notifier)
                                    .cancelOutgoingRequest(request.id),
                              );
                            },
                          ),
          ),
        ),
      ],
    );
  }
}

class _TabSelector extends StatelessWidget {
  final String selectedTab;
  final Function(String) onTabChange;
  final bool isDark;

  const _TabSelector({
    required this.selectedTab,
    required this.onTabChange,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0);

    return Neumorphic(
      style: NeumorphicStyle(
        depth: isDark ? -3 : -6,
        intensity: isDark ? 0.5 : 0.7,
        surfaceIntensity: 0.15,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
        color: bgColor,
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: 'Incoming',
              isSelected: selectedTab == 'incoming',
              onTap: () => onTabChange('incoming'),
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TabButton(
              label: 'Outgoing',
              isSelected: selectedTab == 'outgoing',
              onTap: () => onTabChange('outgoing'),
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: isSelected
            ? Neumorphic(
                style: NeumorphicStyle(
                  depth: 4,
                  intensity: 0.7,
                  surfaceIntensity: 0.2,
                  boxShape:
                      NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                  color: AppColors.primary,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              )
            : Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final VerificationRequestModel request;
  final bool isOutgoing;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onApprove;
  final VoidCallback onDeny;
  final VoidCallback onCancel;

  const _RequestCard({
    required this.request,
    required this.isOutgoing,
    required this.isDark,
    required this.onTap,
    required this.onApprove,
    required this.onDeny,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor =
        isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE8EBF0);
    final textColor = isDark ? Colors.grey.shade100 : Colors.grey.shade900;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return GestureDetector(
      onTap: onTap,
      child: Neumorphic(
        margin: const EdgeInsets.only(bottom: 16),
        style: NeumorphicStyle(
          depth: isDark ? 4 : 6,
          intensity: isDark ? 0.5 : 0.7,
          surfaceIntensity: 0.2,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
          color: cardColor,
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Neumorphic(
                    style: NeumorphicStyle(
                      depth: isDark ? 3 : 4,
                      intensity: isDark ? 0.4 : 0.65,
                      surfaceIntensity: 0.15,
                      boxShape: const NeumorphicBoxShape.circle(),
                      color: cardColor,
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.transparent,
                      backgroundImage: request.requesterAvatar != null
                          ? NetworkImage(request.requesterAvatar!)
                          : null,
                      child: request.requesterAvatar == null
                          ? Text(
                              (request.requesterName ?? 'U')[0].toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              if (!isOutgoing) ...[
                                TextSpan(
                                  text: request.requesterName ?? 'Unknown',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                                TextSpan(
                                  text: ' requested',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: subtextColor,
                                  ),
                                ),
                              ] else ...[
                                TextSpan(
                                  text: 'You sent request',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: subtextColor,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          request.getTimeAgo(),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.grey.shade600
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Neumorphic(
                style: NeumorphicStyle(
                  depth: isDark ? -2 : -3,
                  intensity: isDark ? 0.4 : 0.6,
                  surfaceIntensity: 0.1,
                  boxShape:
                      NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                  color: cardColor,
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.getDisplayTitle(),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.grey.shade200
                            : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.getDisplaySubtitle(),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!isOutgoing &&
                      request.status == VerificationStatus.pending) ...[
                    Expanded(
                      child: NeumorphicButton(
                        onPressed: onApprove,
                        style: NeumorphicStyle(
                          depth: 4,
                          intensity: 0.7,
                          boxShape: NeumorphicBoxShape.roundRect(
                              BorderRadius.circular(14)),
                          color: AppColors.primary,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            'Approve',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NeumorphicButton(
                        onPressed: onDeny,
                        style: NeumorphicStyle(
                          depth: 4,
                          intensity: isDark ? 0.5 : 0.7,
                          boxShape: NeumorphicBoxShape.roundRect(
                              BorderRadius.circular(14)),
                          color: cardColor,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            'Deny',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Neumorphic(
                      style: NeumorphicStyle(
                        depth: -2,
                        intensity: 0.6,
                        boxShape: NeumorphicBoxShape.roundRect(
                            BorderRadius.circular(10)),
                        color: (request.status == VerificationStatus.approved
                                ? const Color(0xFF10B981)
                                : const Color(0xFFFBBF24))
                            .withOpacity(0.1),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            request.status == VerificationStatus.approved
                                ? Icons.check_circle_rounded
                                : Icons.schedule_rounded,
                            size: 16,
                            color: request.status == VerificationStatus.approved
                                ? const Color(0xFF10B981)
                                : const Color(0xFFFBBF24),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            request.status
                                .toString()
                                .split('.')
                                .last
                                .toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color:
                                  request.status == VerificationStatus.approved
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFFBBF24),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isOutgoing &&
                        request.status == VerificationStatus.pending) ...[
                      const Spacer(),
                      NeumorphicButton(
                        onPressed: onCancel,
                        style: NeumorphicStyle(
                          depth: 3,
                          intensity: 0.6,
                          boxShape: NeumorphicBoxShape.roundRect(
                              BorderRadius.circular(12)),
                          color: cardColor,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFEF4444),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
