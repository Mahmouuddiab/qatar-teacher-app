import '../../domain/entities/chat_message_entity.dart';

class ChatMessageModel extends ChatMessageEntity {
  const ChatMessageModel({
    required super.id,
    required super.senderId,
    required super.receiverId,
    required super.isMine,
    required super.type,
    super.text,
    super.mediaUrl,
    super.durationSeconds,
    super.latitude,
    super.longitude,
    required super.isRead,
    required super.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: (json['id'] ?? 0) as int,
      senderId: (json['senderId'] ?? 0) as int,
      receiverId: (json['receiverId'] ?? 0) as int,
      isMine: (json['isMine'] ?? false) as bool,
      type: (json['type'] ?? 'text').toString(),
      text: json['text'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isRead: (json['isRead'] ?? false) as bool,
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }
}
