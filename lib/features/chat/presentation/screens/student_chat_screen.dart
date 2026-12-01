import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/params/send_message_params.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import 'package:qatar_teachers/core/widgets/app_snackbar.dart';
import '../../../../core/utils/chat_attachment_picker.dart';
import '../providers/chat_providers.dart';
import '../widgets/attachment_sheet.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';

class StudentChatArgs {
  final int studentId;
  final String studentName;

  const StudentChatArgs({
    required this.studentId,
    required this.studentName,
  });
}

/// Teacher side: one conversation with a student.
class StudentChatScreen extends ConsumerStatefulWidget {
  const StudentChatScreen({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final int studentId;
  final String studentName;

  @override
  ConsumerState<StudentChatScreen> createState() => _StudentChatScreenState();
}

class _StudentChatScreenState extends ConsumerState<StudentChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(SendMessageParams params, {String? restoreText}) async {
    if (ref.read(sendMessageProvider)) return;

    final result = await ref.read(sendMessageProvider.notifier).send(params);
    if (!mounted) return;

    if (result.message != null) {
      ref.read(chatProvider(widget.studentId).notifier).add(result.message!);
    } else {
      if (restoreText != null) {
        _controller.text = restoreText;
        _controller.selection =
            TextSelection.collapsed(offset: restoreText.length);
      }
      AppSnackBar.error(result.error ?? 'Failed to send message');
    }
  }

  Future<void> _sendText() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await _submit(
      SendMessageParams.text(widget.studentId, text),
      restoreText: text,
    );
  }

  Future<void> _attach() async {
    FocusScope.of(context).unfocus();
    final action = await showAttachmentSheet(context);
    if (action == null || !mounted) return;
    try {
      final params = await ChatAttachmentPicker.pick(action, widget.studentId);
      if (params != null) await _submit(params);
    } on AttachmentException catch (e) {
      AppSnackBar.error(e.message);
    } catch (_) {
      AppSnackBar.error('Could not attach. Check permissions and try again.');
    }
  }

  Future<void> _sendVoice(String path, int seconds) =>
      _submit(SendMessageParams.voice(widget.studentId, path, seconds));

  Widget _body(ChatState chat) {
    if (chat.loading && chat.messages.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (chat.error != null && chat.messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              chat.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              onPressed: () =>
                  ref.read(chatProvider(widget.studentId).notifier).load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (chat.messages.isEmpty) {
      return _EmptyChat(name: widget.studentName);
    }

    final messages = chat.messages;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          ref.read(chatProvider(widget.studentId).notifier).load(silent: true),
      child: ListView.builder(
        reverse: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        itemCount: messages.length,
        itemBuilder: (_, i) {
          final m = messages[messages.length - 1 - i];
          return ChatBubble(
              key: ValueKey(m.id),
              message: m,
              seen: m.isMine && m.id <= chat.lastSeenId
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sending = ref.watch(sendMessageProvider);
    final chat = ref.watch(chatProvider(widget.studentId));
    final name = widget.studentName;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: _body(chat),
            ),
          ),
          ChatInputBar(
            controller: _controller,
            sending: sending,
            onSend: _sendText,
            onAttach: _attach,
            onVoice: _sendVoice,
            onError: AppSnackBar.error,
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 34,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No messages with $name yet',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Send a message to start the conversation.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}