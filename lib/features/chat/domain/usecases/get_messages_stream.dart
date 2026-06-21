import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';

class GetMessagesStreamUseCase {
  final ChatRepository _repository;

  GetMessagesStreamUseCase(this._repository);

  Stream<List<Message>> call(String chatId) {
    return _repository.getChatMessages(chatId);
  }
}
