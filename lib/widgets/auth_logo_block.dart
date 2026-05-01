import 'package:flutter/material.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/widgets/app_logo.dart';

class AuthLogoBlock extends StatelessWidget {
  const AuthLogoBlock({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFEFFAF7)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: const [
          AppLogo(size: 84),
          SizedBox(height: 16),
          Divider(color: AppColors.borderSoft),
        ],
      ),
    );
  }
}
