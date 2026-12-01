import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/router/app_routes.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import '../providers/teacher_notifications_providers.dart';

class TeacherNotificationBell extends ConsumerWidget {
  const TeacherNotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No badge while loading or on error; the bell still works
    final count = ref.watch(unreadCountProvider).value ?? 0;

    return Tooltip(
      message: 'Notifications',
      child: Material(
        color: AppColors.primaryLight,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            await Navigator.pushNamed(context, AppRoutes.teacherNotifications);
            // Refresh the badge when coming back from the list
            ref.invalidate(unreadCountProvider);
          },
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Badge(
                isLabelVisible: count > 0,
                label: Text(count > 99 ? '99+' : '$count'),
                backgroundColor: AppColors.red,
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}