import '../repository/chat_repository.dart';

class MarkReadUseCase {
  final ChatRepository _repository;
  const MarkReadUseCase(this._repository);

  Future<void> call(int otherUserId) => _repository.markRead(otherUserId);
}