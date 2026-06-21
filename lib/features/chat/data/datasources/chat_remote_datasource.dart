import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  // ============================================================
  // 📋 CHAT OPERATIONS
  // ============================================================
  
  /// Obtener todos los chats de un usuario en tiempo real
  Stream<List<ChatModel>> getUserChats(String userId);
  
  /// Crear un chat directo entre dos usuarios
  Future<ChatModel> createDirectChat({
    required String userId,
    required String otherUserId,
  });

  /// Obtener un chat directo entre dos usuarios
  Future<ChatModel?> getDirectChatWithUser({
    required String userId,
    required String otherUserId,
  });

  /// Obtener un chat por su ID
  Future<ChatModel> getChat(String chatId);

  /// Actualizar datos de un chat
  Future<void> updateChat({
    required String chatId,
    required Map<String, dynamic> data,
  });

  // ============================================================
  // 💬 MESSAGE OPERATIONS
  // ============================================================
  
  /// Obtener mensajes de un chat en tiempo real
  Stream<List<MessageModel>> getChatMessages(String chatId);

  /// Enviar un mensaje de texto
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
  });

  /// Enviar un mensaje con imagen
  Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String imageUrl,
    String? senderPhotoUrl,
  });

  /// Marcar un mensaje como leído
  Future<void> markMessageAsRead({
    required String chatId,
    required String messageId,
  });

  /// Eliminar un mensaje
  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  });

  // ============================================================
  // 🔧 UTILITY METHODS
  // ============================================================
  
  /// Actualizar nombres de chats existentes
  Future<void> updateExistingChatNames();
  
  /// Eliminar todos los chats (¡CUIDADO!)
  Future<void> deleteAllChats();
  
  /// Eliminar solo mensajes (mantener chats)
  Future<void> deleteAllMessages();
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore _firestore;

  ChatRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ============================================================
  // 📋 CHAT OPERATIONS IMPLEMENTATION
  // ============================================================

  @override
  Stream<List<ChatModel>> getUserChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participantIds', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<ChatModel> createDirectChat({
    required String userId,
    required String otherUserId,
  }) async {
    try {
      // ✅ Obtener el nombre del otro usuario
      final otherUserDoc = await _firestore
          .collection('users')
          .doc(otherUserId)
          .get();
      
      final otherUserData = otherUserDoc.data();
      final otherUserName = otherUserData?['displayName'] ?? 'Usuario';
      
      final docId = _generateDirectChatId(userId, otherUserId);
      final now = DateTime.now();

      final chatData = {
        'type': 'direct',
        'name': otherUserName,
        'participantIds': [userId, otherUserId],
        'createdAt': Timestamp.fromDate(now),
        'lastMessageAt': null,
        'lastMessageId': null,
        'lastMessageContent': null,
        'lastMessageSenderName': null,
        'unreadCount': 0,
      };

      await _firestore.collection('chats').doc(docId).set(chatData);

      return ChatModel.fromFirestore(
        await _firestore.collection('chats').doc(docId).get(),
      );
    } catch (e) {
      print('❌ Error en createDirectChat: $e');
      rethrow;
    }
  }

  @override
  Future<ChatModel?> getDirectChatWithUser({
    required String userId,
    required String otherUserId,
  }) async {
    try {
      final docId = _generateDirectChatId(userId, otherUserId);
      final doc = await _firestore.collection('chats').doc(docId).get();

      if (doc.exists) {
        return ChatModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('❌ Error en getDirectChatWithUser: $e');
      rethrow;
    }
  }

  @override
  Future<ChatModel> getChat(String chatId) async {
    try {
      final doc = await _firestore.collection('chats').doc(chatId).get();
      if (!doc.exists) {
        throw Exception('Chat no encontrado');
      }
      return ChatModel.fromFirestore(doc);
    } catch (e) {
      print('❌ Error en getChat: $e');
      rethrow;
    }
  }

  @override
  Future<void> updateChat({
    required String chatId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection('chats').doc(chatId).update(data);
    } catch (e) {
      print('❌ Error en updateChat: $e');
      rethrow;
    }
  }

  // ============================================================
  // 💬 MESSAGE OPERATIONS IMPLEMENTATION
  // ============================================================

  @override
  Stream<List<MessageModel>> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required MessageModel message,
  }) async {
    try {
      // Guardar el mensaje
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(message.id)
          .set(message.toFirestore());

      // Actualizar último mensaje en el chat
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessageId': message.id,
        'lastMessageContent': message.content,
        'lastMessageSenderName': message.senderName,
        'lastMessageAt': Timestamp.fromDate(message.timestamp),
        'unreadCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('❌ Error en sendMessage: $e');
      rethrow;
    }
  }

  @override
  Future<void> sendImageMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String imageUrl,
    String? senderPhotoUrl,
  }) async {
    try {
      final messageId = const Uuid().v4();
      final now = DateTime.now();

      final messageData = {
        'id': messageId,
        'chatId': chatId,
        'senderId': senderId,
        'senderName': senderName,
        'senderPhotoUrl': senderPhotoUrl,
        'content': '📷 Imagen',
        'type': 'image',
        'imageUrl': imageUrl,
        'timestamp': Timestamp.fromDate(now),
        'isRead': false,
        'editedAt': null,
        'fileUrl': null,
        'fileName': null,
      };

      // Guardar el mensaje con imagen
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(messageData);

      // Actualizar último mensaje en el chat
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessageId': messageId,
        'lastMessageContent': '📷 Imagen',
        'lastMessageSenderName': senderName,
        'lastMessageAt': Timestamp.fromDate(now),
        'unreadCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('❌ Error en sendImageMessage: $e');
      rethrow;
    }
  }

  @override
  Future<void> markMessageAsRead({
    required String chatId,
    required String messageId,
  }) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .update({'isRead': true});
    } catch (e) {
      print('❌ Error en markMessageAsRead: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  }) async {
    try {
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      print('❌ Error en deleteMessage: $e');
      rethrow;
    }
  }

  // ============================================================
  // 🔧 UTILITY METHODS IMPLEMENTATION
  // ============================================================

  @override
  Future<void> updateExistingChatNames() async {
    try {
      final snapshot = await _firestore.collection('chats').get();
      int updatedCount = 0;
      
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final currentName = data['name'] ?? '';
        
        // Si el nombre está vacío o es "Chat" o "Usuario"
        if (currentName.isEmpty || 
            currentName == 'Chat' || 
            currentName == 'Usuario') {
          
          final participantIds = List<String>.from(data['participantIds'] ?? []);
          
          if (participantIds.isNotEmpty) {
            // Tomar el primer usuario como "el otro"
            final otherUserId = participantIds.first;
            
            final userDoc = await _firestore.collection('users').doc(otherUserId).get();
            final userData = userDoc.data();
            final userName = userData?['displayName'] ?? 'Usuario';
            
            await doc.reference.update({'name': userName});
            updatedCount++;
            print('✅ Chat actualizado: $userName (${doc.id})');
          }
        }
      }
      print('✅ $updatedCount chats actualizados');
    } catch (e) {
      print('❌ Error actualizando chats: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteAllChats() async {
    try {
      final snapshot = await _firestore.collection('chats').get();
      int deletedCount = 0;
      
      for (var doc in snapshot.docs) {
        // 1. Eliminar todos los mensajes del chat
        final messages = await doc.reference.collection('messages').get();
        for (var msg in messages.docs) {
          await msg.reference.delete();
        }
        
        // 2. Eliminar el chat
        await doc.reference.delete();
        deletedCount++;
        print('🗑️ Chat eliminado: ${doc.id}');
      }
      
      print('✅ $deletedCount chats eliminados');
    } catch (e) {
      print('❌ Error eliminando chats: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteAllMessages() async {
    try {
      final snapshot = await _firestore.collection('chats').get();
      int deletedCount = 0;
      
      for (var doc in snapshot.docs) {
        final messages = await doc.reference.collection('messages').get();
        for (var msg in messages.docs) {
          await msg.reference.delete();
          deletedCount++;
        }
        
        // Resetear el último mensaje del chat
        await doc.reference.update({
          'lastMessageId': null,
          'lastMessageContent': null,
          'lastMessageSenderName': null,
          'lastMessageAt': null,
          'unreadCount': 0,
        });
        
        print('🧹 Mensajes eliminados del chat: ${doc.id}');
      }
      
      print('✅ $deletedCount mensajes eliminados');
    } catch (e) {
      print('❌ Error eliminando mensajes: $e');
      rethrow;
    }
  }

  // ============================================================
  // 🔧 PRIVATE UTILITY METHODS
  // ============================================================

  /// Genera un ID único para un chat directo (ordenado alfabéticamente)
  String _generateDirectChatId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }
}