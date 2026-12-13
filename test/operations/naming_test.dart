import 'package:flutter_test/flutter_test.dart';
import 'package:orbi/data/local/local_file_system.dart';
import 'package:orbi/features/operations/naming.dart';
import 'package:path/path.dart' as p;

import '../helpers.dart';

void main() {
  final box = Sandbox()..setUpSandbox();
  const fs = LocalFileSystem();

  group('uniquePath', () {
    test('keeps the name when it is free', () async {
      expect(await uniquePath(fs, box.root.path, 'photo.jpg'), box.path('photo.jpg'));
    });

    test('adds a counter before the extension', () async {
      await box.file('photo.jpg');
      await box.file('photo (1).jpg');
      expect(p.basename(await uniquePath(fs, box.root.path, 'photo.jpg')), 'photo (2).jpg');
    });

    test('works for names without extension', () async {
      await box.dir('Music');
      expect(p.basename(await uniquePath(fs, box.root.path, 'Music')), 'Music (1)');
    });
  });

  group('validateFileName', () {
    test('accepts ordinary names, including hidden ones', () {
      expect(validateFileName('notes.txt'), isNull);
      expect(validateFileName('.hidden'), isNull);
      expect(validateFileName('Fotos 2026'), isNull);
    });

    test('rejects empty names', () {
      expect(validateFileName(''), NameProblem.empty);
      expect(validateFileName('   '), NameProblem.empty);
    });

    test('rejects dot names', () {
      expect(validateFileName('.'), NameProblem.invalid);
      expect(validateFileName('..'), NameProblem.invalid);
    });

    test('rejects slashes and NUL', () {
      expect(validateFileName('a/b'), NameProblem.slash);
      expect(validateFileName('a\u0000b'), NameProblem.slash);
    });
  });
}
