import 'package:flutter/material.dart';

class AppColors {
  // Splash Screen Gradients (Figma Screen 1)
  static const Color gradientTop = Color(0xFFA4C5FE);
  static const Color gradientUpperMid = Color(0xFF8BB5FE);
  static const Color gradientLowerMid = Color(0xFF6C9DFE);
  static const Color gradientBottom = Color(0xFF5590FE);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      gradientTop,
      gradientUpperMid,
      gradientLowerMid,
      gradientBottom,
    ],
    stops: [0.0, 0.35, 0.7, 1.0],
  );

  // Onboarding Screen Colors (Figma Screen 2, 3, 4)
  static const Color onboardingBgTop = Color(0xFFF2F7FE);
  static const Color onboardingBgCenter = Color(0xFFEBF3FE);
  static const Color onboardingBgBottom = Color(0xFFE7F1FE);

  static const LinearGradient onboardingGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      onboardingBgTop,
      onboardingBgCenter,
      onboardingBgBottom,
    ],
  );

  static const Color onboardingTitle = Color(0xFF203A82);
  static const Color onboardingSubtitle = Color(0xFF667CB3);
  static const Color ringOuter = Color(0xFFE4F0FF);
  static const Color ringMiddle = Color(0xFF98C0FE);
  static const Color ringInner = Colors.white;

  // Primary Button & Indicator Dots
  static const Color buttonPrimary = Color(0xFF4F8CFF);
  static const Color dotActive = Color(0xFF4F8CFF);
  static const Color dotInactive = Color(0xFFBFD7FE);

  // Brand Colors
  static const Color brandDarkBlue = Color(0xFF004F79);
  static const Color brandTeal = Color(0xFF0097B2);

  // Text & Indicator
  static const Color textWhite = Colors.white;
  static final Color indicatorTrack = Colors.white.withValues(alpha: 0.38);
  static const Color indicatorActive = Colors.white;

  // Auth & Beranda Form Colors
  static const Color inputBorder = Color(0xFFBFD7FE);
  static const Color inputLabel = Color(0xFF4B5563);
  static const Color inputHint = Color(0xFF9CA3AF);
  static const Color buttonWhiteText = Color(0xFF555555);
  static const Color linkBlue = Color(0xFF3B82F6);
  static const Color lockAmber = Color(0xFFF59E0B);

  // Beranda / Home Colors (Figma Beranda)
  static const Color cardBg = Color(0xFFE1ECF9);
  static const Color searchBarBg = Color(0xFFE2EDFA);
  static const Color searchBarBorder = Color(0xFFC6DAF3);
  static const Color navInactive = Color(0xFF8EA0B8);
  // Status & Tab Segment Colors
  static const Color statusRed = Color(0xFFEF4444);
  static const Color statusGreen = Color(0xFF1E9E5A);
  static const Color segmentBg = Color(0xFFE2EDFA);
  static const Color tagPeachBg = Color(0xFFFFE8CD);
  static const Color tagPeachText = Color(0xFFB45309);
  static const Color logoutBg = Color(0xFFFFE5E5);
}
