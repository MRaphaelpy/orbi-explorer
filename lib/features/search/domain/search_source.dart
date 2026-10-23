import '../../../domain/entities/file_entry.dart';
import 'search_query.dart';

class SearchEvent {
  final List<FileEntry> batch;

  final String? scanning;
  final int scannedDirs;

  const SearchEvent({this.batch = const [], this.scanning, this.scannedDirs = 0});
}

class CancelToken {
  bool _cancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _cancelled;

  void onCancel(void Function() listener) => _listeners.add(listener);

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final l in _listeners) {
      l();
    }
  }
}

abstract interface class SearchSource {
  Stream<SearchEvent> search(SearchQuery query, CancelToken cancel);
}

class SearchStep {
  final SearchSource source;
  final SearchQuery query;
  final SearchStep? fallback;

  const SearchStep(this.source, this.query, {this.fallback});
}

abstract interface class SearchPlanner {
  List<SearchStep> plan(SearchQuery query);
}
