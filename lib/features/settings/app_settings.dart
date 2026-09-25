import 'package:material_ui/material_ui.dart';

import '../../domain/ports/key_value_store.dart';

enum ViewMode { list, grid }

enum SortBy { name, size, date, type }

class AppSettings extends ChangeNotifier {
  final KeyValueStore _store;

  AppSettings(this._store);

  ThemeMode get themeMode => ThemeMode.values[_store.getInt('themeMode') ?? ThemeMode.system.index];
  set themeMode(ThemeMode v) => _setInt('themeMode', v.index);

  String? get themeId => _store.getString('themeId');
  set themeId(String? v) {
    v == null ? _store.remove('themeId') : _store.setString('themeId', v);
    notifyListeners();
  }

  int? get seedColor => _store.getInt('seedColor');
  set seedColor(int? v) {
    v == null ? _store.remove('seedColor') : _store.setInt('seedColor', v);
    notifyListeners();
  }

  String? get localeCode => _store.getString('localeCode');
  set localeCode(String? v) {
    v == null ? _store.remove('localeCode') : _store.setString('localeCode', v);
    notifyListeners();
  }

  bool get showHidden => _store.getBool('showHidden') ?? false;
  set showHidden(bool v) => _setBool('showHidden', v);

  ViewMode get viewMode => ViewMode.values[_store.getInt('viewMode') ?? ViewMode.list.index];
  set viewMode(ViewMode v) => _setInt('viewMode', v.index);

  SortBy get sortBy => SortBy.values[_store.getInt('sortBy') ?? SortBy.name.index];
  set sortBy(SortBy v) => _setInt('sortBy', v.index);

  bool get sortAscending => _store.getBool('sortAscending') ?? true;
  set sortAscending(bool v) => _setBool('sortAscending', v);

  bool get foldersFirst => _store.getBool('foldersFirst') ?? true;
  set foldersFirst(bool v) => _setBool('foldersFirst', v);

  bool get useTrash => _store.getBool('useTrash') ?? true;
  set useTrash(bool v) => _setBool('useTrash', v);

  bool get showThumbnails => _store.getBool('showThumbnails') ?? true;
  set showThumbnails(bool v) => _setBool('showThumbnails', v);

  List<String> get favorites => _store.getStringList('favorites') ?? const [];

  bool isFavorite(String path) => favorites.contains(path);

  void toggleFavorite(String path) {
    final list = [...favorites];
    list.contains(path) ? list.remove(path) : list.add(path);
    _store.setStringList('favorites', list);
    notifyListeners();
  }

  List<String> get searchHistory => _store.getStringList('searchHistory') ?? const [];

  void addSearchHistory(String keyword) {
    final k = keyword.trim();
    if (k.isEmpty) return;
    _store.setStringList('searchHistory', [k, ...searchHistory.where((e) => e != k)].take(20).toList());
    notifyListeners();
  }

  void clearSearchHistory() {
    _store.remove('searchHistory');
    notifyListeners();
  }

  void _setInt(String key, int v) {
    _store.setInt(key, v);
    notifyListeners();
  }

  void _setBool(String key, bool v) {
    _store.setBool(key, v);
    notifyListeners();
  }
}
