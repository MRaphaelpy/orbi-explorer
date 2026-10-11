import 'package:material_ui/material_ui.dart';

import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';
import '../../domain/ports/file_launcher.dart';
import '../actions/dialogs.dart';
import 'archive_viewer.dart';
import 'file_opener.dart';
import 'image_viewer.dart';
import 'media_player.dart';
import 'text_editor.dart';
import '../../l10n/l10n.dart';

Future<void> _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

(List<FileEntry>, int) _playlist(FileEntry entry, List<FileEntry> siblings, bool Function(String) accepts) {
  final list = [for (final s in siblings) if (!s.isDir && accepts(s.path)) s];
  final i = list.indexWhere((s) => s.path == entry.path);
  return i < 0 ? ([entry], 0) : (list, i);
}

class ImageOpener implements FileOpener {
  const ImageOpener();

  @override
  String label(AppLocalizations l10n) => l10n.openerImage;
  @override
  IconData get icon => Icons.image_rounded;
  @override
  bool canOpen(FileEntry e) => isImage(e.path);

  @override
  Future<void> open(BuildContext context, FileEntry entry, {List<FileEntry> siblings = const []}) {
    final (images, index) = _playlist(entry, siblings, isImage);
    return _push(context, ImageViewerPage(images: images, initialIndex: index));
  }
}

class MediaOpener implements FileOpener {
  const MediaOpener();

  @override
  String label(AppLocalizations l10n) => l10n.openerMedia;
  @override
  IconData get icon => Icons.play_circle_rounded;
  @override
  bool canOpen(FileEntry e) => isAudio(e.path) || isVideo(e.path);

  @override
  Future<void> open(BuildContext context, FileEntry entry, {List<FileEntry> siblings = const []}) {
    final sameKind = isVideo(entry.path) ? isVideo : isAudio;
    final (queue, index) = _playlist(entry, siblings, sameKind);
    return _push(context, MediaPlayerPage(queue: queue, initialIndex: index));
  }
}

class TextOpener implements FileOpener {
  const TextOpener();

  @override
  String label(AppLocalizations l10n) => l10n.openerText;
  @override
  IconData get icon => Icons.text_snippet_rounded;
  @override
  bool canOpen(FileEntry e) => isText(e.path) || (extOf(e.path).isEmpty && e.size < 64 * 1024);

  @override
  Future<void> open(BuildContext context, FileEntry entry, {List<FileEntry> siblings = const []}) =>
      _push(context, TextEditorPage(entry: entry));
}

class ArchiveOpener implements FileOpener {
  const ArchiveOpener();

  @override
  String label(AppLocalizations l10n) => l10n.openerArchive;
  @override
  IconData get icon => Icons.folder_zip_rounded;

  @override
  bool canOpen(FileEntry e) => const ['zip', 'jar'].contains(extOf(e.path));

  @override
  Future<void> open(BuildContext context, FileEntry entry, {List<FileEntry> siblings = const []}) =>
      _push(context, ArchiveViewerPage(entry: entry));
}

class ExternalOpener implements FileOpener {
  final FileLauncher _launcher;
  const ExternalOpener(this._launcher);

  @override
  String label(AppLocalizations l10n) => l10n.openerOther;
  @override
  IconData get icon => Icons.apps_rounded;
  @override
  bool canOpen(FileEntry e) => true;

  @override
  Future<void> open(BuildContext context, FileEntry entry, {List<FileEntry> siblings = const []}) async {
    final error = await _launcher.open(entry.path);
    if (error != null && context.mounted) showMessage(context, context.l10n.noAppToOpen(error));
  }
}
