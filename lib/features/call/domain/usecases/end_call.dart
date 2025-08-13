import '../repositories/call_repository.dart';

class EndCall {
  final CallRepository _repository;

  EndCall(this._repository);

  Future<void> call(String callId, int duration) async {
    await _repository.endCall(callId, duration);
  }
}