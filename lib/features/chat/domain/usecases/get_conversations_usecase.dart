import '../entities/chat_conversation_entity.dart';
import '../repository/chat_repository.dart';

class GetConversationsUseCase {
  final ChatRepository _repository;
  const GetConversationsUseCase(this._repository);

  Future<List<ChatConversationEntity>> call({
    int page = 1,
    int pageSize = 20,
  }) =>
      _repository.getConversations(page: page, pageSize: pageSize);
}