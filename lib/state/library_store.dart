import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/installed_mod.dart';
import '../models/modio_mod.dart';
import '../utils/format_utils.dart';

enum InstallStatus {
  installed,
  updateAvailable,
  notInstalled,
  foreignInstalled,
}

class LibraryStore extends ChangeNotifier {
  LibraryStore(this._modsDir);

  String _modsDir;
  List<InstalledMod> _mods = [];
  bool _scanning = false;

  String get modsDir => _modsDir;
  List<InstalledMod> get mods => _mods;
  bool get scanning => _scanning;

  set modsDir(String dir) {
    _modsDir = dir;
    notifyListeners();
  }

  Future<void> rescan() async {
    _scanning = true;
    notifyListeners();
    try {
      _mods = _scan();
    } finally {
      _scanning = false;
      notifyListeners();
    }
  }

  List<InstalledMod> _scan() {
    final found = <InstalledMod>[];
    final dir = Directory(_modsDir);
    if (dir.existsSync()) {
      for (final e in dir.listSync()) {
        if (e is Directory) {
          final m = InstalledMod.read(e);
          if (m != null) found.add(m);
        }
      }
    }
    found.sort((a, b) => a.folderName.compareTo(b.folderName));
    return found;
  }

  InstalledMod? matchFor(ModioMod mod) {
    final expected = normalizeFolderName(mod.expectedFolderName);
    final byId = mod.id;
    for (final m in _mods) {
      if (m.modId != null && m.modId == byId) return m;
      if (normalizeFolderName(m.folderName) == expected) return m;
    }
    return null;
  }

  InstallStatus statusFor(ModioMod mod) {
    final inst = matchFor(mod);
    if (inst == null) return InstallStatus.notInstalled;
    if (!inst.managed) return InstallStatus.foreignInstalled;
    final file = mod.modfile;
    if (file == null) return InstallStatus.installed;
    if (inst.modfileId != null && inst.modfileId == file.id) {
      return InstallStatus.installed;
    }
    if (inst.md5 != null && file.md5 != null && inst.md5 == file.md5) {
      return InstallStatus.installed;
    }
    return InstallStatus.updateAvailable;
  }

  void markInstalled(InstalledMod mod) {
    _mods.removeWhere((m) => m.path == mod.path);
    _mods.add(mod);
    _mods.sort((a, b) => a.folderName.compareTo(b.folderName));
    notifyListeners();
  }

  void markRemoved(String path) {
    _mods.removeWhere((m) => m.path == path);
    notifyListeners();
  }
}
