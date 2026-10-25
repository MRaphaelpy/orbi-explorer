import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart' hide CornerRounding, RoundedPolygon;
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../domain/entities/storage_volume.dart';
import '../navigation/explorer_window.dart';
import '../navigation/location.dart';
import '../navigation/nav_destinations.dart';
import '../navigation/window_manager.dart';
import '../search/domain/search_query.dart';
import '../settings/app_settings.dart';
import '../storage/volumes_controller.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class ExpressiveDrawer extends StatelessWidget {
  const ExpressiveDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final volumes = context.watch<VolumesController>();
    final window = context.watch<ExplorerWindow>();
    final windows = context.read<WindowManager>();
    final m3e = M3ETheme.of(context);
    final drawerTheme = m3e.navigationDrawerTheme;

    final sections = mainNavigation(
      context.l10n,
      volumes: volumes.list,
      defaultRoot: volumes.defaultRoot,
      favorites: settings.favorites,
    );
    final flat = [for (final s in sections) ...s.items];
    final selected = flat.indexWhere((i) => i.location != null && i.location == window.location);
    M3ENavigationDestination destination(NavItem i) =>
        M3ENavigationDestination(label: i.label, icon: Icon(i.icon), selectedIcon: Icon(i.icon));
    final loose = sections.firstWhere((s) => s.id == NavSectionId.local);

    return SizedBox(
      width: drawerTheme.width,
      child: Material(
        color: drawerTheme.containerColor(m3e.colorScheme),
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(28))),
        child: Column(
          children: [
            SafeArea(bottom: false, child: _Header(volume: volumes.primary)),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: M3ENavigationDrawer(
                  destinations: [for (final i in loose.items) destination(i)],
                  sections: [
                    for (final s in sections)
                      if (!identical(s, loose))
                        M3ENavigationDrawerSection(header: s.title, destinations: [for (final i in s.items) destination(i)]),
                  ],
                  selectedIndex: selected,
                  onDestinationSelected: (index) => flat[index].open(context, windows),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final StorageVolume? volume;
  const _Header({required this.volume});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final windows = context.read<WindowManager>();
    final v = volume;

    void go(Location loc) {
      Navigator.of(context).pop();
      windows.open(loc);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              M3EShapeContainer(
                kind: M3EShapeKind.cookie9Sided,
                width: 52,
                height: 52,
                color: scheme.primary,
                child: Icon(Icons.folder_open_rounded, color: scheme.onPrimary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.appName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text(context.l10n.tagline, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (v != null) ...[
            const SizedBox(height: 16),
            Material(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => go(Location.dir(v.path)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(v.label,
                              style: theme.textTheme.titleSmall?.copyWith(color: scheme.onPrimaryContainer)),
                        ),
                        Text('${(v.usedFraction * 100).round()}%',
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer)),
                      ]),
                      const SizedBox(height: 10),
                      M3EProgressIndicator.linearWavy(value: v.usedFraction),
                      const SizedBox(height: 8),
                      Text(
                        context.l10n.freeOfTotal(formatSize(v.free), formatSize(v.total)),
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton.tonal(
                  label: context.l10n.search,
                  icon: Icons.search_rounded,
                  onPressed: () => go(Location.search(SearchQuery(
                    root: context.read<VolumesController>().defaultRoot,
                    showHidden: context.read<AppSettings>().showHidden,
                  ))),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton.tonal(
                  label: context.l10n.window,
                  icon: Icons.add_to_photos_rounded,
                  onPressed: () {
                    Navigator.of(context).pop();
                    windows.open(const Location.home(), newWindow: true);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
