import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/providers/notification_provider.dart';
import 'package:ai_smart_study_planner/widgets/notification_card.dart';

/// Widget to display list of notifications
class NotificationList extends StatelessWidget {
  final bool showOnlyUnread;
  final bool showHeader;
  final VoidCallback? onMarkAllAsRead;

  const NotificationList({
    super.key,
    this.showOnlyUnread = false,
    this.showHeader = true,
    this.onMarkAllAsRead,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, notificationProvider, _) {
        final notifications = showOnlyUnread
            ? notificationProvider.unreadNotifications
            : notificationProvider.notifications;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader && notifications.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    if (notificationProvider.unreadCount > 0)
                      TextButton(
                        onPressed: () {
                          notificationProvider.markAllAsRead();
                          onMarkAllAsRead?.call();
                        },
                        child: const Text(
                          'Mark all as read',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (notifications.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 48,
                          color: AppColors.borderSoft,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No notifications',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return NotificationCard(
                      notification: notification,
                      onTap: () {
                        if (!notification.isRead) {
                          notificationProvider.markAsRead(notification.id);
                        }
                      },
                      onDismiss: () {
                        notificationProvider.removeNotification(
                          notification.id,
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
