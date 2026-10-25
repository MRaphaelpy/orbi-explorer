import 'package:material_ui/material_ui.dart';

import 'app_layout.dart';
import 'app_theme.dart';
import 'components/component_kit.dart';
import 'components/material_kit.dart';
import '../../l10n/l10n.dart';

const esBlue = Color(0xFF2274E6);
const esLightBlue = Color(0xFF35A4F2);

class ClassicEsTheme implements AppTheme {
  @override
  final AppLayout layout;

  const ClassicEsTheme({required this.layout});

  @override
  String get id => 'classic_es';
  @override
  String name(AppLocalizations l10n) => l10n.classicName;
  @override
  String description(AppLocalizations l10n) => l10n.classicDescription;
  @override
  Color get defaultSeed => esBlue;
  @override
  bool get supportsCustomColor => false;
  @override
  ComponentKit get components => const MaterialKit();

  @override
  ThemeData build(Brightness brightness, {Color? seed}) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: esBlue,
      brightness: brightness,
      primary: dark ? esLightBlue : esBlue,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? const Color(0xFF15181C) : const Color(0xFFF3F5F8),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? const Color(0xFF1E2329) : esBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        titleTextStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: Colors.white),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? const Color(0xFF1F242A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: esBlue, foregroundColor: Colors.white),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: dark ? const Color(0xFF1E2329) : Colors.white,
        elevation: 8,
        height: 64,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
