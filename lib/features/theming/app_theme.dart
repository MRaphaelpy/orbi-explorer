import 'package:material_ui/material_ui.dart';

import 'app_layout.dart';
import 'components/component_kit.dart';
import '../../l10n/l10n.dart';

abstract interface class AppTheme {
  String get id;

  String name(AppLocalizations l10n);
  String description(AppLocalizations l10n);

  Color get defaultSeed;

  bool get supportsCustomColor;

  ThemeData build(Brightness brightness, {Color? seed});

  ComponentKit get components;

  AppLayout get layout;
}

class ThemeRegistry {
  final List<AppTheme> themes;

  const ThemeRegistry(this.themes);

  AppTheme byId(String? id) => themes.firstWhere((t) => t.id == id, orElse: () => themes.first);
}

final accentChoices = <(String Function(AppLocalizations), Color)>[
  ((l) => l.accentBlue, const Color(0xFF2274E6)),
  ((l) => l.accentViolet, const Color(0xFF6750A4)),
  ((l) => l.accentGreen, const Color(0xFF2E7D32)),
  ((l) => l.accentOrange, const Color(0xFFE8710A)),
  ((l) => l.accentPink, const Color(0xFFD81B60)),
  ((l) => l.accentTeal, const Color(0xFF00897B)),
];
