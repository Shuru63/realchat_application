import 'package:flutter/foundation.dart';

/// App Configuration
/// Handles environment-specific configurations and API keys
class AppConfig {
  // Environment
  static const String environment = kDebugMode ? 'development' : 'production';
  static const bool isDebug = kDebugMode;
  static const bool isProduction = !kDebugMode;
  
  // API Configuration
  static const String baseUrl = isProduction 
    ? 'https://api.chatcall.com' 
    : 'https://dev-api.chatcall.com';
  
  static const String apiVersion = 'v1';
  static const String apiUrl = '$baseUrl/$apiVersion';
  
  // Firebase Configuration
  static const String firebaseProjectId = 'chatcall-app-prod';
  static const String firebaseApiKey = 'AIzaSyC1234567890abcdefghijklmnopqrstuvwxyz'; // Replace with actual key
  static const String firebaseAppId = '1:123456789:android:abcdef1234567890'; // Replace with actual ID
  
  // ZegoCloud Configuration
  static const int zegoAppId = 1234567890; // Replace with your ZegoCloud App ID
  static const String zegoAppSign = 'your_zego_app_sign_here'; // Replace with your ZegoCloud App Sign
  
  // Storage Configuration
  static const String firebaseStorageBucket = 'chatcall-app-prod.appspot.com';
  static const int maxFileSize = 100 * 1024 * 1024; // 100MB
  static const int maxImageSize = 25 * 1024 * 1024; // 25MB
  static const int maxVideoSize = 100 * 1024 * 1024; // 100MB
  static const int maxAudioSize = 25 * 1024 * 1024; // 25MB
  
  // Chat Configuration
  static const int maxMessageLength = 4000;
  static const int maxGroupMembers = 256;
  static const int messageLoadLimit = 50;
  static const int typingIndicatorTimeout = 5; // seconds
  
  // Call Configuration
  static const int callTimeoutDuration = 30; // seconds
  static const int maxCallDuration = 3600; // 1 hour in seconds
  static const int reconnectAttempts = 3;
  static const int reconnectDelay = 2; // seconds
  
  // Notification Configuration
  static const String fcmServerKey = 'your_fcm_server_key_here'; // Replace with actual key
  static const bool enablePushNotifications = true;
  static const bool enableInAppNotifications = true;
  
  // Cache Configuration
  static const int imageCacheMaxAge = 7 * 24 * 60 * 60; // 7 days in seconds
  static const int dataCacheMaxAge = 24 * 60 * 60; // 1 day in seconds
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
  
  // Security Configuration
  static const int otpExpiryTime = 5; // minutes
  static const int maxOtpAttempts = 3;
  static const int sessionTimeout = 30 * 24 * 60 * 60; // 30 days in seconds
  static const bool enableBiometricAuth = true;
  
  // Media Configuration
  static const List<String> supportedImageFormats = [
    'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'
  ];
  
  static const List<String> supportedVideoFormats = [
    'mp4', 'avi', 'mov', 'wmv', 'flv', '3gp', 'webm'
  ];
  
  static const List<String> supportedAudioFormats = [
    'mp3', 'wav', 'aac', 'm4a', 'flac', 'ogg'
  ];
  
  static const List<String> supportedDocumentFormats = [
    'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt'
  ];
  
  // UI Configuration
  static const double defaultAnimationDuration = 300; // milliseconds
  static const int maxRecentEmojis = 50;
  static const int chatBubbleMaxWidth = 280;
  static const bool enableHapticFeedback = true;
  
  // Backup Configuration
  static const bool enableAutoBackup = true;
  static const int backupInterval = 24; // hours
  static const int maxBackupFiles = 5;
  
  // Analytics Configuration
  static const bool enableAnalytics = isProduction;
  static const bool enableCrashlytics = isProduction;
  static const String analyticsTrackingId = 'your_analytics_tracking_id';
  
