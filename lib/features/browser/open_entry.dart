import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/file_entry.dart';
import '../navigation/explorer_window.dart';
import '../navigation/location.dart';
import '../viewers/file_opener.dart';

Future<void> openEntry(BuildContext context, FileEntry entry, {List<FileEntry> siblings = const []}) async {
  if (entry.isDir) {
    context.read<ExplorerWindow>().go(Location.dir(entry.path));
    return;
  }
  await context.read<OpenerRegistry>().openerFor(entry).open(context, entry, siblings: siblings);
}
