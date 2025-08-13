import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/text_styles.dart';
import '../../domain/entities/call_status.dart';
import '../providers/call_provider.dart';

class CallStatusWidget extends ConsumerWidget {
  final String remoteUserName;
  
  const CallStatusWidget({
    super.key,
    required this.remoteUserName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(callProvider);
    final status = callState.status;
    final isVideoCall = callState.isVideoCall;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Contact Name
        Text(
          remoteUserName,
          style: TextStyles.headlineMedium.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Status Text with Animation
        _buildStatusText(status),
        
        const SizedBox(height: 16),
        
        // Call Type Indicator
        if (status.isActive) 
          _buildCallTypeIndicator(isVideoCall),
        
        // Connection Quality Indicator
        if (status == CallStatus.ongoing)
          _buildConnectionQualityIndicator(),
      ],
    );
  }

  Widget _buildStatusText(CallStatus status) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        _getStatusText(status),
        key: ValueKey<String>(_getStatusText(status)),
        style: TextStyles.bodyLarge.copyWith(
          color: Colors.white70,
          fontSize: 16,
        ),
      ),
    );
  }

  String _getStatusText(CallStatus status) {
    switch (status) {
      case CallStatus.connecting:
        return AppStrings.connecting;
      case CallStatus.ringing:
        return AppStrings.ringing;
      case CallStatus.ongoing:
        return AppStrings.callInProgress;
      case CallStatus.ended:
        return AppStrings.callEnded;
      case CallStatus.rejected:
        return AppStrings.callRejected;
      case CallStatus.missed:
        return AppStrings.missedCall;
      case CallStatus.busy:
        return AppStrings.userBusy;
      default:
        return AppStrings.initializingCall;
    }
  }

  Widget _buildCallTypeIndicator(bool isVideoCall) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVideoCall ? Icons.videocam : Icons.call,
            size: 16,
            color: Colors.white70,
          ),
          const SizedBox(width: 6),
          Text(
            isVideoCall ? AppStrings.videoCall : AppStrings.audioCall,
            style: TextStyles.bodyMedium.copyWith(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionQualityIndicator() {
    // In a real app, you would get this from ZegoCloud
    return Consumer(
      builder: (context, ref, child) {
        final quality = ref.watch(callProvider.select((s) => s.connectionQuality));
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Quality Level
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _getQualityColor(quality),
                borderRadius: BorderRadius.circular(4),
              child: Text(
                _getQualityText(quality),
                style: TextStyles.bodySmall.copyWith(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Network Indicator
            _buildNetworkIndicator(quality),
          ],
        );
      },
    );
  }

  Widget _buildNetworkIndicator(int quality) {
    return Row(
      children: List.generate(4, (index) {
        final isActive = index < quality;
        return Container(
          width: 4,
          height: (index + 1) * 5,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: isActive ? Colors.green : Colors.white30,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }

  String _getQualityText(int quality) {
    switch (quality) {
      case 4:
        return AppStrings.excellentQuality;
      case 3:
        return AppStrings.goodQuality;
      case 2:
        return AppStrings.fairQuality;
      case 1:
        return AppStrings.poorQuality;
      default:
        return AppStrings.unknownQuality;
    }
  }

  Color _getQualityColor(int quality) {
    switch (quality) {
      case 4:
        return AppColors.success;
      case 3:
        return AppColors.success.withOpacity(0.8);
      case 2:
        return AppColors.warning;
      case 1:
        return AppColors.error;
      default:
        return AppColors.surfaceVariant;
    }
  }
}