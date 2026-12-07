import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

abstract final class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const controlRadius = BorderRadius.all(Radius.circular(13));
    const cardRadius = BorderRadius.all(Radius.circular(16));
    const dialogRadius = BorderRadius.all(Radius.circular(20));
    const inputBorder = OutlineInputBorder(borderRadius: controlRadius);

    const focusSky = AppColors.accentSky;
    const errorText = Color(0xFFB91C1C);
    const restingBorderColor = Color(0xFFCBD8E6);
    const inputFillColor = Color(0xFFF6F9FD);
    const primaryContainerTint = Color(0xFFE3EEF8);
    const surfaceContainerHigh = Color(0xFFE5EEF7);

    const textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.6,
        color: AppColors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.5,
        color: AppColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.4,
        color: AppColors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.3,
        color: AppColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: AppColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: -0.1,
        color: AppColors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.42,
        color: AppColors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.1,
        color: AppColors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.2,
        color: AppColors.textSecondary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.25,
        letterSpacing: 0.25,
        color: AppColors.textMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryNavy,
        onPrimary: AppColors.textOnNavy,
        primaryContainer: primaryContainerTint,
        onPrimaryContainer: AppColors.primaryNavy,
        secondary: AppColors.accentSky,
        onSecondary: AppColors.textOnNavy,
        secondaryContainer: AppColors.accentSkySurface,
        onSecondaryContainer: AppColors.primaryNavy,
        surface: AppColors.cardSurface,
        surfaceContainerLowest: AppColors.cardSurface,
        surfaceContainerLow: AppColors.scaffoldBackground,
        surfaceContainer: AppColors.elevatedSurface,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: AppColors.dividerBorder,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        outline: restingBorderColor,
        outlineVariant: AppColors.dividerBorder,
        error: AppColors.errorRed,
        onError: AppColors.textOnNavy,
        errorContainer: AppColors.errorSurface,
        onErrorContainer: errorText,
        shadow: AppColors.cardShadowColor,
        scrim: Color(0x520A192F),
      ),
      appBarTheme: const AppBarThemeData(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: AppColors.textOnNavy,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: AppColors.textOnNavy,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.cardShadowColor,
        elevation: 1.5,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: AppColors.dividerBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.dividerBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceMD,
          vertical: 15,
        ),
        border: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.dividerBorder),
        ),
        enabledBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: restingBorderColor),
        ),
        disabledBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.dividerBorder),
        ),
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: focusSky, width: 1.8),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.errorRed, width: 1.25),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.errorRed, width: 1.75),
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: const TextStyle(
          color: focusSky,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        helperStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          height: 1.35,
        ),
        errorStyle: const TextStyle(
          color: errorText,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageHorizontalPadding,
            vertical: AppDimensions.spaceSM,
          ),
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: AppColors.textOnNavy,
          disabledBackgroundColor: AppColors.elevatedSurface,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 1,
          shadowColor: const Color(0x240A192F),
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(
            double.infinity,
            AppDimensions.primaryButtonHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageHorizontalPadding,
            vertical: AppDimensions.spaceSM,
          ),
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: AppColors.textOnNavy,
          disabledBackgroundColor: AppColors.elevatedSurface,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 1.5,
          shadowColor: const Color(0x260A192F),
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageHorizontalPadding,
            vertical: AppDimensions.spaceSM,
          ),
          backgroundColor: AppColors.cardSurface,
          foregroundColor: AppColors.primaryNavy,
          disabledForegroundColor: AppColors.textMuted,
          side: const BorderSide(color: restingBorderColor, width: 1.25),
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceSM,
            vertical: AppDimensions.spaceXS,
          ),
          foregroundColor: focusSky,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppDimensions.radiusSM),
            ),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.cardSurface,
        selectedColor: AppColors.accentSkySurface,
        disabledColor: AppColors.elevatedSurface,
        side: BorderSide(color: AppColors.dividerBorder),
        labelStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: TextStyle(
          color: AppColors.primaryNavy,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: focusSky,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: StadiumBorder(),
        elevation: 0,
        pressElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.cardShadowColor,
        elevation: 4,
        height: AppDimensions.bottomNavBarHeight,
        indicatorColor: AppColors.accentSkySurface,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? AppColors.primaryNavy
                : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected ? focusSky : AppColors.textSecondary,
          );
        }),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardSurface,
        elevation: 6,
        selectedItemColor: focusSky,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        ),
        type: BottomNavigationBarType.fixed,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.cardShadowColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: dialogRadius,
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: AppColors.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.45,
          color: AppColors.textSecondary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.cardShadowColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusLG),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryNavy,
        contentTextStyle: TextStyle(
          color: AppColors.textOnNavy,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
        actionTextColor: AppColors.accentTurquoiseLight,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
        insetPadding: EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceMD,
          vertical: AppDimensions.spaceSM,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: focusSky,
        linearTrackColor: AppColors.elevatedSurface,
        circularTrackColor: AppColors.elevatedSurface,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceMD,
          vertical: AppDimensions.spaceXXS,
        ),
        iconColor: AppColors.primaryNavy,
      ),
    );
  }
}