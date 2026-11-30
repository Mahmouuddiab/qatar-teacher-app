import '../entities/chat_message_entity.dart';
import '../repository/chat_repository.dart';

class GetMessagesUseCase {
  final ChatRepository _repository;
  const GetMessagesUseCase(this._repository);

  Future<List<ChatMessageEntity>> call(int otherUserId) =>
      _repository.getMessages(otherUserId);
}