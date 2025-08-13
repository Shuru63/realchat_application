import 'dart:io';
import '../entities/message.dart';
import '../repositories/chat_repository.dart';

class SendMessage {
  final ChatRepository _repository;

  SendMessage(this._repository);

  Future<String> sendText({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    return await _repository.sendTextMessage(
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
    );
  }

  Future<String> sendMedia({
    required String chatId,
    required String senderId,
    required String receiverId,
    required File mediaFile,
    required MessageType type,
    String? content,
  }) async {
    return await _repository.sendMediaMessage(
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      mediaFile: mediaFile,
      type: type,
      content: content,
    );
  }
}