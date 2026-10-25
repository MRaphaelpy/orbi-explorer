import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../theming/app_theme.dart';
import '../theming/components/app_components.dart';
import '../theming/theme_settings_page.dart';
import 'app_settings.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final l10n = context.l10n;
    Widget header(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(t, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          header(l10n.appearance),
          ListTile(
            leading: const Icon(Icons.palette_rounded),
            title: Text(l10n.theme),
            subtitle: Text(context.read<ThemeRegistry>().byId(s.themeId).name(l10n)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ThemeSettingsPage())),
          ),
          ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(l10n.language),
            subtitle: Text(supportedLanguages[s.localeCode] ?? l10n.systemLanguage),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickLanguage(context, s),
          ),
          AppSwitchTile(
            title: Text(l10n.gridView),
            value: s.viewMode == ViewMode.grid,
            onChanged: (v) => s.viewMode = v ? ViewMode.grid : ViewMode.list,
          ),
          AppSwitchTile(
            title: Text(l10n.thumbnails),
            value: s.showThumbnails,
            onChanged: (v) => s.showThumbnails = v,
          ),
          header(l10n.files),
          AppSwitchTile(title: Text(l10n.showHiddenFiles), value: s.showHidden, onChanged: (v) => s.showHidden = v),
          AppSwitchTile(title: Text(l10n.foldersFirst), value: s.foldersFirst, onChanged: (v) => s.foldersFirst = v),
          AppSwitchTile(
            title: Text(l10n.useTrash),
            subtitle: Text(l10n.useTrashHint),
            value: s.useTrash,
            onChanged: (v) => s.useTrash = v,
          ),
          ListTile(
            title: Text(l10n.clearSearchHistory),
            onTap: () {
              s.clearSearchHistory();
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.historyCleared)));
            },
          ),
          header(l10n.privacy),
          ListTile(
            leading: const Icon(Icons.wifi_off_rounded),
            title: Text(l10n.noInternet),
            subtitle: Text(l10n.noInternetHint),
          ),
          header(l10n.about),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l10n.appName),
            subtitle: Text(l10n.aboutText),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context, AppSettings s) async {
    const system = '';
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(ctx.l10n.language),
        children: [
          RadioGroup<String>(
            groupValue: s.localeCode ?? system,
            onChanged: (v) => Navigator.pop(ctx, v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(value: system, title: Text(ctx.l10n.systemLanguage)),
                for (final MapEntry(key: code, value: name) in supportedLanguages.entries)
                  RadioListTile<String>(value: code, title: Text(name)),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked != null) s.localeCode = picked == system ? null : picked;
  }
}
