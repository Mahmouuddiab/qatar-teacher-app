import 'package:qatar_teachers/core/error/app_exception.dart';
import 'package:qatar_teachers/core/error/failure.dart';
import 'package:qatar_teachers/core/params/send_message_params.dart';
import '../../domain/entities/chat_conversation_entity.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repository/chat_repository.dart';
import '../data source/chat_ds.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatDs _remote;
  const ChatRepositoryImpl(this._remote);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }

  @override
  Future<ChatMessageEntity> sendMessage(SendMessageParams params) =>
      _guard(() => _remote.sendMessage(params));

  @override
  Future<List<ChatMessageEntity>> getMessages(int otherUserId) =>
      _guard(() => _remote.getMessages(otherUserId));

  @override
  Future<List<ChatConversationEntity>> getConversations({
    int page = 1,
    int pageSize = 20,
  }) => _guard(() => _remote.getConversations(page: page, pageSize: pageSize));

  @override
  Future<void> markRead(int otherUserId) =>
      _guard(() => _remote.markRead(otherUserId));

  @override
  Future<int> getLastSeenMessageId(int otherUserId) =>
      _guard(() => _remote.getLastSeenMessageId(otherUserId));
}
