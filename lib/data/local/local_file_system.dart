import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../domain/entities/file_entry.dart';
import '../../domain/entities/tree_stats.dart';
import '../../domain/ports/file_system.dart';

class LocalFileSystem implements FileSystemProvider {
  static const _exdev = 18;

  const LocalFileSystem();

  @override
  bool handles(String path) => path.startsWith('/');

  @override
  Future<List<FileEntry>> list(String dir, {required bool showHidden}) async {
    final out = <FileEntry>[];
    await for (final e in Directory(dir).list(followLinks: false)) {
      if (!showHidden && p.basename(e.path).startsWith('.')) continue;
      final entry = await stat(e.path);
      if (entry != null) out.add(entry);
    }
    return out;
  }

  @override
  Future<FileEntry?> stat(String path) async {
    try {
      final s = await FileStat.stat(path);
      if (s.type == FileSystemEntityType.notFound) return null;
      final isDir = s.type == FileSystemEntityType.directory;
      return FileEntry(path: path, isDir: isDir, size: isDir ? 0 : s.size, modified: s.modified);
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> createDirectory(String path) async {
    if (await stat(path) != null) throw AlreadyExistsException(path);
    await Directory(path).create(recursive: true);
  }

  @override
  Future<void> createFile(String path) async {
    if (await stat(path) != null) throw AlreadyExistsException(path);
    await File(path).create();
  }

  @override
  Future<void> rename(String from, String to) async {
    try {
      if (await FileSystemEntity.isDirectory(from)) {
        await Directory(from).rename(to);
      } else {
        await File(from).rename(to);
      }
    } on FileSystemException catch (e) {
      if (e.osError?.errorCode == _exdev) throw CrossDeviceException(from);
      rethrow;
    }
  }

  @override
  Future<void> delete(String path) async {
    final type = await FileSystemEntity.type(path, followLinks: false);
    switch (type) {
      case FileSystemEntityType.directory:
        await Directory(path).delete(recursive: true);
      case FileSystemEntityType.notFound:
        return;
      default:
        await File(path).delete();
    }
  }

  @override
  Stream<List<int>> openRead(String path) => File(path).openRead();

  @override
  Future<void> write(String path, Stream<List<int>> data) async {
    final sink = File(path).openWrite();
    try {
      await sink.addStream(data);
    } catch (_) {
      try {
        await sink.close();
      } on FileSystemException catch (_) {}
      rethrow;
    }
    await sink.close();
  }

  @override
  Future<void> setModified(String path, DateTime time) async {
    try {
      await File(path).setLastModified(time);
    } on FileSystemException catch (_) {}
  }

  @override
  Future<TreeStats> measure(List<String> paths) => Isolate.run(() => measureSync(paths));

  static TreeStats measureSync(List<String> paths) {
    var bytes = 0, files = 0, dirs = 0;
    void walk(String path) {
      final type = FileSystemEntity.typeSync(path, followLinks: false);
      if (type == FileSystemEntityType.directory) {
        dirs++;
        try {
          for (final e in Directory(path).listSync(followLinks: false)) {
            walk(e.path);
          }
        } on FileSystemException catch (_) {}
      } else if (type == FileSystemEntityType.file) {
        files++;
        try {
          bytes += File(path).lengthSync();
        } on FileSystemException catch (_) {}
      }
    }

    for (final path in paths) {
      walk(path);
    }
    return TreeStats(bytes: bytes, files: files, dirs: dirs);
  }
}
