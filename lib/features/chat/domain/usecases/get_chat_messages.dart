import '../entities/message.dart';
import '../repositories/chat_repository.dart';

class GetChatMessages {
  final ChatRepository _repository;

  GetChatMessages(this._repository);

  Stream<List<Message>> call(String chatId) {
    return _repository.getChatMessages(chatId);
  }
}