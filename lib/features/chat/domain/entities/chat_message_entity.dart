class ChatMessageEntity {
  final int id;
  final int senderId;
  final int receiverId;
  final bool isMine;
  final String type;
  final String? text;
  final String? mediaUrl;
  final int? durationSeconds;
  final double? latitude;
  final double? longitude;
  final bool isRead;
  final DateTime createdAt;

  const ChatMessageEntity({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.isMine,
    required this.type,
    this.text,
    this.mediaUrl,
    this.durationSeconds,
    this.latitude,
    this.longitude,
    required this.isRead,
    required this.createdAt,
  });
}