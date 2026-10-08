import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/format.dart';
import '../../domain/entities/file_entry.dart';
import '../../domain/entities/tree_stats.dart';
import '../../domain/ports/file_system.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

Future<void> showPropertiesDialog(BuildContext context, FileSystemProvider fs, List<FileEntry> entries) {
  final l10n = context.l10n;
  final single = entries.length == 1 ? entries.first : null;
  final needsMeasure = entries.length > 1 || (single?.isDir ?? false);
  final stats = needsMeasure ? fs.measure([for (final e in entries) e.path]) : null;

  Widget row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 96, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
            Expanded(child: SelectableText(value)),
          ],
        ),
      );

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(single?.name ?? l10n.itemsCount(entries.length)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (single != null) ...[
              row(l10n.propLocation, p.dirname(single.path)),
              row(l10n.propType, single.isDir ? l10n.folder : (p.extension(single.name).isEmpty ? l10n.file : p.extension(single.name))),
              row(l10n.propModified, formatDate(single.modified)),
              if (!single.isDir) row(l10n.propSize, l10n.sizeWithBytes(formatSize(single.size), single.size)),
            ],
            if (stats != null)
              FutureBuilder<TreeStats>(
                future: stats,
                builder: (ctx, snap) {
                  final s = snap.data;
                  if (s == null) return row(l10n.propSize, l10n.calculating);
                  return Column(children: [
                    row(l10n.propSize, l10n.sizeWithBytes(formatSize(s.bytes), s.bytes)),
                    row(l10n.propContents, l10n.contentsValue(s.files, single == null ? s.dirs : s.dirs - 1)),
                  ]);
                },
              ),
          ],
        ),
      ),
      actions: [AppButton.text(label: l10n.close, onPressed: () => Navigator.pop(ctx))],
    ),
  );
}
