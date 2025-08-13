import '../entities/chat.dart';
import '../repositories/chat_repository.dart';

class GetUserChats {
  final ChatRepository _repository;

  GetUserChats(this._repository);

  Stream<List<Chat>> call(String userId) {
    return _repository.getUserChats(userId);
  }
}