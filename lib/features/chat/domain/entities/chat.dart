import 'package:equatable/equatable.dart';

enum ChatType { direct, group }

class Chat extends Equatable {
  final String id;
  final ChatType type;
  final String name;
  final String? photoUrl;
  final List<String> participantIds;
  final String? lastMessageId;
  final String? lastMessageContent;
  final String? lastMessageSenderName;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final DateTime createdAt;

  const Chat({
    required this.id,
    required this.type,
    required this.name,
    this.photoUrl,
    required this.participantIds,
    this.lastMessageId,
    this.lastMessageContent,
    this.lastMessageSenderName,
    this.lastMessageAt,
    this.unreadCount = 0,
    required this.createdAt,
  });

  Chat copyWith({
    String? id,
    ChatType? type,
    String? name,
    String? photoUrl,
    List<String>? participantIds,
    String? lastMessageId,
    String? lastMessageContent,
    String? lastMessageSenderName,
    DateTime? lastMessageAt,
    int? unreadCount,
    DateTime? createdAt,
  }) {
    return Chat(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      participantIds: participantIds ?? this.participantIds,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageSenderName: lastMessageSenderName ?? this.lastMessageSenderName,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        name,
        photoUrl,
        participantIds,
        lastMessageId,
        lastMessageContent,
        lastMessageSenderName,
        lastMessageAt,
        unreadCount,
        createdAt,
      ];
}