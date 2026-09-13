import '../../domain/entities/storage_volume.dart';
import '../../domain/ports/storage.dart';
import 'native_channel.dart';

class AndroidStorage implements StorageVolumesSource, StoragePermission {
  final NativeChannel _native;

  const AndroidStorage(this._native);

  @override
  Future<List<StorageVolume>> load() async {
    final raw = await _native.callList('storageVolumes');
    return [
      for (final m in raw)
        StorageVolume(
          path: m['path'] as String,
          label: m['label'] as String,
          total: (m['total'] as num).toInt(),
          free: (m['free'] as num).toInt(),
          removable: m['removable'] as bool,
          primary: m['primary'] as bool,
        ),
    ];
  }

  @override
  Future<bool> isGranted() async => await _native.call<bool>('hasAllFilesAccess') ?? false;

  @override
  Future<void> request() => _native.call('requestAllFilesAccess');
}
