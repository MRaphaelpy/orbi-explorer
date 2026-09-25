import 'package:material_ui/material_ui.dart';

import '../../domain/entities/file_category.dart';

extension FileCategoryVisuals on FileCategory {
  IconData get icon => switch (this) {
        FileCategory.image => Icons.image_rounded,
        FileCategory.music => Icons.music_note_rounded,
        FileCategory.video => Icons.movie_rounded,
        FileCategory.document => Icons.description_rounded,
        FileCategory.apk => Icons.android_rounded,
        FileCategory.archive => Icons.folder_zip_rounded,
      };

  Color get color => switch (this) {
        FileCategory.image => const Color(0xFF26A69A),
        FileCategory.music => const Color(0xFFEF5350),
        FileCategory.video => const Color(0xFF7E57C2),
        FileCategory.document => const Color(0xFF42A5F5),
        FileCategory.apk => const Color(0xFF66BB6A),
        FileCategory.archive => const Color(0xFFFFA726),
      };
}

const folderColor = Color(0xFFFFB300);

IconData iconFor(String path, {required bool isDir}) {
  if (isDir) return Icons.folder_rounded;
  final e = extOf(path);
  if (e == 'pdf') return Icons.picture_as_pdf_rounded;
  if (const ['doc', 'docx', 'odt', 'rtf'].contains(e)) return Icons.article_rounded;
  if (const ['xls', 'xlsx', 'ods', 'csv'].contains(e)) return Icons.table_chart_rounded;
  if (const ['ppt', 'pptx', 'odp'].contains(e)) return Icons.slideshow_rounded;
  if (isText(path)) return Icons.text_snippet_rounded;
  return categoryOf(path)?.icon ?? Icons.insert_drive_file_rounded;
}

Color colorFor(String path, {required bool isDir}) {
  if (isDir) return folderColor;
  final e = extOf(path);
  if (e == 'pdf') return const Color(0xFFE53935);
  if (const ['xls', 'xlsx', 'ods', 'csv'].contains(e)) return const Color(0xFF43A047);
  if (const ['ppt', 'pptx', 'odp'].contains(e)) return const Color(0xFFF4511E);
  if (isText(path)) return const Color(0xFF78909C);
  return categoryOf(path)?.color ?? const Color(0xFF90A4AE);
}
