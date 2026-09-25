import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/file_entry.dart';
import '../actions/file_action.dart';
import '../navigation/explorer_window.dart';
import '../../l10n/l10n.dart';

class SelectionBar extends StatelessWidget {
  final List<FileEntry> visible;

  const SelectionBar({super.key, required this.visible});

  @override
  Widget build(BuildContext context) {
    final window = context.watch<ExplorerWindow>();
    if (!window.selecting) return const SizedBox.shrink();
    final selection = [for (final e in visible) if (window.selection.contains(e.path)) e];
    final actions = context.read<ActionRegistry>().available(selection);
    final primary = actions.where((a) => a.primary).toList();
    final more = actions.where((a) => !a.primary).toList();
    final ctx = ActionContext(context: context, selection: selection, visible: visible, window: window);

    return BottomAppBar(
      child: Row(
        children: [
          for (final a in primary) Expanded(child: _BarButton(icon: a.icon, label: a.label(context.l10n), onTap: () => a.run(ctx))),
          if (more.isNotEmpty)
            Expanded(
              child: PopupMenuButton<FileAction>(
                onSelected: (a) => a.run(ctx),
                itemBuilder: (_) => [
                  for (final a in more)
                    PopupMenuItem(value: a, child: ListTile(leading: Icon(a.icon), title: Text(a.label(context.l10n)))),
                ],
                child: _BarButton(icon: Icons.more_horiz_rounded, label: context.l10n.more),
              ),
            ),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _BarButton({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
    return onTap == null ? content : InkWell(onTap: onTap, child: content);
  }
}
