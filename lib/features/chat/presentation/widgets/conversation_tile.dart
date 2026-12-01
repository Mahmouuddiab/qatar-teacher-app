import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import '../../../../core/utils/chat_formatters.dart';
import '../../domain/entities/chat_conversation_entity.dart';

class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  final ChatConversationEntity conversation;
  final VoidCallback onTap;

  IconData? get _typeIcon {
    switch (conversation.lastType.toLowerCase()) {
      case 'image':
        return Icons.photo_outlined;
      case 'video':
        return Icons.videocam_outlined;
      case 'voice':
      case 'audio':
        return Icons.mic_none_rounded;
      case 'location':
        return Icons.location_on_outlined;
      case 'file':
        return Icons.insert_drive_file_outlined;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final unread = c.unreadCount;
    final hasUnread = unread > 0;
    final icon = _typeIcon;

    return Material(
      color: hasUnread
          ? AppColors.primaryLight.withOpacity(0.55)
          : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: hasUnread ? AppColors.primaryLight : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor:
                hasUnread ? AppColors.primary : AppColors.primaryLight,
                child: Text(
                  c.name.isEmpty ? '?' : c.name[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: hasUnread ? Colors.white : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          conversationTime(c.lastAt),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                            hasUnread ? FontWeight.w700 : FontWeight.w400,
                            color: hasUnread
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (icon != null) ...[
                          Icon(icon,
                              size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 5),
                        ],
                        Expanded(
                          child: Text(
                            conversationPreview(c),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: hasUnread
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: hasUnread
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (hasUnread) ...[
                          const SizedBox(width: 10),
                          Container(
                            constraints: const BoxConstraints(
                                minWidth: 22, minHeight: 22),
                            padding:
                            const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              unread > 99 ? '99+' : '$unread',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}