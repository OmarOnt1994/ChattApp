import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat.dart';

class ChatModel extends Chat {
  const ChatModel({
    required String id,
    required ChatType type,
    required String name,
    String? photoUrl,
    required List<String> participantIds,
    String? lastMessageId,
    String? lastMessageContent,
    String? lastMessageSenderName,
    DateTime? lastMessageAt,
    int unreadCount = 0,
    required DateTime createdAt,
  }) : super(
          id: id,
          type: type,
          name: name,
          photoUrl: photoUrl,
          participantIds: participantIds,
          lastMessageId: lastMessageId,
          lastMessageContent: lastMessageContent,
          lastMessageSenderName: lastMessageSenderName,
          lastMessageAt: lastMessageAt,
          unreadCount: unreadCount,
          createdAt: createdAt,
        );

  // ✅ Convierte de Model a Entity
  Chat toEntity() {
    return Chat(
      id: id,
      type: type,
      name: name,
      photoUrl: photoUrl,
      participantIds: participantIds,
      lastMessageId: lastMessageId,
      lastMessageContent: lastMessageContent,
      lastMessageSenderName: lastMessageSenderName,
      lastMessageAt: lastMessageAt,
      unreadCount: unreadCount,
      createdAt: createdAt,
    );
  }

  // 📥 Desde Firestore
  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatModel(
      id: doc.id,
      type: ChatType.values.firstWhere(
        (e) => e.toString() == data['type'],
        orElse: () => ChatType.direct,
      ),
      name: data['name'] ?? 'Chat',
      photoUrl: data['photoUrl'],
      participantIds: List<String>.from(data['participantIds'] ?? []),
      lastMessageId: data['lastMessageId'],
      lastMessageContent: data['lastMessageContent'],
      lastMessageSenderName: data['lastMessageSenderName'],
      lastMessageAt: data['lastMessageAt'] != null
          ? (data['lastMessageAt'] as Timestamp).toDate()
          : null,
      unreadCount: data['unreadCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // 📤 A Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'type': type.toString().split('.').last,
      'name': name,
      'photoUrl': photoUrl,
      'participantIds': participantIds,
      'lastMessageId': lastMessageId,
      'lastMessageContent': lastMessageContent,
      'lastMessageSenderName': lastMessageSenderName,
      'lastMessageAt': lastMessageAt != null
          ? Timestamp.fromDate(lastMessageAt!)
          : null,
      'unreadCount': unreadCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}