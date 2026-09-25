import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../domain/entities/file_entry.dart';
import '../../domain/ports/file_system.dart';
import '../actions/dialogs.dart';
import '../navigation/explorer_window.dart';
import '../operations/clipboard.dart';
import '../operations/file_operations.dart';
import '../settings/app_settings.dart';
import 'file_list.dart';
import 'path_bar.dart';
import 'selection_bar.dart';
import 'sorting.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class DirectoryView extends StatefulWidget {
  final String path;
  const DirectoryView({super.key, required this.path});

  @override
  State<DirectoryView> createState() => _DirectoryViewState();
}

class _DirectoryViewState extends State<DirectoryView> {
  List<FileEntry>? _entries;
  String? _error;
  int _loadedVersion = -1;

  Future<void> _load() async {
    final fs = context.read<FileSystemProvider>();
    final settings = context.read<AppSettings>();
    try {
      final list = await fs.list(widget.path, showHidden: settings.showHidden);
      settings.sort(list);
      if (mounted) {
        setState(() {
          _entries = list;
          _error = null;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _entries = const [];
          _error = context.l10n.openFolderFailed(context.l10n.error(e));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final version = context.select<FileOperations, int>((o) => o.version);
    final settings = context.watch<AppSettings>();
    final key = Object.hash(version, settings.showHidden, settings.sortBy, settings.sortAscending, settings.foldersFirst);
    if (key != _loadedVersion) {
      _loadedVersion = key;
      _load();
    }

    final entries = _entries;
    final window = context.watch<ExplorerWindow>();
    final visible = entries == null ? const <FileEntry>[] : FileListView.visibleEntries(entries, window.filter);
    return Scaffold(
      body: Column(
        children: [
          PathBar(path: widget.path),
          Expanded(
            child: entries == null
                ? const AppLoading()
                : _error != null
                    ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)))
                    : FileListView(entries: entries, onRefresh: _load),
          ),
          if (window.selecting) SelectionBar(visible: visible) else _PasteBar(destDir: widget.path),
        ],
      ),
      floatingActionButton: window.selecting
          ? null
          : AppFab(icon: Icons.add_rounded, tooltip: context.l10n.newItem, onPressed: () => _create(context)),
    );
  }

  Future<void> _create(BuildContext context) async {
    final ops = context.read<FileOperations>();
    final kind = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.create_new_folder_rounded),
            title: Text(ctx.l10n.newFolder),
            onTap: () => Navigator.pop(ctx, 'folder'),
          ),
          ListTile(
            leading: const Icon(Icons.note_add_rounded),
            title: Text(ctx.l10n.newFile),
            onTap: () => Navigator.pop(ctx, 'file'),
          ),
        ]),
      ),
    );
    if (kind == null || !context.mounted) return;
    final folder = kind == 'folder';
    final name = await askFileName(context, title: folder ? context.l10n.newFolder : context.l10n.newFile, initial: folder ? '' : '${context.l10n.newFile}.txt');
    if (name == null || !context.mounted) return;
    try {
      folder ? await ops.createFolder(widget.path, name) : await ops.createFile(widget.path, name);
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, context.l10n.createFailed(context.l10n.error(e)));
    }
  }
}

class _PasteBar extends StatelessWidget {
  final String destDir;
  const _PasteBar({required this.destDir});

  @override
  Widget build(BuildContext context) {
    final clipboard = context.watch<FileClipboard>();
    if (clipboard.isEmpty) return const SizedBox.shrink();
    final n = clipboard.paths.length;
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Icon(clipboard.isCut ? Icons.content_cut_rounded : Icons.copy_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  n == 1 ? p.basename(clipboard.paths.first) : context.l10n.itemsCount(n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppButton.text(label: context.l10n.cancel, onPressed: clipboard.clear),
              AppButton(label: context.l10n.paste, icon: Icons.content_paste_rounded, onPressed: () => _paste(context, clipboard)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _paste(BuildContext context, FileClipboard clipboard) async {
    final ops = context.read<FileOperations>();
    final paths = clipboard.paths;
    final move = clipboard.isCut;
    clipboard.clear();
    final task = await ops.transfer(paths, destDir, move: move, resolver: dialogConflictResolver(context));
    if (context.mounted) {
      reportErrors(context, task.errors, success: task.isCancelled ? context.l10n.cancelled : (move ? context.l10n.moved : context.l10n.copied));
    }
  }
}
