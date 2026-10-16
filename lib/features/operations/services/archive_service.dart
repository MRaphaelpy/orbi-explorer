import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../file_task.dart';

class ArchiveEntryInfo {
  final String name;
  final int size;
  final bool isDir;

  const ArchiveEntryInfo(this.name, this.size, this.isDir);
}

class ArchiveService {
  const ArchiveService();

  Future<void> compress(List<String> sources, String zipPath, FileTask task) async {
    task.totalItems = sources.length;
    final encoder = ZipFileEncoder()..create(zipPath);
    try {
      for (final s in sources) {
        task.throwIfCancelled();
        task
          ..current = p.basename(s)
          ..report();
        if (await FileSystemEntity.isDirectory(s)) {
          await encoder.addDirectory(Directory(s));
        } else {
          await encoder.addFile(File(s));
        }
        task.doneItems++;
          task.report();
      }
      await encoder.close();
    } on OperationCancelled {
      await encoder.close();
      await File(zipPath).delete();
    }
  }

  Future<void> extract(String archivePath, String destDir, FileTask task) async {
    task
      ..current = p.basename(archivePath)
      ..report();
    await Directory(destDir).create(recursive: true);
    await Isolate.run(() => extractFileToDisk(archivePath, destDir));
  }

  Future<List<ArchiveEntryInfo>> listZip(String path) => Isolate.run(() {
        final input = InputFileStream(path);
        try {
          final archive = ZipDecoder().decodeStream(input);
          return [for (final f in archive) ArchiveEntryInfo(f.name, f.size, !f.isFile)];
        } finally {
          input.closeSync();
        }
      });
}
