// lib/features/chat/presentation/providers/chat_provider.dart

import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/create_or_get_chat.dart';
import '../../domain/usecases/get_user_chats.dart';
import '../../domain/usecases/mark_messages_as_read.dart';
import '../../domain/usecases/update_typing_status.dart';
import 'chat_repository_provider.dart';

// Chat list state
class ChatListState {
  final List<ChatEntity> chats;
  final bool isLoading;
  final String? error;

  const ChatListState({
    this.chats = const [],
    this.isLoading = false,
    this.error,
  });

  ChatListState copyWith({
    List<ChatEntity>? chats,
    bool? isLoading,
    String? error,
  }) {
    return ChatListState(
      chats: chats ?? this.chats,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Chat list provider
class ChatListNotifier extends StateNotifier<ChatListState> {
  final GetUserChats _getUserChats;
  final CreateOrGetChat _createOrGetChat;
  final MarkAllMessagesAsRead _markAllMessagesAsRead;
  final UpdateTypingStatus _updateTypingStatus;
  
  StreamSubscription<dynamic>? _chatsSubscription;
  String? _currentUserId;

  ChatListNotifier(
    this._getUserChats,
    this._createOrGetChat,
    this._markAllMessagesAsRead,
    this._updateTypingStatus,
  ) : super(const ChatListState());

  void initialize(String userId) {
    if (_currentUserId == userId) return;
    
    _currentUserId = userId;
    _listenToChats();
  }

  void _listenToChats() {
    if (_currentUserId == null) return;

    state = state.copyWith(isLoading: true);
    
    _chatsSubscription?.cancel();
    _chatsSubscription = _getUserChats(_currentUserId!).listen(
      (result) {
        result.fold(
          (failure) => state = state.copyWith(
            isLoading: false,
            error: failure.message,
          ),
          (chats) => state = state.copyWith(
            chats: chats,
            isLoading: false,
            error: null,
          ),
        );
      },
    );
  }

  Future<String?> createOrGetChat(List<String> participants) async {
    final result = await _createOrGetChat(participants);
    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return null;
      },
      (chatId) => chatId,
    );
  }

  Future<void> markAllMessagesAsRead(String chatId) async {
    if (_currentUserId == null) return;

    await _markAllMessagesAsRead(
      MarkAllMessagesAsReadParams(
        chatId: chatId,
        userId: _currentUserId!,
      ),
    );
  }

  Future<void> updateTypingStatus(String chatId, bool isTyping) async {
    if (_currentUserId == null) return;

    await _updateTypingStatus(
      UpdateTypingStatusParams(
        chatId: chatId,
        userId: _currentUserId!,
        isTyping: isTyping,
      ),
    );
  }

  void refresh() {
    if (_currentUserId != null) {
      _listenToChats();
    }
  }

  @override
  void dispose() {
    _chatsSubscription?.cancel();
    super.dispose();
  }
}

final chatListProvider = StateNotifierProvider<ChatListNotifier, ChatListState>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return ChatListNotifier(
    GetUserChats(repository),
    CreateOrGetChat(repository),
    MarkAllMessagesAsRead(repository),
    UpdateTypingStatus(repository),
  );
});

// Auto-initialize chat list when user is authenticated
final chatListAutoInitProvider = Provider<void>((ref) {
  final user = ref.watch(currentUserProvider);
  final chatListNotifier = ref.read(chatListProvider.notifier);
  
  if (user != null) {
    chatListNotifier.initialize(user.id);
  }
});

// Selected chat provider
final selectedChatIdProvider = StateProvider<String?>((ref) => null);

final selectedChatProvider = Provider<ChatEntity?>((ref) {
  final selectedChatId = ref.watch(selectedChatIdProvider);
  final chatListState = ref.watch(chatListProvider);
  
  if (selectedChatId == null) return null;
  
  return chatListState.chats.firstWhere(
    (chat) => chat.id == selectedChatId,
    orElse: () => throw StateError('Chat not found'),
  );
});
