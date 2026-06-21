import 'package:equatable/equatable.dart';

enum MessageType {
  text,
  image,
  file,
  system,
}

class Message extends Equatable {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String? senderPhotoUrl;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final DateTime? editedAt;
  final bool isRead;
  final String? imageUrl;
  final String? fileUrl;
  final String? fileName;

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    this.senderPhotoUrl,
    required this.content,
    this.type = MessageType.text,
    required this.timestamp,
    this.editedAt,
    this.isRead = false,
    this.imageUrl,
    this.fileUrl,
    this.fileName,
  });

  // ✅ NUEVO: Factory para crear mensaje de imagen
  factory Message.image({
    required String id,
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String imageUrl,
    required DateTime timestamp,
  }) {
    return Message(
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

  // ✅ NUEVO: Factory para crear mensaje de archivo
  factory Message.file({
    required String id,
    required String chatId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String fileUrl,
    required String fileName,
    required DateTime timestamp,
  }) {
    return Message(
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

  Message copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? senderName,
    String? senderPhotoUrl,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    DateTime? editedAt,
    bool? isRead,
    String? imageUrl,
    String? fileUrl,
    String? fileName,
  }) {
    return Message(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderPhotoUrl: senderPhotoUrl ?? this.senderPhotoUrl,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      editedAt: editedAt ?? this.editedAt,
      isRead: isRead ?? this.isRead,
      imageUrl: imageUrl ?? this.imageUrl,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        chatId,
        senderId,
        senderName,
        senderPhotoUrl,
        content,
        type,
        timestamp,
        editedAt,
        isRead,
        imageUrl,
        fileUrl,
        fileName,
      ];
}