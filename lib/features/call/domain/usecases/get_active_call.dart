import '../entities/call.dart';
import '../repositories/call_repository.dart';

class GetActiveCall {
  final CallRepository _repository;

  GetActiveCall(this._repository);

  Stream<Call?> call(String userId) {
    return _repository.getActiveCall(userId);
  }
}