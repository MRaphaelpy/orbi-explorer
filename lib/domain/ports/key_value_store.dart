abstract interface class KeyValueStore {
  int? getInt(String key);
  bool? getBool(String key);
  String? getString(String key);
  List<String>? getStringList(String key);
  Future<void> setInt(String key, int value);
  Future<void> setBool(String key, bool value);
  Future<void> setString(String key, String value);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}
