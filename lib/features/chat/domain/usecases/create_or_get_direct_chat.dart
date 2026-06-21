import '../../domain/entities/chat.dart';
import '../../domain/repositories/chat_repository.dart';

class CreateOrGetDirectChatUseCase {
  final ChatRepository _repository;

  CreateOrGetDirectChatUseCase(this._repository);

  Future<Chat> call({
    required String userId,
    required String otherUserId,
  }) async {
    final existingChat = await _repository.getDirectChatWithUser(
      userId: userId,
      otherUserId: otherUserId,
    );

    if (existingChat != null) {
      return existingChat;
    }

    return await _repository.createDirectChat(
      userId: userId,
      otherUserId: otherUserId,
    );
  }
}
