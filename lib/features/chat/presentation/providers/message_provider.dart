
// lib/features/chat/presentation/providers/message_provider.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/get_chat_messages.dart';
import '../../domain/usecases/send_text_message.dart';
import '../../domain/usecases/send_media_message.dart';
import 'chat_repository_provider.dart';

// Message list state
class MessageListState {
  final List<MessageEntity> messages;
  final bool isLoading;
  final bool isSending;
  final String? error;

  const MessageListState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.error,
  });

  MessageListState copyWith({
    List<MessageEntity>? messages,
    bool? isLoading,
    bool? isSending,
    String? error,
  }) {
    return MessageListState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      error: error,
    );
  }
}

// Message list provider
class MessageListNotifier extends StateNotifier<MessageListState> {
  final GetChatMessages _getChatMessages;
  final SendTextMessage _sendTextMessage;
  final SendMediaMessage _sendMediaMessage;
  
  StreamSubscription<dynamic>? _messagesSubscription;
  String? _currentChatId;

  MessageListNotifier(
    this._getChatMessages,
    this._sendTextMessage,
    this._sendMediaMessage,
  ) : super(const MessageListState());

  void initialize(String chatId) {
    if (_currentChatId == chatId) return;
    
    _currentChatId = chatId;
    _listenToMessages();
  }

  void _listenToMessages() {
    if (_currentChatId == null) return;

    state = state.copyWith(isLoading: true);
    
    _messagesSubscription?.cancel();
    _messagesSubscription = _getChatMessages(
      GetChatMessagesParams(chatId: _currentChatId!),
    ).listen(
      (result) {
        result.fold(
          (failure) => state = state.copyWith(
            isLoading: false,
            error: failure.message,
          ),
          (messages) => state = state.copyWith(
            messages: messages,
            isLoading: false,
            error: null,
          ),
        );
      },
    );
  }

  Future<void> sendTextMessage({
    required String senderId,
    required String receiverId,
    required String content,
    String? replyToMessageId,
  }) async {
    if (_currentChatId == null) return;

    state = state.copyWith(isSending: true);

    final result = await _sendTextMessage(
      SendTextMessageParams(
        chatId: _currentChatId!,
        senderId: senderId,
        receiverId: receiverId,
        content: content,
        replyToMessageId: replyToMessageId,
      ),
    );

    result.fold(
      (failure) => state = state.copyWith(
        isSending: false,
        error: failure.message,
      ),
      (message) => state = state.copyWith(
        isSending: false,
        error: null,
      ),
    );
  }

  Future<void> sendMediaMessage({
    required String senderId,
    required String receiverId,
    required File mediaFile,
    required MessageType messageType,
    String? caption,
    String? replyToMessageId,
  }) async {
    if (_currentChatId == null) return;

    state = state.copyWith(isSending: true);

    final result = await _sendMediaMessage(
      SendMediaMessageParams(
        chatId: _currentChatId!,
        senderId: senderId,
        receiverId: receiverId,
        mediaFile: mediaFile,
        messageType: messageType,
        caption: caption,
        replyToMessageId: replyToMessageId,
      ),
    );

    result.fold(
      (failure) => state = state.copyWith(
        isSending: false,
        error: failure.message,
      ),
      (message) => state = state.copyWith(
        isSending: false,
        error: null,
      ),
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    super.dispose();
  }
}

// Message provider by chat ID
final messageProvidersFamily = StateNotifierProvider.family<MessageListNotifier, MessageListState, String>((ref, chatId) {
  final repository = ref.watch(chatRepositoryProvider);
  final notifier = MessageListNotifier(
    GetChatMessages(repository),
    SendTextMessage(repository),
    SendMediaMessage(repository),
  );
  notifier.initialize(chatId);
  return notifier;
});

// Current message provider (based on selected chat)
final currentMessageProvider = Provider<MessageListState>((ref) {
  final selectedChatId = ref.watch(selectedChatIdProvider);
  
  if (selectedChatId == null) {
    return const MessageListState();
  }
  
  return ref.watch(messageProvidersFamily(selectedChatId));
});

// Reply message provider
final replyToMessageProvider = StateProvider<MessageEntity?>((ref) => null);