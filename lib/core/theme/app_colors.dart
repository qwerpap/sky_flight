import 'package:flutter/material.dart';

class AppColors {
  static const Color whiteColor = Colors.white;
  static const Color blackColor = Color.fromRGBO(45, 55, 72, 1);

  // Primary (Dark theme)
  static const Color primaryColor = Color(0xFF6BB6FF); // Light blue for dark theme
  static const Color primaryColor50 = Color.fromARGB(128, 107, 182, 255); // 0.50

  // Neutrals / Greys (Dark theme)
  static const Color greyColor = Color(0xFFB0B0C0); // Light gray for dark theme
  static const Color lightGreyColor = Color(0xFF3A3A4A); // Dark gray for dark theme

  static const Color whiteColor26 = Color.fromARGB(66, 255, 255, 255);
  static const Color whiteColor06 = Color.fromARGB(15, 255, 255, 255);

  static const Color shadowBlack12 = Color.fromARGB(31, 0, 0, 0); // 0.12

  static const Color scaffoldBgColor = Color(0xFF1A1A2E); // Dark background

  // Modern colors for silent tracks
  static const Color silentTrackBg = Color(
    0xFFF1F5F9,
  ); // Soft blue-gray background
  static const Color silentTrackBorder = Color(0xFFCBD5E1); // Subtle border
  static const Color silentTrackIcon = Color(0xFF64748B); // Muted icon color
  static const Color silentTrackText = Color(0xFF64748B); // Muted text color

  // Game colors - Aviation theme (Dark)
  // Sky colors (dark night sky)
  static const Color skyBlueLight = Color(0xFF1A1A2E); // Dark navy
  static const Color skyBlueMedium = Color(0xFF16213E); // Darker navy
  static const Color skyBlueDark = Color(0xFF0F1419); // Almost black
  
  // Cloud colors (soft white)
  static const Color cloudWhite = Color(0xFFFFFFFF);
  static const Color cloudWhiteSoft = Color(0xFFF5F5F5);
  static const Color cloudShadow = Color(0xFFE0E0E0);

  // Mountain colors (dark earth tones)
  static const Color mountainBrown = Color(0xFF3A3A2A);
  static const Color mountainBrownDark = Color(0xFF2A2A1A);
  static const Color mountainGreen = Color(0xFF2A3A2A);

  // Airplane colors
  static const Color airplaneBody = Color(0xFFE8E8E8);
  static const Color airplaneWindow = Color(0xFF4A90E2);
  static const Color airplaneWing = Color(0xFFD0D0D0);

  // Background gradients (Dark)
  static const Color menuBackgroundLight = Color(0xFF1A1A2E); // Dark navy
  static const Color secondaryGradientBlue = Color(0xFF2A2A3E);

  // Game UI colors (Dark)
  static const Color gameBackgroundPrimary = Color(0xFF1A1A2E); // Dark navy
  static const Color gameBackgroundSecondary = Color(0xFF16213E); // Darker navy
  static const Color scoreBackground = Color(0xFF000000);
  static const Color pauseButtonBackground = Color(0xFF2A2A3E);
  static const Color restartButtonBackground = Color(0xFF3A3A4E);

  // Dialog colors - Dark theme
  static const Color dialogBackground = Color(0xFFFFFFFF);
  static const Color dialogBackgroundDark = Color(0xFF1E1E2E); // Dark background
  static const Color dialogBorderColor = Color(0xFF3A3A4A); // Dark border
  static const Color dialogTextColor = Color(0xFFFFFFFF); // White text
  static const Color dialogSecondaryTextColor = Color(0xFFB0B0C0); // Light gray text
  static const Color dialogButtonPrimary = Color(0xFF4A90E2); // Blue primary button
  static const Color dialogButtonSecondary = Color(0xFF6BB6FF); // Light blue secondary button

  // Menu button colors
  static const Color menuButtonBorderColor = Color.fromRGBO(121, 129, 143, 1);

  // Opacity values
  static const double opacity08 = 0.8;
  static const double opacity07 = 0.7;
  static const double opacity06 = 0.6;
  static const double opacity05 = 0.5;
  static const double opacity04 = 0.4;
  static const double opacity03 = 0.3;
  static const double opacity02 = 0.2;
  static const double opacity095 = 0.95;
}
