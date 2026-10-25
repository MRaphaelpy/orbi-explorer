import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../settings/app_settings.dart';
import 'app_theme.dart';
import 'components/app_components.dart';
import '../../l10n/l10n.dart';

class ThemeSettingsPage extends StatelessWidget {
  const ThemeSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final registry = context.read<ThemeRegistry>();
    final current = registry.byId(s.themeId);
    final scheme = Theme.of(context).colorScheme;

    Widget header(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(t, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.theme)),
      body: ListView(
        padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: _ThemePreview()),
          header(context.l10n.style),
          for (final t in registry.themes)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _StyleOption(theme: t, selected: t.id == current.id, onTap: () => s.themeId = t.id),
            ),
          if (current.supportsCustomColor) ...[
            header(context.l10n.accentColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final (name, color) in accentChoices)
                    _Swatch(
                      name: name(context.l10n),
                      color: color,
                      selected: (s.seedColor ?? current.defaultSeed.toARGB32()) == color.toARGB32(),
                      onTap: () => s.seedColor = color.toARGB32(),
                    ),
                ],
              ),
            ),
          ],
          header(context.l10n.mode),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto_rounded), label: Text(context.l10n.modeSystem)),
                ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_rounded), label: Text(context.l10n.modeLight)),
                ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_rounded), label: Text(context.l10n.modeDark)),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => s.themeMode = v.first,
            ),
          ),
        ],
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  final AppTheme theme;
  final bool selected;
  final VoidCallback onTap;

  const _StyleOption({required this.theme, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sample = theme.build(Theme.of(context).brightness).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Row(children: [
                for (final c in [sample.primary, sample.secondaryContainer, sample.tertiary])
                  Container(
                    width: 18,
                    height: 36,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(9)),
                  ),
              ]),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(theme.name(context.l10n), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(theme.description(context.l10n), style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({required this.name, required this.color, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Tooltip(
        message: name,
        child: InkResponse(
          onTap: onTap,
          radius: 32,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(selected ? 16 : 26),
              border: selected ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3) : null,
            ),
            child: selected ? const Icon(Icons.check_rounded, color: Colors.white) : null,
          ),
        ),
      );
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: theme.appBarTheme.backgroundColor ?? scheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Icon(Icons.menu_rounded, color: theme.appBarTheme.foregroundColor),
              const SizedBox(width: 16),
              Text(context.l10n.previewStorage, style: theme.appBarTheme.titleTextStyle),
              const Spacer(),
              Icon(Icons.search_rounded, color: theme.appBarTheme.foregroundColor),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.folder_rounded, color: scheme.primary, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('DCIM', style: theme.textTheme.titleMedium),
                      Text(context.l10n.filesCount(128), style: theme.textTheme.bodySmall),
                    ]),
                  ),
                  AppSwitch(value: true, onChanged: (_) {}),
                ]),
                const SizedBox(height: 12),
                const AppProgressBar(value: 0.62),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  AppFilterChip(label: context.l10n.catImages, selected: true, onSelected: () {}),
                  AppFilterChip(label: context.l10n.catVideos, selected: false, onSelected: () {}),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  AppButton(label: context.l10n.paste, onPressed: () {}),
                  const SizedBox(width: 8),
                  AppButton.text(label: context.l10n.cancel, onPressed: () {}),
                  const Spacer(),
                  AppFab(icon: Icons.add_rounded, onPressed: () {}),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
