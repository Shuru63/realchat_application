import 'package:equatable/equatable.dart';

class Chat extends Equatable {
  final String id;
  final List<String> participants;
  final String lastMessage;
  final DateTime lastMessageTime;
  final Map<String, int> unreadCount;
  final bool isTyping;
  final String? typingUserId;
  final DateTime? createdAt;

  const Chat({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    this.isTyping = false,
    this.typingUserId,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        participants,
        lastMessage,
        lastMessageTime,
        unreadCount,
        isTyping,
        typingUserId,
        createdAt,
      ];
}