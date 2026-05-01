import 'package:flutter/material.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';

/// Badge widget to display unread notification count
class NotificationBadge extends StatelessWidget {
  final int count;
  final bool visible;

  const NotificationBadge({
    super.key,
    required this.count,
    this.visible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible || count == 0) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: const BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
        child: Text(
          count > 99 ? '99+' : count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
