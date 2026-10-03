import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../domain/entities/trash_item.dart';
import '../../domain/ports/trash_repository.dart';
import '../actions/dialogs.dart';
import '../browser/file_visuals.dart';
import '../navigation/explorer_window.dart';
import '../operations/file_operations.dart';
import '../search/domain/search_query.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class TrashView extends StatefulWidget {
  const TrashView({super.key});

  @override
  State<TrashView> createState() => _TrashViewState();
}

class _TrashViewState extends State<TrashView> {
  List<TrashItem>? _items;
  int _version = -1;

  Future<void> _load() async {
    final items = await context.read<TrashRepository>().list();
    if (mounted) setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    final version = context.select<FileOperations, int>((o) => o.version);
    if (version != _version) {
      _version = version;
      _load();
    }
    final window = context.watch<ExplorerWindow>();
    final items = _items;
    if (items == null) return const AppLoading();
    final q = SearchQuery(root: '', keywordText: window.filter);
    final visible = [for (final i in items) if (q.scoreName(i.name) >= 0) i];
    final selected = [for (final i in visible) if (window.selection.contains(i.storedPath)) i];

    return Column(
      children: [
        Expanded(
          child: visible.isEmpty
              ? Center(child: Text(context.l10n.trashEmpty))
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (ctx, i) {
                    final item = visible[i];
                    final isSelected = window.selection.contains(item.storedPath);
                    return ListTile(
                      selected: isSelected,
                      leading: Icon(iconFor(item.originalPath, isDir: item.isDir),
                          color: colorFor(item.originalPath, isDir: item.isDir), size: 36),
                      title: Text(item.name),
                      subtitle: Text(
                        '${p.dirname(item.originalPath)}\n${context.l10n.deletedOn(formatDate(item.deletedAt))}'
                        '${item.isDir ? '' : ' · ${formatSize(item.size)}'}',
                      ),
                      isThreeLine: true,
                      trailing: isSelected ? const Icon(Icons.check_circle_rounded) : null,
                      onTap: () => window.toggle(item.storedPath),
                      onLongPress: () => window.toggle(item.storedPath),
                    );
                  },
                ),
        ),
        BottomAppBar(
          child: Row(
            children: [
              if (selected.isNotEmpty) ...[
                Expanded(
                  child: AppButton.text(
                    label: context.l10n.restoreCount(selected.length),
                    icon: Icons.restore_rounded,
                    onPressed: () => _restore(selected),
                  ),
                ),
                Expanded(
                  child: AppButton.text(
                    label: context.l10n.delete,
                    icon: Icons.delete_forever_rounded,
                    onPressed: () => _deleteForever(selected),
                  ),
                ),
              ] else
                Expanded(
                  child: AppButton.text(
                    label: context.l10n.emptyTrash,
                    icon: Icons.delete_sweep_rounded,
                    onPressed: items.isEmpty ? null : () => _deleteForever(items),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _restore(List<TrashItem> items) async {
    final ops = context.read<FileOperations>();
    context.read<ExplorerWindow>().clearSelection();
    for (final i in items) {
      await ops.restoreFromTrash(i);
    }
    if (mounted) showMessage(context, context.l10n.restoredCount(items.length));
  }

  Future<void> _deleteForever(List<TrashItem> items) async {
    final ok = await confirm(
      context,
      title: context.l10n.deleteForever,
      message: context.l10n.deleteForeverMessage(items.length),
      ok: context.l10n.delete,
    );
    if (!ok || !mounted) return;
    final ops = context.read<FileOperations>();
    context.read<ExplorerWindow>().clearSelection();
    for (final i in items) {
      await ops.deleteFromTrash(i);
    }
  }
}
