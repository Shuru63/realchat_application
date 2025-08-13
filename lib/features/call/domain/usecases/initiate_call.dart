import '../entities/call.dart';
import '../repositories/call_repository.dart';

class InitiateCall {
  final CallRepository _repository;

  InitiateCall(this._repository);

  Future<Call> call({
    required String callerId,
    required String receiverId,
    required String callerName,
    required String receiverName,
    required CallType type,
    String? callerAvatar,
    String? receiverAvatar,
  }) async {
    return await _repository.initiateCall(
      callerId: callerId,
      receiverId: receiverId,
      callerName: callerName,
      receiverName: receiverName,
      type: type,
      callerAvatar: callerAvatar,
      receiverAvatar: receiverAvatar,
    );
  }
}