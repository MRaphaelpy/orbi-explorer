import 'package:material_ui/material_ui.dart';

import 'app_layout.dart';
import 'app_theme.dart';
import 'components/component_kit.dart';
import 'components/material_kit.dart';
import '../../l10n/l10n.dart';

const orbitViolet = Color(0xFF8B7CFF);
const cosmicCyan = Color(0xFF55D6E8);
const spaceNavy = Color(0xFF111522);
const lunarWhite = Color(0xFFF4F5FA);

class OrbiTheme implements AppTheme {
  @override
  final AppLayout layout;

  const OrbiTheme({required this.layout});

  @override
  String get id => 'orbi';
  @override
  String name(AppLocalizations l10n) => l10n.orbiName;
  @override
  String description(AppLocalizations l10n) => l10n.orbiDescription;
  @override
  Color get defaultSeed => orbitViolet;
  @override
  bool get supportsCustomColor => false;
  @override
  ComponentKit get components => const MaterialKit();

  static final _dark = ColorScheme.fromSeed(seedColor: orbitViolet, brightness: Brightness.dark).copyWith(
    primary: orbitViolet,
    onPrimary: const Color(0xFF171329),
    primaryContainer: const Color(0xFF3A3170),
    onPrimaryContainer: const Color(0xFFE4DFFF),
    secondary: cosmicCyan,
    onSecondary: const Color(0xFF06232A),
    secondaryContainer: const Color(0xFF0E4A55),
    onSecondaryContainer: const Color(0xFFB8F1F9),
    surface: spaceNavy,
    onSurface: lunarWhite,
    onSurfaceVariant: const Color(0xFFAAB2C7),
    surfaceContainerLowest: const Color(0xFF0C0F19),
    surfaceContainerLow: const Color(0xFF151A27),
    surfaceContainer: const Color(0xFF191E2D),
    surfaceContainerHigh: const Color(0xFF1F2537),
    surfaceContainerHighest: const Color(0xFF242D42),
    outline: const Color(0xFF49516A),
    outlineVariant: const Color(0xFF343B50),
    error: const Color(0xFFFF7185),
    onError: const Color(0xFF3D0712),
  );

  static final _light = ColorScheme.fromSeed(seedColor: orbitViolet, brightness: Brightness.light).copyWith(
    primary: const Color(0xFF6555D9),
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFE6E1FF),
    onPrimaryContainer: const Color(0xFF21175F),
    secondary: const Color(0xFF087E91),
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFCFF4FA),
    onSecondaryContainer: const Color(0xFF00363F),
    surface: lunarWhite,
    onSurface: const Color(0xFF171A29),
    onSurfaceVariant: const Color(0xFF62697C),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: const Color(0xFFEEF0F7),
    surfaceContainerHigh: const Color(0xFFE9EBF5),
    surfaceContainerHighest: const Color(0xFFE2E5F0),
    outline: const Color(0xFF8E94A8),
    outlineVariant: const Color(0xFFD9DCE8),
    error: const Color(0xFFBA1A3A),
    onError: Colors.white,
  );

  @override
  ThemeData build(Brightness brightness, {Color? seed}) {
    final dark = brightness == Brightness.dark;
    final scheme = dark ? _dark : _light;
    RoundedRectangleBorder rounded(double r) => RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
    final medium = rounded(16);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? scheme.surfaceContainer : scheme.surfaceContainerLowest,
        shape: medium,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(style: ButtonStyle(shape: WidgetStatePropertyAll(rounded(10)))),
      textButtonTheme: TextButtonThemeData(style: ButtonStyle(shape: WidgetStatePropertyAll(rounded(10)))),
      outlinedButtonTheme: OutlinedButtonThemeData(style: ButtonStyle(shape: WidgetStatePropertyAll(rounded(10)))),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: medium,
      ),
      dialogTheme: DialogThemeData(backgroundColor: scheme.surfaceContainerHigh, shape: rounded(24)),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(24))),
      ),
      popupMenuTheme: PopupMenuThemeData(color: scheme.surfaceContainerHigh, shape: medium),
      listTileTheme: ListTileThemeData(
        shape: rounded(10),
        selectedColor: scheme.onSecondaryContainer,
        selectedTileColor: scheme.secondaryContainer,
      ),
      chipTheme: ChipThemeData(shape: rounded(10), side: BorderSide(color: scheme.outlineVariant)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.secondary),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: rounded(10)),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        height: 64,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
