import '../entities/call.dart';
import '../repositories/call_repository.dart';

class GetIncomingCall {
  final CallRepository _repository;

  GetIncomingCall(this._repository);

  Stream<Call?> call(String userId) {
    return _repository.getIncomingCall(userId);
  }
}