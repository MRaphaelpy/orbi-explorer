import 'dart:async';

import '../../domain/entities/file_entry.dart';
import 'domain/search_query.dart';
import 'domain/search_source.dart';

class SearchSession {
  final Stream<SearchEvent> events;
  final CancelToken _token;

  SearchSession._(this.events, this._token);

  void cancel() => _token.cancel();
}

class SearchService {
  final SearchPlanner _planner;

  final bool Function(String path) _exclude;

  const SearchService(this._planner, {bool Function(String path)? exclude}) : _exclude = exclude ?? _none;

  static bool _none(String _) => false;

  SearchSession start(SearchQuery query) {
    final token = CancelToken();
    final controller = StreamController<SearchEvent>();
    token.onCancel(() {
      if (!controller.isClosed) controller.close();
    });
    _run(query, token, controller);
    return SearchSession._(controller.stream, token);
  }

  Future<void> _run(SearchQuery query, CancelToken token, StreamController<SearchEvent> out) async {
    final seen = <String>{};
    Future<void> runStep(SearchStep step) async {
      try {
        await for (final e in step.source.search(step.query, token)) {
          if (token.isCancelled) return;
          final fresh = <FileEntry>[
            for (final f in e.batch)
              if (!_exclude(f.path) && seen.add(f.path)) f,
          ];
          out.add(SearchEvent(batch: fresh, scanning: e.scanning, scannedDirs: e.scannedDirs));
        }
      } on Exception {
        if (step.fallback != null && !token.isCancelled) await runStep(step.fallback!);
      }
    }

    for (final step in _planner.plan(query)) {
      if (token.isCancelled) break;
      await runStep(step);
    }
    if (!out.isClosed) await out.close();
  }
}
