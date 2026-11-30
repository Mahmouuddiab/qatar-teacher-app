import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';

/// "5 conversations" on the left, an unread pill on the right.
class ConversationsSummaryBar extends StatelessWidget {
  const ConversationsSummaryBar({
    super.key,
    required this.total,
    required this.unread,
  });

  final int total;
  final int unread;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            total == 1 ? '1 conversation' : '$total conversations',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (unread > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$unread unread',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}