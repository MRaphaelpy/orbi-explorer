import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbi/data/local/folder_trash_repository.dart';
import 'package:orbi/data/local/local_file_system.dart';
import 'package:orbi/domain/entities/storage_volume.dart';
import 'package:orbi/features/operations/file_task.dart';
import 'package:orbi/features/operations/services/delete_service.dart';

import '../helpers.dart';

void main() {
  final box = Sandbox()..setUpSandbox();
  late FolderTrashRepository trash;
  late DeleteService deleter;

  setUp(() {
    final volume = StorageVolume(path: box.root.path, label: 'Test', total: 0, free: 0, removable: false, primary: true);
    trash = FolderTrashRepository(() => [volume]);
    deleter = DeleteService(const LocalFileSystem(), trash);
  });

  Future<FileTask> delete(List<String> paths, {required bool toTrash}) async {
    final task = FileTask(toTrash ? TaskKind.trash : TaskKind.delete);
    await deleter.delete(paths, toTrash: toTrash, task: task);
    return task;
  }

  group('permanent delete', () {
    test('removes files and whole folders', () async {
      final file = await box.file('a.txt', 'x');
      await box.file('Folder/sub/b.txt', 'y');

      final task = await delete([file, box.path('Folder')], toTrash: false);

      expect(box.exists('a.txt'), isFalse);
      expect(box.exists('Folder'), isFalse);
      expect(task.doneItems, 2);
      expect(task.errors, isEmpty);
    });

    test('stops when cancelled', () async {
      final files = [for (final n in ['1', '2', '3']) await box.file('$n.txt')];
      final task = FileTask(TaskKind.delete);
      task.addListener(() {
        if (!task.isCancelled && task.doneItems == 1) task.cancel();
      });

      await deleter.delete(files, toTrash: false, task: task);

      expect(box.exists('1.txt'), isFalse);
      expect(box.exists('2.txt'), isTrue);
      expect(box.exists('3.txt'), isTrue);
    });
  });

  group('trash', () {
    test('moves items to the trash folder and lists them', () async {
      final file = await box.file('Docs/notes.txt', 'hello');
      await box.file('Docs/Old/x.txt');

      await delete([file, box.path('Docs/Old')], toTrash: true);
      final items = await trash.list();

      expect(box.exists('Docs/notes.txt'), isFalse);
      expect(box.exists('Docs/Old'), isFalse);
      expect(items.map((i) => i.originalPath), unorderedEquals([file, box.path('Docs/Old')]));
      final notes = items.firstWhere((i) => i.name == 'notes.txt');
      expect(notes.size, 5);
      expect(notes.isDir, isFalse);
      expect(trash.isTrashPath(notes.storedPath), isTrue);
      expect(box.exists('${FolderTrashRepository.dirName}/.nomedia'), isTrue);
    });

    test('restores to the original place', () async {
      final file = await box.file('Docs/notes.txt', 'hello');
      await delete([file], toTrash: true);

      final restored = await trash.restore((await trash.list()).single);

      expect(restored, file);
      expect(await box.read('Docs/notes.txt'), 'hello');
      expect(await trash.list(), isEmpty);
    });

    test('restores next to a file that took its name', () async {
      final file = await box.file('notes.txt', 'old');
      await delete([file], toTrash: true);
      await box.file('notes.txt', 'new');

      final restored = await trash.restore((await trash.list()).single);

      expect(restored, box.path('notes (1).txt'));
      expect(await box.read('notes.txt'), 'new');
      expect(await box.read('notes (1).txt'), 'old');
    });

    test('recreates a missing parent folder on restore', () async {
      final file = await box.file('Gone/notes.txt', 'hello');
      await delete([file], toTrash: true);
      await Directory(box.path('Gone')).delete();

      await trash.restore((await trash.list()).single);

      expect(await box.read('Gone/notes.txt'), 'hello');
    });

    test('deletes forever', () async {
      final file = await box.file('notes.txt', 'hello');
      await delete([file], toTrash: true);
      final item = (await trash.list()).single;

      await trash.deleteForever(item);

      expect(File(item.storedPath).existsSync(), isFalse);
      expect(await trash.list(), isEmpty);
    });

    test('items moved before a failure stay listed in the trash', () async {
      final first = await box.file('first.txt', 'keep me findable');
      final missing = box.path('already-gone.txt');

      try {
        await trash.moveToTrash([first, missing]);
      } on FileSystemException catch (_) {}

      expect(box.exists('first.txt'), isFalse);
      expect((await trash.list()).map((i) => i.originalPath), contains(first),
          reason: 'a file moved to the trash must not become invisible');
    });
  });
}
