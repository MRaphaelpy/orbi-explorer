import 'dart:typed_data';

import '../../domain/entities/installed_app.dart';
import '../../domain/ports/app_catalog.dart';
import 'native_channel.dart';

class AndroidAppCatalog implements AppCatalog {
  final NativeChannel _native;
  final Map<String, Uint8List> _icons = {};

  AndroidAppCatalog(this._native);

  @override
  Future<List<InstalledApp>> list({required bool includeSystem}) async {
    final raw = await _native.callList('listApps', {'system': includeSystem});
    return [
      for (final m in raw)
        InstalledApp(
          packageName: m['package'] as String,
          label: m['label'] as String,
          version: m['version'] as String,
          apkPath: m['apkPath'] as String,
          size: (m['size'] as num).toInt(),
          system: m['system'] as bool,
          installed: DateTime.fromMillisecondsSinceEpoch((m['installed'] as num).toInt()),
          updated: DateTime.fromMillisecondsSinceEpoch((m['updated'] as num).toInt()),
        ),
    ];
  }

  @override
  Future<Uint8List?> icon(String packageName) async {
    final cached = _icons[packageName];
    if (cached != null) return cached;
    try {
      final bytes = await _native.call<Uint8List>('appIcon', {'package': packageName});
      if (bytes != null) _icons[packageName] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> launch(String packageName) async =>
      await _native.call<bool>('launchApp', {'package': packageName}) ?? false;

  @override
  Future<void> openDetails(String packageName) => _native.call('appDetails', {'package': packageName});

  @override
  Future<void> uninstall(String packageName) => _native.call('uninstallApp', {'package': packageName});
}
