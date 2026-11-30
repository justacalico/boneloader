import '../utils/version_utils.dart';

class AppUpdate {
  const AppUpdate({
    required this.tag,
    required this.version,
    required this.url,
  });
  final String tag;
  final Version version;
  final String url;
}

enum UpdateCheckResult { upToDate, updateAvailable, failed }
