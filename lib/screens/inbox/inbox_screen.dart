import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../services/notification_service.dart';
import '../../utils/colors.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../verification/verification_detail_screen.dart';
import '../requests/contact_response_screen.dart';
import '../requests/background_check_response_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  @override
  Widget build(BuildContext context) {
    final ns = NotificationService();
    final notifications = ns.notifications;

    // Sort by timestamp descending
    final sortedNotifications = List<NotificationModel>.from(notifications)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // Grouping by date
    final groups = <String, List<NotificationModel>>{};
    for (var notif in sortedNotifications) {
      final dateKey = _getDateKey(notif.timestamp);
      if (!groups.containsKey(dateKey)) {
        groups[dateKey] = [];
      }
      groups[dateKey]!.add(notif);
    }

    final groupKeys = groups.keys.toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Inbox',
        showNotificationBell: false,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.clear_all, color: Colors.white70),
          //   onPressed: () {
          //     setState(() {
          //       ns.clearAll();
          //     });
          //   },
          // ),
        ],
      ),
      body: SafeArea(
        child: notifications.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_none_outlined,
                        size: 64, color: Colors.grey.shade800),
                    const SizedBox(height: 16),
                    Text(
                      'No notifications yet',
                      style: GoogleFonts.outfit(
                        color: Colors.grey.shade600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: groupKeys.length,
                itemBuilder: (context, groupIndex) {
                  final dateLabel = groupKeys[groupIndex];
                  final groupNotifs = groups[dateLabel]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            dateLabel.toUpperCase(),
                            style: GoogleFonts.outfit(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                      ...groupNotifs.map((notif) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _NotificationCard(
                              notification: notif,
                              onTap: () {
                                setState(() {
                                  ns.markAsRead(notif.id);
                                });
                                _handleNavigation(notif);
                              },
                            ),
                          )),
                    ],
                  );
                },
              ),
      ),
    );
  }

  String _getDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final notificationDate = DateTime(date.year, date.month, date.day);

    if (notificationDate == today) {
      return 'Today';
    } else if (notificationDate == yesterday) {
      return 'Yesterday';
    } else {
      return DateFormat('MMMM d, y').format(date);
    }
  }

  void _handleNavigation(NotificationModel notif) {
    final String? type = notif.data['type'];
    final String? requestId = notif.data['requestId'];

    if (requestId != null) {
      if (type == 'verification_request_incoming' ||
          type == 'verification_request_update') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VerificationDetailScreen(requestId: requestId),
          ),
        );
      } else if (type == 'contact_request_incoming') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ContactResponseScreen(requestId: requestId),
          ),
        );
      } else if (type == 'background_check_incoming') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BackgroundCheckResponseScreen(requestId: requestId),
          ),
        );
      }
    }
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0F1C),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: notification.isRead
                ? Colors.transparent
                : AppColors.vibrantPurple.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: notification.isRead
                    ? Colors.grey.shade900
                    : AppColors.vibrantPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIconForType(notification.data['type']),
                color: notification.isRead
                    ? Colors.grey.shade600
                    : AppColors.vibrantPurple,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: GoogleFonts.outfit(
                            color: notification.isRead
                                ? Colors.grey.shade400
                                : Colors.white,
                            fontSize: 16,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('h:mm a').format(notification.timestamp),
                        style: GoogleFonts.outfit(
                          color: Colors.grey.shade700,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.body,
                          style: GoogleFonts.outfit(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.neonYellow,
                            shape: BoxShape.circle,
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

  IconData _getIconForType(String? type) {
    switch (type) {
      case 'verification_request_incoming':
        return Icons.person_search_rounded;
      case 'verification_request_update':
        return Icons.update_rounded;
      case 'contact_request_incoming':
        return Icons.contact_mail_rounded;
      case 'background_check_incoming':
        return Icons.badge_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }
}
