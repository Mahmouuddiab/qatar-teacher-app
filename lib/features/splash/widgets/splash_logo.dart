import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key, this.size = 132});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.2),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.12),
            blurRadius: 60,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Image.asset(
        'assets/app-logo.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.school_rounded,
          size: 56,
          color: AppColors.primary,
        ),
      ),
    );
  }
}