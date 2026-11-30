import '../../features/chat/domain/entities/chat_conversation_entity.dart';

String conversationPreview(ChatConversationEntity c) {
  String withPrefix(String s) => c.lastIsMine ? 'You: $s' : s;

  switch (c.lastType.toLowerCase()) {
    case 'image':
      return withPrefix('Photo');
    case 'voice':
    case 'audio':
      return withPrefix('Voice message');
    case 'location':
      return withPrefix('Location');
    case 'file':
      return withPrefix('File');
    default:
      final t = c.lastText ?? '';
      return t.isEmpty ? 'No messages yet' : withPrefix(t);
  }
}

String conversationTime(DateTime? t) {
  if (t == null) return '';
  final now = DateTime.now();
  final sameDay =
      t.year == now.year && t.month == now.month && t.day == now.day;
  if (sameDay) {
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }
  final yesterday = now.subtract(const Duration(days: 1));
  if (t.year == yesterday.year &&
      t.month == yesterday.month &&
      t.day == yesterday.day) {
    return 'Yesterday';
  }
  return '${t.day}/${t.month}/${t.year}';
}