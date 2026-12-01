import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/params/send_message_params.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import 'package:qatar_teachers/core/widgets/app_snackbar.dart';
import '../../../../core/utils/chat_media.dart';
import '../../domain/entities/chat_message_entity.dart';
import 'chat_media_widgets.dart';
import 'linki_fied.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message, this.seen = false});

  final ChatMessageEntity message;

  /// True when the other person has seen this message (only used for mine).
  final bool seen;

  String get _time {
    final t = message.createdAt;
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }

  Widget _content() {
    final m = message;
    final mine = m.isMine;
    final url = m.mediaUrl == null ? null : resolveMediaUrl(m.mediaUrl!);

    switch (m.type.toLowerCase()) {
      case MessageType.image:
        if (url != null) return ChatImageContent(url: url);
      case MessageType.video:
        if (url != null) return ChatVideoContent(url: url);
      case MessageType.voice:
        if (url != null) {
          return ChatVoiceContent(
              url: url, seconds: m.durationSeconds ?? 0, mine: mine);
        }
      case MessageType.file:
        if (url != null) return ChatFileContent(url: url, mine: mine);
      case MessageType.location:
        if (m.latitude != null && m.longitude != null) {
          return ChatLocationContent(
              lat: m.latitude!, lng: m.longitude!, mine: mine);
        }
    }

    final text = (m.text?.isNotEmpty ?? false) ? m.text! : 'Unsupported message';

    final textStyle = TextStyle(
      fontSize: 15,
      height: 1.4,
      color: mine ? Colors.white : AppColors.textPrimary,
    );

    // Links are underlined and bold, and open in the browser when tapped.
    final linkColor = mine ? Colors.white : AppColors.primary;

    return LinkifiedText(
      text: text,
      style: textStyle,
      linkStyle: textStyle.copyWith(
        color: linkColor,
        decoration: TextDecoration.underline,
        decorationColor: linkColor,
        fontWeight: FontWeight.w600,
      ),
      onOpenFailed: () => AppSnackBar.error('Could not open the link'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final isVisual = message.type == MessageType.image ||
        message.type == MessageType.video;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: isVisual
            ? const EdgeInsets.fromLTRB(4, 4, 4, 6)
            : const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
          border: mine ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            _content(),
            const SizedBox(height: 4),
            Padding(
              padding: EdgeInsets.only(right: isVisual ? 8 : 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _time,
                    style: TextStyle(
                      fontSize: 11,
                      color: mine ? Colors.white70 : AppColors.textSecondary,
                    ),
                  ),
                  if (mine) ...[
                    const SizedBox(width: 4),
                    Icon(
                      seen ? Icons.done_all_rounded : Icons.done_rounded,
                      size: 15,
                      color: seen ? Colors.white : Colors.white60,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}