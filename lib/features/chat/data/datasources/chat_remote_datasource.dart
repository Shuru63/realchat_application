import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../../domain/entities/message.dart';

abstract class ChatRemoteDataSource {
  Stream<List<ChatModel>> getUserChats(String userId);
  Stream<List<MessageModel>> getChatMessages(String chatId);
  Future<String> sendMessage(MessageModel message);
  Future<void> markMessageAsRead(String chatId, String messageId, String userId);
  Future<void> updateTypingStatus(String chatId, String userId, bool isTyping);
  Future<String> uploadMedia(File file, String fileName);
  Future<String> createOrGetChat(List<String> participants);
  Future<void> deleteMessage(String chatId, String messageId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  ChatRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
  })  : _firestore = firestore,
        _storage = storage;

  @override
  Stream<List<ChatModel>> getUserChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatModel.fromFirestore(doc))
            .toList());
  }

  @override
  Stream<List<MessageModel>> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<String> sendMessage(MessageModel message) async {
    final chatRef = _firestore.collection('chats').doc(message.chatId);
    final messageRef = chatRef.collection('messages').doc();

    final messageWithId = message.copyWith(id: messageRef.id);

    // Send message
    await messageRef.set(messageWithId.toJson());

    // Update chat document
    await chatRef.update({
      'lastMessage': message.type == MessageType.text 
          ? message.content 
          : _getMessageTypeDisplay(message.type),
      'lastMessageTime': Timestamp.fromDate(message.timestamp),
      'unreadCount.${message.receiverId}': FieldValue.increment(1),
    });

    return messageRef.id;
  }

  @override
  Future<void> markMessageAsRead(String chatId, String messageId, String userId) async {
    final batch = _firestore.batch();

    // Mark message as read
    final messageRef = _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId);
    
    batch.update(messageRef, {'isRead': true});

    // Reset unread count
    final chatRef = _firestore.collection('chats').doc(chatId);
    batch.update(chatRef, {'unreadCount.$userId': 0});

    await batch.commit();
  }

  @override
  Future<void> updateTypingStatus(String chatId, String userId, bool isTyping) async {
    await _firestore.collection('chats').doc(chatId).update({
      'isTyping': isTyping,
      'typingUserId': isTyping ? userId : null,
    });
  }

  @override
  Future<String> uploadMedia(File file, String fileName) async {
    final ref = _storage.ref().child('chat_media').child(fileName);
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask.whenComplete(() {});
    return await snapshot.ref.getDownloadURL();
  }

  @override
  Future<String> createOrGetChat(List<String> participants) async {
    // Sort participants to ensure consistent chat ID
    participants.sort();
    
    // Check if chat already exists
    final existingChats = await _firestore
        .collection('chats')
        .where('participants', isEqualTo: participants)
        .limit(1)
        .get();

    if (existingChats.docs.isNotEmpty) {
      return existingChats.docs.first.id;
    }

    // Create new chat
    final chatRef = _firestore.collection('chats').doc();
    final chat = ChatModel(
      id: chatRef.id,
      participants: participants,
      lastMessage: '',
      lastMessageTime: DateTime.now(),
      unreadCount: {for (String userId in participants) userId: 0},
      isTyping: false,
      createdAt: DateTime.now(),
    );

    await chatRef.set(chat.toJson());
    return chatRef.id;
  }

  @override
  Future<void> deleteMessage(String chatId, String messageId) async {
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  String _getMessageTypeDisplay(MessageType type) {
    switch (type) {
      case MessageType.image:
        return '📷 Image';
      case MessageType.video:
        return '🎥 Video';
      case MessageType.audio:
        return '🎵 Audio';
      case MessageType.document:
        return '📄 Document';
      default:
        return 'Message';
    }
  }
}