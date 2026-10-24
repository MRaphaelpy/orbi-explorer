import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../browser/file_thumbnail.dart';
import '../browser/file_visuals.dart';
import '../browser/open_entry.dart';
import '../navigation/explorer_window.dart';
import '../navigation/location.dart';
import 'storage_analyzer.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class AnalyzerView extends StatefulWidget {
  final String root;
  const AnalyzerView({super.key, required this.root});

  @override
  State<AnalyzerView> createState() => _AnalyzerViewState();
}

class _AnalyzerViewState extends State<AnalyzerView> {
  late Future<StorageReport> _report = context.read<StorageAnalyzer>().analyze(widget.root);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<StorageReport>(
      future: _report,
      builder: (context, snap) {
        if (!snap.hasData) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const AppLoading(),
              const SizedBox(height: 16),
              Text(context.l10n.analyzing),
            ]),
          );
        }
        final r = snap.data!;
        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _report = context.read<StorageAnalyzer>().analyze(widget.root));
            await _report;
          },
          child: ListView(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.paddingOf(context).bottom),
            children: [
              _card(context, context.l10n.summary, [
                ListTile(
                  title: Text(formatSize(r.totalBytes), style: Theme.of(context).textTheme.headlineSmall),
                  subtitle: Text(context.l10n.filesIn(r.totalFiles, widget.root)),
                ),
                for (final entry in (r.byCategory.entries.toList()..sort((a, b) => b.value - a.value)))
                  _bar(context, entry.key == null ? context.l10n.other : context.l10n.category(entry.key!), entry.value, r.totalBytes,
                      entry.key?.color ?? Colors.blueGrey, entry.key?.icon ?? Icons.insert_drive_file_rounded),
              ]),
              const SizedBox(height: 10),
              _card(context, context.l10n.biggestFolders, [
                for (final f in r.folders.take(15))
                  InkWell(
                    onTap: () => context.read<ExplorerWindow>().go(Location.dir(f.path)),
                    child: _bar(context, p.basename(f.path), f.bytes, r.totalBytes, folderColor, Icons.folder_rounded,
                        trailing: context.l10n.filesShort(f.files)),
                  ),
              ]),
              const SizedBox(height: 10),
              _card(context, context.l10n.biggestFiles, [
                for (final e in r.largestFiles)
                  ListTile(
                    leading: FileThumbnail(entry: e, size: 40),
                    title: Text(e.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(p.dirname(e.path), maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Text(formatSize(e.size)),
                    onTap: () => openEntry(context, e),
                  ),
              ]),
            ],
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context, String title, List<Widget> children) => Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            ...children,
            const SizedBox(height: 8),
          ],
        ),
      );

  Widget _bar(BuildContext context, String label, int bytes, int total, Color color, IconData icon, {String? trailing}) {
    final frac = total == 0 ? 0.0 : bytes / total;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text('${formatSize(bytes)}${trailing == null ? '' : ' · $trailing'}'),
                ]),
                const SizedBox(height: 4),
                AppProgressBar(value: frac, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
