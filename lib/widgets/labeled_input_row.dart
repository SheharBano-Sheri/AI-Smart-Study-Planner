import 'package:flutter/material.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';

class LabeledInputRow extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final double labelWidth;
  final bool readOnly;
  final bool obscureText;
  final bool enabled;
  final Widget? suffixIcon;
  final VoidCallback? onTap;

  const LabeledInputRow({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.labelWidth = 120,
    this.readOnly = false,
    this.obscureText = false,
    this.enabled = true,
    this.suffixIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              obscureText: obscureText,
              enabled: enabled,
              onTap: onTap,
              decoration: InputDecoration(
                hintText: hint,
                suffixIcon: suffixIcon,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
