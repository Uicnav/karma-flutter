import 'package:flutter/material.dart';
import 'karma_colors.dart';

class KarmaTheme {
  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.light(
          primary: KarmaColors.amber,
          secondary: KarmaColors.teal,
          surface: KarmaColors.white,
          error: KarmaColors.coral,
        ),
        scaffoldBackgroundColor: KarmaColors.cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: KarmaColors.cream,
          foregroundColor: KarmaColors.charcoal,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: KarmaColors.amber.withValues(alpha: 0.2),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12),
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: KarmaColors.charcoal,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: KarmaColors.charcoal,
          ),
          headlineSmall: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: KarmaColors.charcoal,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: KarmaColors.charcoal,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: KarmaColors.charcoal,
          ),
          labelLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: KarmaColors.charcoal,
          ),
        ),
      );
}
