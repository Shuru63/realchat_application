import 'dart:io';
import '../entities/chat.dart';
import '../entities/message.dart';

abstract class ChatRepository {
  Stream<List<Chat>> getUserChats(String userId);
  Stream<List<Message>> getChatMessages(String chatId);
  
  Future<String> sendTextMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
  });
  
  Future<String> sendMediaMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required File mediaFile,
    required MessageType type,
    String? content,
  });
  
  Future<void> markMessageAsRead(String chatId, String messageId, String userId);
  Future<void> updateTypingStatus(String chatId, String userId, bool isTyping);
  Future<String> createOrGetChat(List<String> participants);
  Future<void> deleteMessage(String chatId, String messageId);
}