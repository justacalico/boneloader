import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../models/modio_mod.dart';
import '../models/installed_mod.dart';

class ModInstaller {
  const ModInstaller(this._http);

  final http.Client _http;

  Future<String> install(
    ModioMod mod,
    String modsDir, {
    void Function(int received, int total)? onProgress,
    void Function()? onExtracting,
  }) async {
    final file = mod.modfile;
    final url = file?.binaryUrl;
    if (file == null || url == null) {
      throw StateError('mod ${mod.id} has no downloadable file');
    }
    final tmp = await File(
      '${Directory.systemTemp.path}/boneloader-${mod.id}-${file.id}.zip',
    ).create(recursive: true);
    try {
      await _download(url, tmp, file.filesize, onProgress);
      onExtracting?.call();
      final bytes = await tmp.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      final roots = <String>{};
      for (final e in archive.files) {
        final first = e.name.split('/').first;
        if (first.isNotEmpty) roots.add(first);
      }
      if (roots.length == 1) {
        for (final e in archive.files) {
          await _writeEntry(e, modsDir);
        }
        await _writeManifest(modsDir, mod, file, roots.first);
        return p.join(modsDir, roots.first);
      }
      final dest = p.join(modsDir, mod.expectedFolderName);
      for (final e in archive.files) {
        await _writeEntry(e, dest);
      }
      await _writeManifest(
        Directory(dest).parent.path,
        mod,
        file,
        mod.expectedFolderName,
      );
      return dest;
    } finally {
      if (await tmp.exists()) await tmp.delete();
    }
  }

  Future<void> _writeEntry(ArchiveFile e, String base) async {
    final clean = e.name.replaceAll('\\', '/');
    if (clean.contains('..')) return;
    final out = File(p.join(base, clean));
    if (e.isFile) {
      await out.parent.create(recursive: true);
      await out.writeAsBytes(e.content as List<int>);
    } else {
      await Directory(out.path).create(recursive: true);
    }
  }

  Future<void> _writeManifest(
    String modsDir,
    ModioMod mod,
    ModioFile file,
    String folderName,
  ) async {
    final manifest = File(
      p.join(modsDir, folderName, InstalledMod.manifestName),
    );
    await manifest.create(recursive: true);
    await manifest.writeAsString(
      jsonEncode({
        'mod_id': mod.id,
        'modfile_id': file.id,
        'md5': file.md5,
        'installed_at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      }),
    );
  }

  Future<void> _download(
    String url,
    File dest,
    int total,
    void Function(int received, int total)? onProgress,
  ) async {
    final req = http.Request('GET', Uri.parse(url));
    final res = await _http.send(req);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw HttpException(
        'download failed: ${res.statusCode}',
        uri: Uri.parse(url),
      );
    }
    final sink = dest.openWrite();
    var received = 0;
    final declared = (res.contentLength ?? 0) > 0 ? res.contentLength! : total;
    try {
      await for (final chunk in res.stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, declared);
      }
    } finally {
      await sink.close();
    }
  }

  Future<void> uninstall(InstalledMod mod) async =>
      Directory(mod.path).deleteSync(recursive: true);
}
