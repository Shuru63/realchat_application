import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/debouncer.dart';
import '../providers/call_provider.dart';

class CallControls extends ConsumerWidget {
  final bool isVideoCall;
  
  const CallControls({
    super.key,
    required this.isVideoCall,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(callProvider);
    final callNotifier = ref.read(callProvider.notifier);
    final debouncer = Debouncer(milliseconds: 300);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: callState.status.isActive
          ? Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.horizontalPadding,
                vertical: 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isVideoCall) ...[
                    _VideoControls(callNotifier: callNotifier),
                    const SizedBox(height: 24),
                  ],
                  _AudioControls(callNotifier: callNotifier),
                  const SizedBox(height: 24),
                  _EndCallButton(callNotifier: callNotifier),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _VideoControls extends StatelessWidget {
  final CallNotifier callNotifier;

  const _VideoControls({required this.callNotifier});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final callState = ref.watch(callProvider);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ControlButton(
              icon: Iconsax.camera,
              isActive: !callState.isFrontCamera,
              onPressed: callNotifier.switchCamera,
              tooltip: 'Switch Camera',
            ),
            _ControlButton(
              icon: Iconsax.video,
              isActive: callState.isVideoOn,
              onPressed: callNotifier.toggleVideo,
              tooltip: callState.isVideoOn ? 'Turn Off Video' : 'Turn On Video',
            ),
            _ControlButton(
              icon: Iconsax.gallery,
              isActive: false,
              onPressed: () {}, // TODO: Implement screen sharing
              tooltip: 'Share Screen',
            ),
          ],
        );
      },
    );
  }
}

class _AudioControls extends StatelessWidget {
  final CallNotifier callNotifier;

  const _AudioControls({required this.callNotifier});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final callState = ref.watch(callProvider);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ControlButton(
              icon: Iconsax.microphone,
              isActive: !callState.isMuted,
              onPressed: callNotifier.toggleMute,
              activeColor: AppColors.error,
              tooltip: callState.isMuted ? 'Unmute' : 'Mute',
            ),
            _ControlButton(
              icon: Iconsax.speaker,
              isActive: callState.isSpeakerOn,
              onPressed: callNotifier.toggleSpeaker,
              tooltip: callState.isSpeakerOn ? 'Speaker Off' : 'Speaker On',
            ),
            _ControlButton(
              icon: Iconsax.bluetooth,
              isActive: false,
              onPressed: () {}, // TODO: Implement Bluetooth audio
              tooltip: 'Bluetooth Audio',
            ),
          ],
        );
      },
    );
  }
}

class _EndCallButton extends StatelessWidget {
  final CallNotifier callNotifier;

  const _EndCallButton({required this.callNotifier});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.error,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: const Icon(Icons.call_end, color: Colors.white),
        iconSize: 32,
        onPressed: callNotifier.endCall,
        tooltip: 'End Call',
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onPressed;
  final Color? activeColor;
  final String tooltip;

  const _ControlButton({
    required this.icon,
    required this.isActive,
    required this.onPressed,
    this.activeColor,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        decoration: BoxDecoration(
          color: isActive 
              ? (activeColor ?? AppColors.primary)
              : AppColors.surfaceVariant.withOpacity(0.7),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: Icon(icon, 
              color: isActive ? Colors.white : AppColors.onSurface,
              size: 28),
          onPressed: onPressed,
        ),
      ),
    );
  }
}