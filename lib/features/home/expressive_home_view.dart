import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart' hide CornerRounding, RoundedPolygon;
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../domain/entities/file_category.dart';
import '../../domain/entities/storage_volume.dart';
import '../browser/file_visuals.dart';
import '../navigation/explorer_window.dart';
import '../navigation/location.dart';
import '../search/domain/search_query.dart';
import '../settings/app_settings.dart';
import '../storage/volumes_controller.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

const _categoryShapes = {
  FileCategory.image: M3EShapeKind.flower,
  FileCategory.music: M3EShapeKind.cookie9Sided,
  FileCategory.video: M3EShapeKind.softBurst,
  FileCategory.document: M3EShapeKind.cookie4Sided,
  FileCategory.apk: M3EShapeKind.clover4Leaf,
  FileCategory.archive: M3EShapeKind.puffyDiamond,
};

class ExpressiveHomeView extends StatelessWidget {
  const ExpressiveHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final volumes = context.watch<VolumesController>();
    final settings = context.watch<AppSettings>();
    final window = context.read<ExplorerWindow>();
    final theme = Theme.of(context);
    final root = volumes.defaultRoot;
    final free = volumes.list.fold<int>(0, (sum, v) => sum + v.free);

    return RefreshIndicator(
      onRefresh: volumes.refresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 20, 16, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          Text(context.l10n.yourFiles, style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(context.l10n.freeOnDevice(formatSize(free)), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          _SearchPill(
            onTap: () => window.go(Location.search(SearchQuery(root: root, showHidden: settings.showHidden))),
          ),
          const SizedBox(height: 20),
          for (final v in volumes.list) ...[
            _StorageCard(volume: v, onTap: () => window.go(Location.dir(v.path))),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          _SectionTitle(context.l10n.library),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.92,
            children: [
              for (final c in FileCategory.values)
                _ShapeTile(
                  shape: _categoryShapes[c]!,
                  color: c.color,
                  icon: c.icon,
                  label: context.l10n.category(c),
                  onTap: () => window.go(Location.category(c)),
                ),
              _ShapeTile(
                shape: M3EShapeKind.sunny,
                color: const Color(0xFF5C6BC0),
                icon: Icons.history_rounded,
                label: context.l10n.recent,
                onTap: () => window.go(const Location.recent()),
              ),
              _ShapeTile(
                shape: M3EShapeKind.arch,
                color: const Color(0xFF0288D1),
                icon: Icons.download_rounded,
                label: context.l10n.downloads,
                onTap: () => window.go(Location.dir(p.join(root, 'Download'))),
              ),
              _ShapeTile(
                shape: M3EShapeKind.gem,
                color: const Color(0xFF00897B),
                icon: Icons.account_tree_rounded,
                label: context.l10n.rootSlash,
                onTap: () => window.go(const Location.dir('/')),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionTitle(context.l10n.tools),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton.tonal(label: context.l10n.apps, icon: Icons.apps_rounded, onPressed: () => window.go(const Location.apps())),
              AppButton.tonal(
                label: context.l10n.analyzer,
                icon: Icons.pie_chart_rounded,
                onPressed: () => window.go(Location.analyzer(root)),
              ),
              AppButton.tonal(label: context.l10n.trash, icon: Icons.delete_rounded, onPressed: () => window.go(const Location.trash())),
            ],
          ),
          if (settings.favorites.isNotEmpty) ...[
            const SizedBox(height: 24),
            _SectionTitle(context.l10n.favorites),
            for (final f in settings.favorites)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: theme.colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(Icons.star_rounded, color: folderColor),
                    title: Text(p.basename(f)),
                    subtitle: Text(f, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => window.go(Location.dir(f)),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _SearchPill extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 20),
              Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
              const SizedBox(width: 14),
              Text(context.l10n.searchDevice, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 16)),
            ],
          ),
        ),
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
    final scheme = theme.colorScheme;
    final background = volume.removable ? scheme.tertiaryContainer : scheme.primaryContainer;
    final foreground = volume.removable ? scheme.onTertiaryContainer : scheme.onPrimaryContainer;
    final accent = volume.removable ? scheme.tertiary : scheme.primary;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(32),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  M3EShapeContainer(
                    kind: volume.removable ? M3EShapeKind.pill : M3EShapeKind.softBoom,
                    width: 48,
                    height: 48,
                    color: accent,
                    child: Icon(
                      volume.removable ? Icons.sd_card_rounded : Icons.smartphone_rounded,
                      color: volume.removable ? scheme.onTertiary : scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(volume.label, style: theme.textTheme.titleMedium?.copyWith(color: foreground)),
                  ),
                  Text(
                    '${(volume.usedFraction * 100).round()}%',
                    style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: foreground),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              M3EProgressIndicator.linearWavy(value: volume.usedFraction, color: accent),
              const SizedBox(height: 10),
              Text(
                context.l10n.usedFreeOfTotal(formatSize(volume.used), formatSize(volume.free), formatSize(volume.total)),
                style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShapeTile extends StatelessWidget {
  final M3EShapeKind shape;
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShapeTile({
    required this.shape,
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            M3EShapeContainer(
              kind: shape,
              width: 68,
              height: 68,
              color: color,
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 8),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      );
}
