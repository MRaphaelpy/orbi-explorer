import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';
import '../../domain/ports/file_launcher.dart';
import '../../domain/ports/file_system.dart';
import '../navigation/location.dart';
import '../navigation/window_manager.dart';
import '../operations/clipboard.dart';
import '../operations/file_operations.dart';
import '../operations/naming.dart';
import '../settings/app_settings.dart';
import '../viewers/file_opener.dart';
import 'dialogs.dart';
import 'file_action.dart';
import 'properties_dialog.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

bool _single(List<FileEntry> s) => s.length == 1;

class CopyAction extends FileAction {
  final FileClipboard _clipboard;
  const CopyAction(this._clipboard);

  @override
  String label(AppLocalizations l10n) => l10n.copy;
  @override
  IconData get icon => Icons.copy_rounded;
  @override
  bool get primary => true;

  @override
  Future<void> run(ActionContext ctx) async {
    _clipboard.set([for (final e in ctx.selection) e.path], cut: false);
    ctx.window.clearSelection();
    showMessage(ctx.context, ctx.context.l10n.itemsCopied(ctx.selection.length));
  }
}

class CutAction extends FileAction {
  final FileClipboard _clipboard;
  const CutAction(this._clipboard);

  @override
  String label(AppLocalizations l10n) => l10n.cut;
  @override
  IconData get icon => Icons.content_cut_rounded;
  @override
  bool get primary => true;

  @override
  Future<void> run(ActionContext ctx) async {
    _clipboard.set([for (final e in ctx.selection) e.path], cut: true);
    ctx.window.clearSelection();
    showMessage(ctx.context, ctx.context.l10n.itemsCut(ctx.selection.length));
  }
}

class DeleteAction extends FileAction {
  final FileOperations _ops;
  final AppSettings _settings;
  const DeleteAction(this._ops, this._settings);

  @override
  String label(AppLocalizations l10n) => l10n.delete;
  @override
  IconData get icon => Icons.delete_outline_rounded;
  @override
  bool get primary => true;

  @override
  Future<void> run(ActionContext ctx) async {
    var toTrash = _settings.useTrash;
    final n = ctx.selection.length;
    final ok = await showDialog<bool>(
      context: ctx.context,
      builder: (dctx) => StatefulBuilder(
        builder: (dctx, setState) => AlertDialog(
          title: Text(dctx.l10n.delete),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n == 1 ? dctx.l10n.deleteOne(ctx.selection.first.name) : dctx.l10n.deleteMany(n)),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: toTrash,
                onChanged: (v) => setState(() => toTrash = v!),
                title: Text(dctx.l10n.moveToTrash),
              ),
            ],
          ),
          actions: [
            AppButton.text(label: dctx.l10n.cancel, onPressed: () => Navigator.pop(dctx, false)),
            AppButton(label: dctx.l10n.delete, onPressed: () => Navigator.pop(dctx, true)),
          ],
        ),
      ),
    );
    if (ok != true || !ctx.context.mounted) return;
    ctx.window.clearSelection();
    final task = await _ops.delete([for (final e in ctx.selection) e.path], toTrash: toTrash);
    if (ctx.context.mounted) {
      reportErrors(ctx.context, task.errors, success: toTrash ? ctx.context.l10n.movedToTrash : ctx.context.l10n.deleted);
    }
  }
}

class RenameAction extends FileAction {
  final FileOperations _ops;
  const RenameAction(this._ops);

  @override
  String label(AppLocalizations l10n) => l10n.rename;
  @override
  IconData get icon => Icons.drive_file_rename_outline_rounded;
  @override
  bool get primary => true;
  @override
  bool isAvailable(List<FileEntry> selection) => _single(selection);

  @override
  Future<void> run(ActionContext ctx) async {
    final entry = ctx.selection.first;
    final name = await askFileName(ctx.context, title: ctx.context.l10n.rename, initial: entry.name);
    if (name == null || name == entry.name || !ctx.context.mounted) return;
    try {
      await _ops.rename(entry.path, name);
      ctx.window.clearSelection();
    } on Exception catch (e) {
      if (ctx.context.mounted) showMessage(ctx.context, ctx.context.l10n.renameFailed(ctx.context.l10n.error(e)));
    }
  }
}

class SelectAllAction extends FileAction {
  const SelectAllAction();

  @override
  String label(AppLocalizations l10n) => l10n.selectAll;
  @override
  IconData get icon => Icons.select_all_rounded;

  @override
  Future<void> run(ActionContext ctx) async => ctx.window.selectAll([for (final e in ctx.visible) e.path]);
}

class ShareAction extends FileAction {
  final FileLauncher _launcher;
  const ShareAction(this._launcher);

  @override
  String label(AppLocalizations l10n) => l10n.share;
  @override
  IconData get icon => Icons.share_rounded;
  @override
  bool isAvailable(List<FileEntry> selection) => selection.isNotEmpty && selection.every((e) => !e.isDir);

  @override
  Future<void> run(ActionContext ctx) => _launcher.share([for (final e in ctx.selection) e.path]);
}

class CompressAction extends FileAction {
  final FileOperations _ops;
  final FileSystemProvider _fs;
  const CompressAction(this._ops, this._fs);

