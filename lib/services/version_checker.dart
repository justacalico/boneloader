import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_update.dart';
import '../utils/version_utils.dart';

class VersionChecker {
  const VersionChecker(
    this._http, {
    this.projectPath = 'HttpAnimations/boneloader',
  });

  final http.Client _http;
  final String projectPath;

  String get releasesUrl => 'https://gitlab.com/$projectPath/-/releases';

  Future<AppUpdate?> latestRelease() async {
    var page = 1;
    AppUpdate? best;
    while (true) {
      final res = await _http.get(
        Uri.parse(
          'https://gitlab.com/api/v4/projects/${Uri.encodeComponent(projectPath)}'
          '/releases?per_page=100&page=$page&order_by=released_at&sort=desc',
        ),
      );
      if (res.statusCode != 200) {
        throw Exception('releases api: ${res.statusCode}');
      }
      final list = jsonDecode(res.body) as List;
      if (list.isEmpty) break;
      for (final r in list) {
        final tag = (r as Map<String, dynamic>)['tag_name'] as String? ?? '';
        final v = Version.tryParse(tag);
        if (v != null && (best == null || v > best.version)) {
          best = AppUpdate(
            tag: tag,
            version: v,
            url: 'https://gitlab.com/$projectPath/-/releases/$tag',
          );
        }
      }
      if (list.length < 100) break;
      page++;
    }
    return best;
  }

  Future<UpdateCheckResult> check(Version installed) async {
    try {
      final latest = await latestRelease();
      if (latest == null || latest.version > installed) {
        return latest == null
            ? UpdateCheckResult.upToDate
            : UpdateCheckResult.updateAvailable;
      }
      return UpdateCheckResult.upToDate;
    } catch (_) {
      return UpdateCheckResult.failed;
    }
  }
}
