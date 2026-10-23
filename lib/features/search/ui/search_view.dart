import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../../domain/entities/file_category.dart';
import '../../../domain/entities/file_entry.dart';
import '../../../domain/entities/storage_volume.dart';
import '../../browser/file_list.dart';
import '../../browser/file_visuals.dart';
import '../../browser/selection_bar.dart';
import '../../navigation/explorer_window.dart';
import '../../navigation/location.dart';
import '../../operations/file_operations.dart';
import '../../settings/app_settings.dart';
import '../../storage/volumes_controller.dart';
import '../domain/search_query.dart';
import '../search_service.dart';
import 'search_filters_sheet.dart';
import '../../theming/components/app_components.dart';
import '../../../l10n/l10n.dart';

class SearchView extends StatefulWidget {
  final SearchQuery query;
  const SearchView({super.key, required this.query});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late final _text = TextEditingController(text: widget.query.keywordText);
  final List<FileEntry> _results = [];
  SearchSession? _session;
  StreamSubscription<void>? _sub;
  String? _scanning;
  int _dirs = 0;
  bool _running = false;
  int _version = -1;

  SearchQuery get query => widget.query;

  @override
  void initState() {
    super.initState();
    if (!query.isEmpty) _start();
  }

  @override
  void dispose() {
    _stop();
    _text.dispose();
    super.dispose();
  }

  void _start() {
    _stop();
    setState(() {
      _results.clear();
      _running = true;
      _dirs = 0;
      _scanning = null;
    });
    final session = context.read<SearchService>().start(query);
    _session = session;
    _sub = session.events.listen(
      (e) => setState(() {
        _insertByScore(e.batch);
        _scanning = e.scanning ?? _scanning;
        _dirs = e.scannedDirs > 0 ? e.scannedDirs : _dirs;
      }),
      onDone: () {
        if (mounted) setState(() => _running = false);
      },
    );
  }

  void _insertByScore(List<FileEntry> batch) {
    for (final e in batch) {
      var i = _results.length;
      while (i > 0 && _results[i - 1].score < e.score) {
        i--;
      }
      _results.insert(i, e);
    }
  }

  void _stop() {
    _sub?.cancel();
    _session?.cancel();
    _session = null;
    if (mounted && _running) setState(() => _running = false);
  }

  void _submit(SearchQuery next) {
    context.read<AppSettings>().addSearchHistory(next.keywordText);
    context.read<ExplorerWindow>().replace(Location.search(next));
  }

  @override
  Widget build(BuildContext context) {
    final version = context.select<FileOperations, int>((o) => o.version);
    if (_version != -1 && version != _version && !query.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
    _version = version;

    final window = context.watch<ExplorerWindow>();
    final volumes = context.watch<VolumesController>().list;
    final visible = FileListView.visibleEntries(_results, window.filter);
    return Column(
      children: [
        _searchBox(context),
        _categoryChips(),
        _status(context, volumes),
        Expanded(
          child: query.isEmpty
              ? _history(context)
              : FileListView(
                  entries: _results,
                  emptyText: _running ? context.l10n.searching : context.l10n.nothingFound,
                  subtitle: (e) => _relativeParent(e.path, volumes),
                ),
        ),
        SelectionBar(visible: visible),
      ],
    );
  }

  String _relativeParent(String path, List<StorageVolume> volumes) {
    final dir = p.dirname(path);
    final v = volumeOf(dir, volumes);
    if (v == null) return dir;
    final rel = p.relative(dir, from: v.path);
    return rel == '.' ? v.label : '${v.label}/$rel';
  }

  Widget _searchBox(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                autofocus: query.isEmpty,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: context.l10n.searchHint,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
                onSubmitted: (t) => _submit(query.copyWith(keywordText: t)),
              ),
            ),
            IconButton(
              tooltip: context.l10n.filters,
              icon: Badge(
                isLabelVisible: query.minSize >= 0 || query.maxSize >= 0 || query.minDate >= 0 || query.deep,
                child: const Icon(Icons.tune_rounded),
              ),
              onPressed: () async {
                final next = await showSearchFilters(context, query.copyWith(keywordText: _text.text));
                if (next != null) _submit(next);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChips() {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AppFilterChip(
              label: context.l10n.all,
              selected: query.category == null,
              onSelected: () => _submit(query.copyWith(keywordText: _text.text, clearCategory: true)),
            ),
          ),
          for (final c in FileCategory.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AppFilterChip(
                avatar: Icon(c.icon, size: 18, color: c.color),
                label: context.l10n.category(c),
                selected: query.category == c,
                onSelected: () => _submit(query.copyWith(keywordText: _text.text, category: c)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _status(BuildContext context, List<StorageVolume> volumes) {
    if (query.isEmpty) return const SizedBox.shrink();
    final where = volumeOf(query.root, volumes)?.label ?? query.root;
    final text = _running
        ? (_scanning == null ? context.l10n.searchingIn(where) : context.l10n.searchingDir(p.basename(_scanning!), _dirs))
        : '${context.l10n.resultsIn(_results.length, where)}${query.deep ? ' ${context.l10n.deepSuffix}' : ''}';
    return Column(
      children: [
        if (_running) const AppProgressBar(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
          child: Row(
            children: [
              Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (_running) AppButton.text(label: context.l10n.stop, icon: Icons.stop_rounded, onPressed: _stop),
            ],
          ),
        ),
      ],
    );
  }

  Widget _history(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final history = settings.searchHistory;
    if (history.isEmpty) {
      return Center(child: Text(context.l10n.searchEmptyHint));
    }
    return ListView(
      children: [
        ListTile(
          title: Text(context.l10n.recentSearches, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: AppButton.text(label: context.l10n.clear, onPressed: settings.clearSearchHistory),
        ),
        for (final h in history)
          ListTile(
            leading: const Icon(Icons.history_rounded),
            title: Text(h),
            onTap: () => _submit(query.copyWith(keywordText: h)),
          ),
      ],
    );
  }
}
