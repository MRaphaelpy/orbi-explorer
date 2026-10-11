import 'package:flutter/widgets.dart';

import '../../domain/entities/file_entry.dart';
import '../../l10n/l10n.dart';

abstract interface class FileOpener {
  String label(AppLocalizations l10n);

  IconData get icon;

  bool canOpen(FileEntry entry);

  Future<void> open(BuildContext context, FileEntry entry, {List<FileEntry> siblings = const []});
}

class OpenerRegistry {
  final List<FileOpener> openers;

  final FileOpener fallback;

  const OpenerRegistry(this.openers, {required this.fallback});

  FileOpener openerFor(FileEntry entry) =>
      openers.firstWhere((o) => o.canOpen(entry), orElse: () => fallback);

  List<FileOpener> get all => [...openers, fallback];
}
