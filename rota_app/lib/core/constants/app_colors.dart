import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  static const Color primaryNavy = Color(0xFF0A192F);
  static const Color primaryNavyLight = Color(0xFF172A45);
  static const Color primaryNavyDark = Color(0xFF050D1A);

  static const Color accentTurquoise = Color(0xFF00B4D8);
  static const Color accentTurquoiseLight = Color(0xFF90E0EF);
  static const Color accentTurquoiseSurface = Color(0xFFDCF2FC);

  // Temiz gökyüzü mavisi vurgu tonları
  static const Color accentSky = Color(0xFF0284C7);
  static const Color accentSkySurface = Color(0xFFE0F2FE);

  // Beyaz kartları öne çıkaran hafif gökyüzü nötr zemin
  static const Color scaffoldBackground = Color(0xFFEEF4FA);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color elevatedSurface = Color(0xFFE3ECF6);
  static const Color dividerBorder = Color(0xFFD9E4F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF8A99AE);
  static const Color textOnNavy = Color(0xFFFFFFFF);

  static const Color successGreen = Color(0xFF10B981);
  static const Color successSurface = Color(0xFFD1FAE5);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color errorSurface = Color(0xFFFEE2E2);
  static const Color diffRemovedBg = Color(0xFFFEE2E2);
  static const Color diffAddedBg = Color(0xFFD1FAE5);

  static const Color cardShadowColor = Color(0x140A192F);

  static const List<BoxShadow> softCardShadows = [
    BoxShadow(
      color: Color(0x0D0A192F),
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x060A192F),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  static const LinearGradient navyTurquoiseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryNavy, primaryNavyLight, accentSky],
    stops: [0.0, 0.72, 1.0],
  );
}