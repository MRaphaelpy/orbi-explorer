import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../features/navigation/explorer_window.dart';
import '../features/navigation/location.dart';
import '../features/navigation/window_manager.dart';
import '../features/operations/file_operations.dart';
import '../features/operations/file_task.dart';
import '../features/search/domain/search_query.dart';
import '../features/settings/app_settings.dart';
import '../features/settings/settings_page.dart';
import '../features/storage/volumes_controller.dart';
import '../features/theming/app_layout.dart';
import '../features/theming/components/app_components.dart';
import 'location_views.dart';
import '../l10n/l10n.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  DateTime? _lastBack;

  void _onBack(BuildContext context, ExplorerWindow window) {
    if (window.back()) return;
    final now = DateTime.now();
    if (_lastBack != null && now.difference(_lastBack!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.pressBackAgain), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wm = context.watch<WindowManager>();
    return ChangeNotifierProvider.value(
      value: wm.active,
      child: Consumer<ExplorerWindow>(
        builder: (context, window, _) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onBack(context, window);
          },
          child: Scaffold(
            drawer: AppLayoutScope.of(context).drawer(),
            appBar: _ExplorerAppBar(window: window),
            body: Column(
              children: [
                Expanded(
                  child: KeyedSubtree(
                    key: ValueKey(Object.hash(window, window.location)),
                    child: buildLocationView(context, window.location),
                  ),
                ),
                const _TaskBanner(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExplorerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final ExplorerWindow window;
  const _ExplorerAppBar({required this.window});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    if (window.selecting) {
      return AppBar(
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: window.clearSelection),
        title: Text(context.l10n.selectedCount(window.selection.length)),
      );
    }
    if (window.filtering) {
      final fg = Theme.of(context).appBarTheme.foregroundColor ?? Theme.of(context).colorScheme.onSurface;
      return AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => window.setFiltering(false)),
        title: TextField(
          autofocus: true,
          style: TextStyle(color: fg),
          cursorColor: fg,
          decoration: InputDecoration(
            hintText: context.l10n.filterHint,
            hintStyle: TextStyle(color: fg.withValues(alpha: 0.7)),
            border: InputBorder.none,
            filled: false,
          ),
          onChanged: window.setFilter,
        ),
      );
    }

    final loc = window.location;
    final volumes = context.watch<VolumesController>();
    final windows = context.watch<WindowManager>().windows.length;
    return AppBar(
      leading: Builder(
        builder: (ctx) => IconButton(icon: const Icon(Icons.menu_rounded), onPressed: () => Scaffold.of(ctx).openDrawer()),
      ),
      title: Text(loc.title(context.l10n, volumes.list), overflow: TextOverflow.ellipsis),
      actions: [
        if (!hidesSearch(loc.kind))
          IconButton(
            tooltip: context.l10n.search,
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              if (filtersInPlace(loc.kind)) return window.setFiltering(true);
              final root = loc.kind == LocationKind.dir ? loc.path! : volumes.defaultRoot;
              final showHidden = context.read<AppSettings>().showHidden;
              window.go(Location.search(SearchQuery(root: root, showHidden: showHidden)));
            },
          ),
        IconButton(
          tooltip: context.l10n.windows,
          onPressed: () => _showWindows(context),
          icon: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.crop_square_rounded, size: 26),
              Text('$windows', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const _OverflowMenu(),
      ],
    );
  }

  void _showWindows(BuildContext context) {
    final wm = context.read<WindowManager>();
    final volumes = context.read<VolumesController>().list;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: wm,
        builder: (ctx, _) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ctx.l10n.windows, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (var i = 0; i < wm.windows.length; i++)
                      ListTile(
                        selected: i == wm.activeIndex,
                        leading: const Icon(Icons.web_asset_rounded),
                        title: Text(wm.windows[i].location.title(ctx.l10n, volumes)),
                        subtitle: wm.windows[i].location.path == null ? null : Text(wm.windows[i].location.path!),
                        trailing: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => wm.close(i)),
                        onTap: () {
                          wm.switchTo(i);
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.add_rounded),
                title: Text(ctx.l10n.newWindow),
                onTap: () {
                  wm.open(const Location.home(), newWindow: true);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverflowMenu extends StatelessWidget {
  const _OverflowMenu();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final grid = s.viewMode == ViewMode.grid;
    return PopupMenuButton<VoidCallback>(
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => s.viewMode = grid ? ViewMode.list : ViewMode.grid,
          child: ListTile(
            leading: Icon(grid ? Icons.view_list_rounded : Icons.grid_view_rounded),
            title: Text(grid ? context.l10n.viewAsList : context.l10n.viewAsGrid),
          ),
        ),
        PopupMenuItem(
          value: () => showSortDialog(context),
          child: ListTile(leading: const Icon(Icons.sort_rounded), title: Text(context.l10n.sort)),
        ),
        PopupMenuItem(
          value: () => s.showHidden = !s.showHidden,
          child: ListTile(
            leading: Icon(s.showHidden ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded),
            title: Text(context.l10n.showHidden),
          ),
        ),
        PopupMenuItem(
          value: () => context.read<FileOperations>().changed(),
          child: ListTile(leading: const Icon(Icons.refresh_rounded), title: Text(context.l10n.refresh)),
        ),
        PopupMenuItem(
          value: () => context.read<WindowManager>().open(const Location.home(), newWindow: true),
          child: ListTile(leading: const Icon(Icons.add_box_outlined), title: Text(context.l10n.newWindow)),
        ),
        PopupMenuItem(
          value: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
          child: ListTile(leading: const Icon(Icons.settings_rounded), title: Text(context.l10n.settings)),
        ),
      ],
    );
  }
}

Future<void> showSortDialog(BuildContext context) => showDialog<void>(
      context: context,
      builder: (ctx) => Consumer<AppSettings>(
        builder: (ctx, s, _) => AlertDialog(
          title: Text(ctx.l10n.sortBy),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioGroup<SortBy>(
                groupValue: s.sortBy,
                onChanged: (v) => s.sortBy = v!,
                child: Column(children: [for (final b in SortBy.values) RadioListTile<SortBy>(value: b, title: Text(ctx.l10n.sortLabel(b)))]),
              ),
              const Divider(),
              AppSwitchTile(title: Text(ctx.l10n.ascending), value: s.sortAscending, onChanged: (v) => s.sortAscending = v),
              AppSwitchTile(title: Text(ctx.l10n.foldersFirst), value: s.foldersFirst, onChanged: (v) => s.foldersFirst = v),
            ],
          ),
          actions: [AppButton.text(label: ctx.l10n.ok, onPressed: () => Navigator.pop(ctx))],
        ),
      ),
    );

class _TaskBanner extends StatelessWidget {
  const _TaskBanner();

  @override
  Widget build(BuildContext context) {
    final task = context.select<FileOperations, FileTask?>((o) => o.running);
    if (task == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: task,
      builder: (context, _) {
        final frac = task.fraction;
        return Material(
          elevation: 6,
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${context.l10n.task(task.kind)}${frac == null ? '' : ' — ${(frac * 100).toStringAsFixed(0)}%'}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (task.current.isNotEmpty) Text(task.current, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        AppProgressBar(value: frac),
                      ],
                    ),
                  ),
                  IconButton(tooltip: context.l10n.cancel, icon: const Icon(Icons.close_rounded), onPressed: task.cancel),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
