import 'dart:convert';
import 'dart:io';

class InstalledMod {
  const InstalledMod({
    required this.folderName,
    required this.path,
    this.modId,
    this.modfileId,
    this.md5,
    this.installedAt,
    this.modified,
    this.size = 0,
    this.managed = false,
  });

  final String folderName;
  final String path;
  final int? modId;
  final int? modfileId;
  final String? md5;
  final DateTime? installedAt;
  final DateTime? modified;
  final int size;
  final bool managed;

  factory InstalledMod.fromManifest(
    String folderName,
    String path,
    Map<String, dynamic> j, {
    DateTime? modified,
    int size = 0,
  }) => InstalledMod(
    folderName: folderName,
    path: path,
    modId: j['mod_id'] as int?,
    modfileId: j['modfile_id'] as int?,
    md5: j['md5'] as String?,
    installedAt: j['installed_at'] is int
        ? DateTime.fromMillisecondsSinceEpoch((j['installed_at'] as int) * 1000)
        : null,
    modified: modified,
    size: size,
    managed: true,
  );

  static const manifestName = '.boneloader.json';

  static InstalledMod? read(Directory dir) {
    final stat = dir.statSync();
    var size = 0;
    for (final e in dir.listSync(recursive: true)) {
      if (e is File) size += e.lengthSync();
    }
    final manifest = File('${dir.path}/$manifestName');
    if (manifest.existsSync()) {
      try {
        final j =
            jsonDecode(manifest.readAsStringSync()) as Map<String, dynamic>;
        return InstalledMod.fromManifest(
          dir.uri.pathSegments.where((s) => s.isNotEmpty).last,
          dir.path,
          j,
          modified: stat.modified,
          size: size,
        );
      } on FormatException {
        return null;
      } on FileSystemException {
        return null;
      }
    }
    return InstalledMod(
      folderName: dir.uri.pathSegments.where((s) => s.isNotEmpty).last,
      path: dir.path,
      modified: stat.modified,
      size: size,
    );
  }
}
