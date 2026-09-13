import 'package:flutter/foundation.dart';

import '../../domain/entities/storage_volume.dart';
import '../../domain/ports/storage.dart';

class VolumesController extends ChangeNotifier {
  final StorageVolumesSource _source;
  List<StorageVolume> list = const [];

  VolumesController(this._source);

  StorageVolume? get primary => list.isEmpty ? null : list.firstWhere((v) => v.primary, orElse: () => list.first);

  String get defaultRoot => primary?.path ?? '/storage/emulated/0';

  Future<void> refresh() async {
    try {
      list = await _source.load();
    } on Exception {
      list = const [];
    }
    notifyListeners();
  }
}
