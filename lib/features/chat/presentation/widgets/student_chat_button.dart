import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';

class StudentChatButton extends StatelessWidget {
  const StudentChatButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Chat',
      child: Material(
        color: AppColors.primaryLight,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 24,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}