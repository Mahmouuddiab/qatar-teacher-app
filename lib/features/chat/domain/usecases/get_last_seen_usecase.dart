import '../repository/chat_repository.dart';

class GetLastSeenUseCase {
  final ChatRepository _repository;
  const GetLastSeenUseCase(this._repository);

  Future<int> call(int otherUserId) =>
      _repository.getLastSeenMessageId(otherUserId);
}