import '../entities/storage_volume.dart';

abstract interface class StorageVolumesSource {
  Future<List<StorageVolume>> load();
}

abstract interface class StoragePermission {
  Future<bool> isGranted();
  Future<void> request();
}
