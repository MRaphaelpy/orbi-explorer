import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../domain/entities/storage_volume.dart';
import '../navigation/explorer_window.dart';
import '../navigation/location.dart';
import '../storage/volumes_controller.dart';
import '../../l10n/l10n.dart';

class PathBar extends StatefulWidget {
  final String path;
  const PathBar({super.key, required this.path});

  @override
  State<PathBar> createState() => _PathBarState();
}

class _PathBarState extends State<PathBar> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(PathBar old) {
    super.didUpdateWidget(old);
    _scrollToEnd();
  }

  @override
  void initState() {
    super.initState();
    _scrollToEnd();
  }

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<(String, String)> _segments(AppLocalizations l10n, List<StorageVolume> volumes) {
    final volume = volumeOf(widget.path, volumes);
    final segments = <(String, String)>[];
    var current = volume?.path ?? '/';
    segments.add((volume?.label ?? l10n.root, current));
    final rest = p.relative(widget.path, from: current);
    if (rest != '.') {
      for (final part in p.split(rest)) {
        current = p.join(current, part);
        segments.add((part, current));
      }
    }
    return segments;
  }

  @override
  Widget build(BuildContext context) {
    final segments = _segments(context.l10n, context.watch<VolumesController>().list);
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: segments.length,
          separatorBuilder: (_, _) => const Icon(Icons.chevron_right_rounded, size: 18),
          itemBuilder: (ctx, i) {
            final (label, path) = segments[i];
            final last = i == segments.length - 1;
            return TextButton(
              style: TextButton.styleFrom(
                foregroundColor: last ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              onPressed: last ? null : () => context.read<ExplorerWindow>().go(Location.dir(path)),
              child: Text(label, style: TextStyle(fontWeight: last ? FontWeight.w700 : FontWeight.w500)),
            );
          },
        ),
      ),
    );
  }
}
