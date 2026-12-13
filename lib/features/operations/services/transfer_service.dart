import 'package:path/path.dart' as p;

import '../../../domain/ports/file_system.dart';
import '../conflict.dart';
import '../file_task.dart';
import '../naming.dart';

class TransferService {
  final FileSystemProvider _fs;

  const TransferService(this._fs);

  Future<List<String>> transfer(
    List<String> sources,
    String destDir, {
    required bool move,
    required ConflictResolver resolver,
    required FileTask task,
  }) async {
    for (final s in sources) {
      if (destDir == s || p.isWithin(s, destDir)) {
        task.errors.add(IntoItselfError(p.basename(s)));
        return const [];
      }
    }
    final totals = await _fs.measure(sources);
    task
      ..totalBytes = totals.bytes
      ..totalItems = totals.items
      ..report();

    final touched = <String>[];
    final conflicts = _ConflictPolicy(_fs, resolver);
    try {
      for (final src in sources) {
        task.throwIfCancelled();
        if (move && p.dirname(src) == destDir) continue;
        final natural = p.join(destDir, p.basename(src));
        final target = natural == src
            ? await uniquePath(_fs, destDir, p.basename(src))
            : await conflicts.resolve(natural);
        if (target == null) continue;
        if (!(move && await _tryRename(src, target, task))) {
          await _copyTree(src, target, task, conflicts, move: move);
        }
        touched.addAll([src, target]);
      }
    } on OperationCancelled catch (_) {}
    return touched;
  }

  Future<void> copyAs(String src, String target, FileTask task) async {
    final totals = await _fs.measure([src]);
    task
      ..totalBytes = totals.bytes
      ..totalItems = totals.items;
    await _copyTree(src, target, task, _ConflictPolicy(_fs, (_) async => const ConflictChoice(ConflictAction.cancel)));
  }

  Future<bool> _tryRename(String src, String target, FileTask task) async {
    if (await _fs.stat(target) != null) return false;
    try {
      final size = await _fs.measure([src]);
      await _fs.rename(src, target);
      task
        ..doneBytes += size.bytes
        ..doneItems += size.items
        ..report();
      return true;
    } on CrossDeviceException {
      return false;
    }
  }

  Future<void> _copyTree(String src, String target, FileTask task, _ConflictPolicy conflicts, {bool move = false}) async {
    task.throwIfCancelled();
    final entry = await _fs.stat(src);
    if (entry == null) return;
    if (entry.isDir) {
      if (await _fs.stat(target) == null) await _fs.createDirectory(target);
      task.doneItems++;
      for (final child in await _fs.list(src, showHidden: true)) {
        final childTarget = await conflicts.resolve(p.join(target, child.name));
        if (childTarget != null) await _copyTree(child.path, childTarget, task, conflicts, move: move);
      }
      if (move && (await _fs.list(src, showHidden: true)).isEmpty) await _fs.delete(src);
    } else {
      task
        ..current = entry.name
        ..report();
      try {
        await _fs.write(
          target,
          _fs.openRead(src).map((chunk) {
            task.throwIfCancelled();
            task
              ..doneBytes += chunk.length
              ..report();
            return chunk;
          }),
        );
      } on OperationCancelled {
        await _fs.delete(target);
        rethrow;
      }
      await _fs.setModified(target, entry.modified);
      if (move) await _fs.delete(src);
      task.doneItems++;
    }
  }
}

class _ConflictPolicy {
  final FileSystemProvider _fs;
  final ConflictResolver _ask;
  ConflictChoice? _remembered;

  _ConflictPolicy(this._fs, this._ask);

  Future<String?> resolve(String target) async {
    final existing = await _fs.stat(target);
    if (existing == null) return target;
    final choice = _remembered ?? await _ask(p.basename(target));
    if (choice.applyToAll) _remembered = choice;
    switch (choice.action) {
      case ConflictAction.cancel:
        throw const OperationCancelled();
      case ConflictAction.skip:
        return null;
      case ConflictAction.rename:
        return uniquePath(_fs, p.dirname(target), p.basename(target));
      case ConflictAction.overwrite:
        if (!existing.isDir) await _fs.delete(target);
        return target;
    }
  }
}
