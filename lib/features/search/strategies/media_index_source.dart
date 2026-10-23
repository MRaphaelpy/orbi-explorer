import '../../../domain/ports/media_index.dart';
import '../domain/search_query.dart';
import '../domain/search_source.dart';

class MediaIndexSource implements SearchSource {
  final MediaIndex _index;

  const MediaIndexSource(this._index);

  @override
  Stream<SearchEvent> search(SearchQuery query, CancelToken cancel) async* {
    final hits = await _index.query(MediaIndexQuery(
      root: query.root,
      keywords: query.keywords,
      category: query.category,
      minSize: query.minSize,
      maxSize: query.maxSize,
      minDate: query.minDate,
      maxDate: query.maxDate,
      showHidden: query.showHidden,
    ));
    if (cancel.isCancelled) return;
    final batch = [
      for (final h in hits)
        if (query.match(h.path, isDir: false, size: h.size, modifiedMs: h.modified.millisecondsSinceEpoch)
            case final score when score >= 0)
          h.withScore(score),
    ]..sort((a, b) => b.score - a.score);
    yield SearchEvent(batch: batch);
  }
}
