import '../repositories/call_repository.dart';

class DeclineCall {
  final CallRepository _repository;

  DeclineCall(this._repository);

  Future<void> call(String callId) async {
    await _repository.declineCall(callId);
  }
}