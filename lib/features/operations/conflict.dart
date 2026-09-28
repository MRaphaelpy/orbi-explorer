enum ConflictAction { overwrite, skip, rename, cancel }

class ConflictChoice {
  final ConflictAction action;
  final bool applyToAll;

  const ConflictChoice(this.action, {this.applyToAll = false});
}

typedef ConflictResolver = Future<ConflictChoice> Function(String name);
