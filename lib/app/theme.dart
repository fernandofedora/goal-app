import 'package:flutter/material.dart';

/// Colores con significado (ingreso, gasto, alerta). El resto de la UI usa
/// el `ColorScheme` neutro.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.income,
    required this.expense,
    required this.warning,
  });

  final Color income;
  final Color expense;
  final Color warning;

  static const light = AppColors(
    income: Color(0xFF059669),
    expense: Color(0xFFE11D48),
    warning: Color(0xFFD97706),
  );

  static const dark = AppColors(
    income: Color(0xFF34D399),
    expense: Color(0xFFFB7185),
    warning: Color(0xFFFBBF24),
  );

  @override
  AppColors copyWith({Color? income, Color? expense, Color? warning}) =>
      AppColors(
        income: income ?? this.income,
        expense: expense ?? this.expense,
        warning: warning ?? this.warning,
      );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

/// Escala de espaciado (múltiplos de 4).
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Margen lateral de las pantallas.
  static const double gutter = 16;
}

abstract final class Radii {
  static const double card = 16;
  static const double input = 12;
  static const double button = 14;
}

/// Paleta de goalssis.org: marca esmeralda (`--brand: #059669`) sobre
/// superficies grises neutras (escala `neutral` de Tailwind), sin tintes.
abstract final class AppTheme {
  static const Color brand = Color(0xFF059669); // emerald-600

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ColorScheme _scheme(Brightness brightness) {
    final base = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    if (brightness == Brightness.light) {
      return base.copyWith(
        primary: brand,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD1FAE5), // emerald-100
        onPrimaryContainer: const Color(0xFF064E3B), // emerald-900
        secondaryContainer: const Color(0xFFD1FAE5),
        onSecondaryContainer: const Color(0xFF064E3B),
        surface: Colors.white,
        onSurface: const Color(0xFF171717), // neutral-900
        onSurfaceVariant: const Color(0xFF737373), // neutral-500
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: const Color(0xFFF5F5F5), // neutral-100
        surfaceContainer: const Color(0xFFF5F5F5),
        surfaceContainerHigh: const Color(0xFFEDEDED),
        surfaceContainerHighest: const Color(0xFFE5E5E5), // neutral-200
        outline: const Color(0xFFA3A3A3),
        outlineVariant: const Color(0xFFE5E5E5),
      );
    }
    return base.copyWith(
      primary: const Color(0xFF10B981), // emerald-500 (más legible en oscuro)
      onPrimary: const Color(0xFF0A0A0A),
      primaryContainer: const Color(0xFF064E3B),
      onPrimaryContainer: const Color(0xFFA7F3D0), // emerald-200
      secondaryContainer: const Color(0xFF064E3B),
      onSecondaryContainer: const Color(0xFFA7F3D0),
      surface: const Color(0xFF0A0A0A), // neutral-950
      onSurface: const Color(0xFFE5E5E5), // neutral-200
      onSurfaceVariant: const Color(0xFFA3A3A3), // neutral-400
      surfaceContainerLowest: const Color(0xFF0A0A0A),
      surfaceContainerLow: const Color(0xFF171717), // neutral-900
      surfaceContainer: const Color(0xFF171717),
      surfaceContainerHigh: const Color(0xFF262626), // neutral-800
      surfaceContainerHighest: const Color(0xFF262626),
      outline: const Color(0xFF737373),
      outlineVariant: const Color(0xFF404040), // neutral-700
    );
  }

  static ThemeData _build(Brightness brightness) {
    final scheme = _scheme(brightness);
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
    );
    final text = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      extensions: [
        brightness == Brightness.light ? AppColors.light : AppColors.dark,
      ],
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.button),
          ),
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.button),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 72,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.input),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: Space.gutter),
      ),
    );
  }
}
