import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/ports/key_value_store.dart';

class SharedPrefsStore implements KeyValueStore {
  final SharedPreferences _prefs;

  const SharedPrefsStore(this._prefs);

  @override
  int? getInt(String key) => _prefs.getInt(key);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  @override
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> setStringList(String key, List<String> value) => _prefs.setStringList(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
