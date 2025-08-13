import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/call_model.dart';
import '../models/call_history_model.dart';
import '../../domain/entities/call.dart';
import '../../../../services/zego_service.dart';
import '../../../../services/notification_service.dart';

abstract class CallRemoteDataSource {
  Future<CallModel> initiateCall(CallModel call);
  Future<void> updateCallStatus(String callId, CallStatus status);
  Future<void> endCall(String callId, int duration);
  Stream<CallModel?> getIncomingCall(String userId);
  Stream<CallModel?> getActiveCall(String userId);
  Future<List<CallHistoryModel>> getCallHistory(String userId);
  Future<void> saveCallToHistory(CallModel call, String userId);
  Future<String> generateZegoToken(String roomId, String userId);
}

class CallRemoteDataSourceImpl implements CallRemoteDataSource {
  final FirebaseFirestore _firestore;
  final ZegoService _zegoService;
  final NotificationService _notificationService;

  CallRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required ZegoService zegoService,
    required NotificationService notificationService,
  })  : _firestore = firestore,
        _zegoService = zegoService,
        _notificationService = notificationService;

  @override
  Future<CallModel> initiateCall(CallModel call) async {
    // Generate unique room ID for Zego
    final roomId = 'room_${call.callerId}_${call.receiverId}_${DateTime.now().millisecondsSinceEpoch}';
    
    // Generate Zego token
    final zegoToken = await generateZegoToken(roomId, call.callerId);
    
    final callWithZego = call.copyWith(
      zegoRoomId: roomId,
      zegoToken: zegoToken,
      status: CallStatus.ringing,
    );

    // Save call to Firestore
    final callRef = _firestore.collection('calls').doc();
    final callWithId = callWithZego.copyWith(id: callRef.id);
    
    await callRef.set(callWithId.toJson());

    // Send push notification to receiver
    await _sendCallNotification(callWithId);

    // Initialize Zego room
    await _zegoService.createRoom(roomId);

    return callWithId;
  }

  @override
  Future<void> updateCallStatus(String callId, CallStatus status) async {
    await _firestore.collection('calls').doc(callId).update({
      'status': status.name,
      if (status == CallStatus.answered) 'answeredAt': Timestamp.now(),
    });
  }

  @override
  Future<void> endCall(String callId, int duration) async {
    final endTime = DateTime.now();
    
    await _firestore.collection('calls').doc(callId).update({
      'status': CallStatus.ended.name,
      'endTime': Timestamp.fromDate(endTime),
      'duration': duration,
    });

    // Clean up Zego room
    final callDoc = await _firestore.collection('calls').doc(callId).get();
    if (callDoc.exists) {
      final call = CallModel.fromFirestore(callDoc);
      if (call.zegoRoomId != null) {
        await _zegoService.leaveRoom();
        await _zegoService.destroyRoom(call.zegoRoomId!);
      }
    }
  }

  @override
  Stream<CallModel?> getIncomingCall(String userId) {
    return _firestore
        .collection('calls')
        .where('receiverId', isEqualTo: userId)
        .where('status', isEqualTo: CallStatus.ringing.name)
        .orderBy('startTime', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return CallModel.fromFirestore(snapshot.docs.first);
    });
  }

  @override
  Stream<CallModel?> getActiveCall(String userId) {
    return _firestore
        .collection('calls')
        .where('status', whereIn: [
          CallStatus.answered.name,
          CallStatus.ringing.name,
          CallStatus.connecting.name,
        ])
        .where('participants', arrayContains: userId)
        .orderBy('startTime', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return CallModel.fromFirestore(snapshot.docs.first);
    });
  }

  @override
  Future<List<CallHistoryModel>> getCallHistory(String userId) async {
    final querySnapshot = await _firestore
        .collection('call_history')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .get();

    return querySnapshot.docs
        .map((doc) => CallHistoryModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<void> saveCallToHistory(CallModel call, String userId) async {
    final historyItem = CallHistoryModel.fromCall(call, userId);
    
    await _firestore
        .collection('call_history')
        .doc()
        .set(historyItem.toJson());
  }

  @override
  Future<String> generateZegoToken(String roomId, String userId) async {
    // Generate token using ZegoService
    return await _zegoService.generateToken(roomId, userId);
  }

  Future<void> _sendCallNotification(CallModel call) async {
    try {
      await _notificationService.sendCallNotification(
        targetUserId: call.receiverId,
        callerName: call.callerName,
        callType: call.type,
        callId: call.id,
      );
    } catch (e) {
      // Log error but don't fail the call
      print('Failed to send call notification: $e');
    }
  }
}