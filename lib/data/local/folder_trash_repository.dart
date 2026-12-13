import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/entities/storage_volume.dart';
import '../../domain/entities/trash_item.dart';
import '../../domain/ports/trash_repository.dart';

class FolderTrashRepository implements TrashRepository {
  static const dirName = '.lixeira_explorador';
  static const _indexName = 'index.json';

  final List<StorageVolume> Function() _volumes;

  FolderTrashRepository(this._volumes);

  @override
  bool isTrashPath(String path) => path.contains('/$dirName');

  String _trashDirFor(String path) {
    final volume = volumeOf(path, _volumes());
    return p.join(volume?.path ?? p.dirname(path), dirName);
  }

  Future<Map<String, dynamic>> _readIndex(String trashDir) async {
    final f = File(p.join(trashDir, _indexName));
    if (!await f.exists()) return {};
    try {
      return jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    } on FormatException {
      return {};
    }
  }

  Future<void> _writeIndex(String trashDir, Map<String, dynamic> index) =>
      File(p.join(trashDir, _indexName)).writeAsString(jsonEncode(index));

  @override
  Future<void> moveToTrash(List<String> paths) async {
    final byTrash = <String, List<String>>{};
    for (final path in paths) {
      byTrash.putIfAbsent(_trashDirFor(path), () => []).add(path);
    }
    for (final MapEntry(key: trashDir, value: group) in byTrash.entries) {
      await Directory(trashDir).create(recursive: true);
      await File(p.join(trashDir, '.nomedia')).create();
      final index = await _readIndex(trashDir);
      try {
        for (final path in group) {
          final stat = await FileStat.stat(path);
          if (stat.type == FileSystemEntityType.notFound) continue;
          final isDir = stat.type == FileSystemEntityType.directory;
          final id = '${DateTime.now().microsecondsSinceEpoch}_${p.basename(path)}';
          await _rename(path, p.join(trashDir, id), isDir);
          index[id] = {
            'original': path,
            'deletedAt': DateTime.now().millisecondsSinceEpoch,
            'isDir': isDir,
            'size': isDir ? 0 : stat.size,
          };
        }
      } finally {
        await _writeIndex(trashDir, index);
      }
    }
  }

  @override
  Future<List<TrashItem>> list() async {
    final items = <TrashItem>[];
    for (final v in _volumes()) {
      final trashDir = p.join(v.path, dirName);
      final index = await _readIndex(trashDir);
      for (final MapEntry(key: id, value: raw) in index.entries) {
        final m = raw as Map<String, dynamic>;
        final stored = p.join(trashDir, id);
        if (await FileSystemEntity.type(stored) == FileSystemEntityType.notFound) continue;
        items.add(TrashItem(
          id: id,
          storedPath: stored,
          originalPath: m['original'] as String,
          deletedAt: DateTime.fromMillisecondsSinceEpoch(m['deletedAt'] as int),
          isDir: m['isDir'] as bool,
          size: m['size'] as int,
        ));
      }
    }
    items.sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
    return items;
  }

  @override
  Future<String> restore(TrashItem item) async {
    var target = item.originalPath;
    for (var n = 1; await FileSystemEntity.type(target) != FileSystemEntityType.notFound; n++) {
      final ext = p.extension(item.originalPath);
      target = p.join(p.dirname(item.originalPath), '${p.basenameWithoutExtension(item.originalPath)} ($n)$ext');
    }
    await Directory(p.dirname(target)).create(recursive: true);
    await _rename(item.storedPath, target, item.isDir);
    await _forget(item);
    return target;
  }

  @override
  Future<void> deleteForever(TrashItem item) async {
    if (item.isDir) {
      await Directory(item.storedPath).delete(recursive: true);
    } else {
      await File(item.storedPath).delete();
    }
    await _forget(item);
  }

  Future<void> _forget(TrashItem item) async {
    final trashDir = p.dirname(item.storedPath);
    final index = await _readIndex(trashDir);
    index.remove(item.id);
    await _writeIndex(trashDir, index);
  }

  Future<void> _rename(String from, String to, bool isDir) =>
      isDir ? Directory(from).rename(to) : File(from).rename(to);
}
