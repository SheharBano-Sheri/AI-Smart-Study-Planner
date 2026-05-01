import 'package:flutter/material.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.36),
        gradient: const LinearGradient(
          colors: [AppColors.primarySoft, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2A000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: size * 0.18,
            left: size * 0.18,
            right: size * 0.18,
            child: Container(
              height: size * 0.56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size * 0.28),
              ),
            ),
          ),
          Positioned(
            top: size * 0.33,
            left: size * 0.32,
            child: _Eye(size: size),
          ),
          Positioned(
            top: size * 0.33,
            right: size * 0.32,
            child: _Eye(size: size),
          ),
          Positioned(
            top: size * 0.47,
            left: size * 0.31,
            right: size * 0.31,
            child: Container(
              height: size * 0.08,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.primaryDark,
                    width: size * 0.032,
                  ),
                ),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Positioned(
            top: size * 0.56,
            left: size * 0.46,
            child: Container(
              width: size * 0.08,
              height: size * 0.05,
              decoration: const BoxDecoration(
                color: Color(0xFFFF9AB5),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
            ),
          ),
          Positioned(
            top: size * 0.42,
            left: size * 0.18,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: const BoxDecoration(
                color: Color(0xFFFFC4D8),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: size * 0.42,
            right: size * 0.18,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: const BoxDecoration(
                color: Color(0xFFFFC4D8),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: size * 0.08,
            left: size * 0.24,
            child: Transform.rotate(
              angle: -0.45,
              child: Container(
                width: size * 0.12,
                height: size * 0.2,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(size),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Eye extends StatelessWidget {
  const _Eye({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 0.09,
      height: size * 0.11,
      decoration: const BoxDecoration(
        color: Color(0xFF1F2333),
        shape: BoxShape.circle,
      ),
      child: Align(
        alignment: const Alignment(-0.2, -0.2),
        child: Container(
          width: size * 0.02,
          height: size * 0.02,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
