class InstalledApp {
  final String packageName;
  final String label;
  final String version;
  final String apkPath;
  final int size;
  final bool system;
  final DateTime installed;
  final DateTime updated;

  const InstalledApp({
    required this.packageName,
    required this.label,
    required this.version,
    required this.apkPath,
    required this.size,
    required this.system,
    required this.installed,
    required this.updated,
  });
}
