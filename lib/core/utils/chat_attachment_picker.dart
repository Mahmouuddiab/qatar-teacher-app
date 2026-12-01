import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qatar_teachers/core/params/send_message_params.dart';

enum AttachmentAction { camera, gallery, video, file, location }

class AttachmentException implements Exception {
  final String message;
  const AttachmentException(this.message);

  @override
  String toString() => message;
}

class ChatAttachmentPicker {
  static final _picker = ImagePicker();

  /// Returns null if the user cancelled.
  static Future<SendMessageParams?> pick(
      AttachmentAction action,
      int receiverId,
      ) async {
    switch (action) {
      case AttachmentAction.camera:
        return _image(ImageSource.camera, receiverId);

      case AttachmentAction.gallery:
        return _image(ImageSource.gallery, receiverId);

      case AttachmentAction.video:
        final video = await _picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 3),
        );
        return video == null
            ? null
            : SendMessageParams.file(receiverId, MessageType.video, video.path);

      case AttachmentAction.file:
        final file = await FilePicker.pickFile();
        final path = file?.path;
        return path == null
            ? null
            : SendMessageParams.file(receiverId, MessageType.file, path);

      case AttachmentAction.location:
        return _location(receiverId);
    }
  }

  static Future<SendMessageParams?> _image(
      ImageSource source,
      int receiverId,
      ) async {
    final image = await _picker.pickImage(source: source, imageQuality: 80);
    return image == null
        ? null
        : SendMessageParams.file(receiverId, MessageType.image, image.path);
  }

  static Future<SendMessageParams> _location(int receiverId) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AttachmentException('Turn on location services');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const AttachmentException('Location permission denied');
    }

    final position = await Geolocator.getCurrentPosition();
    return SendMessageParams.location(
      receiverId,
      position.latitude,
      position.longitude,
    );
  }
}