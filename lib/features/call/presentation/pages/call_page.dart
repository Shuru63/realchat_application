// lib/features/call/presentation/pages/call_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../domain/entities/call_entity.dart';
import '../providers/call_provider.dart';
import '../widgets/call_action_button.dart';
import '../widgets/call_controls.dart';
import '../widgets/caller_info_widget.dart';

class CallPage extends ConsumerStatefulWidget {
  final String callId;
  final String userId;
  final CallType callType;
  final bool isOutgoing;
  final String? contactName;
  final String? contactAvatar;

  const CallPage({
    super.key,
    required this.callId,
    required this.userId,
    required this.callType,
    this.isOutgoing = false,
    this.contactName,
    this.contactAvatar,
  });

  @override
  ConsumerState<CallPage> createState() => _CallPageState();
}

class _CallPageState extends ConsumerState<CallPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isOutgoing) {
        ref.read(callProvider.notifier).initiateCall(
              callId: widget.callId,
              callType: widget.callType,
              contactId: widget.userId,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final callState = ref.watch(callProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: SafeArea(
        child: callState.when(
          data: (call) => _buildCallInterface(context, call),
          loading: () => const LoadingWidget(
            message: AppStrings.connectingCall,
          ),
          error: (error, stackTrace) => CustomErrorWidget(
            message: error.toString(),
            onRetry: () => _retryCall(),
          ),
        ),
      ),
    );
  }

  Widget _buildCallInterface(BuildContext context, CallEntity? call) {
    if (call == null) {
      return _buildWaitingInterface(context);
    }

    return ZegoUIKitPrebuiltCall(
      appID: int.parse('YOUR_ZEGO_APP_ID'), // Replace with actual App ID
      appSign: 'YOUR_ZEGO_APP_SIGN', // Replace with actual App Sign
      userID: widget.userId,
      userName: 'User ${widget.userId}',
      callID: widget.callId,
      config: _getCallConfig(),
    );
  }

  Widget _buildWaitingInterface(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CallerInfoWidget(
                contactName: widget.contactName ?? 'Unknown',
                contactAvatar: widget.contactAvatar,
                callStatus: widget.isOutgoing
                    ? AppStrings.calling
                    : AppStrings.incomingCall,
              ),
              const SizedBox(height: 60),
              if (widget.callType == CallType.video)
                Text(
                  AppStrings.videoCall,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.whiteColor,
                      ),
                ),
              if (widget.callType == CallType.audio)
                Text(
                  AppStrings.voiceCall,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.whiteColor,
                      ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: CallControls(
            isOutgoing: widget.isOutgoing,
            onEndCall: _endCall,
            onAcceptCall: widget.isOutgoing ? null : _acceptCall,
            onMuteToggle: _toggleMute,
            onSpeakerToggle: _toggleSpeaker,
            callType: widget.callType,
          ),
        ),
      ],
    );
  }

  ZegoUIKitPrebuiltCallConfig _getCallConfig() {
    final isVideoCall = widget.callType == CallType.video;
    
    return isVideoCall
        ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
        : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall()
      ..onOnlySelfInRoom = (context) => _onCallEnded()
      ..onHangUp = () => _onCallEnded();
  }

  void _acceptCall() {
    ref.read(callProvider.notifier).acceptCall(widget.callId);
  }

  void _endCall() {
    ref.read(callProvider.notifier).endCall(widget.callId);
    _onCallEnded();
  }

  void _toggleMute() {
    ref.read(callProvider.notifier).toggleMute();
  }

  void _toggleSpeaker() {
    ref.read(callProvider.notifier).toggleSpeaker();
  }

  void _retryCall() {
    ref.read(callProvider.notifier).initiateCall(
          callId: widget.callId,
          callType: widget.callType,
          contactId: widget.userId,
        );
  }

  void _onCallEnded() {
    if (mounted) {
      context.pop();
    }
  }
}

enum CallType { audio, video }