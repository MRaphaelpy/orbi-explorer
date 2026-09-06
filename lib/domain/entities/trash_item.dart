import 'package:path/path.dart' as p;

class TrashItem {
  final String id;

  final String storedPath;
  final String originalPath;
  final DateTime deletedAt;
  final bool isDir;
  final int size;

  const TrashItem({
    required this.id,
    required this.storedPath,
    required this.originalPath,
    required this.deletedAt,
    required this.isDir,
    required this.size,
  });

  String get name => p.basename(originalPath);
}
