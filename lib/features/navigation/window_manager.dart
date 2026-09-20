import 'package:flutter/foundation.dart';

import 'explorer_window.dart';
import 'location.dart';

class WindowManager extends ChangeNotifier {
  final List<ExplorerWindow> windows = [ExplorerWindow(const Location.home())];
  int _active = 0;

  ExplorerWindow get active => windows[_active];
  int get activeIndex => _active;

  void open(Location loc, {bool newWindow = false}) {
    if (newWindow) {
      windows.add(ExplorerWindow(loc));
      _active = windows.length - 1;
    } else {
      active.go(loc);
    }
    notifyListeners();
  }

  void switchTo(int i) {
    _active = i;
    notifyListeners();
  }

  void close(int i) {
    if (windows.length == 1) {
      windows[0].dispose();
      windows[0] = ExplorerWindow(const Location.home());
    } else {
      windows.removeAt(i).dispose();
      if (_active > i || _active >= windows.length) _active--;
    }
    notifyListeners();
  }
}
