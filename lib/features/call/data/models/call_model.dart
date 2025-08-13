import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/call.dart';

class CallModel extends Call {
  const CallModel({
    required super.id,
    required super.callerId,
    required super.receiverId,
    required super.callerName,
    required super.receiverName,
    super.callerAvatar,
    super.receiverAvatar,
    required super.type,
    required super.status,
    required super.startTime,
    super.endTime,
    super.duration,
    super.zegoRoomId,
    super.zegoToken,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      id: json['id'] as String,
      callerId: json['callerId'] as String,
      receiverId: json['receiverId'] as String,
      callerName: json['callerName'] as String,
      receiverName: json['receiverName'] as String,
      callerAvatar: json['callerAvatar'] as String?,
      receiverAvatar: json['receiverAvatar'] as String?,
      type: CallType.values.firstWhere(
        (type) => type.name == json['type'],
        orElse: () => CallType.audio,
      ),
      status: CallStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => CallStatus.initiated,
      ),
      startTime: (json['startTime'] as Timestamp).toDate(),
      endTime: json['endTime'] != null 
          ? (json['endTime'] as Timestamp).toDate() 
          : null,
      duration: json['duration'] as int?,
      zegoRoomId: json['zegoRoomId'] as String?,
      zegoToken: json['zegoToken'] as String?,
    );
  }

  factory CallModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CallModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'callerId': callerId,
      'receiverId': receiverId,
      'callerName': callerName,
      'receiverName': receiverName,
      if (callerAvatar != null) 'callerAvatar': callerAvatar,
      if (receiverAvatar != null) 'receiverAvatar': receiverAvatar,
      'type': type.name,
      'status': status.name,
      'startTime': Timestamp.fromDate(startTime),
      if (endTime != null) 'endTime': Timestamp.fromDate(endTime!),
      if (duration != null) 'duration': duration,
      if (zegoRoomId != null) 'zegoRoomId': zegoRoomId,
      if (zegoToken != null) 'zegoToken': zegoToken,
    };
  }

  CallModel copyWith({
    String? id,
    String? callerId,
    String? receiverId,
    String? callerName,
    String? receiverName,
    String? callerAvatar,
    String? receiverAvatar,
    CallType? type,
    CallStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    String? zegoRoomId,
    String? zegoToken,
  }) {
    return CallModel(
      id: id ?? this.id,
      callerId: callerId ?? this.callerId,
      receiverId: receiverId ?? this.receiverId,
      callerName: callerName ?? this.callerName,
      receiverName: receiverName ?? this.receiverName,
      callerAvatar: callerAvatar ?? this.callerAvatar,
      receiverAvatar: receiverAvatar ?? this.receiverAvatar,
      type: type ?? this.type,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      zegoRoomId: zegoRoomId ?? this.zegoRoomId,
      zegoToken: zegoToken ?? this.zegoToken,
    );
  }
}