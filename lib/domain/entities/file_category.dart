import 'package:path/path.dart' as p;

enum FileCategory {
  image(imageExts),
  music(audioExts),
  video(videoExts),
  document(documentExts),
  apk(['apk', 'xapk', 'apks']),
  archive(archiveExts);

  final List<String> extensions;

  const FileCategory(this.extensions);

  String get key => name;

  bool get isMediaType => this == image || this == music || this == video;

  static FileCategory? fromKey(String? key) {
    for (final c in values) {
      if (c.key == key) return c;
    }
    return null;
  }
}

const imageExts = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic', 'heif', 'svg', 'ico', 'tif', 'tiff'];
const audioExts = ['mp3', 'm4a', 'aac', 'ogg', 'oga', 'opus', 'wav', 'flac', 'amr', 'wma', 'mid', 'midi', '3ga'];
const videoExts = ['mp4', 'mkv', 'webm', 'avi', 'mov', '3gp', 'm4v', 'wmv', 'flv', 'ts', 'mpg', 'mpeg'];
const documentExts = [
  'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'odt', 'ods', 'odp', 'rtf', 'txt', 'epub', 'csv', 'md'
];
const archiveExts = ['zip', 'rar', '7z', 'tar', 'gz', 'tgz', 'bz2', 'xz', 'jar'];
const textExts = [
  'txt', 'log', 'md', 'json', 'xml', 'csv', 'ini', 'conf', 'cfg', 'prop', 'properties', 'yaml', 'yml', 'toml',
  'html', 'htm', 'css', 'js', 'ts', 'dart', 'java', 'kt', 'kts', 'py', 'c', 'h', 'cpp', 'hpp', 'cs', 'go', 'rs',
  'sh', 'bat', 'sql', 'gradle', 'srt', 'vtt', 'nfo', 'rc'
];

const extractableExts = ['zip', 'jar', 'apk', 'tar', 'gz', 'tgz', 'bz2', 'xz'];

String extOf(String path) {
  final e = p.extension(path);
  return e.isEmpty ? '' : e.substring(1).toLowerCase();
}

FileCategory? categoryOf(String path) {
  final e = extOf(path);
  if (e.isEmpty) return null;
  for (final c in FileCategory.values) {
    if (c.extensions.contains(e)) return c;
  }
  return null;
}

bool isImage(String path) => imageExts.contains(extOf(path)) && extOf(path) != 'svg';
bool isVideo(String path) => videoExts.contains(extOf(path));
bool isAudio(String path) => audioExts.contains(extOf(path));
bool isText(String path) => textExts.contains(extOf(path));
bool isExtractable(String path) => extractableExts.contains(extOf(path));
