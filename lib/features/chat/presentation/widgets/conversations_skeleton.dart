import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';

/// Pulsing placeholder rows shown while the list loads.
class ConversationsSkeleton extends StatefulWidget {
  const ConversationsSkeleton({super.key, this.count = 6});

  final int count;

  @override
  State<ConversationsSkeleton> createState() => _ConversationsSkeletonState();
}

class _ConversationsSkeletonState extends State<ConversationsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _box(double w, double h, {bool circle = false}) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: AppColors.border,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(6),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 1).animate(_controller),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: widget.count,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _box(52, 52, circle: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _box(120, 14),
                    const SizedBox(height: 8),
                    _box(200, 12),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _box(36, 10),
            ],
          ),
        ),
      ),
    );
  }
}