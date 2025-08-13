import '../repositories/chat_repository.dart';

class CreateChat {
  final ChatRepository _repository;

  CreateChat(this._repository);

  Future<String> call(List<String> participants) async {
    return await _repository.createOrGetChat(participants);
  }
}