  // Feature Flags
  static const bool enableVoiceMessages = true;
  static const bool enableVideoMessages = true;
  static const bool enableGroupCalls = true;
  static const bool enableScreenSharing = false;
  static const bool enableMessageReactions = true;
  static const bool enableMessageForwarding = true;
  static const bool enableMessageEditing = true;
  static const bool enableMessageScheduling = false;
  
  // Rate Limiting
  static const int messagesPerMinute = 60;
  static const int callsPerHour = 100;
  static const int loginAttemptsPerHour = 10;
  
  // Logging Configuration
  static const bool enableLogging = isDebug;
  static const String logLevel = isDebug ? 'DEBUG' : 'ERROR';
  static const int maxLogFileSize = 10 * 1024 * 1024; // 10MB
  static const int maxLogFiles = 5;
  
  // Network Configuration
  static const int connectionTimeout = 30; // seconds
  static const int receiveTimeout = 30; // seconds
  static const int sendTimeout = 30; // seconds
  static const int maxRetryAttempts = 3;
  
  // Privacy Configuration
  static const bool enableReadReceipts = true;
  static const bool enableTypingIndicators = true;
  static const bool enableLastSeen = true;
  static const bool enableOnlineStatus = true;
  
  // Development Only Configuration
  static const bool enableDebugMode = isDebug;
  static const bool enablePerformanceOverlay = false;
  static const bool enableInspectorSelectButton = isDebug;
  
  // Static instance for initialization
  static bool _isInitialized = false;
  
  /// Initialize app configuration
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Perform any async initialization here
      // e.g., load config from remote, validate keys, etc.
      
      await _validateConfiguration();
      
      _isInitialized = true;
      
      if (enableLogging) {
        debugPrint('✅ AppConfig initialized successfully');
        _logConfiguration();
      }
    } catch (e) {
      debugPrint('❌ Failed to initialize AppConfig: $e');
      rethrow;
    }
  }
  
  /// Validate configuration values
  static Future<void> _validateConfiguration() async {
    // Validate ZegoCloud configuration
    if (zegoAppId == 1234567890 || zegoAppSign == 'your_zego_app_sign_here') {
      debugPrint('⚠️  Warning: Using default ZegoCloud configuration');
    }
    
    // Validate Firebase configuration
    if (firebaseApiKey.contains('1234567890')) {
      debugPrint('⚠️  Warning: Using default Firebase configuration');
    }
    
    // Validate file size limits
    assert(maxFileSize > maxImageSize, 'Max file size should be greater than max image size');
    assert(maxFileSize > maxVideoSize, 'Max file size should be greater than max video size');
    assert(maxFileSize > maxAudioSize, 'Max file size should be greater than max audio size');
  }
  
  /// Log configuration for debugging
  static void _logConfiguration() {
    if (!enableLogging) return;
    
    debugPrint('🔧 App Configuration:');
    debugPrint('   Environment: $environment');
    debugPrint('   Debug Mode: $isDebug');
    debugPrint('   API URL: $apiUrl');
    debugPrint('   ZegoCloud App ID: $zegoAppId');
    debugPrint('   Max File Size: ${maxFileSize ~/ (1024 * 1024)}MB');
    debugPrint('   Push Notifications: $enablePushNotifications');
    debugPrint('   Analytics: $enableAnalytics');
  }
  
  /// Get configuration as map for debugging
  static Map<String, dynamic> toMap() {
    return {
      'environment': environment,
      'isDebug': isDebug,
      'isProduction': isProduction,
      'baseUrl': baseUrl,
      'apiVersion': apiVersion,
      'zegoAppId': zegoAppId,
      'maxFileSize': maxFileSize,
      'enablePushNotifications': enablePushNotifications,
      'enableAnalytics': enableAnalytics,
      'supportedImageFormats': supportedImageFormats,
      'supportedVideoFormats': supportedVideoFormats,
      'supportedAudioFormats': supportedAudioFormats,
      'supportedDocumentFormats': supportedDocumentFormats,
    };
  }
  
  // Prevent instantiation
  const AppConfig._();
}