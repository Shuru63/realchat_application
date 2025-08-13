import '../repositories/chat_repository.dart';

class UpdateTypingStatus {
  final ChatRepository _repository;

  UpdateTypingStatus(this._repository);

  Future<void> call(String chatId, String userId, bool isTyping) async {
    return await _repository.updateTypingStatus(chatId, userId, isTyping);
  }
}