/// Values for the API's `Type` field. Only "text" is confirmed; verify the rest.
abstract final class MessageType {
  static const text = 'text';
  static const image = 'image';
  static const video = 'video';
  static const voice = 'voice';
  static const location = 'location';
  static const file = 'file';
}

class SendMessageParams {
  final int receiverId;
  final String type;
  final String? text;
  final double? latitude;
  final double? longitude;
  final int? durationSeconds;
  final String? filePath;

  const SendMessageParams({
    required this.receiverId,
    required this.type,
    this.text,
    this.latitude,
    this.longitude,
    this.durationSeconds,
    this.filePath,
  });

  factory SendMessageParams.text(int receiverId, String text) =>
      SendMessageParams(
          receiverId: receiverId, type: MessageType.text, text: text);

  factory SendMessageParams.location(int receiverId, double lat, double lng) =>
      SendMessageParams(
        receiverId: receiverId,
        type: MessageType.location,
        latitude: lat,
        longitude: lng,
      );

  factory SendMessageParams.voice(int receiverId, String path, int seconds) =>
      SendMessageParams(
        receiverId: receiverId,
        type: MessageType.voice,
        filePath: path,
        durationSeconds: seconds,
      );

  factory SendMessageParams.file(int receiverId, String type, String path) =>
      SendMessageParams(receiverId: receiverId, type: type, filePath: path);
}