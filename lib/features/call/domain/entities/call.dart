import 'package:equatable/equatable.dart';

enum CallType {
  audio,
  video,
}

enum CallStatus {
  initiated,
  ringing,
  connecting,
  answered,
  ended,
  declined,
  missed,
  failed,
  busy,
  cancelled,
}

class Call extends Equatable {
  final String id;
  final String callerId;
  final String receiverId;
  final String callerName;
  final String receiverName;
  final String? callerAvatar;
  final String? receiverAvatar;
  final CallType type;
  final CallStatus status;
  final DateTime startTime;
  final DateTime? endTime;
  final int? duration; // Duration in seconds
  final String? zegoRoomId;
  final String? zegoToken;

  const Call({
    required this.id,
    required this.callerId,
    required this.receiverId,
    required this.callerName,
    required this.receiverName,
    this.callerAvatar,
    this.receiverAvatar,
    required this.type,
    required this.status,
    required this.startTime,
    this.endTime,
    this.duration,
    this.zegoRoomId,
    this.zegoToken,
  });

  bool get isIncoming => receiverId != callerId;
  bool get isOutgoing => !isIncoming;
  bool get isActive => status == CallStatus.answered || status == CallStatus.connecting;
  bool get isEnded => status == CallStatus.ended || 
                     status == CallStatus.declined || 
                     status == CallStatus.missed ||
                     status == CallStatus.failed ||
                     status == CallStatus.cancelled;

  @override
  List<Object?> get props => [
        id,
        callerId,
        receiverId,
        callerName,
        receiverName,
        callerAvatar,
        receiverAvatar,
        type,
        status,
        startTime,
        endTime,
        duration,
        zegoRoomId,
        zegoToken,
      ];
}