import 'package:path/path.dart' as p;

import '../../domain/ports/file_system.dart';

Future<String> uniquePath(FileSystemProvider fs, String dir, String name) async {
  final base = p.basenameWithoutExtension(name);
  final ext = p.extension(name);
  var candidate = p.join(dir, name);
  for (var n = 1; await fs.stat(candidate) != null; n++) {
    candidate = p.join(dir, '$base ($n)$ext');
  }
  return candidate;
}

enum NameProblem { empty, invalid, slash }

NameProblem? validateFileName(String name) {
  final n = name.trim();
  if (n.isEmpty) return NameProblem.empty;
  if (n == '.' || n == '..') return NameProblem.invalid;
  if (n.contains('/') || n.contains('\u0000')) return NameProblem.slash;
  return null;
}
