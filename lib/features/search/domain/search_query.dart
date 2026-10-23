import 'package:path/path.dart' as p;

import '../../../domain/entities/file_category.dart';
import 'keyword_parser.dart';

class SearchQuery {
  final String root;
  final String keywordText;
  final FileCategory? category;
  final int minSize;
  final int maxSize;

  final int minDate;
  final int maxDate;
  final bool recursive;
  final bool showHidden;

  final bool deep;

  late final List<String> keywords = [for (final k in parseKeywords(keywordText)) k.toLowerCase()];

  SearchQuery({
    required this.root,
    this.keywordText = '',
    this.category,
    this.minSize = -1,
    this.maxSize = -1,
    this.minDate = -1,
    this.maxDate = -1,
    this.recursive = true,
    this.showHidden = false,
    this.deep = false,
  });

  bool get hasFilters => category != null || minSize >= 0 || maxSize >= 0 || minDate >= 0 || maxDate >= 0;
  bool get isEmpty => keywords.isEmpty && !hasFilters;

  SearchQuery copyWith({
    String? root,
    String? keywordText,
    FileCategory? category,
    bool clearCategory = false,
    int? minSize,
    int? maxSize,
    int? minDate,
    int? maxDate,
    bool? recursive,
    bool? showHidden,
    bool? deep,
  }) =>
      SearchQuery(
        root: root ?? this.root,
        keywordText: keywordText ?? this.keywordText,
        category: clearCategory ? null : (category ?? this.category),
        minSize: minSize ?? this.minSize,
        maxSize: maxSize ?? this.maxSize,
        minDate: minDate ?? this.minDate,
        maxDate: maxDate ?? this.maxDate,
        recursive: recursive ?? this.recursive,
        showHidden: showHidden ?? this.showHidden,
        deep: deep ?? this.deep,
      );

  int scoreName(String name) {
    if (keywords.isEmpty) return 0;
    final lower = name.toLowerCase();
    final score = keywords.where(lower.contains).length;
    return score > 0 ? score : -1;
  }

  int match(String path, {required bool isDir, required int size, required int modifiedMs}) {
    final score = scoreName(p.basename(path));
    if (score < 0) return -1;
    if (!hasFilters) return score;
    if (isDir) return -1;
    if (category != null && !category!.extensions.contains(extOf(path))) return -1;
    if (minSize >= 0 && size < minSize) return -1;
    if (maxSize >= 0 && size > maxSize) return -1;
    if (minDate >= 0 && modifiedMs < minDate) return -1;
    if (maxDate >= 0 && modifiedMs > maxDate) return -1;
    return score;
  }

  String toPattern() => [
        'searchPath=$root',
        if (keywordText.trim().isNotEmpty) 'keyword=${Uri.encodeComponent(keywordText)}',
        if (category != null) 'category=${category!.key}',
        if (minSize >= 0) 'minSize=$minSize',
        if (maxSize >= 0) 'maxSize=$maxSize',
        if (minDate >= 0) 'minDate=$minDate',
        if (maxDate >= 0) 'maxDate=$maxDate',
        'recursion=$recursive',
      ].join('&&');

  factory SearchQuery.fromPattern(String pattern, {bool showHidden = false, bool deep = false}) {
    final map = <String, String>{};
    for (final part in pattern.split('&&')) {
      final kv = part.split('=');
      if (kv.length == 2) map[kv[0]] = kv[1];
    }
    int number(String k) => int.tryParse(map[k] ?? '') ?? -1;
    return SearchQuery(
      root: map['searchPath'] ?? '/',
      keywordText: Uri.decodeComponent(map['keyword'] ?? ''),
      category: FileCategory.fromKey(map['category']),
      minSize: number('minSize'),
      maxSize: number('maxSize'),
      minDate: number('minDate'),
      maxDate: number('maxDate'),
      recursive: map['recursion'] != 'false',
      showHidden: showHidden,
      deep: deep,
    );
  }
}
