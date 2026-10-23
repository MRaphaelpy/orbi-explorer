List<String> parseKeywords(String text) {
  final out = <String>[];
  void addWords(String s) => out.addAll(s.split(' ').where((w) => w.isNotEmpty));
  void addPart(int i, String part) {
    if (i.isEven) {
      addWords(part);
    } else if (part.isNotEmpty) {
      out.add(part);
    }
  }

  final parts = '$text '.split('"');
  if (parts.length.isOdd) {
    for (var i = 0; i < parts.length; i++) {
      addPart(i, parts[i]);
    }
  } else {
    for (var i = 0; i < parts.length - 2; i++) {
      addPart(i, parts[i]);
    }
    addWords('${parts[parts.length - 2]}"${parts[parts.length - 1]}');
  }
  return out;
}
