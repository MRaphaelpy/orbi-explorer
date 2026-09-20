import 'package:flutter/foundation.dart';

import 'location.dart';

class ExplorerWindow extends ChangeNotifier {
  final List<Location> _history;
  final Set<String> selection = {};
  String filter = '';
  bool filtering = false;

  ExplorerWindow(Location start) : _history = [start];

  Location get location => _history.last;
  bool get canGoBack => _history.length > 1;
  bool get selecting => selection.isNotEmpty;

  void go(Location loc) {
    if (loc == location) return;
    _history.add(loc);
    _resetView();
  }

  void replace(Location loc) {
    _history[_history.length - 1] = loc;
    _resetView();
  }

  bool back() {
    if (selecting) {
      clearSelection();
    } else if (filtering) {
      setFiltering(false);
    } else if (canGoBack) {
      _history.removeLast();
      _resetView();
    } else {
      return false;
    }
    return true;
  }

  void _resetView() {
    selection.clear();
    filter = '';
    filtering = false;
    notifyListeners();
  }

  void toggle(String path) {
    selection.contains(path) ? selection.remove(path) : selection.add(path);
    notifyListeners();
  }

  void selectAll(Iterable<String> paths) {
    selection.addAll(paths);
    notifyListeners();
  }

  void clearSelection() {
    selection.clear();
    notifyListeners();
  }

  void setFiltering(bool on) {
    filtering = on;
    if (!on) filter = '';
    notifyListeners();
  }

  void setFilter(String text) {
    filter = text;
    notifyListeners();
  }
}
