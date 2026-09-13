import 'package:flutter/services.dart';

class NativeChannel {
  final MethodChannel _channel;

  const NativeChannel([this._channel = const MethodChannel('orbi/native')]);

  Future<T?> call<T>(String method, [Map<String, Object?>? args]) => _channel.invokeMethod<T>(method, args);

  Future<List<Map<dynamic, dynamic>>> callList(String method, [Map<String, Object?>? args]) async =>
      await _channel.invokeListMethod<Map<dynamic, dynamic>>(method, args) ?? const [];
}
