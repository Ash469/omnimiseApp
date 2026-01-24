import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/verification_request_model.dart';
import '../../providers/verification_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/colors.dart';
import 'verification_detail_screen.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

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

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: _TabSelector(
              selectedTab: _selectedTab,
              onTabChange: (tab) => setState(() => _selectedTab = tab),
              isDark: isDark,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(verificationProvider.notifier).fetchRequests(),
              color: AppColors.primary,
              backgroundColor: isDark ? AppColors.darkCard : Colors.white,
              child: verificationState.error != null
                  ? _buildErrorState(verificationState.error!, isDark)
                  : verificationState.isLoading && requests.isEmpty
                      ? _buildLoadingState(isDark)
                      : requests.isEmpty
                          ? _buildEmptyState(isDark)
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
                                        builder: (_) =>
                                            VerificationDetailScreen(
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
                                  // onCancel: () => ref
                                  //     .read(verificationProvider.notifier)
                                  //     .cancelOutgoingRequest(request.id),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
      ),
    );
  }

  Widget _buildErrorState(String error, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Error loading requests',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              error,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () =>
                ref.read(verificationProvider.notifier).fetchRequests(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.verified_user_rounded,
              size: 64,
              color: AppColors.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            _selectedTab == 'incoming'
                ? 'No incoming requests'
                : 'No outgoing requests',
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Pull down to refresh and check for updates',
            style: GoogleFonts.inter(
              fontSize: 15,
              color: isDark ? Colors.grey[500] : Colors.grey[600],
            ),
          ),
        ],
      ),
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
    return Neumorphic(
      style: NeumorphicStyle(
        depth: -5,
        intensity: 0.8,
        surfaceIntensity: 0.2,
        color: isDark ? AppColors.darkCard : Colors.grey[200],
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(24)),
      ),
      padding: const EdgeInsets.all(6),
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
    return NeumorphicButton(
      onPressed: onTap,
      duration: const Duration(milliseconds: 300),
      style: NeumorphicStyle(
        depth: isSelected ? 4 : 0,
        intensity: 0.8,
        surfaceIntensity: 0.1,
        color: isSelected
            ? AppColors.accent
            : (isDark ? AppColors.darkCard : Colors.grey[200]),
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(18)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? Colors.black87
              : (isDark ? Colors.grey[500] : Colors.grey[600]),
          letterSpacing: 0.2,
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
  // final VoidCallback onCancel;

  const _RequestCard({
    required this.request,
    required this.isOutgoing,
    required this.isDark,
    required this.onTap,
    required this.onApprove,
    required this.onDeny,
    // required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : const Color.fromARGB(184, 170, 169, 169),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : AppColors.primary.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : AppColors.primary.withOpacity(0.05),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: AppColors.animatedGradient2,
                      ),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor:
                          isDark ? AppColors.darkCard : Colors.white,
                      backgroundImage: request.requesterAvatar != null
                          ? NetworkImage(request.requesterAvatar!)
                          : null,
                      child: request.requesterAvatar == null
                          ? Text(
                              (request.requesterName ?? 'U')[0].toUpperCase(),
                              style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: isOutgoing
                                    ? 'You sent'
                                    : (request.requesterName ?? 'Unknown'),
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                              TextSpan(
                                text: isOutgoing ? ' a request' : ' asked you',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color:
                                  isDark ? Colors.grey[500] : const Color.fromARGB(255, 32, 32, 32),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              request.getTimeAgo(),
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: isDark
                                    ? Colors.grey[500]
                                    : const Color.fromARGB(255, 18, 18, 18),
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
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.03)
                    : (Colors.grey[50] ?? Colors.grey).withOpacity(0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[200]!,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.getDisplayTitle(),
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.grey[200] : Colors.grey[800],
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          request.message,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (!isOutgoing &&
                      request.status == VerificationStatus.pending) ...[
                    Expanded(
                      child: _StatusButton(
                        label: 'Approve',
                        onTap: onApprove,
                        color: const Color.fromARGB(255, 52, 54, 53),
                        isPrimary: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatusButton(
                        label: 'Deny',
                        onTap: onDeny,
                        color: AppColors.error,
                        isPrimary: true,
                      ),
                    ),
                  ] else ...[
                    _StatusIndicator(status: request.status),
                    if (isOutgoing &&
                        request.status == VerificationStatus.pending) ...[
                      const Spacer(),
                      // Material(
                      //   color: Colors.transparent,
                      //   // child: InkWell(
                      //   //   // onTap: onCancel,
                      //   //   borderRadius: BorderRadius.circular(12),
                      //   //   child: Padding(
                      //   //     padding: const EdgeInsets.symmetric(
                      //   //         horizontal: 16, vertical: 8),
                      //   //     child: Text(
                      //   //       'Cancel',
                      //   //       style: GoogleFonts.outfit(
                      //   //         fontSize: 14,
                      //   //         fontWeight: FontWeight.w600,
                      //   //         color: AppColors.error,
                      //   //       ),
                      //   //     ),
                      //   //   ),
                      //   // ),
                      // ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool isPrimary;

  const _StatusButton({
    required this.label,
    required this.onTap,
    required this.color,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isPrimary ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: isPrimary ? null : Border.all(color: color.withOpacity(0.3)),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isPrimary ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final VerificationStatus status;

  const _StatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color color;
    late final IconData icon;

    switch (status) {
      case VerificationStatus.approved:
        color = AppColors.accent; // yellow / success
        icon = Icons.check_circle_rounded;
        break;

      case VerificationStatus.rejected:
        color = Colors.red;
        icon = Icons.cancel_rounded;
        break;

      case VerificationStatus.pending:
      default:
        color = const Color(0xFFE68648); // orange
        icon = Icons.schedule_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            status.toString().split('.').last.toUpperCase(),
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