  @override
  String label(AppLocalizations l10n) => l10n.compressZip;
  @override
  IconData get icon => Icons.folder_zip_rounded;

  @override
  Future<void> run(ActionContext ctx) async {
    final first = ctx.selection.first;
    final suggested = ctx.selection.length == 1 ? '${p.basenameWithoutExtension(first.name)}.zip' : '${ctx.context.l10n.defaultZipName}.zip';
    final name = await askFileName(ctx.context, title: ctx.context.l10n.compressAs, initial: suggested);
    if (name == null || !ctx.context.mounted) return;
    final dir = p.dirname(first.path);
    final zipPath = await uniquePath(_fs, dir, name.endsWith('.zip') ? name : '$name.zip');
    ctx.window.clearSelection();
    final task = await _ops.compress([for (final e in ctx.selection) e.path], zipPath);
    if (ctx.context.mounted) reportErrors(ctx.context, task.errors, success: ctx.context.l10n.created(p.basename(zipPath)));
  }
}

class ExtractAction extends FileAction {
  final FileOperations _ops;
  final FileSystemProvider _fs;
  const ExtractAction(this._ops, this._fs);

  @override
  String label(AppLocalizations l10n) => l10n.extractHere;
  @override
  IconData get icon => Icons.unarchive_rounded;
  @override
  bool isAvailable(List<FileEntry> selection) =>
      _single(selection) && !selection.first.isDir && isExtractable(selection.first.path);

  @override
  Future<void> run(ActionContext ctx) async {
    final entry = ctx.selection.first;
    final dest = await uniquePath(_fs, p.dirname(entry.path), p.basenameWithoutExtension(entry.name));
    ctx.window.clearSelection();
    final task = await _ops.extract(entry.path, dest);
    if (ctx.context.mounted) reportErrors(ctx.context, task.errors, success: ctx.context.l10n.extractedTo(p.basename(dest)));
  }
}

class OpenAsAction extends FileAction {
  final OpenerRegistry _openers;
  const OpenAsAction(this._openers);

  @override
  String label(AppLocalizations l10n) => l10n.openAs;
  @override
  IconData get icon => Icons.open_in_new_rounded;
  @override
  bool isAvailable(List<FileEntry> selection) => _single(selection) && !selection.first.isDir;

  @override
  Future<void> run(ActionContext ctx) async {
    final opener = await showDialog<FileOpener>(
      context: ctx.context,
      builder: (dctx) => SimpleDialog(
        title: Text(dctx.l10n.openAsTitle),
        children: [
          for (final o in _openers.all)
            ListTile(leading: Icon(o.icon), title: Text(o.label(dctx.l10n)), onTap: () => Navigator.pop(dctx, o)),
        ],
      ),
    );
    if (opener != null && ctx.context.mounted) {
      ctx.window.clearSelection();
      await opener.open(ctx.context, ctx.selection.first);
    }
  }
}

class FavoriteAction extends FileAction {
  final AppSettings _settings;
  const FavoriteAction(this._settings);

  @override
  String label(AppLocalizations l10n) => l10n.toggleFavorite;
  @override
  IconData get icon => Icons.star_rounded;
  @override
  bool isAvailable(List<FileEntry> selection) => _single(selection) && selection.first.isDir;

  @override
  Future<void> run(ActionContext ctx) async {
    final path = ctx.selection.first.path;
    _settings.toggleFavorite(path);
    ctx.window.clearSelection();
    showMessage(ctx.context, _settings.isFavorite(path) ? ctx.context.l10n.favoriteAdded : ctx.context.l10n.favoriteRemoved);
  }
}

class OpenInNewWindowAction extends FileAction {
  final WindowManager _windows;
  const OpenInNewWindowAction(this._windows);

  @override
  String label(AppLocalizations l10n) => l10n.openInNewWindow;
  @override
  IconData get icon => Icons.add_to_photos_rounded;
  @override
  bool isAvailable(List<FileEntry> selection) => _single(selection) && selection.first.isDir;

  @override
  Future<void> run(ActionContext ctx) async {
    ctx.window.clearSelection();
    _windows.open(Location.dir(ctx.selection.first.path), newWindow: true);
  }
}

class CopyPathAction extends FileAction {
  const CopyPathAction();

  @override
  String label(AppLocalizations l10n) => l10n.copyPath;
  @override
  IconData get icon => Icons.link_rounded;
  @override
  bool isAvailable(List<FileEntry> selection) => _single(selection);

  @override
  Future<void> run(ActionContext ctx) async {
    await Clipboard.setData(ClipboardData(text: ctx.selection.first.path));
    if (ctx.context.mounted) showMessage(ctx.context, ctx.context.l10n.pathCopied);
  }
}

class PropertiesAction extends FileAction {
  final FileSystemProvider _fs;
  const PropertiesAction(this._fs);

  @override
  String label(AppLocalizations l10n) => l10n.properties;
  @override
  IconData get icon => Icons.info_outline_rounded;

  @override
  Future<void> run(ActionContext ctx) => showPropertiesDialog(ctx.context, _fs, ctx.selection);
}
