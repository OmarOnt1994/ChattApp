import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remoteDataSource;

  ChatRepositoryImpl({required ChatRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Stream<List<Chat>> getUserChats(String userId) {
    return _remoteDataSource.getUserChats(userId).map(
      (chatModels) => chatModels.map((model) => model.toEntity()).toList(),
    );
  }

  @override
  Future<Chat> createDirectChat({
    required String userId,
    required String otherUserId,
  }) {
    return _remoteDataSource.createDirectChat(
      userId: userId,
      otherUserId: otherUserId,
    );
  }

  @override
  Future<Chat?> getDirectChatWithUser({
    required String userId,
    required String otherUserId,
  }) {
    return _remoteDataSource.getDirectChatWithUser(
      userId: userId,
      otherUserId: otherUserId,
    );
  }

  @override
  Future<Chat> getChat(String chatId) {
    return _remoteDataSource.getChat(chatId);
  }

  @override
  Stream<List<Message>> getChatMessages(String chatId) {
    return _remoteDataSource.getChatMessages(chatId).map(
      (messageModels) => messageModels.map((model) => model.toEntity()).toList(),
    );
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required Message message,
  }) {
    // ✅ Convierte Message a MessageModel
    final messageModel = MessageModel(
      id: message.id,
      chatId: message.chatId,
      senderId: message.senderId,
      senderName: message.senderName,
      senderPhotoUrl: message.senderPhotoUrl,
      content: message.content,
      type: message.type,
      timestamp: message.timestamp,
      editedAt: message.editedAt,
      isRead: message.isRead,
      imageUrl: message.imageUrl,
      fileUrl: message.fileUrl,
      fileName: message.fileName,
    );
    
    return _remoteDataSource.sendMessage(
      chatId: chatId,
      message: messageModel,
    );
  }

  // ✅ NUEVO: Enviar mensaje con imagen
  @override
  Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String imageUrl,
    String? senderPhotoUrl,
  }) {
    return _remoteDataSource.sendImageMessage(
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      imageUrl: imageUrl,
      senderPhotoUrl: senderPhotoUrl,
    );
  }

  @override
  Future<void> markMessageAsRead({
    required String chatId,
    required String messageId,
  }) {
    return _remoteDataSource.markMessageAsRead(
      chatId: chatId,
      messageId: messageId,
    );
  }

  @override
  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  }) {
    return _remoteDataSource.deleteMessage(
      chatId: chatId,
      messageId: messageId,
    );
  }

  @override
  Future<void> updateChat({
    required String chatId,
    required Map<String, dynamic> data,
  }) {
    return _remoteDataSource.updateChat(chatId: chatId, data: data);
  }
}