import 'package:flutter/material.dart';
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
    // ignore: unused_local_variable
    final isDark = ref.watch(
        themeProvider); // Kept for other logic if needed, but UI is forced dark
    final requests = _selectedTab == 'incoming'
        ? verificationState.incomingRequests
        : verificationState.outgoingRequests;

    // FORCED DARK THEME
    const bgColor = Color(0xFF0A0F1C);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _TabSelector(
                selectedTab: _selectedTab,
                onTabChange: (tab) => setState(() => _selectedTab = tab),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(verificationProvider.notifier).fetchRequests(),
                color: AppColors.vibrantPurple,
                backgroundColor: const Color(0xFF1E293B),
                child: verificationState.error != null
                    ? _buildErrorState(verificationState.error!)
                    : verificationState.isLoading && requests.isEmpty
                        ? _buildLoadingState()
                        : requests.isEmpty
                            ? _buildEmptyState()
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 8, 20, 20),
                                itemCount: requests.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final request = requests[index];
                                  return _RequestCard(
                                    request: request,
                                    isOutgoing: _selectedTab == 'outgoing',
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
                                  );
                                },
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.vibrantPurple),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.error.withOpacity(0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () =>
                  ref.read(verificationProvider.notifier).fetchRequests(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.vibrantPurple,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.verified_user_outlined,
              size: 48,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _selectedTab == 'incoming'
                ? 'No incoming requests'
                : 'No outgoing requests',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for updates',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey[500],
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

  const _TabSelector({
    required this.selectedTab,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: 'Incoming',
              isSelected: selectedTab == 'incoming',
              onTap: () => onTabChange('incoming'),
            ),
          ),
          Expanded(
            child: _TabButton(
              label: 'Outgoing',
              isSelected: selectedTab == 'outgoing',
              onTap: () => onTabChange('outgoing'),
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

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E293B) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: Colors.white.withOpacity(0.1))
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.neonYellow : Colors.grey[400],
          ),
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final VerificationRequestModel request;
  final bool isOutgoing;
  final VoidCallback onTap;
  final VoidCallback onApprove;
  final VoidCallback onDeny;

  const _RequestCard({
    required this.request,
    required this.isOutgoing,
    required this.onTap,
    required this.onApprove,
    required this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    // Forced dark card
    const bgColor = Color(0xFF111827);
    final borderColor = Colors.white.withOpacity(0.05);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: const Color(0xFF1E293B),
                    backgroundImage: (isOutgoing
                                ? request.verifierAvatar
                                : request.requesterAvatar) !=
                            null
                        ? NetworkImage(isOutgoing
                            ? request.verifierAvatar!
                            : request.requesterAvatar!)
                        : null,
                    child: (isOutgoing
                                ? request.verifierAvatar
                                : request.requesterAvatar) ==
                            null
                        ? Text(
                            (isOutgoing
                                    ? (request.verifierNamePopulated ??
                                        request.verifierName ??
                                        request.verifierEmail ??
                                        'V')
                                    : (request.requesterName ?? 'U'))[0]
                                .toUpperCase(),
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              color: AppColors.vibrantPurple,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isOutgoing
                              ? 'To: ${request.verifierNamePopulated ?? request.verifierName ?? request.verifierEmail ?? "Verifier"}'
                              : (request.requesterName ?? 'Unknown User'),
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        if (isOutgoing &&
                            request.verifierId == null &&
                            request.verifierEmail != null) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(153, 160, 32, 240).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color.fromARGB(206, 160, 32, 240).withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              request.verifierEmail!,
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFA020F0),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 2),
                        Text(
                          request.getTimeAgo(),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(status: request.status),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                    color: const Color(0xFF0A0F1C),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.05),
                    )),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: AppColors.vibrantPurple,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Verifying: ${request.getDisplayTitle()}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[300],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isOutgoing &&
                  request.status == VerificationStatus.pending) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: 'Decline',
                        onTap: onDeny,
                        isPrimary: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionButton(
                        label: 'Approve',
                        onTap: onApprove,
                        isPrimary: true,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final VerificationStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case VerificationStatus.approved:
        color = const Color.fromARGB(255, 47, 206, 23);
        text = 'Approved';
        break;
      case VerificationStatus.rejected:
        color = Colors.red;
        text = 'Rejected';
        break;
      case VerificationStatus.pending:
      default:
        color = Colors.orange;
        text = 'Pending';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _ActionButton({
    required this.label,
    required this.onTap,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.neonYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isPrimary ? null : Border.all(color: Colors.grey[700]!),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isPrimary ? const Color(0xFF0A0F1C) : Colors.white,
          ),
        ),
      ),
    );
  }
}
