import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';
import '../settings/app_settings.dart';

void sortEntries(List<FileEntry> list, {required SortBy by, required bool ascending, required bool foldersFirst}) {
  int compare(FileEntry a, FileEntry b) {
    final r = switch (by) {
      SortBy.name => 0,
      SortBy.size => a.size.compareTo(b.size),
      SortBy.date => a.modified.compareTo(b.modified),
      SortBy.type => extOf(a.path).compareTo(extOf(b.path)),
    };
    final result = r != 0 ? r : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return ascending ? result : -result;
  }

  list.sort((a, b) {
    if (foldersFirst && a.isDir != b.isDir) return a.isDir ? -1 : 1;
    return compare(a, b);
  });
}

extension SortWithSettings on AppSettings {
  void sort(List<FileEntry> list) =>
      sortEntries(list, by: sortBy, ascending: sortAscending, foldersFirst: foldersFirst);
}
