import '../repositories/call_repository.dart';

class AnswerCall {
  final CallRepository _repository;

  AnswerCall(this._repository);

  Future<void> call(String callId) async {
    await _repository.answerCall(callId);
  }
}