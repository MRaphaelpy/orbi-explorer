import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/file_category.dart';
import '../../domain/entities/file_entry.dart';
import 'file_visuals.dart';

class FileThumbnail extends StatelessWidget {
  final FileEntry entry;
  final double size;
  final bool showPreview;

  const FileThumbnail({super.key, required this.entry, required this.size, this.showPreview = true});

  @override
  Widget build(BuildContext context) {
    final color = colorFor(entry.path, isDir: entry.isDir);
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: entry.isDir ? Colors.transparent : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Icon(iconFor(entry.path, isDir: entry.isDir), color: color, size: entry.isDir ? size : size * 0.6),
    );
    if (!showPreview || entry.isDir || !isImage(entry.path)) return fallback;
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.18),
      child: Image.file(
        File(entry.path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: px,
        filterQuality: FilterQuality.low,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
