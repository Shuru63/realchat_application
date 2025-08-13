import 'dart:io';
import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remoteDataSource;

  ChatRepositoryImpl({required ChatRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Stream<List<Chat>> getUserChats(String userId) {
    return _remoteDataSource.getUserChats(userId);
  }

  @override
  Stream<List<Message>> getChatMessages(String chatId) {
    return _remoteDataSource.getChatMessages(chatId);
  }

  @override
  Future<String> sendTextMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    final message = MessageModel(
      id: '',
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      type: MessageType.text,
      timestamp: DateTime.now(),
      isDelivered: false,
      isRead: false,
    );

    return await _remoteDataSource.sendMessage(message);
  }

  @override
  Future<String> sendMediaMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required File mediaFile,
    required MessageType type,
    String? content,
  }) async {
    // Generate unique filename
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${mediaFile.path.split('/').last}';
    
    // Upload media
    final mediaUrl = await _remoteDataSource.uploadMedia(mediaFile, fileName);
    
    final message = MessageModel(
      id: '',
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      content: content ?? '',
      type: type,
      timestamp: DateTime.now(),
      isDelivered: false,
      isRead: false,
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSize: await mediaFile.length(),
    );

    return await _remoteDataSource.sendMessage(message);
  }

  @override
  Future<void> markMessageAsRead(String chatId, String messageId, String userId) async {
    await _remoteDataSource.markMessageAsRead(chatId, messageId, userId);
  }

  @override
  Future<void> updateTypingStatus(String chatId, String userId, bool isTyping) async {
    await _remoteDataSource.updateTypingStatus(chatId, userId, isTyping);
  }

  @override
  Future<String> createOrGetChat(List<String> participants) async {
    return await _remoteDataSource.createOrGetChat(participants);
  }

  @override
  Future<void> deleteMessage(String chatId, String messageId) async {
    await _remoteDataSource.deleteMessage(chatId, messageId);
  }
}