import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';
import '../browser/file_list.dart';
import '../browser/selection_bar.dart';
import '../browser/sorting.dart';
import '../navigation/explorer_window.dart';
import '../operations/file_operations.dart';
import '../settings/app_settings.dart';
import '../storage/volumes_controller.dart';
import 'category_repository.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class CategoryView extends StatefulWidget {
  final FileCategory? category;
  const CategoryView({super.key, required this.category});

  @override
  State<CategoryView> createState() => _CategoryViewState();
}

class _CategoryViewState extends State<CategoryView> {
  List<FileEntry>? _entries;
  bool _refreshing = false;
  int _version = -1;

  Future<void> _load({bool useCache = true}) async {
    final repo = context.read<CategoryRepository>();
    final root = context.read<VolumesController>().defaultRoot;
    if (useCache) {
      final cached = await repo.cached(widget.category);
      if (cached != null && mounted) setState(() => _entries = cached);
    }
    if (mounted) setState(() => _refreshing = true);
    final fresh = await repo.refresh(widget.category, root);
    if (mounted) {
      setState(() {
        _entries = fresh;
        _refreshing = false;
      });
    }
  }

  List<FileEntry> _sorted(List<FileEntry> list, AppSettings settings) {
    final copy = [...list];
    if (widget.category == null) {
      copy.sort((a, b) => b.modified.compareTo(a.modified));
    } else {
      settings.sort(copy);
    }
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final version = context.select<FileOperations, int>((o) => o.version);
    if (version != _version) {
      final first = _version == -1;
      _version = version;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load(useCache: first));
    }
    final settings = context.watch<AppSettings>();
    final window = context.watch<ExplorerWindow>();
    final entries = _entries == null ? null : _sorted(_entries!, settings);
    return Column(
      children: [
        if (_refreshing) const AppProgressBar(),
        Expanded(
          child: entries == null
              ? const AppLoading()
              : FileListView(
                  entries: entries,
                  emptyText: context.l10n.noFiles,
                  onRefresh: () => _load(useCache: false),
                  header: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: Text(context.l10n.filesCount(entries.length), style: Theme.of(context).textTheme.labelLarge),
                  ),
                ),
        ),
        if (entries != null) SelectionBar(visible: FileListView.visibleEntries(entries, window.filter)),
      ],
    );
  }
}
