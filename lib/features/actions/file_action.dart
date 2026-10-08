import 'package:material_ui/material_ui.dart';

import '../../domain/entities/file_entry.dart';
import '../navigation/explorer_window.dart';
import '../../l10n/l10n.dart';

class ActionContext {
  final BuildContext context;
  final List<FileEntry> selection;

  final List<FileEntry> visible;
  final ExplorerWindow window;

  const ActionContext({
    required this.context,
    required this.selection,
    required this.visible,
    required this.window,
  });
}

abstract class FileAction {
  const FileAction();

  String label(AppLocalizations l10n);
  IconData get icon;

  bool get primary => false;

  bool isAvailable(List<FileEntry> selection) => selection.isNotEmpty;

  Future<void> run(ActionContext ctx);
}

class ActionRegistry {
  final List<FileAction> actions;

  const ActionRegistry(this.actions);

  List<FileAction> available(List<FileEntry> selection) =>
      [for (final a in actions) if (a.isAvailable(selection)) a];
}
