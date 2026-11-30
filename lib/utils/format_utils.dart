String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var v = bytes / 1024.0;
  var u = 0;
  while (v >= 1024 && u < units.length - 1) {
    v /= 1024;
    u++;
  }
  return '${v.toStringAsFixed(v >= 100 ? 0 : 1)} ${units[u]}';
}

String formatCount(int n) {
  if (n < 1000) return '$n';
  if (n < 1000000) return '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}K';
  return '${(n / 1000000).toStringAsFixed(1)}M';
}

String formatDate(DateTime? d) {
  if (d == null) return '';
  final l = d.toLocal();
  String two(int x) => x.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)}';
}

String formatDateTime(DateTime? d) {
  if (d == null) return '';
  final l = d.toLocal();
  String two(int x) => x.toString().padLeft(2, '0');
  return '${formatDate(d)} ${two(l.hour)}:${two(l.minute)}';
}

String normalizeFolderName(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
