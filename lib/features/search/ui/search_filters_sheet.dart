import 'package:material_ui/material_ui.dart';

import '../domain/search_query.dart';
import '../../theming/components/app_components.dart';
import '../../../l10n/l10n.dart';

typedef _Label = String Function(AppLocalizations l10n);

String _any(AppLocalizations l) => l.any;

final _sizePresets = <(_Label, int, int)>[
  (_any, -1, -1),
  ((_) => '< 100 KB', -1, 100 * 1024),
  ((_) => '100 KB – 1 MB', 100 * 1024, 1024 * 1024),
  ((_) => '1 – 16 MB', 1024 * 1024, 16 * 1024 * 1024),
  ((_) => '16 – 128 MB', 16 * 1024 * 1024, 128 * 1024 * 1024),
  ((_) => '> 128 MB', 128 * 1024 * 1024, -1),
];

final _datePresets = <(_Label, Duration?)>[
  (_any, null),
  ((l) => l.today, const Duration(days: 1)),
  ((l) => l.lastWeek, const Duration(days: 7)),
  ((l) => l.lastMonth, const Duration(days: 30)),
  ((l) => l.lastYear, const Duration(days: 365)),
];

Future<SearchQuery?> showSearchFilters(BuildContext context, SearchQuery initial) {
  var q = initial;
  return showModalBottomSheet<SearchQuery>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final sizeIndex = _sizePresets.indexWhere((s) => s.$2 == q.minSize && s.$3 == q.maxSize);
        final now = DateTime.now().millisecondsSinceEpoch;
        final dateIndex = _datePresets.indexWhere((d) => d.$2 == null
            ? q.minDate < 0
            : q.minDate >= 0 && ((now - q.minDate) - d.$2!.inMilliseconds).abs() < Duration.millisecondsPerDay);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ctx.l10n.filters, style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 16),
                Text(ctx.l10n.size, style: const TextStyle(fontWeight: FontWeight.w600)),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var i = 0; i < _sizePresets.length; i++)
                    AppFilterChip(
                      label: _sizePresets[i].$1(ctx.l10n),
                      selected: i == sizeIndex,
                      onSelected: () => setState(() => q = q.copyWith(minSize: _sizePresets[i].$2, maxSize: _sizePresets[i].$3)),
                    ),
                ]),
                const SizedBox(height: 16),
                Text(ctx.l10n.modified, style: const TextStyle(fontWeight: FontWeight.w600)),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var i = 0; i < _datePresets.length; i++)
                    AppFilterChip(
                      label: _datePresets[i].$1(ctx.l10n),
                      selected: i == dateIndex,
                      onSelected: () => setState(() {
                        final d = _datePresets[i].$2;
                        q = q.copyWith(minDate: d == null ? -1 : now - d.inMilliseconds, maxDate: -1);
                      }),
                    ),
                ]),
                const SizedBox(height: 8),
                AppSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ctx.l10n.deepSearch),
                  subtitle: Text(ctx.l10n.deepSearchHint),
                  value: q.deep,
                  onChanged: (v) => setState(() => q = q.copyWith(deep: v)),
                ),
                AppSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ctx.l10n.includeHidden),
                  value: q.showHidden,
                  onChanged: (v) => setState(() => q = q.copyWith(showHidden: v)),
                ),
                AppSwitchTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ctx.l10n.includeSubfolders),
                  value: q.recursive,
                  onChanged: (v) => setState(() => q = q.copyWith(recursive: v)),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(label: ctx.l10n.search, onPressed: () => Navigator.pop(ctx, q)),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
