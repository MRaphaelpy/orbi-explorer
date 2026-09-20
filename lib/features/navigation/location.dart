import 'package:path/path.dart' as p;

import '../../domain/entities/file_category.dart';
import '../../domain/entities/storage_volume.dart';
import '../search/domain/search_query.dart';
import '../../l10n/l10n.dart';

enum LocationKind { home, dir, category, recent, search, apps, trash, analyzer }

class Location {
  final LocationKind kind;
  final String? path;
  final FileCategory? category;
  final SearchQuery? query;

  const Location._(this.kind, {this.path, this.category, this.query});

  const Location.home() : this._(LocationKind.home);
  const Location.dir(String path) : this._(LocationKind.dir, path: path);
  const Location.category(FileCategory c) : this._(LocationKind.category, category: c);
  const Location.recent() : this._(LocationKind.recent);
  const Location.search(SearchQuery q) : this._(LocationKind.search, query: q);
  const Location.apps() : this._(LocationKind.apps);
  const Location.trash() : this._(LocationKind.trash);
  const Location.analyzer(String path) : this._(LocationKind.analyzer, path: path);

  String title(AppLocalizations l10n, List<StorageVolume> volumes) => switch (kind) {
        LocationKind.home => l10n.home,
        LocationKind.dir => _dirTitle(l10n, volumes),
        LocationKind.category => l10n.category(category!),
        LocationKind.recent => l10n.recent,
        LocationKind.search => l10n.search,
        LocationKind.apps => l10n.apps,
        LocationKind.trash => l10n.trash,
        LocationKind.analyzer => l10n.analyzer,
      };

  String _dirTitle(AppLocalizations l10n, List<StorageVolume> volumes) {
    for (final v in volumes) {
      if (v.path == path) return v.label;
    }
    return path == '/' ? l10n.root : p.basename(path!);
  }

  @override
  bool operator ==(Object other) =>
      other is Location &&
      other.kind == kind &&
      other.path == path &&
      other.category == category &&
      identical(other.query, query);

  @override
  int get hashCode => Object.hash(kind, path, category, query);
}
