import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import '../../../../core/utils/chat_attachment_picker.dart';

Future<AttachmentAction?> showAttachmentSheet(BuildContext context) {
  const items = [
    (AttachmentAction.camera, Icons.photo_camera_outlined, 'Camera'),
    (AttachmentAction.gallery, Icons.image_outlined, 'Photo'),
    (AttachmentAction.video, Icons.videocam_outlined, 'Video'),
    (AttachmentAction.file, Icons.insert_drive_file_outlined, 'File'),
    (AttachmentAction.location, Icons.location_on_outlined, 'Location'),
  ];

  return showModalBottomSheet<AttachmentAction>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Wrap(
          alignment: WrapAlignment.spaceEvenly,
          runSpacing: 20,
          spacing: 12,
          children: [
            for (final (action, icon, label) in items)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.pop(context, action),
                child: SizedBox(
                  width: 80,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          )),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}