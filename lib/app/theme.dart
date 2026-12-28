import 'package:flutter/material.dart';

/// Spacing scale from design.md section 3 (4 dp base).
abstract final class Space {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32;
}

abstract final class Radii {
  static const double field = 12, card = 16, hero = 24;
}

/// Finance and chart roles that Material's ColorScheme has no slot for.
@immutable
class PqColors extends ThemeExtension<PqColors> {
  const PqColors({
    required this.income,
    required this.incomeContainer,
    required this.expense,
    required this.expenseContainer,
    required this.warning,
    required this.warningContainer,
    required this.heroStart,
    required this.heroEnd,
    required this.chart,
  });

  final Color income, incomeContainer, expense, expenseContainer;
  final Color warning, warningContainer, heroStart, heroEnd;

  /// Three largest categories, then "Other".
  final List<Color> chart;

  static const light = PqColors(
    income: Color(0xFF08755F),
    incomeContainer: Color(0xFFDDF4EC),
    expense: Color(0xFFB43B56),
    expenseContainer: Color(0xFFFBE6EA),
    warning: Color(0xFF9A610D),
    warningContainer: Color(0xFFFFF0D2),
    heroStart: Color(0xFF29205D),
    heroEnd: Color(0xFF5544D0),
    chart: [
      Color(0xFF6E59E0),
      Color(0xFF1B8A6D),
      Color(0xFFB87414),
      Color(0xFF8474BD),
    ],
  );

  static const dark = PqColors(
    income: Color(0xFF7FE0BC),
    incomeContainer: Color(0xFF1D4239),
    expense: Color(0xFFFFA8B8),
    expenseContainer: Color(0xFF482936),
    warning: Color(0xFFFFD38B),
    warningContainer: Color(0xFF46351E),
    heroStart: Color(0xFF251C53),
    heroEnd: Color(0xFF4C3C9C),
    chart: [
      Color(0xFFB6AAFF),
      Color(0xFF7FE0BC),
      Color(0xFFFFD38B),
      Color(0xFF9487CA),
    ],
  );

  static PqColors of(BuildContext context) =>
      Theme.of(context).extension<PqColors>()!;

  @override
  PqColors copyWith() => this;

  @override
  PqColors lerp(PqColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

const _light = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF5747CF),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFEAE7FC),
  onPrimaryContainer: Color(0xFF392A99),
  secondary: Color(0xFF5747CF),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFEAE7FC),
  onSecondaryContainer: Color(0xFF392A99),
  error: Color(0xFFB43B56),
  onError: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF),
  onSurface: Color(0xFF211D32),
  onSurfaceVariant: Color(0xFF6B647B),
  surfaceContainerLowest: Color(0xFFF5F5F9),
  surfaceContainerHighest: Color(0xFFF0EDF8),
  // Control borders need 3:1, so they use the readable tone; dividers do not.
  outline: Color(0xFF6B647B),
  outlineVariant: Color(0xFFE6E2EE),
);

const _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFB6AAFF),
  onPrimary: Color(0xFF211D32),
  primaryContainer: Color(0xFF32285C),
  onPrimaryContainer: Color(0xFFE4DEFF),
  secondary: Color(0xFFB6AAFF),
  onSecondary: Color(0xFF211D32),
  secondaryContainer: Color(0xFF32285C),
  onSecondaryContainer: Color(0xFFE4DEFF),
  error: Color(0xFFFFA8B8),
  onError: Color(0xFF211D32),
  surface: Color(0xFF211E31),
  onSurface: Color(0xFFF6F3FC),
  onSurfaceVariant: Color(0xFFBBB4CE),
  surfaceContainerLowest: Color(0xFF151322),
  surfaceContainerHighest: Color(0xFF2C273D),
  outline: Color(0xFFBBB4CE),
  outlineVariant: Color(0xFF362F48),
);

TextStyle _type(double size, double line, FontWeight weight) =>
    TextStyle(fontSize: size, height: line / size, fontWeight: weight);

final _text = TextTheme(
  displaySmall: _type(32, 40, FontWeight.w700),
  headlineSmall: _type(24, 32, FontWeight.w700),
  titleLarge: _type(20, 28, FontWeight.w700),
  titleMedium: _type(16, 24, FontWeight.w600),
  bodyLarge: _type(16, 24, FontWeight.w400),
  bodyMedium: _type(14, 22, FontWeight.w400),
  bodySmall: _type(12, 18, FontWeight.w400),
  labelLarge: _type(14, 22, FontWeight.w600),
  labelMedium: _type(12, 18, FontWeight.w600),
);

ThemeData buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final scheme = isLight ? _light : _dark;
  final fieldRadius = BorderRadius.circular(Radii.field);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: color, width: width),
      );
  const buttonSize = Size(64, 52);
  final buttonShape = RoundedRectangleBorder(borderRadius: fieldRadius);

  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'PlusJakartaSans',
    textTheme: _text,
    scaffoldBackgroundColor: scheme.surfaceContainerLowest,
    extensions: [isLight ? PqColors.light : PqColors.dark],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surfaceContainerLowest,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: _text.headlineSmall!.copyWith(
        color: scheme.onSurface,
        fontFamily: 'PlusJakartaSans',
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: border(scheme.outline),
      enabledBorder: border(scheme.outline),
      focusedBorder: border(scheme.primary, 2),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
  );
}
