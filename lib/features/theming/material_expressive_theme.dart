import 'package:material_ui/material_ui.dart';

import 'app_layout.dart';
import 'app_theme.dart';
import 'classic_es_theme.dart';
import 'components/component_kit.dart';
import 'components/expressive_kit.dart';
import '../../l10n/l10n.dart';

class MaterialExpressiveTheme implements AppTheme {
  @override
  final AppLayout layout;

  const MaterialExpressiveTheme({required this.layout});

  @override
  String get id => 'material_expressive';
  @override
  String name(AppLocalizations l10n) => l10n.expressiveName;
  @override
  String description(AppLocalizations l10n) => l10n.expressiveDescription;
  @override
  Color get defaultSeed => esBlue;
  @override
  bool get supportsCustomColor => true;
  @override
  ComponentKit get components => const ExpressiveKit();

  @override
  ThemeData build(Brightness brightness, {Color? seed}) {
    final scheme = m3eThemeData(brightness, seed ?? defaultSeed).colorScheme.toColorScheme();
    final text = _emphasized(ThemeData(colorScheme: scheme, brightness: brightness).textTheme);
    const pill = StadiumBorder();
    RoundedRectangleBorder rounded(double r) => RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainer,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHigh,
        shape: rounded(28),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(pill),
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: const ButtonStyle(shape: WidgetStatePropertyAll(pill)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: const ButtonStyle(shape: WidgetStatePropertyAll(pill)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: rounded(28),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(32))),
      ),
      popupMenuTheme: PopupMenuThemeData(color: scheme.surfaceContainerHigh, shape: rounded(20)),
      listTileTheme: ListTileThemeData(
        shape: rounded(20),
        selectedColor: scheme.onSecondaryContainer,
        selectedTileColor: scheme.secondaryContainer,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.secondaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      // ignore: deprecated_member_use
      sliderTheme: const SliderThemeData(year2023: false),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: rounded(16)),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        height: 72,
        padding: EdgeInsets.zero,
      ),
    );
  }

  TextTheme _emphasized(TextTheme t) {
    TextStyle? heavy(TextStyle? s, FontWeight w, {double spacing = 0}) =>
        s?.copyWith(fontWeight: w, letterSpacing: spacing);
    return t.copyWith(
      displayLarge: heavy(t.displayLarge, FontWeight.w800, spacing: -1),
      displayMedium: heavy(t.displayMedium, FontWeight.w800, spacing: -0.5),
      displaySmall: heavy(t.displaySmall, FontWeight.w700),
      headlineLarge: heavy(t.headlineLarge, FontWeight.w800, spacing: -0.5),
      headlineMedium: heavy(t.headlineMedium, FontWeight.w700, spacing: -0.25),
      headlineSmall: heavy(t.headlineSmall, FontWeight.w700),
      titleLarge: heavy(t.titleLarge, FontWeight.w700)?.copyWith(fontSize: 24),
      titleMedium: heavy(t.titleMedium, FontWeight.w600),
      titleSmall: heavy(t.titleSmall, FontWeight.w700),
      labelLarge: heavy(t.labelLarge, FontWeight.w700),
    );
  }
}
