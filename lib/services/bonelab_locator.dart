import 'dart:io';

import 'package:path/path.dart' as p;

class BonelabLocator {
  const BonelabLocator({
    this.steamRoots,
    this.userProfile,
    this.windowsOverride,
  });

  final List<String>? steamRoots;
  final String? userProfile;
  final bool? windowsOverride;

  static const appId = '1592190';
  static const modsTail = 'Stress Level Zero/BONELAB/Mods';

  bool get _isWindows => windowsOverride ?? Platform.isWindows;

  Future<List<String>> findCandidates() async {
    final out = <String>[];
    if (_isWindows) {
      final profile = userProfile ?? Platform.environment['USERPROFILE'];
      if (profile != null) {
        out.add(
          p.join(
            profile,
            'AppData',
            'LocalLow',
            'Stress Level Zero',
            'BONELAB',
            'Mods',
          ),
        );
      }
    } else {
      for (final lib in await _steamLibraries()) {
        out.add(
          p.join(
            lib,
            'steamapps',
            'compatdata',
            appId,
            'pfx',
            'drive_c',
            'users',
            'steamuser',
            'AppData',
            'LocalLow',
            'Stress Level Zero',
            'BONELAB',
            'Mods',
          ),
        );
      }
    }
    return out;
  }

  Future<String?> detect() async {
    for (final dir in await findCandidates()) {
      if (await Directory(dir).exists()) return dir;
    }
    return null;
  }

  Future<List<String>> _steamLibraries() async {
    final roots =
        steamRoots ??
        [
          '${Platform.environment['HOME']}/.steam/steam',
          '${Platform.environment['HOME']}/.local/share/Steam',
          '${Platform.environment['HOME']}/.var/app/com.valvesoftware.Steam/.steam/steam',
        ];
    final libs = <String>{};
    for (final root in roots) {
      if (await Directory('$root/steamapps/common/BONELAB').exists()) {
        libs.add(root);
      }
      final vdf = File('$root/steamapps/libraryfolders.vdf');
      if (await vdf.exists()) {
        for (final m in RegExp(
          '"path"\\s+"([^"]+)"',
        ).allMatches(await vdf.readAsString())) {
          final lib = m.group(1)!.replaceAll('\\\\', '/').replaceAll('\\', '/');
          if (await Directory('$lib/steamapps/common/BONELAB').exists()) {
            libs.add(lib);
          }
        }
      }
    }
    return libs.toList();
  }

  String normalize(String dir) {
    if (p.basename(dir) == 'BONELAB') return p.join(dir, 'Mods');
    return dir;
  }

  Future<bool> validate(String dir) => Directory(normalize(dir)).exists();
}
