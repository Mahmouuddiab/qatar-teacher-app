import 'package:qatar_teachers/core/params/send_message_params.dart';
import '../entities/chat_message_entity.dart';
import '../repository/chat_repository.dart';

class SendMessageUseCase {
  final ChatRepository _repository;
  const SendMessageUseCase(this._repository);

  Future<ChatMessageEntity> call(SendMessageParams params) =>
      _repository.sendMessage(params);
}