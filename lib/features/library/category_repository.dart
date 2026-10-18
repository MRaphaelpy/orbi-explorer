import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';
import '../../domain/ports/file_system.dart';
import '../search/domain/search_query.dart';
import '../search/search_service.dart';

class CategoryRepository {
  final SearchService _search;
  final FileSystemProvider _fs;
  final String _cacheDir;

  const CategoryRepository(this._search, this._fs, this._cacheDir);

  SearchQuery queryFor(FileCategory? category, String root) => category == null
      ? SearchQuery(root: root, minDate: DateTime.now().subtract(const Duration(days: 7)).millisecondsSinceEpoch)
      : SearchQuery(root: root, category: category);

  File _cacheFile(FileCategory? category) => File(p.join(_cacheDir, 'category_${category?.key ?? 'recent'}.json'));

  Future<List<FileEntry>?> cached(FileCategory? category) async {
    final f = _cacheFile(category);
    if (!await f.exists()) return null;
    try {
      final paths = (jsonDecode(await f.readAsString()) as List).cast<String>();
      final out = <FileEntry>[];
      for (final path in paths) {
        final e = await _fs.stat(path);
        if (e != null) out.add(e);
      }
      return out;
    } on FormatException {
      return null;
    }
  }

  Future<List<FileEntry>> refresh(FileCategory? category, String root) async {
    final results = <FileEntry>[];
    await for (final e in _search.start(queryFor(category, root)).events) {
      results.addAll(e.batch);
    }
    final f = _cacheFile(category);
    await f.parent.create(recursive: true);
    await f.writeAsString(jsonEncode([for (final e in results) e.path]));
    return results;
  }
}
