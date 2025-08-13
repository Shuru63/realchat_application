import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';
import 'package:flutter/material.dart';

class ZegoService {
  static final ZegoService _instance = ZegoService._internal();
  factory ZegoService() => _instance;
  ZegoService._internal();

  // Replace with your actual App ID and App Sign
  static const int appID = 1234567890; // Your ZegoCloud App ID
  static const String appSign = "your_app_sign_here"; // Your ZegoCloud App Sign

  bool _isInitialized = false;

  Future<void> initializeZego({
    required String userID,
    required String userName,
  }) async {
    if (_isInitialized) return;

    try {
      await ZegoUIKitPrebuiltCallInvitationService().init(
        appID: appID,
        appSign: appSign,
        userID: userID,
        userName: userName,
        plugins: [ZegoUIKitSignalingPlugin()],
        requireConfig: (ZegoCallInvitationData data) {
          final config = ZegoUIKitPrebuiltCallConfig();
          
          // Configure call settings
          config.avatarBuilder = (context, size, user, extraInfo) {
            return CircleAvatar(
              radius: size.width / 2,
              backgroundImage: user?.avatarUrl?.isNotEmpty == true
                  ? NetworkImage(user!.avatarUrl!)
                  : null,
              child: user?.avatarUrl?.isEmpty != false
                  ? Text(
                      user?.name?.isNotEmpty == true
                          ? user!.name!.substring(0, 1).toUpperCase()
                          : 'U',
                      style: TextStyle(fontSize: size.width * 0.4),
                    )
                  : null,
            );
          };

          // Call settings
          config.turnOnCameraWhenJoining = data.type == ZegoInvitationType.videoCall;
          config.turnOnMicrophoneWhenJoining = true;
          config.useSpeakerWhenJoining = true;

          // UI configurations
          config.topMenuBarConfig.isVisible = true;
          config.bottomMenuBarConfig.isVisible = true;
          config.memberListConfig.isVisible = true;

          return config;
        },
      );

      _isInitialized = true;
    } catch (e) {
      debugPrint('ZegoService initialization error: $e');
      throw Exception('Failed to initialize ZegoService: $e');
    }
  }

  Future<void> uninitialize() async {
    if (!_isInitialized) return;
    
    try {
      await ZegoUIKitPrebuiltCallInvitationService().uninit();
      _isInitialized = false;
    } catch (e) {
      debugPrint('ZegoService uninitialize error: $e');
    }
  }

  // Send call invitation
  Future<bool> sendCallInvitation({
    required List<ZegoUIKitUser> invitees,
    required ZegoInvitationType type,
    String? customData,
    int timeout = 60,
  }) async {
    if (!_isInitialized) {
      throw Exception('ZegoService not initialized');
    }

    try {
      final result = await ZegoUIKitPrebuiltCallInvitationService()
          .send(
            isVideoCall: type == ZegoInvitationType.videoCall,
            invitees: invitees,
            customData: customData,
            timeout: timeout,
          );
      return result.error == null;
    } catch (e) {
      debugPrint('Send call invitation error: $e');
      return false;
    }
  }

  // Cancel call invitation
  Future<bool> cancelCallInvitation({
    required List<String> inviteeIDs,
    String? customData,
  }) async {
    if (!_isInitialized) {
      throw Exception('ZegoService not initialized');
    }

    try {
      final result = await ZegoUIKitPrebuiltCallInvitationService()
          .cancel(
            invitees: inviteeIDs,
            customData: customData,
          );
      return result.error == null;
    } catch (e) {
      debugPrint('Cancel call invitation error: $e');
      return false;
    }
  }

  // Accept call invitation
  Future<bool> acceptCallInvitation({String? customData}) async {
    if (!_isInitialized) {
      throw Exception('ZegoService not initialized');
    }

    try {
      final result = await ZegoUIKitPrebuiltCallInvitationService()
          .accept(customData: customData);
      return result.error == null;
    } catch (e) {
      debugPrint('Accept call invitation error: $e');
      return false;
    }
  }

  // Reject call invitation
  Future<bool> rejectCallInvitation({String? customData}) async {
    if (!_isInitialized) {
      throw Exception('ZegoService not initialized');
    }

    try {
      final result = await ZegoUIKitPrebuiltCallInvitationService()
          .reject(customData: customData);
      return result.error == null;
    } catch (e) {
      debugPrint('Reject call invitation error: $e');
      return false;
    }
  }

  // Set call invitation listeners
  void setCallInvitationListeners({
    Function(ZegoCallInvitationSentInfo)? onSent,
    Function(ZegoCallInvitationCancelledInfo)? onCancelled,
    Function(ZegoCallInvitationReceivedInfo)? onReceived,
    Function(ZegoCallInvitationAcceptedInfo)? onAccepted,
    Function(ZegoCallInvitationRejectedInfo)? onRejected,
    Function(ZegoCallInvitationTimeoutInfo)? onTimeout,
  }) {
    if (!_isInitialized) return;

    ZegoUIKitPrebuiltCallInvitationService().setListener(
      ZegoUIKitPrebuiltCallInvitationEvents(
        onSent: onSent,
        onCancelled: onCancelled,
        onReceived: onReceived,
        onAccepted: onAccepted,
        onRejected: onRejected,
        onTimeout: onTimeout,
      ),
    );
  }

  // Get call invitation widget
  Widget getCallInvitationWidget({required Widget child}) {
    return ZegoUIKitPrebuiltCallWithInvitation(
      appID: appID,
      appSign: appSign,
      userID: '', // Will be set during initialization
      userName: '', // Will be set during initialization
      plugins: [ZegoUIKitSignalingPlugin()],
      child: child,
    );
  }

  // Check if user is online
  Future<bool> isUserOnline(String userID) async {
    if (!_isInitialized) return false;

    try {
      // This would typically involve checking the user's online status
      // Implementation depends on your specific requirements
      return true; // Placeholder
    } catch (e) {
      debugPrint('Check user online status error: $e');
      return false;
    }
  }

  // Get current call state
  ZegoCallInvitationState getCurrentCallState() {
    return ZegoUIKitPrebuiltCallInvitationService().currentState;
  }

  bool get isInitialized => _isInitialized;
}