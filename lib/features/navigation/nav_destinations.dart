import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/file_category.dart';
import '../../domain/entities/storage_volume.dart';
import '../browser/file_visuals.dart';
import '../settings/settings_page.dart';
import 'location.dart';
import 'window_manager.dart';
import '../../l10n/l10n.dart';

class NavItem {
  final String label;
  final IconData icon;
  final Color? color;
  final Location? location;
  final void Function(NavigatorState navigator)? onOpen;

  const NavItem(this.label, this.icon, {this.color, this.location, this.onOpen});

  void open(BuildContext context, WindowManager windows) {
    final navigator = Navigator.of(context);
    navigator.pop();
    if (location != null) windows.open(location!);
    onOpen?.call(navigator);
  }
}

enum NavSectionId { local, favorites, library, tools }

class NavSection {
  final NavSectionId id;
  final String? title;
  final List<NavItem> items;

  const NavSection(this.id, this.title, this.items);
}

List<NavSection> mainNavigation(
  AppLocalizations l10n, {
  required List<StorageVolume> volumes,
  required String defaultRoot,
  required List<String> favorites,
}) =>
    [
      NavSection(NavSectionId.local, null, [
        NavItem(l10n.home, Icons.home_rounded, location: const Location.home()),
        for (final v in volumes)
          NavItem(
            v.label,
            v.removable ? Icons.sd_card_rounded : Icons.smartphone_rounded,
            location: Location.dir(v.path),
          ),
        NavItem(l10n.downloads, Icons.download_rounded, location: Location.dir(p.join(defaultRoot, 'Download'))),
        NavItem(l10n.rootSlash, Icons.account_tree_rounded, location: const Location.dir('/')),
      ]),
      if (favorites.isNotEmpty)
        NavSection(NavSectionId.favorites, l10n.favorites, [
          for (final f in favorites) NavItem(p.basename(f), Icons.star_rounded, color: folderColor, location: Location.dir(f)),
        ]),
      NavSection(NavSectionId.library, l10n.library, [
        for (final c in FileCategory.values) NavItem(l10n.category(c), c.icon, color: c.color, location: Location.category(c)),
        NavItem(l10n.recent, Icons.history_rounded, location: const Location.recent()),
      ]),
      NavSection(NavSectionId.tools, l10n.tools, [
        NavItem(l10n.apps, Icons.apps_rounded, location: const Location.apps()),
        NavItem(l10n.analyzer, Icons.pie_chart_rounded, location: Location.analyzer(defaultRoot)),
        NavItem(l10n.trash, Icons.delete_rounded, location: const Location.trash()),
        NavItem(
          l10n.settings,
          Icons.settings_rounded,
          onOpen: (nav) => nav.push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
        ),
      ]),
    ];
