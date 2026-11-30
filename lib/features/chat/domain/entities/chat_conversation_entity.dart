class ChatConversationEntity {
  final int userId; // otherUserId
  final String name;
  final String role;
  final int lastMessageId;
  final String lastType;
  final String? lastText;
  final bool lastIsMine;
  final DateTime? lastAt;
  final int unreadCount;

  const ChatConversationEntity({
    required this.userId,
    required this.name,
    this.role = '',
    this.lastMessageId = 0,
    this.lastType = 'text',
    this.lastText,
    this.lastIsMine = false,
    this.lastAt,
    this.unreadCount = 0,
  });
}