import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qatar_teachers/core/params/send_message_params.dart';

enum AttachmentAction { camera, gallery, video, file, location }

class AttachmentException implements Exception {
  final String message;
  const AttachmentException(this.message);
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
        final x = await _picker.pickImage(
            source: ImageSource.camera, imageQuality: 80);
        return x == null
            ? null
            : SendMessageParams.file(receiverId, MessageType.image, x.path);
      case AttachmentAction.gallery:
        final x = await _picker.pickImage(
            source: ImageSource.gallery, imageQuality: 80);
        return x == null
            ? null
            : SendMessageParams.file(receiverId, MessageType.image, x.path);
      case AttachmentAction.video:
        final x = await _picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 3),
        );
        return x == null
            ? null
            : SendMessageParams.file(receiverId, MessageType.video, x.path);
      case AttachmentAction.file:
        final r = await FilePicker.platform.pickFiles();
        final path = r?.files.single.path;
        return path == null
            ? null
            : SendMessageParams.file(receiverId, MessageType.file, path);
      case AttachmentAction.location:
        return _location(receiverId);
    }
  }

  static Future<SendMessageParams> _location(int receiverId) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AttachmentException('Turn on location services');
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      throw const AttachmentException('Location permission denied');
    }
    final p = await Geolocator.getCurrentPosition();
    return SendMessageParams.location(receiverId, p.latitude, p.longitude);
  }
}