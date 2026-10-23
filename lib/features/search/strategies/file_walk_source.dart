import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../../domain/entities/file_entry.dart';
import '../domain/search_query.dart';
import '../domain/search_source.dart';

class FileWalkSource implements SearchSource {
  final List<String> excludedDirNames;

  const FileWalkSource({this.excludedDirNames = const []});

  @override
  Stream<SearchEvent> search(SearchQuery query, CancelToken cancel) {
    final controller = StreamController<SearchEvent>();
    final port = ReceivePort();
    Isolate? isolate;

    void close() {
      port.close();
      isolate?.kill(priority: Isolate.immediate);
      if (!controller.isClosed) controller.close();
    }

    cancel.onCancel(close);
    port.listen((msg) {
      if (msg == null) return close();
      final m = msg as Map;
      controller.add(SearchEvent(
        batch: [for (final e in m['batch'] as List) FileEntry.fromMap(e as Map)],
        scanning: m['scanning'] as String?,
        scannedDirs: m['dirs'] as int,
      ));
    });
    Isolate.spawn(_walk, _WalkArgs(port.sendPort, query.toPattern(), query.showHidden, excludedDirNames)).then((i) {
      if (cancel.isCancelled) {
        i.kill(priority: Isolate.immediate);
      } else {
        isolate = i;
      }
    });
    return controller.stream;
  }
}

class _WalkArgs {
  final SendPort port;
  final String pattern;
  final bool showHidden;
  final List<String> excluded;

  const _WalkArgs(this.port, this.pattern, this.showHidden, this.excluded);
}

void _walk(_WalkArgs args) {
  final query = SearchQuery.fromPattern(args.pattern, showHidden: args.showHidden);
  final queue = Queue<String>()..add(query.root);
  final visited = <String>{};
  final pending = <Map<String, Object>>[];
  var dirs = 0;
  var lastFlush = DateTime.now();
  String? current;

  void flush({bool force = false}) {
    final now = DateTime.now();
    if (!force && now.difference(lastFlush).inMilliseconds < 120) return;
    pending.sort((a, b) => (b['score'] as int) - (a['score'] as int));
    args.port.send({'batch': List.of(pending), 'scanning': current, 'dirs': dirs});
    pending.clear();
    lastFlush = now;
  }

  while (queue.isNotEmpty) {
    final dir = queue.removeFirst();
    try {
      if (!visited.add(Directory(dir).resolveSymbolicLinksSync())) continue;
    } on FileSystemException {
      continue;
    }
    current = dir;
    dirs++;

    final List<FileSystemEntity> children;
    try {
      children = Directory(dir).listSync(followLinks: false);
    } on FileSystemException {
      continue;
    }
    for (final e in children) {
      if (e is Link) continue;
      final name = p.basename(e.path);
      if (!query.showHidden && name.startsWith('.')) continue;
      final isDir = e is Directory;
      if (isDir && args.excluded.contains(name)) continue;
      if (isDir && query.recursive) queue.add(e.path);

      if (query.scoreName(name) < 0) continue;
      final FileStat stat;
      try {
        stat = e.statSync();
      } on FileSystemException {
        continue;
      }
      final size = isDir ? 0 : stat.size;
      final modified = stat.modified.millisecondsSinceEpoch;
      final score = query.match(e.path, isDir: isDir, size: size, modifiedMs: modified);
      if (score < 0) continue;
      pending.add({'path': e.path, 'isDir': isDir, 'size': size, 'modified': modified, 'score': score});
    }
    flush();
  }
  current = null;
  flush(force: true);
  args.port.send(null);
}
