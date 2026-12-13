import 'package:flutter_test/flutter_test.dart';
import 'package:orbi/features/operations/file_task.dart';
import 'package:orbi/features/operations/services/archive_service.dart';

import '../helpers.dart';

void main() {
  final box = Sandbox()..setUpSandbox();
  const archive = ArchiveService();

  test('compress and extract round-trip keeps files and folders', () async {
    await box.file('src/Photos/beach.jpg', 'jpg-bytes');
    await box.file('src/Photos/2026/city.jpg', 'city');
    final readme = await box.file('src/readme.txt', 'hello');
    final zip = box.path('out/backup.zip');
    await box.dir('out');

    final task = FileTask(TaskKind.compress);
    await archive.compress([box.path('src/Photos'), readme], zip, task);
    await archive.extract(zip, box.path('extracted'), FileTask(TaskKind.extract));

    expect(task.doneItems, 2);
    expect(await box.read('extracted/Photos/beach.jpg'), 'jpg-bytes');
    expect(await box.read('extracted/Photos/2026/city.jpg'), 'city');
    expect(await box.read('extracted/readme.txt'), 'hello');
  });

  test('lists zip entries', () async {
    final readme = await box.file('readme.txt', 'hello');
    final zip = box.path('a.zip');
    await archive.compress([readme], zip, FileTask(TaskKind.compress));

    final entries = await archive.listZip(zip);

    expect(entries.single.name, 'readme.txt');
    expect(entries.single.size, 5);
    expect(entries.single.isDir, isFalse);
  });

  test('cancelling compression removes the unfinished zip', () async {
    final a = await box.file('a.txt', 'a');
    final b = await box.file('b.txt', 'b');
    final zip = box.path('a.zip');
    final task = FileTask(TaskKind.compress);
    task.addListener(() {
      if (!task.isCancelled && task.doneItems == 1) task.cancel();
    });

    await archive.compress([a, b], zip, task);

    expect(box.exists('a.zip'), isFalse);
  });
}
