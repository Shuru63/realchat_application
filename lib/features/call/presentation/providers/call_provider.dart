// lib/features/call/presentation/providers/call_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/call_entity.dart';
import '../../domain/usecases/initiate_call_usecase.dart';
import '../../domain/usecases/accept_call_usecase.dart';
import '../../domain/usecases/end_call_usecase.dart';
import '../../domain/usecases/get_call_usecase.dart';
import '../pages/call_page.dart';

final callProvider = StateNotifierProvider<CallNotifier, AsyncValue<CallEntity?>>(
  (ref) => CallNotifier(
    initiateCallUsecase: ref.watch(initiateCallUsecaseProvider),
    acceptCallUsecase: ref.watch(acceptCallUsecaseProvider),
    endCallUsecase: ref.watch(endCallUsecaseProvider),
    getCallUsecase: ref.watch(getCallUsecaseProvider),
  ),
);

class CallNotifier extends StateNotifier<AsyncValue<CallEntity?>> {
  final InitiateCallUsecase _initiateCallUsecase;
  final AcceptCallUsecase _acceptCallUsecase;
  final EndCallUsecase _endCallUsecase;
  final GetCallUsecase _getCallUsecase;

  bool _isMuted = false;
  bool _isSpeakerOn = false;
  CallEntity? _currentCall;

  CallNotifier({
    required InitiateCallUsecase initiateCallUsecase,
    required AcceptCallUsecase acceptCallUsecase,
    required EndCallUsecase endCallUsecase,
    required GetCallUsecase getCallUsecase,
  })  : _initiateCallUsecase = initiateCallUsecase,
        _acceptCallUsecase = acceptCallUsecase,
        _endCallUsecase = endCallUsecase,
        _getCallUsecase = getCallUsecase,
        super(const AsyncValue.data(null));

  bool get isMuted => _isMuted;
  bool get isSpeakerOn => _isSpeakerOn;
  CallEntity? get currentCall => _currentCall;

  Future<void> initiateCall({
    required String callId,
    required CallType callType,
    required String contactId,
  }) async {
    state = const AsyncValue.loading();
    
    try {
      final call = await _initiateCallUsecase.call(
        InitiateCallParams(
          callId: callId,
          callType: callType,
          contactId: contactId,
        ),
      );
      
      call.fold(
        (failure) => state = AsyncValue.error(
          failure.message,
          StackTrace.current,
        ),
        (callEntity) {
          _currentCall = callEntity;
          state = AsyncValue.data(callEntity);
        },
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> acceptCall(String callId) async {
    try {
      final result = await _acceptCallUsecase.call(
        AcceptCallParams(callId: callId),
      );
      
      result.fold(
        (failure) => state = AsyncValue.error(
          failure.message,
          StackTrace.current,
        ),
        (callEntity) {
          _currentCall = callEntity;
          state = AsyncValue.data(callEntity);
        },
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> endCall(String callId) async {
    try {
      final result = await _endCallUsecase.call(
        EndCallParams(callId: callId),
      );
      
      result.fold(
        (failure) => state = AsyncValue.error(
          failure.message,
          StackTrace.current,
        ),
        (success) {
          _currentCall = null;
          state = const AsyncValue.data(null);
          _resetCallSettings();
        },
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> getCall(String callId) async {
    state = const AsyncValue.loading();
    
    try {
      final result = await _getCallUsecase.call(
        GetCallParams(callId: callId),
      );
      
      result.fold(
        (failure) => state = AsyncValue.error(
          failure.message,
          StackTrace.current,
        ),
        (callEntity) {
          _currentCall = callEntity;
          state = AsyncValue.data(callEntity);
        },
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    // Implement actual mute functionality with ZegoCloud SDK
    // ZegoExpressEngine.instance.muteMicrophone(_isMuted);
  }

  void toggleSpeaker() {
    _isSpeakerOn = !_isSpeakerOn;
    // Implement actual speaker functionality with ZegoCloud SDK
    // ZegoExpressEngine.instance.setAudioRouteToSpeaker(_isSpeakerOn);
  }

  void _resetCallSettings() {
    _isMuted = false;
    _isSpeakerOn = false;
  }

  void clearCall() {
    _currentCall = null;
    state = const AsyncValue.data(null);
    _resetCallSettings();
  }

  @override
  void dispose() {
    _resetCallSettings();
    super.dispose();
  }
}

// Provider for use cases
final initiateCallUsecaseProvider = Provider<InitiateCallUsecase>((ref) {
  return InitiateCallUsecase(ref.watch(callRepositoryProvider));
});

final acceptCallUsecaseProvider = Provider<AcceptCallUsecase>((ref) {
  return AcceptCallUsecase(ref.watch(callRepositoryProvider));
});

final endCallUsecaseProvider = Provider<EndCallUsecase>((ref) {
  return EndCallUsecase(ref.watch(callRepositoryProvider));
});

final getCallUsecaseProvider = Provider<GetCallUsecase>((ref) {
  return GetCallUsecase(ref.watch(callRepositoryProvider));
});

// This provider would be defined in the data layer
final callRepositoryProvider = Provider((ref) {
  // Return the actual repository implementation
  throw UnimplementedError('CallRepository provider not implemented');
});