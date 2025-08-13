import '../repositories/chat_repository.dart';

class MarkMessageRead {
  final ChatRepository _repository;

  MarkMessageRead(this._repository);

  Future<void> call(String chatId, String messageId, String userId) async {
    return await _repository.markMessageAsRead(chatId, messageId, userId);
  }
}