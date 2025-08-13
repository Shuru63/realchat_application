import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../domain/entities/call.dart';
import '../providers/call_providers.dart';
import '../providers/call_state_provider.dart';
import '../widgets/call_status.dart';

class IncomingCallPage extends ConsumerStatefulWidget {
  final Call call;

  const IncomingCallPage({
    super.key,
    required this.call,
  });

  @override
  ConsumerState<IncomingCallPage> createState() => _IncomingCallPageState();
}

class _IncomingCallPageState extends ConsumerState<IncomingCallPage>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
    ));

    _slideController.forward();

    // Set vibration pattern for incoming call
    _startIncomingCallVibration();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    HapticFeedback.cancel();
    super.dispose();
  }

  void _startIncomingCallVibration() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        HapticFeedback.heavyImpact();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryColor.withOpacity(0.8),
                    Colors.black.withOpacity(0.9),
                  ],
                ),
              ),
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: _buildCallInfo(),
                  ),
                  _buildActionButtons(),
                  const SizedBox(height: AppDimensions.paddingLarge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Row(
        children: [
          const Text(
            'Incoming call',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            widget.call.type == CallType.video ? 'Video Call' : 'Voice Call',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallInfo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildAvatar(),
        const SizedBox(height: AppDimensions.spacingLarge),
        _buildCallerName(),
        const SizedBox(height: AppDimensions.spacingSmall),
        _buildCallType(),
        const SizedBox(height: AppDimensions.spacingLarge),
        _buildRingingAnimation(),
      ],
    );
  }

  Widget _buildAvatar() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          width: 160 + (20 * _pulseAnimation.value),
          height: 160 + (20 * _pulseAnimation.value),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.3 * _pulseAnimation.value),
                blurRadius: 30 * _pulseAnimation.value,
                spreadRadius: 10 * _pulseAnimation.value,
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 3,
              ),
            ),
            child: ClipOval(
              child: widget.call.callerAvatar != null
                  ? Image.network(
                      widget.call.callerAvatar!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
                    )
                  : _buildDefaultAvatar(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryColor.withOpacity(0.8),
            AppColors.primaryColor.withOpacity(0.6),
          ],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.person,
          size: 80,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCallerName() {
    return Text(
      widget.call.callerName,
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildCallType() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.call.type == CallType.video ? Icons.videocam : Icons.call,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: AppDimensions.spacingSmall),
          Text(
            widget.call.type == CallType.video ? 'Video Call' : 'Voice Call',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRingingAnimation() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: 0.3 + (0.7 * _pulseAnimation.value),
          child: const Text(
            'Ringing...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingXLarge),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.call_end,
            backgroundColor: AppColors.errorColor,
            onTap: _declineCall,
            label: 'Decline',
          ),
          if (widget.call.type == CallType.video) ...[
            _buildActionButton(
              icon: Icons.call,
              backgroundColor: AppColors.successColor,
              onTap: _answerAudioCall,
              label: 'Audio',
            ),
            _buildActionButton(
              icon: Icons.videocam,
              backgroundColor: AppColors.successColor,
              onTap: _answerVideoCall,
              label: 'Video',
            ),
          ] else
            _buildActionButton(
              icon: Icons.call,
              backgroundColor: AppColors.successColor,
              onTap: _answerAudioCall,
              label: 'Answer',
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color backgroundColor,
    required VoidCallback onTap,
    required String label,
  }) {
    return Column(
      children: [
        Material(
          color: backgroundColor,
          shape: const CircleBorder(),
          elevation: 8,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: Icon(
                icon,
                color: Colors.white,
                size: 32,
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

  void _answerAudioCall() async {
    HapticFeedback.lightImpact();
    try {
      await ref.read(answerCallProvider).call(widget.call.id);
      ref.read(callStateProvider.notifier).setCurrentCall(
        widget.call.copyWith(
          status: CallStatus.answered,
          type: CallType.audio,
        ),
      );
      
      if (mounted) {
        context.pushReplacementNamed('/active-call', extra: widget.call);
      }
    } catch (e) {
      _showError('Failed to answer call');
    }
  }

  void _answerVideoCall() async {
    HapticFeedback.lightImpact();
    try {
      await ref.read(answerCallProvider).call(widget.call.id);
      ref.read(callStateProvider.notifier).setCurrentCall(
        widget.call.copyWith(status: CallStatus.answered),
      );
      
      if (mounted) {
        context.pushReplacementNamed('/active-call', extra: widget.call);
      }
    } catch (e) {
      _showError('Failed to answer call');
    }
  }

  void _declineCall() async {
    HapticFeedback.mediumImpact();
    try {
      await ref.read(declineCallProvider).call(widget.call.id);
      ref.read(callStateProvider.notifier).setCurrentCall(null);
      
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      _showError('Failed to decline call');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
  }
}