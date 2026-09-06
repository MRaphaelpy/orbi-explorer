import '../entities/file_entry.dart';
import '../entities/tree_stats.dart';

abstract interface class FileSystemProvider {
  bool handles(String path);

  Future<List<FileEntry>> list(String dir, {required bool showHidden});

  Future<FileEntry?> stat(String path);

  Future<void> createDirectory(String path);

  Future<void> createFile(String path);

  Future<void> rename(String from, String to);

  Future<void> delete(String path);

  Stream<List<int>> openRead(String path);

  Future<void> write(String path, Stream<List<int>> data);

  Future<void> setModified(String path, DateTime time);

  Future<TreeStats> measure(List<String> paths);
}

class CrossDeviceException implements Exception {
  final String path;
  const CrossDeviceException(this.path);
}

class AlreadyExistsException implements Exception {
  final String path;
  const AlreadyExistsException(this.path);

}
