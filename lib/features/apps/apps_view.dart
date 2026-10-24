import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../domain/entities/installed_app.dart';
import '../../domain/ports/app_catalog.dart';
import '../../domain/ports/file_launcher.dart';
import '../actions/dialogs.dart';
import '../navigation/explorer_window.dart';
import '../../domain/ports/file_system.dart';
import '../operations/file_operations.dart';
import '../operations/naming.dart';
import '../search/domain/search_query.dart';
import '../storage/volumes_controller.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class AppsView extends StatefulWidget {
  const AppsView({super.key});

  @override
  State<AppsView> createState() => _AppsViewState();
}

class _AppsViewState extends State<AppsView> {
  List<InstalledApp>? _apps;
  bool _system = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _apps = null);
    final apps = await context.read<AppCatalog>().list(includeSystem: _system);
    if (mounted) setState(() => _apps = apps);
  }

  @override
  Widget build(BuildContext context) {
    final filter = context.watch<ExplorerWindow>().filter;
    final q = SearchQuery(root: '', keywordText: filter);
    final apps = _apps;
    final visible = apps == null
        ? null
        : [for (final a in apps) if (q.scoreName(a.label) >= 0 || q.scoreName(a.packageName) >= 0) a];

    return Column(
      children: [
        AppSwitchTile(
          title: Text(context.l10n.showSystemApps),
          value: _system,
          onChanged: (v) {
            _system = v;
            _load();
          },
        ),
        const Divider(height: 1),
        Expanded(
          child: visible == null
              ? const AppLoading()
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (ctx, i) => _AppTile(app: visible[i], onChanged: _load),
                ),
        ),
      ],
    );
  }
}

class _AppTile extends StatelessWidget {
  final InstalledApp app;
  final VoidCallback onChanged;

  const _AppTile({required this.app, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<AppCatalog>();
    return ListTile(
      leading: FutureBuilder(
        future: catalog.icon(app.packageName),
        builder: (ctx, snap) => snap.data == null
            ? const Icon(Icons.android_rounded, size: 40)
            : Image.memory(snap.data!, width: 40, height: 40, gaplessPlayback: true),
      ),
      title: Text(app.label),
      subtitle: Text('${app.version} · ${formatSize(app.size)}', maxLines: 1),
      onTap: () => _menu(context),
    );
  }

  Future<void> _menu(BuildContext context) async {
    final catalog = context.read<AppCatalog>();
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(app.label, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(app.packageName)),
          ListTile(leading: const Icon(Icons.launch_rounded), title: Text(ctx.l10n.open), onTap: () => Navigator.pop(ctx, 'open')),
          ListTile(leading: const Icon(Icons.save_alt_rounded), title: Text(ctx.l10n.backupApk), onTap: () => Navigator.pop(ctx, 'backup')),
          ListTile(leading: const Icon(Icons.share_rounded), title: Text(ctx.l10n.shareApk), onTap: () => Navigator.pop(ctx, 'share')),
          ListTile(leading: const Icon(Icons.info_outline_rounded), title: Text(ctx.l10n.details), onTap: () => Navigator.pop(ctx, 'details')),
          if (!app.system)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: Text(ctx.l10n.uninstall),
              onTap: () => Navigator.pop(ctx, 'uninstall'),
            ),
        ]),
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case 'open':
        if (!await catalog.launch(app.packageName) && context.mounted) showMessage(context, context.l10n.appCantOpen);
      case 'backup':
        await _backup(context);
      case 'share':
        await context.read<FileLauncher>().share([app.apkPath]);
      case 'details':
        await catalog.openDetails(app.packageName);
      case 'uninstall':
        await catalog.uninstall(app.packageName);
        onChanged();
    }
  }

  Future<void> _backup(BuildContext context) async {
    final ops = context.read<FileOperations>();
    final fs = context.read<FileSystemProvider>();
    final dir = p.join(context.read<VolumesController>().defaultRoot, 'Orbi', 'Backups');
    final name = '${app.label}_${app.version}.apk'.replaceAll(RegExp(r'[/\\:*?"<>|]'), '_');
    if (await fs.stat(dir) == null) await fs.createDirectory(dir);
    final task = await ops.copyAs(app.apkPath, await uniquePath(fs, dir, name));
    if (context.mounted) reportErrors(context, task.errors, success: context.l10n.backupSaved);
  }
}
