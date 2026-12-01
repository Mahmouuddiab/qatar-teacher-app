import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import 'package:qatar_teachers/features/chat/presentation/widgets/student_chat_button.dart';
import 'package:qatar_teachers/features/chat/presentation/widgets/unread_badge.dart';
import '../../../notifications/presentation/widgets/student_notification_bell.dart';

class GreetingHeader extends StatelessWidget {
  const GreetingHeader({
    super.key,
    required this.name,
    required this.onNotificationsTap,
    required this.onChatTap,
  });

  final String name;
  final Future<void> Function() onNotificationsTap;
  final VoidCallback onChatTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back,',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        // Chat button with unread messages badge
        ChatUnreadBadge(
          child: StudentChatButton(onTap: onChatTap),
        ),

        const SizedBox(width: 8),

        // Notifications button
        StudentNotificationBell(onTap: onNotificationsTap),
      ],
    );
  }
}