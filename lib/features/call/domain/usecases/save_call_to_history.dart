import '../entities/call.dart';
import '../repositories/call_repository.dart';

class SaveCallToHistory {
  final CallRepository _repository;

  SaveCallToHistory(this._repository);

  Future<void> call(Call callData, String userId) async {
    await _repository.saveCallToHistory(callData, userId);
  }
}