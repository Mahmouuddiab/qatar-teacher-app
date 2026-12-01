import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import '../../domain/entities/chat_conversation_entity.dart';
import '../providers/chat_providers.dart';
import '../widgets/conversation_tile.dart';
import '../widgets/conversations_empty_view.dart';
import '../widgets/conversations_error_view.dart';
import '../widgets/conversations_skeleton.dart';
import '../widgets/conversations_summary_bar.dart';
import 'student_chat_screen.dart';

/// Teacher side: the list of students who have chatted with this teacher.
class StudentConversationsScreen extends ConsumerWidget {
  const StudentConversationsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(conversationsProvider);
    try {
      await ref.read(conversationsProvider.future);
    } catch (_) {}
  }

  Future<void> _open(
      BuildContext context,
      WidgetRef ref,
      ChatConversationEntity c,
      ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentChatScreen(
          studentId: c.userId,
          studentName: c.name,
        ),
      ),
    );
    ref.invalidate(conversationsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.primary),
        title: const Text(
          'Chats',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: conversations.when(
        skipLoadingOnReload: true,
        loading: () => const ConversationsSkeleton(),
        error: (e, _) => ConversationsErrorView(
          onRetry: () => ref.invalidate(conversationsProvider),
        ),
        data: (items) {
          final unread = items.fold<int>(0, (s, c) => s + c.unreadCount);

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => _refresh(ref),
            child: items.isEmpty
                ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [ConversationsEmptyView()],
            )
                : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: items.length + 1,
              separatorBuilder: (_, i) =>
                  SizedBox(height: i == 0 ? 12 : 10),
              itemBuilder: (_, i) {
                if (i == 0) {
                  return ConversationsSummaryBar(
                    total: items.length,
                    unread: unread,
                  );
                }
                final c = items[i - 1];
                return ConversationTile(
                  key: ValueKey(c.userId),
                  conversation: c,
                  onTap: () => _open(context, ref, c),
                );
              },
            ),
          );
        },
      ),
    );
  }
}