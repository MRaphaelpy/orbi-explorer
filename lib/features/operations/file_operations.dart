import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/trash_item.dart';
import '../../domain/ports/file_system.dart';
import '../../domain/ports/media_index.dart';
import '../../domain/ports/trash_repository.dart';
import 'conflict.dart';
import 'file_task.dart';
import 'services/archive_service.dart';
import 'services/delete_service.dart';
import 'services/transfer_service.dart';

class FileOperations extends ChangeNotifier {
  final FileSystemProvider _fs;
  final TransferService _transfer;
  final DeleteService _delete;
  final ArchiveService _archive;
  final TrashRepository _trash;
  final MediaScanner _scanner;

  FileOperations({
    required this._fs,
    required this._transfer,
    required this._delete,
    required this._archive,
    required this._trash,
    required this._scanner,
  });

  int version = 0;

  FileTask? running;

  void changed([Iterable<String> paths = const []]) {
    version++;
    notifyListeners();
    _scanner.notifyChanged(paths);
  }

  Future<FileTask> _run(FileTask task, Future<List<String>> Function() body) async {
    running = task;
    notifyListeners();
    try {
      changed(await body());
    } on OperationCancelled {
      changed();
    } on Exception catch (e) {
      task.errors.add(e);
      changed();
    } finally {
      running = null;
      notifyListeners();
    }
    return task;
  }

  Future<String> createFolder(String dir, String name) async {
    final path = p.join(dir, name);
    await _fs.createDirectory(path);
    changed([path]);
    return path;
  }

  Future<String> createFile(String dir, String name) async {
    final path = p.join(dir, name);
    await _fs.createFile(path);
    changed([path]);
    return path;
  }

  Future<String> rename(String path, String newName) async {
    final target = p.join(p.dirname(path), newName);
    if (await _fs.stat(target) != null) throw AlreadyExistsException(target);
    await _fs.rename(path, target);
    changed([path, target]);
    return target;
  }

  Future<FileTask> delete(List<String> paths, {required bool toTrash}) {
    final task = FileTask(toTrash ? TaskKind.trash : TaskKind.delete);
    return _run(task, () async {
      await _delete.delete(paths, toTrash: toTrash, task: task);
      return paths;
    });
  }

  Future<FileTask> transfer(
    List<String> sources,
    String destDir, {
    required bool move,
    required ConflictResolver resolver,
  }) {
    final task = FileTask(move ? TaskKind.move : TaskKind.copy);
    return _run(task, () => _transfer.transfer(sources, destDir, move: move, resolver: resolver, task: task));
  }

  Future<FileTask> copyAs(String src, String target) {
    final task = FileTask(TaskKind.copy);
    return _run(task, () async {
      await _transfer.copyAs(src, target, task);
      return [target];
    });
  }

  Future<FileTask> compress(List<String> sources, String zipPath) {
    final task = FileTask(TaskKind.compress);
    return _run(task, () async {
      await _archive.compress(sources, zipPath, task);
      return [zipPath];
    });
  }

  Future<FileTask> extract(String archivePath, String destDir) {
    final task = FileTask(TaskKind.extract);
    return _run(task, () async {
      await _archive.extract(archivePath, destDir, task);
      return [destDir];
    });
  }

  Future<String> restoreFromTrash(TrashItem item) async {
    final path = await _trash.restore(item);
    changed([path]);
    return path;
  }

  Future<void> deleteFromTrash(TrashItem item) async {
    await _trash.deleteForever(item);
    changed();
  }
}
