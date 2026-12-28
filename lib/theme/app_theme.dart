import 'package:material_ui/material_ui.dart';

/// Centralized Blue + Grey Material 3 design system for the Quiz App.
class AppColors {
  AppColors._();

  // Brand Blues
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color royalBlueDark = Color(0xFF1D4ED8);
  static const Color deepIndigo = Color(0xFF1E3A8A);
  static const Color skyBlue = Color(0xFF0EA5E9);
  static const Color skyBlueLight = Color(0xFF38BDF8);
  static const Color blueTint = Color(0xFFEFF6FF);
  static const Color blueBorder = Color(0xFFBFDBFE);

  // Neutrals
  static const Color background = Color(0xFFF3F5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);

  // Feedback
  static const Color correct = Color(0xFF16A34A);
  static const Color correctBright = Color(0xFF22C55E);
  static const Color correctSurface = Color(0xFFECFDF5);
  static const Color correctBorder = Color(0xFF86EFAC);

  static const Color wrong = Color(0xFFDC2626);
  static const Color wrongSoft = Color(0xFFEF4444);
  static const Color wrongSurface = Color(0xFFFEF2F2);
  static const Color wrongBorder = Color(0xFFFCA5A5);

  static const Color amber = Color(0xFFD97706);
  static const Color amberSurface = Color(0xFFFFFBEB);
  static const Color amberBorder = Color(0xFFFCD34D);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalBlue, skyBlue],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepIndigo, royalBlue, skyBlue],
  );

  static const LinearGradient subtleBlueSurface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0F7FF), Color(0xFFE8F4FE)],
  );
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double xxl = 40;
}

class AppRadii {
  AppRadii._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft({Color? color, double opacity = 0.06}) => [
        BoxShadow(
          color: (color ?? const Color(0xFF0F172A)).withValues(alpha: opacity),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: (color ?? const Color(0xFF0F172A))
              .withValues(alpha: opacity * 0.45),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> card() => soft(opacity: 0.055);

  static List<BoxShadow> primaryGlow({double opacity = 0.28}) => [
        BoxShadow(
          color: AppColors.royalBlue.withValues(alpha: opacity),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: AppColors.skyBlue.withValues(alpha: opacity * 0.5),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.royalBlue,
      brightness: Brightness.light,
      primary: AppColors.royalBlue,
      onPrimary: Colors.white,
      secondary: AppColors.skyBlue,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.wrongSoft,
      onError: Colors.white,
    );

    const baseText = TextStyle(color: AppColors.textPrimary, letterSpacing: -0.2);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: AppColors.border,
      textTheme: TextTheme(
        displayLarge: baseText.copyWith(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          height: 1.12,
          letterSpacing: -1.1,
        ),
        displayMedium: baseText.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          height: 1.16,
          letterSpacing: -0.8,
        ),
        headlineMedium: baseText.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 1.24,
          letterSpacing: -0.5,
        ),
        titleLarge: baseText.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          height: 1.32,
          letterSpacing: -0.3,
        ),
        titleMedium: baseText.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        bodyLarge: baseText.copyWith(
          fontSize: 15.5,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: AppColors.textSecondary,
        ),
        labelLarge: baseText.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        labelMedium: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: AppColors.textSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
    );
  }
}
