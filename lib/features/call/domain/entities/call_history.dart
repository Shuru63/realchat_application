import 'package:equatable/equatable.dart';
import 'call.dart';

class CallHistory extends Equatable {
  final String id;
  final String userId;
  final String contactId;
  final String contactName;
  final String? contactAvatar;
  final CallType type;
  final CallStatus status;
  final DateTime timestamp;
  final int duration; // Duration in seconds
  final bool isIncoming;

  const CallHistory({
    required this.id,
    required this.userId,
    required this.contactId,
    required this.contactName,
    this.contactAvatar,
    required this.type,
    required this.status,
    required this.timestamp,
    required this.duration,
    required this.isIncoming,
  });

  bool get isMissed => status == CallStatus.missed || 
                      (status == CallStatus.declined && isIncoming);

  String get formattedDuration {
    if (duration == 0) return '0:00';
    
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        contactId,
        contactName,
        contactAvatar,
        type,
        status,
        timestamp,
        duration,
        isIncoming,
      ];
}