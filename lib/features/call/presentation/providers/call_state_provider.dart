import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/call.dart';

class CallState {
  final Call? currentCall;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isVideoEnabled;
  final Duration callDuration;
  final bool isConnecting;
  final String? error;

  const CallState({
    this.currentCall,
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.isVideoEnabled = true,
    this.callDuration = Duration.zero,
    this.isConnecting = false,
    this.error,
  });

  CallState copyWith({
    Call? currentCall,
    bool? isMuted,
    bool? isSpeakerOn,
    bool? isVideoEnabled,
    Duration? callDuration,
    bool? isConnecting,
    String? error,
  }) {
    return CallState(
      currentCall: currentCall ?? this.currentCall,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      callDuration: callDuration ?? this.callDuration,
      isConnecting: isConnecting ?? this.isConnecting,
      error: error,
    );
  }

  bool get hasActiveCall => currentCall != null && currentCall!.isActive;
  bool get isAudioCall => currentCall?.type == CallType.audio;
  bool get isVideoCall => currentCall?.type == CallType.video;
}

class CallStateNotifier extends StateNotifier<CallState> {
  CallStateNotifier() : super(const CallState());

  Timer? _callTimer;

  void setCurrentCall(Call? call) {
    state = state.copyWith(currentCall: call);
    
    if (call?.status == CallStatus.answered) {
      _startCallTimer();
    } else if (call == null || call.isEnded) {
      _stopCallTimer();
    }
  }

  void toggleMute() {
    state = state.copyWith(isMuted: !state.isMuted);
  }

  void toggleSpeaker() {
    state = state.copyWith(isSpeakerOn: !state.isSpeakerOn);
  }

  void toggleVideo() {
    state = state.copyWith(isVideoEnabled: !state.isVideoEnabled);
  }

  void setConnecting(bool connecting) {
    state = state.copyWith(isConnecting: connecting);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      state = state.copyWith(
        callDuration: Duration(seconds: timer.tick),
      );
    });
  }

  void _stopCallTimer() {
    _callTimer?.cancel();
    state = state.copyWith(callDuration: Duration.zero);
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    super.dispose();
  }
}

final callStateProvider = StateNotifierProvider<CallStateNotifier, CallState>((ref) {
  return CallStateNotifier();
});