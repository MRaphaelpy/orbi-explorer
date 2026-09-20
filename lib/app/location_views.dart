import 'package:flutter/widgets.dart';

import '../features/analyzer/analyzer_view.dart';
import '../features/apps/apps_view.dart';
import '../features/browser/directory_view.dart';
import '../features/library/category_view.dart';
import '../features/navigation/location.dart';
import '../features/search/ui/search_view.dart';
import '../features/theming/app_layout.dart';
import '../features/trash/trash_view.dart';

Widget buildLocationView(BuildContext context, Location loc) => switch (loc.kind) {
      LocationKind.home => AppLayoutScope.of(context).home(),
      LocationKind.dir => DirectoryView(path: loc.path!),
      LocationKind.category => CategoryView(category: loc.category),
      LocationKind.recent => const CategoryView(category: null),
      LocationKind.search => SearchView(query: loc.query!),
      LocationKind.apps => const AppsView(),
      LocationKind.trash => const TrashView(),
      LocationKind.analyzer => AnalyzerView(root: loc.path!),
    };

bool filtersInPlace(LocationKind kind) => const {
      LocationKind.category,
      LocationKind.recent,
      LocationKind.apps,
      LocationKind.trash,
    }.contains(kind);

bool hidesSearch(LocationKind kind) => kind == LocationKind.search || kind == LocationKind.analyzer;
