import 'package:path/path.dart' as p;

import '../../../domain/ports/file_system.dart';
import '../../../domain/ports/trash_repository.dart';
import '../file_task.dart';

class DeleteService {
  final FileSystemProvider _fs;
  final TrashRepository _trash;

  const DeleteService(this._fs, this._trash);

  Future<void> delete(List<String> paths, {required bool toTrash, required FileTask task}) async {
    task.totalItems = paths.length;
    if (toTrash) {
      await _trash.moveToTrash(paths);
      task.doneItems = paths.length;
      return;
    }
    for (final path in paths) {
      if (task.isCancelled) break;
      task
        ..current = p.basename(path)
        ..report();
      try {
        await _fs.delete(path);
      } on Exception catch (e) {
        task.errors.add(ItemError(p.basename(path), e));
      }
      task.doneItems++;
        task.report();
    }
  }
}
