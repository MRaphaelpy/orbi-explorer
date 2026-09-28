import 'package:flutter/foundation.dart';

class FileClipboard extends ChangeNotifier {
  List<String> _paths = const [];
  bool _cut = false;

  List<String> get paths => _paths;
  bool get isCut => _cut;
  bool get isEmpty => _paths.isEmpty;

  void set(List<String> paths, {required bool cut}) {
    _paths = List.unmodifiable(paths);
    _cut = cut;
    notifyListeners();
  }

  void clear() {
    _paths = const [];
    notifyListeners();
  }
}
