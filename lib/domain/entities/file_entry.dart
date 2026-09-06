import 'package:path/path.dart' as p;

class FileEntry {
  final String path;
  final bool isDir;
  final int size;
  final DateTime modified;

  final int score;

  const FileEntry({
    required this.path,
    required this.isDir,
    required this.size,
    required this.modified,
    this.score = 0,
  });

  String get name => p.basename(path);
  bool get isHidden => name.startsWith('.');

  FileEntry withScore(int score) => FileEntry(path: path, isDir: isDir, size: size, modified: modified, score: score);

  Map<String, Object> toMap() => {
        'path': path,
        'isDir': isDir,
        'size': size,
        'modified': modified.millisecondsSinceEpoch,
        'score': score,
      };

  factory FileEntry.fromMap(Map<dynamic, dynamic> m) => FileEntry(
        path: m['path'] as String,
        isDir: m['isDir'] as bool,
        size: m['size'] as int,
        modified: DateTime.fromMillisecondsSinceEpoch(m['modified'] as int),
        score: (m['score'] as int?) ?? 0,
      );
}
