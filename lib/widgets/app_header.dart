import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/constants/app_routes.dart';
import 'package:ai_smart_study_planner/constants/app_strings.dart';
import 'package:ai_smart_study_planner/widgets/app_logo.dart';
import 'package:ai_smart_study_planner/widgets/notification_badge.dart';
import 'package:ai_smart_study_planner/widgets/notifications_panel.dart';
import 'package:ai_smart_study_planner/providers/notification_provider.dart';

class AppHeader extends StatelessWidget {
  final double logoRadius;
  final double logoFontSize;
  final double titleFontSize;
  final bool withDivider;
  final bool navigateToHomeOnTap;

  const AppHeader({
    super.key,
    this.logoRadius = 20,
    this.logoFontSize = 10,
    this.titleFontSize = 20,
    this.withDivider = true,
    this.navigateToHomeOnTap = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: navigateToHomeOnTap
              ? () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.dashboard,
                    (route) => false,
                  );
                }
              : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFFFF), Color(0xFFF4EEFF)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderSoft),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x140F172A),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                AppLogo(size: logoRadius * 2),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.appTitle,
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Consumer<NotificationProvider>(
                  builder: (context, notificationProvider, _) {
                    return Stack(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          onPressed: () {
                            showNotificationsPanel(context);
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                        NotificationBadge(
                          count: notificationProvider.unreadCount,
                          visible: notificationProvider.unreadCount > 0,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        if (withDivider) ...[
          const SizedBox(height: 18),
          const Divider(color: AppColors.borderSoft),
        ],
      ],
    );
  }
}
