import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../navigation/nav_destinations.dart';
import '../navigation/window_manager.dart';
import '../settings/app_settings.dart';
import '../storage/volumes_controller.dart';
import '../theming/components/app_components.dart';

class ClassicDrawer extends StatelessWidget {
  const ClassicDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final volumes = context.watch<VolumesController>();
    final windows = context.read<WindowManager>();
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final sections = mainNavigation(
      l10n,
      volumes: volumes.list,
      defaultRoot: volumes.defaultRoot,
      favorites: settings.favorites,
    );

    Widget sectionTitle(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 4),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
          ),
        );

    return Drawer(
      child: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: scheme.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.folder_open_rounded, color: scheme.onPrimary, size: 44),
                const SizedBox(height: 8),
                Text(l10n.appName, style: TextStyle(color: scheme.onPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
                Text(l10n.tagline, style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.85))),
              ],
            ),
          ),
          for (final section in sections) ...[
            sectionTitle(section.title ?? l10n.local),
            for (final item in section.items)
              ListTile(
                leading: Icon(item.icon, color: item.color),
                title: Text(item.label),
                onTap: () => item.open(context, windows),
                onLongPress: section.id == NavSectionId.favorites && item.location?.path != null
                    ? () => settings.toggleFavorite(item.location!.path!)
                    : null,
              ),
            if (section.id == NavSectionId.tools)
              AppSwitchTile(
                leading: const Icon(Icons.visibility_rounded),
                title: Text(l10n.showHidden),
                value: settings.showHidden,
                onChanged: (v) => settings.showHidden = v,
              ),
          ],
        ],
      ),
    );
  }
}
