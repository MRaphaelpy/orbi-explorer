import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../domain/entities/file_entry.dart';
import '../navigation/explorer_window.dart';
import '../search/domain/search_query.dart';
import '../settings/app_settings.dart';
import 'file_thumbnail.dart';
import 'open_entry.dart';
import '../../l10n/l10n.dart';

class FileListView extends StatelessWidget {
  final List<FileEntry> entries;
  final String? emptyText;

  final String Function(FileEntry)? subtitle;
  final Future<void> Function()? onRefresh;
  final Widget? header;

  const FileListView({
    super.key,
    required this.entries,
    this.emptyText,
    this.subtitle,
    this.onRefresh,
    this.header,
  });

  static List<FileEntry> visibleEntries(List<FileEntry> entries, String filter) {
    if (filter.trim().isEmpty) return entries;
    final q = SearchQuery(root: '', keywordText: filter);
    return [for (final e in entries) if (q.scoreName(e.name) >= 0) e];
  }

  @override
  Widget build(BuildContext context) {
    final window = context.watch<ExplorerWindow>();
    final settings = context.watch<AppSettings>();
    final visible = visibleEntries(entries, window.filter);

    void tap(FileEntry e) =>
        window.selecting ? window.toggle(e.path) : openEntry(context, e, siblings: visible);

    Widget body;
    if (visible.isEmpty) {
      body = ListView(children: [
        ?header,
        const SizedBox(height: 120),
        Icon(Icons.folder_off_outlined, size: 64, color: Theme.of(context).disabledColor),
        const SizedBox(height: 12),
        Center(child: Text(emptyText ?? context.l10n.emptyFolder, style: TextStyle(color: Theme.of(context).disabledColor))),
      ]);
    } else if (settings.viewMode == ViewMode.grid) {
      body = CustomScrollView(slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 110,
              mainAxisExtent: 118,
            ),
            itemCount: visible.length,
            itemBuilder: (ctx, i) => _GridTile(
              entry: visible[i],
              selected: window.selection.contains(visible[i].path),
              preview: settings.showThumbnails,
              onTap: () => tap(visible[i]),
              onLongPress: () => window.toggle(visible[i].path),
            ),
          ),
        ),
      ]);
    } else {
      final hasHeader = header != null;
      body = ListView.builder(
        itemCount: visible.length + (hasHeader ? 1 : 0),
        itemBuilder: (ctx, index) {
          if (hasHeader && index == 0) return header!;
          final e = visible[index - (hasHeader ? 1 : 0)];
          return _ListTile(
            entry: e,
            subtitle: subtitle?.call(e),
            selected: window.selection.contains(e.path),
            preview: settings.showThumbnails,
            onTap: () => tap(e),
            onLongPress: () => window.toggle(e.path),
          );
        },
      );
    }
    return onRefresh == null ? body : RefreshIndicator(onRefresh: onRefresh!, child: body);
  }
}

class _ListTile extends StatelessWidget {
  final FileEntry entry;
  final String? subtitle;
  final bool selected;
  final bool preview;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ListTile({
    required this.entry,
    required this.subtitle,
    required this.selected,
    required this.preview,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final details = [formatDate(entry.modified), if (!entry.isDir) formatSize(entry.size)].join('   ');
    return ListTile(
      selected: selected,
      selectedTileColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
      leading: FileThumbnail(entry: entry, size: 42, showPreview: preview),
      title: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle == null ? details : '$subtitle\n$details', maxLines: 2, overflow: TextOverflow.ellipsis),
      isThreeLine: subtitle != null,
      trailing: selected ? Icon(Icons.check_circle_rounded, color: Theme.of(context).colorScheme.primary) : null,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class _GridTile extends StatelessWidget {
  final FileEntry entry;
  final bool selected;
  final bool preview;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _GridTile({
    required this.entry,
    required this.selected,
    required this.preview,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.14) : null,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            Stack(
              children: [
                FileThumbnail(entry: entry, size: 64, showPreview: preview),
                if (selected) Positioned(right: 0, top: 0, child: Icon(Icons.check_circle_rounded, color: primary)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              entry.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
