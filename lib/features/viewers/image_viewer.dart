import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/file_entry.dart';
import '../../domain/ports/file_launcher.dart';
import '../../domain/ports/file_system.dart';
import '../actions/properties_dialog.dart';

class ImageViewerPage extends StatefulWidget {
  final List<FileEntry> images;
  final int initialIndex;

  const ImageViewerPage({super.key, required this.images, required this.initialIndex});

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  bool _chrome = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.images[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: _chrome
          ? AppBar(
              backgroundColor: Colors.black54,
              title: Text(current.name, overflow: TextOverflow.ellipsis),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(18),
                child: Text('${_index + 1} / ${widget.images.length}', style: const TextStyle(color: Colors.white70)),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () => context.read<FileLauncher>().share([current.path]),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline_rounded),
                  onPressed: () => showPropertiesDialog(context, context.read<FileSystemProvider>(), [current]),
                ),
              ],
            )
          : null,
      body: GestureDetector(
        onTap: () => setState(() => _chrome = !_chrome),
        child: PageView.builder(
          controller: _controller,
          itemCount: widget.images.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (ctx, i) => InteractiveViewer(
            maxScale: 6,
            child: Center(
              child: Image.file(
                File(widget.images[i].path),
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image_rounded, color: Colors.white54, size: 80),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
