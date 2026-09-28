import 'package:flutter/foundation.dart';

enum TaskKind { delete, trash, move, copy, compress, extract }

class IntoItselfError {
  final String name;
  const IntoItselfError(this.name);
}

class ItemError {
  final String name;
  final Object error;
  const ItemError(this.name, this.error);
}

class FileTask extends ChangeNotifier {
  final TaskKind kind;
  String current = '';
  int doneBytes = 0;
  int totalBytes = 0;
  int doneItems = 0;
  int totalItems = 0;
  bool _cancelled = false;
  final List<Object> errors = [];

  FileTask(this.kind);

  bool get isCancelled => _cancelled;

  double? get fraction {
    if (totalBytes > 0) return (doneBytes / totalBytes).clamp(0, 1).toDouble();
    if (totalItems > 0) return (doneItems / totalItems).clamp(0, 1).toDouble();
    return null;
  }

  void report() => notifyListeners();

  void cancel() {
    _cancelled = true;
    notifyListeners();
  }

  void throwIfCancelled() {
    if (_cancelled) throw const OperationCancelled();
  }
}

class OperationCancelled implements Exception {
  const OperationCancelled();
}
