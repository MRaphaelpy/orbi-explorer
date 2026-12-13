import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class Sandbox {
  late Directory root;

  void setUpSandbox() {
    setUp(() async => root = await Directory.systemTemp.createTemp('orbi_test_'));
    tearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
  }

  String path(String relative) => p.join(root.path, relative);

  Future<String> file(String relative, [String content = '']) async {
    final f = File(path(relative));
    await f.parent.create(recursive: true);
    await f.writeAsString(content);
    return f.path;
  }

  Future<String> dir(String relative) async {
    final d = Directory(path(relative));
    await d.create(recursive: true);
    return d.path;
  }

  Future<String> read(String relative) => File(path(relative)).readAsString();

  bool exists(String relative) => FileSystemEntity.typeSync(path(relative)) != FileSystemEntityType.notFound;
}
