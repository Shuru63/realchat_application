import '../../domain/entities/call.dart';
import '../../domain/entities/call_history.dart';
import '../../domain/repositories/call_repository.dart';
import '../datasources/call_remote_datasource.dart';
import '../models/call_model.dart';

class CallRepositoryImpl implements CallRepository {
  final CallRemoteDataSource _remoteDataSource;

  CallRepositoryImpl({required CallRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Call> initiateCall({
    required String callerId,
    required String receiverId,
    required String callerName,
    required String receiverName,
    required CallType type,
    String? callerAvatar,
    String? receiverAvatar,
  }) async {
    final call = CallModel(
      id: '',
      callerId: callerId,
      receiverId: receiverId,
      callerName: callerName,
      receiverName: receiverName,
      callerAvatar: callerAvatar,
      receiverAvatar: receiverAvatar,
      type: type,
      status: CallStatus.initiated,
      startTime: DateTime.now(),
    );

    return await _remoteDataSource.initiateCall(call);
  }

  @override
  Future<void> answerCall(String callId) async {
    await _remoteDataSource.updateCallStatus(callId, CallStatus.answered);
  }

  @override
  Future<void> declineCall(String callId) async {
    await _remoteDataSource.updateCallStatus(callId, CallStatus.declined);
    await _remoteDataSource.endCall(callId, 0);
  }

  @override
  Future<void> endCall(String callId, int duration) async {
    await _remoteDataSource.endCall(callId, duration);
  }

  @override
  Stream<Call?> getIncomingCall(String userId) {
    return _remoteDataSource.getIncomingCall(userId);
  }

  @override
  Stream<Call?> getActiveCall(String userId) {
    return _remoteDataSource.getActiveCall(userId);
  }

  @override
  Future<List<CallHistory>> getCallHistory(String userId) async {
    return await _remoteDataSource.getCallHistory(userId);
  }

  @override
  Future<void> saveCallToHistory(Call call, String userId) async {
    if (call is CallModel) {
      await _remoteDataSource.saveCallToHistory(call, userId);
    }
  }

  @override
  Future<String> generateZegoToken(String roomId, String userId) async {
    return await _remoteDataSource.generateZegoToken(roomId, userId);
  }
}