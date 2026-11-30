import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../models/app_update.dart';
import '../services/version_checker.dart';
import '../utils/version_utils.dart';

class VersionStore extends ChangeNotifier {
  VersionStore(this._checker, {PackageInfo? info})
      : _installed = info != null
            ? Version.tryParse(info.version) ?? const Version(0, 0, 0)
            : const Version(0, 0, 0);

  final VersionChecker _checker;
  final Version _installed;

  Version get installed => _installed;

  bool _checking = false;
  UpdateCheckResult? _result;
  AppUpdate? _latest;
  Future<void>? _pending;

  bool get checking => _checking;
  UpdateCheckResult? get result => _result;
  AppUpdate? get latest => _latest;
  String get releasesUrl => _checker.releasesUrl;

  Future<void> check() {
    _pending ??= _doCheck().whenComplete(() => _pending = null);
    return _pending!;
  }

  Future<void> _doCheck() async {
    _checking = true;
    notifyListeners();
    try {
      _latest = await _checker.latestRelease();
      _result = _latest != null && _latest!.version > _installed
          ? UpdateCheckResult.updateAvailable
          : UpdateCheckResult.upToDate;
    } catch (_) {
      _result = UpdateCheckResult.failed;
    } finally {
      _checking = false;
      notifyListeners();
    }
  }
}
