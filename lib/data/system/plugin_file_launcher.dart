import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/ports/file_launcher.dart';

class PluginFileLauncher implements FileLauncher {
  const PluginFileLauncher();

  @override
  Future<String?> open(String path, {String? mimeType}) async {
    final r = await OpenFilex.open(path, type: mimeType);
    return r.type == ResultType.done ? null : r.message;
  }

  @override
  Future<void> share(List<String> paths) =>
      SharePlus.instance.share(ShareParams(files: [for (final path in paths) XFile(path)]));
}
