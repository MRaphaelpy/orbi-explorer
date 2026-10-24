import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';

class FolderUsage {
  final String path;
  final int bytes;
  final int files;

  const FolderUsage(this.path, this.bytes, this.files);
}

class StorageReport {
  final int totalBytes;
  final int totalFiles;

  final List<FolderUsage> folders;

  final Map<FileCategory?, int> byCategory;

  final List<FileEntry> largestFiles;

  const StorageReport({
    required this.totalBytes,
    required this.totalFiles,
    required this.folders,
    required this.byCategory,
    required this.largestFiles,
  });
}

class StorageAnalyzer {
  final int largestCount;

  final List<String> excludedDirNames;

  const StorageAnalyzer({this.largestCount = 50, this.excludedDirNames = const []});

  Future<StorageReport> analyze(String root) {
    final count = largestCount;
    final excluded = excludedDirNames;
    return Isolate.run(() => _analyze(root, count, excluded));
  }
}

StorageReport _analyze(String root, int largestCount, List<String> excluded) {
  final byCategory = <FileCategory?, int>{};
  final largest = <FileEntry>[];
  var totalBytes = 0, totalFiles = 0;

  void addLargest(FileEntry e) {
    if (largest.length < largestCount) {
      largest.add(e);
      largest.sort((a, b) => b.size - a.size);
    } else if (e.size > largest.last.size) {
      largest[largest.length - 1] = e;
      largest.sort((a, b) => b.size - a.size);
    }
  }

  (int, int) walk(String dir) {
    var bytes = 0, files = 0;
    final List<FileSystemEntity> children;
    try {
      children = Directory(dir).listSync(followLinks: false);
    } on FileSystemException {
      return (0, 0);
    }
    for (final e in children) {
      if (e is Directory) {
        if (excluded.contains(p.basename(e.path))) continue;
        final (b, f) = walk(e.path);
        bytes += b;
        files += f;
      } else if (e is File) {
        try {
          final st = e.statSync();
          bytes += st.size;
          files++;
          final cat = categoryOf(e.path);
          byCategory[cat] = (byCategory[cat] ?? 0) + st.size;
          addLargest(FileEntry(path: e.path, isDir: false, size: st.size, modified: st.modified));
        } on FileSystemException catch (_) {}
      }
    }
    return (bytes, files);
  }

  final folders = <FolderUsage>[];
  final List<FileSystemEntity> top;
  try {
    top = Directory(root).listSync(followLinks: false);
  } on FileSystemException {
    return StorageReport(totalBytes: 0, totalFiles: 0, folders: const [], byCategory: const {}, largestFiles: const []);
  }
  for (final e in top) {
    if (e is Directory) {
      if (excluded.contains(p.basename(e.path))) continue;
      final (b, f) = walk(e.path);
      folders.add(FolderUsage(e.path, b, f));
      totalBytes += b;
      totalFiles += f;
    } else if (e is File) {
      try {
        final st = e.statSync();
        totalBytes += st.size;
        totalFiles++;
        final cat = categoryOf(e.path);
        byCategory[cat] = (byCategory[cat] ?? 0) + st.size;
        addLargest(FileEntry(path: e.path, isDir: false, size: st.size, modified: st.modified));
      } on FileSystemException catch (_) {}
    }
  }
  folders.sort((a, b) => b.bytes - a.bytes);
  return StorageReport(
    totalBytes: totalBytes,
    totalFiles: totalFiles,
    folders: folders,
    byCategory: byCategory,
    largestFiles: largest,
  );
}
