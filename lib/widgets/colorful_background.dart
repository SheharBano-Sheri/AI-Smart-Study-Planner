import 'package:flutter/material.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';

class ColorfulBackground extends StatelessWidget {
  const ColorfulBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.backgroundTop,
                  AppColors.backgroundMid,
                  AppColors.backgroundBottom,
                ],
              ),
            ),
          ),
        ),
        const Positioned(
          top: -90,
          right: -40,
          child: _Blob(size: 240, color: Color(0x5CC8B7FF)),
        ),
        const Positioned(
          top: 220,
          left: -70,
          child: _Blob(size: 200, color: Color(0x4CB7B8FF)),
        ),
        const Positioned(
          bottom: -90,
          right: 40,
          child: _Blob(size: 220, color: Color(0x66D4C3FF)),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
