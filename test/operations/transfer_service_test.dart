import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbi/data/local/local_file_system.dart';
import 'package:orbi/domain/ports/file_system.dart';
import 'package:orbi/features/operations/conflict.dart';
import 'package:orbi/features/operations/file_task.dart';
import 'package:orbi/features/operations/services/transfer_service.dart';

import '../helpers.dart';

class CrossDeviceFileSystem extends LocalFileSystem {
  const CrossDeviceFileSystem();

  @override
  Future<void> rename(String from, String to) async => throw CrossDeviceException(from);
}

ConflictResolver answer(ConflictAction action, {bool applyToAll = false, List<String>? asked}) =>
    (name) async {
      asked?.add(name);
      return ConflictChoice(action, applyToAll: applyToAll);
    };

Future<Never> noConflictExpected(String name) => fail('unexpected conflict for $name');

void main() {
  final box = Sandbox()..setUpSandbox();
  const service = TransferService(LocalFileSystem());

  Future<FileTask> transfer(List<String> sources, String dest, {bool move = false, ConflictResolver? resolver}) async {
    final task = FileTask(move ? TaskKind.move : TaskKind.copy);
    await service.transfer(sources, dest, move: move, resolver: resolver ?? noConflictExpected, task: task);
    return task;
  }

  group('copy', () {
    test('copies a file with its content and modification date', () async {
      final src = await box.file('a/report.txt', 'hello');
      final date = DateTime(2025, 3, 14, 15, 9, 26);
      await File(src).setLastModified(date);
      final dest = await box.dir('b');

      final task = await transfer([src], dest);

      expect(await box.read('b/report.txt'), 'hello');
      expect(await box.read('a/report.txt'), 'hello');
      expect(File(box.path('b/report.txt')).lastModifiedSync(), date);
      expect(task.errors, isEmpty);
      expect(task.doneBytes, 5);
    });

    test('copies folders recursively, including hidden files', () async {
      await box.file('a/Photos/2026/beach.jpg', 'jpg');
      await box.file('a/Photos/.nomedia');
      await box.dir('a/Photos/empty');
      final dest = await box.dir('b');

      await transfer([box.path('a/Photos')], dest);

      expect(await box.read('b/Photos/2026/beach.jpg'), 'jpg');
      expect(box.exists('b/Photos/.nomedia'), isTrue);
      expect(box.exists('b/Photos/empty'), isTrue);
    });

    test('refuses to copy a folder into itself or into a subfolder', () async {
      final folder = await box.file('a/inner/file.txt', 'x').then((_) => box.path('a'));

      final intoItself = await transfer([folder], folder);
      final intoChild = await transfer([folder], box.path('a/inner'));

      expect(intoItself.errors.single, isA<IntoItselfError>());
      expect(intoChild.errors.single, isA<IntoItselfError>());
      expect(box.exists('a/a'), isFalse);
      expect(box.exists('a/inner/a'), isFalse);
    });

    test('copying a file into its own folder makes a numbered copy without asking', () async {
      final src = await box.file('a/only-copy.txt', 'precious');

      await transfer([src], box.path('a'));

      expect(await box.read('a/only-copy.txt'), 'precious');
      expect(await box.read('a/only-copy (1).txt'), 'precious');
    });

    test('copying a folder into its own parent makes a numbered copy', () async {
      await box.file('a/Docs/x.txt', 'x');

      await transfer([box.path('a/Docs')], box.path('a'));

      expect(await box.read('a/Docs/x.txt'), 'x');
      expect(await box.read('a/Docs (1)/x.txt'), 'x');
    });
  });

  group('conflicts', () {
    test('skip keeps both files untouched', () async {
      final src = await box.file('a/x.txt', 'new');
      await box.file('b/x.txt', 'old');

      await transfer([src], box.path('b'), resolver: answer(ConflictAction.skip));

      expect(await box.read('b/x.txt'), 'old');
      expect(await box.read('a/x.txt'), 'new');
    });

    test('rename keeps the existing file and adds a numbered copy', () async {
      final src = await box.file('a/x.txt', 'new');
      await box.file('b/x.txt', 'old');

      await transfer([src], box.path('b'), resolver: answer(ConflictAction.rename));

      expect(await box.read('b/x.txt'), 'old');
      expect(await box.read('b/x (1).txt'), 'new');
    });

    test('overwrite replaces the existing file', () async {
      final src = await box.file('a/x.txt', 'new');
      await box.file('b/x.txt', 'old');

      await transfer([src], box.path('b'), resolver: answer(ConflictAction.overwrite));

      expect(await box.read('b/x.txt'), 'new');
    });

    test('cancel stops before writing anything else', () async {
      final first = await box.file('a/1.txt', 'one');
      final second = await box.file('a/2.txt', 'two');
      await box.file('b/1.txt', 'old');

      await transfer([first, second], box.path('b'), resolver: answer(ConflictAction.cancel));

      expect(await box.read('b/1.txt'), 'old');
      expect(box.exists('b/2.txt'), isFalse);
    });

    test('apply to all asks only once', () async {
      final asked = <String>[];
      final sources = [for (final n in ['1', '2', '3']) await box.file('a/$n.txt', 'new')];
      for (final n in ['1', '2', '3']) {
        await box.file('b/$n.txt', 'old');
      }

      await transfer(sources, box.path('b'), resolver: answer(ConflictAction.skip, applyToAll: true, asked: asked));

      expect(asked, hasLength(1));
      expect(await box.read('b/3.txt'), 'old');
    });

    test('merging folders asks about each conflicting file inside', () async {
      await box.file('a/Docs/same.txt', 'new');
      await box.file('a/Docs/only-new.txt', 'n');
      await box.file('b/Docs/same.txt', 'old');
      await box.file('b/Docs/only-old.txt', 'o');
      final asked = <String>[];

      await transfer(
        [box.path('a/Docs')],
        box.path('b'),
        resolver: (name) async {
          asked.add(name);
          return ConflictChoice(name == 'Docs' ? ConflictAction.overwrite : ConflictAction.skip);
        },
      );

      expect(asked, ['Docs', 'same.txt']);
      expect(await box.read('b/Docs/same.txt'), 'old');
      expect(await box.read('b/Docs/only-new.txt'), 'n');
      expect(await box.read('b/Docs/only-old.txt'), 'o');
    });
  });

  group('move', () {
    test('moves a file and removes the source', () async {
      final src = await box.file('a/x.txt', 'data');
      await box.dir('b');

      final task = await transfer([src], box.path('b'), move: true);

      expect(await box.read('b/x.txt'), 'data');
      expect(box.exists('a/x.txt'), isFalse);
      expect(task.doneItems, 1);
    });

    test('moving into the same folder does nothing', () async {
      final src = await box.file('a/x.txt', 'data');

      await transfer([src], box.path('a'), move: true);

      expect(await box.read('a/x.txt'), 'data');
    });

    test('falls back to copy and delete across storage volumes', () async {
      const crossDevice = TransferService(CrossDeviceFileSystem());
      await box.file('a/Music/song.mp3', 'mp3');
      await box.dir('sd');
      final task = FileTask(TaskKind.move);

      await crossDevice.transfer([box.path('a/Music')], box.path('sd'),
          move: true, resolver: noConflictExpected, task: task);

      expect(await box.read('sd/Music/song.mp3'), 'mp3');
      expect(box.exists('a/Music'), isFalse);
    });

    test('merging folders on move keeps source files the user chose to skip', () async {
      await box.file('a/Docs/same.txt', 'source version');
      await box.file('b/Docs/same.txt', 'destination version');

      await transfer(
        [box.path('a/Docs')],
        box.path('b'),
        move: true,
        resolver: (name) async => ConflictChoice(name == 'Docs' ? ConflictAction.overwrite : ConflictAction.skip),
      );

      expect(await box.read('b/Docs/same.txt'), 'destination version');
      expect(box.exists('a/Docs/same.txt'), isTrue, reason: 'the skipped file must not be deleted');
      expect(await box.read('a/Docs/same.txt'), 'source version');
    });
  });

  group('cancel', () {
    test('removes the partially written file and keeps the source', () async {
      final big = await box.file('a/big.bin', 'x' * (1 << 20));
      await box.dir('b');
      final task = FileTask(TaskKind.move);
      task.addListener(() {
        if (!task.isCancelled && task.doneBytes > 0) task.cancel();
      });

      await const TransferService(CrossDeviceFileSystem())
          .transfer([big], box.path('b'), move: true, resolver: noConflictExpected, task: task);

      expect(box.exists('b/big.bin'), isFalse);
      expect(File(big).lengthSync(), 1 << 20);
    });
  });
}
