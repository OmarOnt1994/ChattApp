import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';

class SendTextMessageUseCase {
  final ChatRepository _repository;

  SendTextMessageUseCase(this._repository);

  Future<void> call({
    required String chatId,
    required Message message,
  }) {
    return _repository.sendMessage(chatId: chatId, message: message);
  }
}
