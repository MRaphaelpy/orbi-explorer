import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../domain/entities/file_category.dart';
import '../../domain/entities/storage_volume.dart';
import '../browser/file_visuals.dart';
import '../navigation/explorer_window.dart';
import '../navigation/location.dart';
import '../settings/app_settings.dart';
import '../storage/volumes_controller.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class ClassicHomeView extends StatelessWidget {
  const ClassicHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final volumes = context.watch<VolumesController>();
    final favorites = context.watch<AppSettings>().favorites;
    final window = context.read<ExplorerWindow>();
    final root = volumes.defaultRoot;

    return RefreshIndicator(
      onRefresh: volumes.refresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.paddingOf(context).bottom),
        children: [
          for (final v in volumes.list) ...[
            _StorageCard(volume: v, onTap: () => window.go(Location.dir(v.path))),
            const SizedBox(height: 10),
          ],
          _Section(
            title: context.l10n.library,
            children: [
              for (final c in FileCategory.values)
                _Shortcut(icon: c.icon, color: c.color, label: context.l10n.category(c), onTap: () => window.go(Location.category(c))),
              _Shortcut(
                icon: Icons.history_rounded,
                color: const Color(0xFF5C6BC0),
                label: context.l10n.recent,
                onTap: () => window.go(const Location.recent()),
              ),
              _Shortcut(
                icon: Icons.download_rounded,
                color: const Color(0xFF29B6F6),
                label: context.l10n.downloads,
                onTap: () => window.go(Location.dir(p.join(root, 'Download'))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Section(
            title: context.l10n.tools,
            children: [
              _Shortcut(
                icon: Icons.apps_rounded,
                color: const Color(0xFF8D6E63),
                label: context.l10n.apps,
                onTap: () => window.go(const Location.apps()),
              ),
              _Shortcut(
                icon: Icons.pie_chart_rounded,
                color: const Color(0xFFEC407A),
                label: context.l10n.analyzer,
                onTap: () => window.go(Location.analyzer(root)),
              ),
              _Shortcut(
                icon: Icons.delete_rounded,
                color: const Color(0xFF78909C),
                label: context.l10n.trash,
                onTap: () => window.go(const Location.trash()),
              ),
              _Shortcut(
                icon: Icons.account_tree_rounded,
                color: const Color(0xFF26C6DA),
                label: context.l10n.rootSlash,
                onTap: () => window.go(const Location.dir('/')),
              ),
            ],
          ),
          if (favorites.isNotEmpty) ...[
            const SizedBox(height: 10),
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(context.l10n.favorites),
                  for (final f in favorites)
                    ListTile(
                      leading: const Icon(Icons.star_rounded, color: folderColor),
                      title: Text(p.basename(f)),
                      subtitle: Text(f, maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () => window.go(Location.dir(f)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StorageCard extends StatelessWidget {
  final StorageVolume volume;
  final VoidCallback onTap;

  const _StorageCard({required this.volume, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (volume.usedFraction * 100).round();
    final warn = volume.usedFraction > 0.9;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(
                  volume.removable ? Icons.sd_card_rounded : Icons.smartphone_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(volume.label, style: theme.textTheme.titleMedium)),
                        Text('$pct%', style: theme.textTheme.titleMedium?.copyWith(color: warn ? Colors.red : null)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AppProgressBar(value: volume.usedFraction, color: warn ? theme.colorScheme.error : null),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.usedOfTotalFree(formatSize(volume.used), formatSize(volume.total), formatSize(volume.free)),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(title),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
              childAspectRatio: 0.9,
              children: children,
            ),
          ],
        ),
      );
}

class _Shortcut extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _Shortcut({required this.icon, required this.color, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 24, backgroundColor: color, child: Icon(icon, color: Colors.white)),
            const SizedBox(height: 6),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
          ],
        ),
      );
}
