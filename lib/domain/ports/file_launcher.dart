abstract interface class FileLauncher {
  Future<String?> open(String path, {String? mimeType});
  Future<void> share(List<String> paths);
}
