import '../entities/call_history.dart';
import '../repositories/call_repository.dart';

class GetCallHistory {
  final CallRepository _repository;

  GetCallHistory(this._repository);

  Future<List<CallHistory>> call(String userId) async {
    return await _repository.getCallHistory(userId);
  }
}