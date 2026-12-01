import 'package:qatar_teachers/core/params/send_message_params.dart';
import '../entities/chat_conversation_entity.dart';
import '../entities/chat_message_entity.dart';

abstract class ChatRepository {
  Future<ChatMessageEntity> sendMessage(SendMessageParams params);
  Future<List<ChatMessageEntity>> getMessages(int otherUserId);
  Future<List<ChatConversationEntity>> getConversations({
    int page = 1,
    int pageSize = 20,
  });
  Future<void> markRead(int otherUserId);
  Future<int> getLastSeenMessageId(int otherUserId);
}
