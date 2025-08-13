import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/call_history.dart';
import 'call_model.dart';

class CallHistoryModel extends CallHistory {
  const CallHistoryModel({
    required super.id,
    required super.userId,
    required super.contactId,
    required super.contactName,
    super.contactAvatar,
    required super.type,
    required super.status,
    required super.timestamp,
    required super.duration,
    required super.isIncoming,
  });

  factory CallHistoryModel.fromJson(Map<String, dynamic> json) {
    return CallHistoryModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      contactId: json['contactId'] as String,
      contactName: json['contactName'] as String,
      contactAvatar: json['contactAvatar'] as String?,
      type: CallType.values.firstWhere(
        (type) => type.name == json['type'],
        orElse: () => CallType.audio,
      ),
      status: CallStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => CallStatus.ended,
      ),
      timestamp: (json['timestamp'] as Timestamp).toDate(),
      duration: json['duration'] as int,
      isIncoming: json['isIncoming'] as bool,
    );
  }

  factory CallHistoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CallHistoryModel.fromJson({...data, 'id': doc.id});
  }

  factory CallHistoryModel.fromCall(CallModel call, String currentUserId) {
    final isIncoming = call.receiverId == currentUserId;
    
    return CallHistoryModel(
      id: call.id,
      userId: currentUserId,
      contactId: isIncoming ? call.callerId : call.receiverId,
      contactName: isIncoming ? call.callerName : call.receiverName,
      contactAvatar: isIncoming ? call.callerAvatar : call.receiverAvatar,
      type: call.type,
      status: call.status,
      timestamp: call.startTime,
      duration: call.duration ?? 0,
      isIncoming: isIncoming,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'contactId': contactId,
      'contactName': contactName,
      if (contactAvatar != null) 'contactAvatar': contactAvatar,
      'type': type.name,
      'status': status.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'duration': duration,
      'isIncoming': isIncoming,
    };
  }
}