// ==================== FILE: lib/screens/verification_screen.dart ====================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnimise/screens/profile_screen.dart';
import 'package:omnimise/screens/my_portfolio_screen.dart';
import 'package:omnimise/screens/search_screen.dart';
import '../models/verification_request_model.dart';
import '../providers/verification_provider.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import 'organization_screen.dart';
import 'verification_detail_screen.dart';
import '../widgets/custom_app_bar.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  int _currentIndex = 2;
  String _selectedTab = 'incoming';

  @override
  Widget build(BuildContext context) {
    final verificationState = ref.watch(verificationProvider);
    final requests = _selectedTab == 'incoming'
        ? verificationState.incomingRequests
        : verificationState.outgoingRequests;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(
                title: 'Verification', showBackButton: false),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TabSelector(
                    selectedTab: _selectedTab,
                    onTabChange: (tab) => setState(() => _selectedTab = tab),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(verificationProvider.notifier).fetchRequests(),
                child: verificationState.isLoading && requests.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : requests.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.verified_user_outlined,
                                    size: 64,
                                    color: AppColors.textTertiary
                                        .withOpacity(0.5)),
                                const SizedBox(height: 16),
                                Text(
                                  _selectedTab == 'incoming'
                                      ? 'No incoming requests'
                                      : 'No outgoing requests',
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () => ref
                                      .read(verificationProvider.notifier)
                                      .fetchRequests(),
                                  child: const Text('Refresh'),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: requests.length,
                            itemBuilder: (context, index) {
                              final request = requests[index];
                              return _RequestCard(
                                request: request,
                                isOutgoing: _selectedTab == 'outgoing',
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
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;

          setState(() => _currentIndex = index);

          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyPortfolioScreen(),
                ),
              );
              break;

            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const SearchScreen(),
                ),
              );
              break;

            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const VerificationScreen(),
                ),
              );
              break;

            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
              break;

            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const OrganizationScreen(),
                ),
              );
              break;
          }
        },
      ),
    );
  }
}

class _TabSelector extends StatelessWidget {
  final String selectedTab;
  final Function(String) onTabChange;

  const _TabSelector({required this.selectedTab, required this.onTabChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryDark : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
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
  final VoidCallback onCancel;

  const _RequestCard({
    required this.request,
    required this.isOutgoing,
    required this.onTap,
    required this.onApprove,
    required this.onDeny,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.lightGreen,
                  backgroundImage: request.requesterAvatar != null
                      ? NetworkImage(request.requesterAvatar!)
                      : null,
                  child: request.requesterAvatar == null
                      ? Text(
                          (request.requesterName ?? 'U')[0].toUpperCase(),
                          style: AppTextStyles.h3
                              .copyWith(color: AppColors.primary),
                        )
                      : null,
                ),
                SizedBox(width: 12),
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
                                style: AppTextStyles.bodyLarge
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                              TextSpan(
                                text: ' requested verification',
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: AppColors.primary),
                              ),
                            ] else ...[
                              TextSpan(
                                text: 'You requested ',
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: AppColors.primary),
                              ),
                              TextSpan(
                                text: request.verifierNamePopulated ??
                                    request.verifierName ??
                                    'Verifier',
                                style: AppTextStyles.bodyLarge
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        request.getTimeAgo(),
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(request.getDisplayTitle(),
                      style: AppTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w600)),
                  Text(request.getDisplaySubtitle(),
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                if (!isOutgoing &&
                    request.status == VerificationStatus.pending) ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('Approve', style: AppTextStyles.button),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onDeny,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'Deny',
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (request.status == VerificationStatus.approved
                              ? AppColors.verified
                              : AppColors.pending)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                            request.status == VerificationStatus.approved
                                ? Icons.check_circle
                                : Icons.access_time,
                            size: 16,
                            color: request.status == VerificationStatus.approved
                                ? AppColors.verified
                                : AppColors.pending),
                        SizedBox(width: 4),
                        Text(
                          request.status
                              .toString()
                              .split('.')
                              .last
                              .toUpperCase(),
                          style: AppTextStyles.caption.copyWith(
                            color: request.status == VerificationStatus.approved
                                ? AppColors.verified
                                : AppColors.pending,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isOutgoing &&
                      request.status == VerificationStatus.pending) ...[
                    Spacer(),
                    OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.error),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
