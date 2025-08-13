import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Permission Utilities
/// Handles all permission requests and checks throughout the application
class PermissionUtils {
  
  /// Request camera permission
  static Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting camera permission: $e');
      return false;
    }
  }
  
  /// Request microphone permission
  static Future<bool> requestMicrophonePermission() async {
    try {
      final status = await Permission.microphone.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting microphone permission: $e');
      return false;
    }
  }
  
  /// Request storage permission
  static Future<bool> requestStoragePermission() async {
    try {
      final status = await Permission.storage.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting storage permission: $e');
      return false;
    }
  }
  
  /// Request photos permission (iOS/Android 13+)
  static Future<bool> requestPhotosPermission() async {
    try {
      final status = await Permission.photos.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting photos permission: $e');
      return false;
    }
  }
  
  /// Request contacts permission
  static Future<bool> requestContactsPermission() async {
    try {
      final status = await Permission.contacts.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting contacts permission: $e');
      return false;
    }
  }
  
  /// Request location permission
  static Future<bool> requestLocationPermission() async {
    try {
      final status = await Permission.location.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      return false;
    }
  }
  
  /// Request notification permission
  static Future<bool> requestNotificationPermission() async {
    try {
      final status = await Permission.notification.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
      return false;
    }
  }
  
  /// Request phone permission
  static Future<bool> requestPhonePermission() async {
    try {
      final status = await Permission.phone.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting phone permission: $e');
      return false;
    }
  }
  
  /// Request SMS permission
  static Future<bool> requestSmsPermission() async {
    try {
      final status = await Permission.sms.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting SMS permission: $e');
      return false;
    }
  }
  
  /// Request all call permissions (camera + microphone)
  static Future<bool> requestCallPermissions() async {
    try {
      final Map<Permission, PermissionStatus> statuses = await [
        Permission.camera,
        Permission.microphone,
      ].request();
      
      return statuses[Permission.camera]?.isGranted == true &&
             statuses[Permission.microphone]?.isGranted == true;
    } catch (e) {
      debugPrint('Error requesting call permissions: $e');
      return false;
    }
  }
  
  /// Request all media permissions (camera + storage/photos)
  static Future<bool> requestMediaPermissions() async {
    try {
      final List<Permission> permissions = [
        Permission.camera,
      ];
      
      // Add appropriate storage permission based on platform
      if (await _isAndroid13OrHigher()) {
        permissions.add(Permission.photos);
      } else {
        permissions.add(Permission.storage);
      }
      
      final Map<Permission, PermissionStatus> statuses = await permissions.request();
      
      return statuses.values.every((status) => status.isGranted);
    } catch (e) {
      debugPrint('Error requesting media permissions: $e');
      return false;
    }
  }
  
  /// Check if camera permission is granted
  static Future<bool> isCameraPermissionGranted() async {
    try {
      final status = await Permission.camera.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking camera permission: $e');
      return false;
    }
  }
  
  /// Check if microphone permission is granted
  static Future<bool> isMicrophonePermissionGranted() async {
    try {
      final status = await Permission.microphone.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking microphone permission: $e');
      return false;
    }
  }
  
  /// Check if storage permission is granted
  static Future<bool> isStoragePermissionGranted() async {
    try {
      final status = await Permission.storage.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking storage permission: $e');
      return false;
    }
  }
  
  /// Check if photos permission is granted
  static Future<bool> isPhotosPermissionGranted() async {
    try {
      final status = await Permission.photos.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking photos permission: $e');
      return false;
    }
  }
  
  /// Check if contacts permission is granted
  static Future<bool> isContactsPermissionGranted() async {
    try {
      final status = await Permission.contacts.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking contacts permission: $e');
      return false;
    }
  }
  
  /// Check if location permission is granted
  static Future<bool> isLocationPermissionGranted() async {
    try {
      final status = await Permission.location.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking location permission: $e');
      return false;
    }
  }
  
  /// Check if notification permission is granted
  static Future<bool> isNotificationPermissionGranted() async {
    try {
      final status = await Permission.notification.status;
      return status.isGranted;
    } catch (e) {
      debugPrint('Error checking notification permission: $e');
      return false;
    }
  }
  
  /// Check if all call permissions are granted
  static Future<bool> areCallPermissionsGranted() async {
    try {
      final cameraGranted = await isCameraPermissionGranted();
      final microphoneGranted = await isMicrophonePermissionGranted();
      
      return cameraGranted && microphoneGranted;
    } catch (e) {
      debugPrint('Error checking call permissions: $e');
      return false;
    }
  }
  
  /// Check if media access permission is granted
  static Future<bool> isMediaPermissionGranted() async {
    try {
      if (await _isAndroid13OrHigher()) {
        return await isPhotosPermissionGranted();
      } else {
        return await isStoragePermissionGranted();
      }
    } catch (e) {
      debugPrint('Error checking media permission: $e');
      return false;
    }
  }
  
  /// Open app settings
  static Future<bool> openAppSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      debugPrint('Error opening app settings: $e');
      return false;
    }
  }
  
  /// Show permission denied dialog
  static Future<void> showPermissionDeniedDialog(
    BuildContext context, {
    required String title,
    required String message,
    String? positiveButtonText,
    String? negativeButtonText,
    VoidCallback? onPositivePressed,
    VoidCallback? onNegativePressed,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            if (negativeButtonText != null)
              TextButton(
                onPressed: onNegativePressed ?? () => Navigator.of(context).pop(),
                child: Text(negativeButtonText),
              ),
            TextButton(
              onPressed: onPositivePressed ?? () => Navigator.of(context).pop(),
              child: Text(positiveButtonText ?? 'OK'),
            ),
          ],
        );
      },
    );
  }
  
  /// Show camera permission dialog
  static Future<void> showCameraPermissionDialog(BuildContext context) async {
    return showPermissionDeniedDialog(
      context,
      title: 'Camera Permission Required',
      message: 'This app needs camera access to take photos and make video calls. Please grant camera permission in settings.',
      positiveButtonText: 'Open Settings',
      negativeButtonText: 'Cancel',
      onPositivePressed: () {
        Navigator.of(context).pop();
        openAppSettings();
      },
    );
  }
  
  /// Show microphone permission dialog
  static Future<void> showMicrophonePermissionDialog(BuildContext context) async {
    return showPermissionDeniedDialog(
      context,
      title: 'Microphone Permission Required',
      message: 'This app needs microphone access to record audio and make calls. Please grant microphone permission in settings.',
      positiveButtonText: 'Open Settings',
      negativeButtonText: 'Cancel',
      onPositivePressed: () {
        Navigator.of(context).pop();
        openAppSettings();
      },
    );
  }
  
  /// Show storage permission dialog
  static Future<void> showStoragePermissionDialog(BuildContext context) async {
    return showPermissionDeniedDialog(
      context,
      title: 'Storage Permission Required',
      message: 'This app needs storage access to save and share files. Please grant storage permission in settings.',
      positiveButtonText: 'Open Settings',
      negativeButtonText: 'Cancel',
      onPositivePressed: () {
        Navigator.of(context).pop();
        openAppSettings();
      },
    );
  }
  
  /// Show contacts permission dialog
  static Future<void> showContactsPermissionDialog(BuildContext context) async {
    return showPermissionDeniedDialog(
      context,
      title: 'Contacts Permission Required',
      message: 'This app needs contacts access to find your friends and make it easier to start conversations.',
      positiveButtonText: 'Open Settings',
      negativeButtonText: 'Cancel',
      onPositivePressed: () {
        Navigator.of(context).pop();
        openAppSettings();
      },
    );
  }
  
  /// Show location permission dialog
  static Future<void> showLocationPermissionDialog(BuildContext context) async {
    return showPermissionDeniedDialog(
      context,
      title: 'Location Permission Required',
      message: 'This app needs location access to share your location with contacts.',
      positiveButtonText: 'Open Settings',
      negativeButtonText: 'Cancel',
      onPositivePressed: () {
        Navigator.of(context).pop();
        openAppSettings();
      },
    );
  }
  
  /// Request permission with dialog handling
  static Future<bool> requestPermissionWithDialog(
    BuildContext context,
    Permission permission,
    String permissionName,
  ) async {
    // Check if permission is already granted
    final status = await permission.status;
    if (status.isGranted) {
      return true;
    }
    
    // If permission is permanently denied, show settings dialog
    if (status.isPermanentlyDenied) {
      await _showPermissionSettingsDialog(context, permissionName);
      return false;
    }
    
    // Request permission
    final result = await permission.request();
    
    if (result.isGranted) {
      return true;
    } else if (result.isPermanentlyDenied) {
      await _showPermissionSettingsDialog(context, permissionName);
      return false;
    }
    
    return false;
  }
  
  /// Show generic permission settings dialog
  static Future<void> _showPermissionSettingsDialog(
    BuildContext context,
    String permissionName,
  ) async {
    return showPermissionDeniedDialog(
      context,
      title: '$permissionName Permission Required',
      message: 'This feature requires $permissionName permission. Please enable it in app settings.',
      positiveButtonText: 'Open Settings',
      negativeButtonText: 'Cancel',
      onPositivePressed: () {
        Navigator.of(context).pop();
        openAppSettings();
      },
    );
  }
  
  /// Check if device is Android 13 or higher
  static Future<bool> _isAndroid13OrHigher() async {
    // This would typically use device_info_plus package
    // For now, we'll assume modern Android
    return true;
  }
  
  /// Get permission status string
  static String getPermissionStatusString(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Granted';
      case PermissionStatus.denied:
        return 'Denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      case PermissionStatus.limited:
        return 'Limited';
      case PermissionStatus.permanentlyDenied:
        return 'Permanently Denied';
      default:
        return 'Unknown';
    }
  }
  
  /// Get all permission statuses for debugging
  static Future<Map<String, String>> getAllPermissionStatuses() async {
    final Map<String, String> statuses = {};
    
    final permissions = [
      'Camera': Permission.camera,
      'Microphone': Permission.microphone,
      'Storage': Permission.storage,
      'Photos': Permission.photos,
      'Contacts': Permission.contacts,
      'Location': Permission.location,
      'Notification': Permission.notification,
      'Phone': Permission.phone,
      'SMS': Permission.sms,
    ];
    
    for (final entry in permissions.entries) {
      try {
        final status = await entry.value.status;
        statuses[entry.key] = getPermissionStatusString(status);
      } catch (e) {
        statuses[entry.key] = 'Error: $e';
      }
    }
    
    return statuses;
  }
  
  // Prevent instantiation
  const PermissionUtils._();
}