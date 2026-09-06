import 'package:path/path.dart' as p;

class StorageVolume {
  final String path;
  final String label;
  final int total;
  final int free;
  final bool removable;
  final bool primary;

  const StorageVolume({
    required this.path,
    required this.label,
    required this.total,
    required this.free,
    required this.removable,
    required this.primary,
  });

  int get used => total - free;
  double get usedFraction => total == 0 ? 0 : used / total;

  bool contains(String path) => path == this.path || p.isWithin(this.path, path);
}

StorageVolume? volumeOf(String path, Iterable<StorageVolume> volumes) {
  StorageVolume? best;
  for (final v in volumes) {
    if (v.contains(path) && (best == null || v.path.length > best.path.length)) best = v;
  }
  return best;
}
