import '../../domain/entities/file_entry.dart';
import '../../domain/entities/tree_stats.dart';
import '../../domain/ports/file_system.dart';

class CompositeFileSystem implements FileSystemProvider {
  final List<FileSystemProvider> _providers;

  const CompositeFileSystem(this._providers);

  FileSystemProvider _for(String path) => _providers.firstWhere(
        (fs) => fs.handles(path),
        orElse: () => throw UnsupportedError('No file system handles $path'),
      );

  @override
  bool handles(String path) => _providers.any((fs) => fs.handles(path));

  @override
  Future<List<FileEntry>> list(String dir, {required bool showHidden}) =>
      _for(dir).list(dir, showHidden: showHidden);

  @override
  Future<FileEntry?> stat(String path) => _for(path).stat(path);

  @override
  Future<void> createDirectory(String path) => _for(path).createDirectory(path);

  @override
  Future<void> createFile(String path) => _for(path).createFile(path);

  @override
  Future<void> rename(String from, String to) {
    final fs = _for(from);
    if (!identical(fs, _for(to))) throw CrossDeviceException(from);
    return fs.rename(from, to);
  }

  @override
  Future<void> delete(String path) => _for(path).delete(path);

  @override
  Stream<List<int>> openRead(String path) => _for(path).openRead(path);

  @override
  Future<void> write(String path, Stream<List<int>> data) => _for(path).write(path, data);

  @override
  Future<void> setModified(String path, DateTime time) => _for(path).setModified(path, time);

  @override
  Future<TreeStats> measure(List<String> paths) async {
    var total = const TreeStats();
    final groups = <FileSystemProvider, List<String>>{};
    for (final path in paths) {
      groups.putIfAbsent(_for(path), () => []).add(path);
    }
    for (final g in groups.entries) {
      total += await g.key.measure(g.value);
    }
    return total;
  }
}
