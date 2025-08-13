import 'package:equatable/equatable.dart';

enum MessageType {
  text,
  image,
  video,
  audio,
  document,
}

class Message extends Equatable {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isDelivered;
  final bool isRead;
  final String? mediaUrl;
  final String? fileName;
  final int? fileSize;

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.type,
    required this.timestamp,
    this.isDelivered = false,
    this.isRead = false,
    this.mediaUrl,
    this.fileName,
    this.fileSize,
  });

  @override
  List<Object?> get props => [
        id,
        chatId,
        senderId,
        receiverId,
        content,
        type,
        timestamp,
        isDelivered,
        isRead,
        mediaUrl,
        fileName,
        fileSize,
      ];
}