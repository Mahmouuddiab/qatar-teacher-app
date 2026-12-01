import '../../domain/entities/notification_entity.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.title,
    required super.body,
    required super.type,
    required super.bookingId,
    super.senderId,
    required super.isRead,
    required super.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['id'] ?? 0) as int,
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      bookingId: json['bookingId'] as int?,
      senderId: json['senderId'] as int?,
      isRead: (json['isRead'] ?? false) as bool,
      createdAt: _parseQatarTime(json['createdAt'] as String),
    );
  }

  /// The server sends Qatar time (UTC+3) without an offset.
  /// Returns it converted to the device's local time.
  static DateTime _parseQatarTime(String raw) {
    final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(raw);
    return DateTime.parse(hasZone ? raw : '$raw+03:00').toLocal();
  }
}