import 'package:material_ui/material_ui.dart';

import '../domain/entities/file_category.dart';
import '../domain/ports/file_system.dart';
import '../features/operations/file_task.dart';
import '../features/operations/naming.dart';
import '../features/settings/app_settings.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

const supportedLanguages = {'pt': 'Português (Brasil)', 'en': 'English', 'es': 'Español'};

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension L10nLabels on AppLocalizations {
  String category(FileCategory c) => switch (c) {
        FileCategory.image => catImages,
        FileCategory.music => catMusic,
        FileCategory.video => catVideos,
        FileCategory.document => catDocuments,
        FileCategory.apk => catApks,
        FileCategory.archive => catArchives,
      };

  String sortLabel(SortBy s) => switch (s) {
        SortBy.name => sortName,
        SortBy.size => sortSize,
        SortBy.date => sortDate,
        SortBy.type => sortType,
      };

  String task(TaskKind k) => switch (k) {
        TaskKind.delete => taskDeleting,
        TaskKind.trash => taskTrashing,
        TaskKind.move => taskMoving,
        TaskKind.copy => taskCopying,
        TaskKind.compress => taskCompressing,
        TaskKind.extract => taskExtracting,
      };

  String nameProblem(NameProblem p) => switch (p) {
        NameProblem.empty => nameEmpty,
        NameProblem.invalid => nameInvalid,
        NameProblem.slash => nameSlash,
      };

  String error(Object e) => switch (e) {
        IntoItselfError(:final name) => errorIntoItself(name),
        ItemError(:final name, :final error) => '$name: ${this.error(error)}',
        AlreadyExistsException(:final path) => errorAlreadyExists(path),
        _ => e.toString(),
      };
}
