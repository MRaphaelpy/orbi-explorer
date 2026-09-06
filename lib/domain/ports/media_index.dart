import '../entities/file_category.dart';
import '../entities/file_entry.dart';

class MediaIndexQuery {
  final String root;
  final List<String> keywords;
  final FileCategory? category;
  final int minSize;
  final int maxSize;
  final int minDate;
  final int maxDate;
  final bool showHidden;
  final int limit;

  const MediaIndexQuery({
    required this.root,
    this.keywords = const [],
    this.category,
    this.minSize = -1,
    this.maxSize = -1,
    this.minDate = -1,
    this.maxDate = -1,
    this.showHidden = false,
    this.limit = 5000,
  });
}

abstract interface class MediaIndex {
  bool covers(String path);

  Future<List<FileEntry>> query(MediaIndexQuery query);
}

abstract interface class MediaScanner {
  Future<void> notifyChanged(Iterable<String> paths);
}
