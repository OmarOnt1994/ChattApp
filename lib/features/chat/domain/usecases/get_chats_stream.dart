import '../../domain/entities/chat.dart';
import '../../domain/repositories/chat_repository.dart';

class GetChatsStreamUseCase {
  final ChatRepository _repository;

  GetChatsStreamUseCase(this._repository);

  Stream<List<Chat>> call(String userId) {
    return _repository.getUserChats(userId);
  }
}
