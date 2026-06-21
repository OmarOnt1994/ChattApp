import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/message.dart';

class MessageModel extends Message {
  const MessageModel({
    required String id,
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String content,
    MessageType type = MessageType.text,
    required DateTime timestamp,
    DateTime? editedAt,
    bool isRead = false,
    String? imageUrl,
    String? fileUrl,
    String? fileName,
  }) : super(
          id: id,
          chatId: chatId,
          senderId: senderId,
          senderName: senderName,
          senderPhotoUrl: senderPhotoUrl,
          content: content,
          type: type,
          timestamp: timestamp,
          editedAt: editedAt,
          isRead: isRead,
          imageUrl: imageUrl,
          fileUrl: fileUrl,
          fileName: fileName,
        );

  // ✅ Convierte de Model a Entity
  Message toEntity() {
    return Message(
      id: id,
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      senderPhotoUrl: senderPhotoUrl,
      content: content,
      type: type,
      timestamp: timestamp,
      editedAt: editedAt,
      isRead: isRead,
      imageUrl: imageUrl,
      fileUrl: fileUrl,
      fileName: fileName,
    );
  }

  // ✅ NUEVO: Convierte de Entity a Model
  factory MessageModel.fromEntity(Message message) {
    return MessageModel(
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
  }

  // ✅ NUEVO: Factory para crear MessageModel de imagen
  factory MessageModel.image({
    required String id,
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String imageUrl,
    required DateTime timestamp,
  }) {
    return MessageModel(
      id: id,
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      senderPhotoUrl: senderPhotoUrl,
      content: '📷 Imagen',
      type: MessageType.image,
      timestamp: timestamp,
      imageUrl: imageUrl,
    );
  }

  // ✅ NUEVO: Factory para crear MessageModel de archivo
  factory MessageModel.file({
    required String id,
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String fileUrl,
    required String fileName,
    required DateTime timestamp,
  }) {
    return MessageModel(
      id: id,
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      senderPhotoUrl: senderPhotoUrl,
      content: '📎 $fileName',
      type: MessageType.file,
      timestamp: timestamp,
      fileUrl: fileUrl,
      fileName: fileName,
    );
  }

  // 📥 Desde Firestore
  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      chatId: data['chatId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      senderPhotoUrl: data['senderPhotoUrl'],
      content: data['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.toString() == data['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      editedAt: data['editedAt'] != null
          ? (data['editedAt'] as Timestamp).toDate()
          : null,
      isRead: data['isRead'] ?? false,
      imageUrl: data['imageUrl'],
      fileUrl: data['fileUrl'],
      fileName: data['fileName'],
    );
  }

  // 📤 A Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'senderName': senderName,
      'senderPhotoUrl': senderPhotoUrl,
      'content': content,
      'type': type.toString().split('.').last,
      'timestamp': Timestamp.fromDate(timestamp),
      'editedAt': editedAt != null ? Timestamp.fromDate(editedAt!) : null,
      'isRead': isRead,
      'imageUrl': imageUrl,
      'fileUrl': fileUrl,
      'fileName': fileName,
    };
  }
}