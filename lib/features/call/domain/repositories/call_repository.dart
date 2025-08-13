import '../entities/call.dart';
import '../entities/call_history.dart';

abstract class CallRepository {
  Future<Call> initiateCall({
    required String callerId,
    required String receiverId,
    required String callerName,
    required String receiverName,
    required CallType type,
    String? callerAvatar,
    String? receiverAvatar,
  });

  Future<void> answerCall(String callId);
  Future<void> declineCall(String callId);
  Future<void> endCall(String callId, int duration);
  
  Stream<Call?> getIncomingCall(String userId);
  Stream<Call?> getActiveCall(String userId);
  
  Future<List<CallHistory>> getCallHistory(String userId);
  Future<void> saveCallToHistory(Call call, String userId);
  Future<String> generateZegoToken(String roomId, String userId);
}