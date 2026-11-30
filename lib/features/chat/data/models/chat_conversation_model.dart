import '../../domain/entities/chat_conversation_entity.dart';

class ChatConversationModel extends ChatConversationEntity {
  const ChatConversationModel({
    required super.userId,
    required super.name,
    super.role,
    super.lastMessageId,
    super.lastType,
    super.lastText,
    super.lastIsMine,
    super.lastAt,
    super.unreadCount,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    final last = json['lastMessage'];
    final lastMap = last is Map<String, dynamic>
        ? last
        : const <String, dynamic>{};

    return ChatConversationModel(
      userId: ((json['otherUserId'] ?? 0) as num).toInt(),
      name: (json['name'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      lastMessageId: ((lastMap['id'] ?? 0) as num).toInt(),
      lastType: (lastMap['type'] ?? 'text').toString(),
      lastText: lastMap['text'] as String?,
      lastIsMine: (lastMap['isMine'] ?? false) as bool,
      lastAt: DateTime.tryParse(
        (lastMap['createdAt'] ?? '').toString(),
      )?.toLocal(),
      unreadCount: ((json['unreadCount'] ?? 0) as num).toInt(),
    );
  }
}
