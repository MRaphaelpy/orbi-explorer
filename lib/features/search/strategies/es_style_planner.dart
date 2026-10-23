import '../../../domain/ports/media_index.dart';
import '../domain/search_query.dart';
import '../domain/search_source.dart';

class EsStylePlanner implements SearchPlanner {
  final MediaIndex _index;
  final SearchSource _indexSource;
  final SearchSource _walkSource;

  const EsStylePlanner(this._index, {required this._indexSource, required this._walkSource});

  @override
  List<SearchStep> plan(SearchQuery query) {
    if (query.deep || !query.recursive || !_index.covers(query.root)) {
      return [SearchStep(_walkSource, query)];
    }
    return [
      SearchStep(_walkSource, query.copyWith(recursive: false)),
      SearchStep(_indexSource, query, fallback: SearchStep(_walkSource, query)),
    ];
  }
}
