import 'package:flutter/material.dart';

/// App Color Palette
/// Defines all colors used throughout the application
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryDark = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFF64B5F6);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF4CAF50);
  static const Color secondaryDark = Color(0xFF388E3C);
  static const Color secondaryLight = Color(0xFF81C784);
  
  // Accent Colors
  static const Color accent = Color(0xFFFF9800);
  static const Color accentLight = Color(0xFFFFB74D);
  
  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);
  
  // Background Colors
  static const Color backgroundPrimary = Color(0xFFFFFFFF);
  static const Color backgroundSecondary = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF303030);
  static const Color backgroundCard = Color(0xFFFFFFFF);
  
  // Surface Colors
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF424242);
  static const Color surfaceLight = Color(0xFFFAFAFA);
  
  // Grey Shades
  static const Color grey = Color(0xFF9E9E9E);
  static const Color greyLight = Color(0xFFE0E0E0);
  static const Color greyDark = Color(0xFF616161);
  static const Color lightGrey = Color(0xFFF5F5F5);
  
  // Chat Colors
  static const Color chatBubbleReceived = Color(0xFFE3F2FD);
  static const Color chatBubbleSent = Color(0xFF2196F3);
  static const Color chatBackground = Color(0xFFF5F5F5);
  static const Color chatInputBackground = Color(0xFFFFFFFF);
  
  // Call Colors
  static const Color callAccept = Color(0xFF4CAF50);
  static const Color callDecline = Color(0xFFF44336);
  static const Color callMute = Color(0xFF757575);
  static const Color callSpeaker = Color(0xFF2196F3);
  
  // Online Status Colors
  static const Color online = Color(0xFF4CAF50);
  static const Color offline = Color(0xFF757575);
  static const Color away = Color(0xFFFF9800);
  static const Color busy = Color(0xFFF44336);
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary, primaryDark],
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryLight, secondary, secondaryDark],
  );
  
  static const LinearGradient chatGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF5F5F5), Color(0xFFE8EAF0)],
  );
  
  // Shadow Colors
  static const Color shadow = Color(0x29000000);
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowDark = Color(0x3D000000);
  
  // Border Colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderLight = Color(0xFFF0F0F0);
  static const Color borderDark = Color(0xFFBDBDBD);
  
  // Transparent Colors
  static const Color transparent = Colors.transparent;
  static const Color blackTransparent = Color(0x80000000);
  static const Color whiteTransparent = Color(0x80FFFFFF);
  
  // Material Design Colors for consistency
  static const MaterialColor primarySwatch = Colors.blue;
  
  // Prevent instantiation
  const AppColors._();
}