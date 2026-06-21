import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';

abstract class ChatRepository {
  // ============================================================
  // 📋 CHAT OPERATIONS
  // ============================================================
  
  Stream<List<Chat>> getUserChats(String userId);

  Future<Chat> createDirectChat({
    required String userId,
    required String otherUserId,
  });

  Future<Chat?> getDirectChatWithUser({
    required String userId,
    required String otherUserId,
  });

  Future<Chat> getChat(String chatId);

  Future<void> updateChat({
    required String chatId,
    required Map<String, dynamic> data,
  });

  // ============================================================
  // 💬 MESSAGE OPERATIONS
  // ============================================================
  
  Stream<List<Message>> getChatMessages(String chatId);

  Future<void> sendMessage({
    required String chatId,
    required Message message,
  });

  // ✅ NUEVO: Enviar mensaje con imagen
  Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String imageUrl,
    String? senderPhotoUrl,
  });

  Future<void> markMessageAsRead({
    required String chatId,
    required String messageId,
  });

  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  });
}