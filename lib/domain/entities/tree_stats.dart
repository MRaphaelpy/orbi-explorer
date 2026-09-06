class TreeStats {
  final int bytes;
  final int files;
  final int dirs;

  const TreeStats({this.bytes = 0, this.files = 0, this.dirs = 0});

  int get items => files + dirs;

  TreeStats operator +(TreeStats o) => TreeStats(bytes: bytes + o.bytes, files: files + o.files, dirs: dirs + o.dirs);
}
