import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../features/settings/app_settings.dart';
import '../features/theming/app_layout.dart';
import '../features/theming/app_theme.dart';
import '../features/theming/components/component_kit.dart';
import '../l10n/l10n.dart';
import 'permission_gate.dart';
import 'shell.dart';

class ExploradorApp extends StatelessWidget {
  const ExploradorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final theme = context.read<ThemeRegistry>().byId(settings.themeId);
    final seed = theme.supportsCustomColor && settings.seedColor != null ? Color(settings.seedColor!) : null;
    final kit = theme.components;
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      locale: settings.localeCode == null ? null : Locale(settings.localeCode!),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      theme: theme.build(Brightness.light, seed: seed),
      darkTheme: theme.build(Brightness.dark, seed: seed),
      themeMode: settings.themeMode,
      builder: (context, child) => AppLayoutScope(
        layout: theme.layout,
        child: ComponentKitScope(
          kit: kit,
          child: kit.scope(
            brightness: Theme.of(context).brightness,
            seed: seed ?? theme.defaultSeed,
            child: Builder(
              builder: (context) {
                Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
                return child!;
              },
            ),
          ),
        ),
      ),
      home: const PermissionGate(child: MainShell()),
    );
  }
}
