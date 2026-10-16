import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../domain/entities/file_entry.dart';
import '../../domain/ports/file_system.dart';
import '../actions/dialogs.dart';
import '../browser/file_visuals.dart';
import '../operations/file_operations.dart';
import '../operations/naming.dart';
import '../operations/services/archive_service.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class ArchiveViewerPage extends StatefulWidget {
  final FileEntry entry;
  const ArchiveViewerPage({super.key, required this.entry});

  @override
  State<ArchiveViewerPage> createState() => _ArchiveViewerPageState();
}

class _ArchiveViewerPageState extends State<ArchiveViewerPage> {
  late final Future<List<ArchiveEntryInfo>> _entries = context.read<ArchiveService>().listZip(widget.entry.path);

  Future<void> _extract() async {
    final fs = context.read<FileSystemProvider>();
    final ops = context.read<FileOperations>();
    final dest = await uniquePath(fs, p.dirname(widget.entry.path), p.basenameWithoutExtension(widget.entry.name));
    final task = await ops.extract(widget.entry.path, dest);
    if (mounted) reportErrors(context, task.errors, success: context.l10n.extractedTo(p.basename(dest)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.entry.name, overflow: TextOverflow.ellipsis)),
      floatingActionButton: AppFab(icon: Icons.unarchive_rounded, label: context.l10n.extractHere, onPressed: _extract),
      body: FutureBuilder<List<ArchiveEntryInfo>>(
        future: _entries,
        builder: (ctx, snap) {
          if (snap.hasError) return Center(child: Text(context.l10n.readFailed('${snap.error}')));
          if (!snap.hasData) return const AppLoading();
          final list = snap.data!;
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final e = list[i];
              return ListTile(
                dense: true,
                leading: Icon(iconFor(e.name, isDir: e.isDir), color: colorFor(e.name, isDir: e.isDir)),
                title: Text(e.name),
                trailing: e.isDir ? null : Text(formatSize(e.size)),
              );
            },
          );
        },
      ),
    );
  }
}
