import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

enum CallStatus {
  incoming,
  outgoing,
  connecting,
  connected,
  ended,
  missed,
  declined,
  busy,
  noAnswer,
  failed,
}

class CallStatusWidget extends StatelessWidget {
  final CallStatus status;
  final String? userName;
  final String? userAvatar;
  final Duration? callDuration;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onEndCall;
  final bool isAudioCall;

  const CallStatusWidget({
    super.key,
    required this.status,
    this.userName,
    this.userAvatar,
    this.callDuration,
    this.onAccept,
    this.onDecline,
    this.onEndCall,
    this.isAudioCall = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: _getBackgroundGradient(),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildUserAvatar(),
            const SizedBox(height: AppDimensions.spacingMedium),
            _buildUserName(),
            const SizedBox(height: AppDimensions.spacingSmall),
            _buildStatusText(),
            if (callDuration != null) ...[
              const SizedBox(height: AppDimensions.spacingSmall),
              _buildCallDuration(),
            ],
            const SizedBox(height: AppDimensions.spacingLarge),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 3,
        ),
      ),
      child: ClipOval(
        child: userAvatar != null
            ? Image.network(
                userAvatar!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
              )
            : _buildDefaultAvatar(),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: AppColors.primaryColor.withOpacity(0.3),
      child: const Icon(
        Icons.person,
        size: 60,
        color: Colors.white,
      ),
    );
  }

  Widget _buildUserName() {
    return Text(
      userName ?? 'Unknown',
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildStatusText() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatusIcon(),
          const SizedBox(width: AppDimensions.spacingSmall),
          Text(
            _getStatusText(),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon() {
    IconData icon;
    Color color = Colors.white;

    switch (status) {
      case CallStatus.incoming:
        icon = Icons.call_received;
        color = AppColors.successColor;
        break;
      case CallStatus.outgoing:
        icon = Icons.call_made;
        color = AppColors.primaryColor;
        break;
      case CallStatus.connecting:
        icon = Icons.sync;
        break;
      case CallStatus.connected:
        icon = Icons.call;
        color = AppColors.successColor;
        break;
      case CallStatus.ended:
        icon = Icons.call_end;
        color = AppColors.errorColor;
        break;
      case CallStatus.missed:
        icon = Icons.call_missed;
        color = AppColors.errorColor;
        break;
      case CallStatus.declined:
        icon = Icons.call_end;
        color = AppColors.errorColor;
        break;
      case CallStatus.busy:
        icon = Icons.busy_signal;
        color = AppColors.warningColor;
        break;
      case CallStatus.noAnswer:
        icon = Icons.phone_disabled;
        color = AppColors.warningColor;
        break;
      case CallStatus.failed:
        icon = Icons.error;
        color = AppColors.errorColor;
        break;
    }

    Widget iconWidget = Icon(icon, color: color, size: 20);

    if (status == CallStatus.connecting) {
      iconWidget = RotationTransition(
        turns: const AlwaysStoppedAnimation(0.5),
        child: iconWidget,
      );
    }

    return iconWidget;
  }

  Widget _buildCallDuration() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: Text(
        _formatDuration(callDuration!),
        style: const TextStyle(
          fontSize: 18,
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    switch (status) {
      case CallStatus.incoming:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(
              icon: Icons.call_end,
              color: AppColors.errorColor,
              onPressed: onDecline,
              label: 'Decline',
            ),
            _buildActionButton(
              icon: isAudioCall ? Icons.call : Icons.videocam,
              color: AppColors.successColor,
              onPressed: onAccept,
              label: 'Accept',
            ),
          ],
        );

      case CallStatus.connected:
        return _buildActionButton(
          icon: Icons.call_end,
          color: AppColors.errorColor,
          onPressed: onEndCall,
          label: 'End Call',
          isLarge: true,
        );

      case CallStatus.connecting:
      case CallStatus.outgoing:
        return _buildActionButton(
          icon: Icons.call_end,
          color: AppColors.errorColor,
          onPressed: onEndCall,
          label: 'Cancel',
          isLarge: true,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    required String label,
    bool isLarge = false,
  }) {
    final size = isLarge ? 70.0 : 60.0;
    final iconSize = isLarge ? 32.0 : 28.0;

    return Column(
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: Icon(
                icon,
                color: Colors.white,
                size: iconSize,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingSmall),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  LinearGradient _getBackgroundGradient() {
    switch (status) {
      case CallStatus.incoming:
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.successColor.withOpacity(0.8),
            AppColors.successColor.withOpacity(0.6),
          ],
        );
      case CallStatus.connected:
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryColor.withOpacity(0.8),
            AppColors.primaryColor.withOpacity(0.6),
          ],
        );
      case CallStatus.ended:
      case CallStatus.missed:
      case CallStatus.declined:
      case CallStatus.failed:
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.errorColor.withOpacity(0.8),
            AppColors.errorColor.withOpacity(0.6),
          ],
        );
      default:
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryColor.withOpacity(0.8),
            AppColors.primaryColor.withOpacity(0.6),
          ],
        );
    }
  }

  String _getStatusText() {
    switch (status) {
      case CallStatus.incoming:
        return 'Incoming ${isAudioCall ? 'call' : 'video call'}';
      case CallStatus.outgoing:
        return 'Calling...';
      case CallStatus.connecting:
        return 'Connecting...';
      case CallStatus.connected:
        return 'Connected';
      case CallStatus.ended:
        return 'Call ended';
      case CallStatus.missed:
        return 'Missed call';
      case CallStatus.declined:
        return 'Call declined';
      case CallStatus.busy:
        return 'User is busy';
      case CallStatus.noAnswer:
        return 'No answer';
      case CallStatus.failed:
        return 'Call failed';
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }
}

// Usage example widget
class CallStatusExample extends StatefulWidget {
  const CallStatusExample({super.key});

  @override
  State<CallStatusExample> createState() => _CallStatusExampleState();
}

class _CallStatusExampleState extends State<CallStatusExample> {
  CallStatus _currentStatus = CallStatus.incoming;
  Duration? _callDuration;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CallStatusWidget(
          status: _currentStatus,
          userName: 'John Doe',
          userAvatar: 'https://via.placeholder.com/150',
          callDuration: _callDuration,
          isAudioCall: true,
          onAccept: () {
            setState(() {
              _currentStatus = CallStatus.connected;
              _callDuration = const Duration(seconds: 0);
            });
            _startCallTimer();
          },
          onDecline: () {
            setState(() {
              _currentStatus = CallStatus.declined;
            });
          },
          onEndCall: () {
            setState(() {
              _currentStatus = CallStatus.ended;
            });
          },
        ),
      ),
    );
  }

  void _startCallTimer() {
    // Timer implementation would go here
    // This is just a placeholder
  }
}