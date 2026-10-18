import '../../domain/entities/file_entry.dart';
import '../../domain/entities/storage_volume.dart';
import '../../domain/ports/media_index.dart';
import 'native_channel.dart';

class AndroidMediaStore implements MediaIndex, MediaScanner {
  final NativeChannel _native;
  final List<StorageVolume> Function() _volumes;

  const AndroidMediaStore(this._native, this._volumes);

  @override
  bool covers(String path) => volumeOf(path, _volumes()) != null;

  @override
  Future<List<FileEntry>> query(MediaIndexQuery q) async {
    final cat = q.category;
    final raw = await _native.callList('mediaSearch', {
      'root': q.root,
      'keywords': q.keywords,
      'category': cat != null && cat.isMediaType ? cat.key : null,
      'extensions': cat != null && !cat.isMediaType ? cat.extensions : const <String>[],
      'minSize': q.minSize,
      'maxSize': q.maxSize,
      'minDate': q.minDate,
      'maxDate': q.maxDate,
      'showHidden': q.showHidden,
      'limit': q.limit,
    });
    return [
      for (final m in raw)
        FileEntry(
          path: m['path'] as String,
          isDir: false,
          size: (m['size'] as num).toInt(),
          modified: DateTime.fromMillisecondsSinceEpoch((m['modified'] as num).toInt()),
        ),
    ];
  }

  @override
  Future<void> notifyChanged(Iterable<String> paths) async {
    final list = paths.toList();
    if (list.isEmpty) return;
    try {
      await _native.call('scanPaths', {'paths': list});
    } catch (_) {
    }
  }
}
