import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import '../../domain/entities/chat_conversation_entity.dart';
import '../providers/chat_providers.dart';
import '../widgets/conversations_empty_view.dart';
import '../widgets/conversations_error_view.dart';
import '../widgets/conversations_search_field.dart';
import '../widgets/conversations_skeleton.dart';
import '../widgets/conversations_summary_bar.dart';
import '../widgets/teacher_conversation_tile.dart';
import 'teacher_chat_screen.dart';

class TeacherConversationsScreen extends ConsumerStatefulWidget {
  const TeacherConversationsScreen({super.key});

  @override
  ConsumerState<TeacherConversationsScreen> createState() =>
      _TeacherConversationsScreenState();
}

class _TeacherConversationsScreenState
    extends ConsumerState<TeacherConversationsScreen> {
  // Space for the floating bottom nav bar. Set to 24 if this screen
  // is pushed on top of the nav bar instead of living inside a tab.
  static const double _bottomSpace = 120;

  String _query = '';

  Future<void> _refresh() async {
    ref.invalidate(conversationsProvider);
    try {
      await ref.read(conversationsProvider.future);
    } catch (_) {}
  }

  Future<void> _open(ChatConversationEntity c) async {
    // The chat screen's "teacher" fields simply mean "the other user",
    // which here is the student.
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherChatScreen(
          teacherId: c.userId,
          teacherName: c.name,
        ),
      ),
    );
    if (mounted) ref.invalidate(conversationsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(conversationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.textPrimary,
          onPressed: () => Navigator.maybePop(context),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'Chats',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: ConversationsSearchField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: conversations.when(
              // Keep the old list visible during pull-to-refresh.
              skipLoadingOnReload: true,
              loading: () => const ConversationsSkeleton(),
              error: (e, _) => ConversationsErrorView(
                onRetry: () => ref.invalidate(conversationsProvider),
              ),
              data: (all) {
                final items = _query.isEmpty
                    ? all
                    : all
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();
                final unread =
                all.fold<int>(0, (sum, c) => sum + c.unreadCount);

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _refresh,
                  child: items.isEmpty
                      ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      _query.isEmpty
                          ? const ConversationsEmptyView()
                          : const ConversationsEmptyView(
                        title: 'No results',
                        message: 'No student matches your search.',
                        icon: Icons.search_off_rounded,
                      ),
                    ],
                  )
                      : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                    EdgeInsets.fromLTRB(16, 0, 16, _bottomSpace),
                    itemCount: items.length + 1,
                    separatorBuilder: (_, i) =>
                        SizedBox(height: i == 0 ? 12 : 10),
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return ConversationsSummaryBar(
                          total: all.length,
                          unread: unread,
                        );
                      }
                      final c = items[i - 1];
                      return TeacherConversationTile(
                        key: ValueKey(c.userId),
                        conversation: c,
                        onTap: () => _open(c),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}