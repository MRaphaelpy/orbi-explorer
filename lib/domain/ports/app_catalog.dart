import 'dart:typed_data';

import '../entities/installed_app.dart';

abstract interface class AppCatalog {
  Future<List<InstalledApp>> list({required bool includeSystem});
  Future<Uint8List?> icon(String packageName);
  Future<bool> launch(String packageName);
  Future<void> openDetails(String packageName);
  Future<void> uninstall(String packageName);
}
