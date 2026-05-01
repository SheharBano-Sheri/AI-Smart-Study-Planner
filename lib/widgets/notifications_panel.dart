import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/providers/notification_provider.dart';
import 'package:ai_smart_study_planner/widgets/notification_list.dart';

/// Full notifications panel widget
class NotificationsPanel extends StatelessWidget {
  final bool isModal;

  const NotificationsPanel({super.key, this.isModal = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  if (isModal)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.primaryDark,
                    )
                  else
                    Consumer<NotificationProvider>(
                      builder: (context, notificationProvider, _) {
                        return TextButton.icon(
                          onPressed: notificationProvider.notifications.isEmpty
                              ? null
                              : () {
                                  notificationProvider.clearAll();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'All notifications cleared',
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                          icon: const Icon(
                            Icons.delete_sweep_rounded,
                            size: 18,
                          ),
                          label: const Text('Clear all'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.danger,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            // Divider
            const Divider(height: 1, thickness: 1),
            // Notifications list
            Expanded(
              child: SingleChildScrollView(
                child: NotificationList(
                  showHeader: false,
                  onMarkAllAsRead: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('All marked as read'),
                        duration: Duration(seconds: 2),
                      ),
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
}

/// Show notifications panel as a modal bottom sheet
void showNotificationsPanel(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const NotificationsPanel(isModal: true),
  );
}
