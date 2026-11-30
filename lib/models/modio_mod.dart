import 'modio_user.dart';

class ModioMediaImage {
  const ModioMediaImage(this.filename, this.original, this.thumb320, this.thumb1280);
  final String filename;
  final String original;
  final String? thumb320;
  final String? thumb1280;

  factory ModioMediaImage.fromJson(Map<String, dynamic> j) => ModioMediaImage(
        j['filename'] as String? ?? '',
        j['original'] as String? ?? '',
        j['thumb_320x180'] as String?,
        j['thumb_1280x720'] as String?,
      );
}

class ModioLogo {
  const ModioLogo({this.original, this.thumb320, this.thumb640, this.thumb1280});
  final String? original;
  final String? thumb320;
  final String? thumb640;
  final String? thumb1280;

  String? get card => thumb640 ?? thumb320 ?? original;
  String? get hero => thumb1280 ?? thumb640 ?? original;

  factory ModioLogo.fromJson(Map<String, dynamic>? j) => ModioLogo(
        original: j?['original'] as String?,
        thumb320: j?['thumb_320x180'] as String?,
        thumb640: j?['thumb_640x360'] as String?,
        thumb1280: j?['thumb_1280x720'] as String?,
      );
}

class ModioFile {
  const ModioFile({
    required this.id,
    required this.version,
    required this.filesize,
    required this.filename,
    this.changelog,
    this.md5,
    this.binaryUrl,
    this.dateAdded,
    this.virusScanStatus,
    this.platforms = const [],
  });

  final int id;
  final String version;
  final int filesize;
  final String filename;
  final String? changelog;
  final String? md5;
  final String? binaryUrl;
  final DateTime? dateAdded;
  final int? virusScanStatus;
  final List<String> platforms;

  factory ModioFile.fromJson(Map<String, dynamic>? j) => ModioFile(
        id: j?['id'] as int? ?? 0,
        version: j?['version'] as String? ?? '',
        filesize: j?['filesize'] as int? ?? 0,
        filename: j?['filename'] as String? ?? '',
        changelog: j?['changelog'] as String?,
        md5: j?['metadata_md5'] as String?,
        binaryUrl: (j?['download'] as Map<String, dynamic>?)?['binary_url'] as String?,
        dateAdded: j?['date_added'] is int
            ? DateTime.fromMillisecondsSinceEpoch((j!['date_added'] as int) * 1000)
            : null,
        virusScanStatus: j?['virus_scan_status'] as int?,
        platforms: [
          for (final p in (j?['platforms'] as List?) ?? const [])
            if (p is Map<String, dynamic>) p['platform'] as String? ?? '',
        ],
      );
}

class ModioStats {
  const ModioStats({
    this.downloadsTotal = 0,
    this.downloadsToday = 0,
    this.subscribersTotal = 0,
    this.ratingsTotal = 0,
    this.ratingsPositive = 0,
    this.ratingsNegative = 0,
    this.ratingsPercentagePositive = 0,
    this.ratingsWeightedAggregate = 0,
    this.playsTotal = 0,
    this.modUniqueDownloadsTotal = 0,
  });

  final int downloadsTotal;
  final int downloadsToday;
  final int subscribersTotal;
  final int ratingsTotal;
  final int ratingsPositive;
  final int ratingsNegative;
  final int ratingsPercentagePositive;
  final double ratingsWeightedAggregate;
  final int playsTotal;
  final int modUniqueDownloadsTotal;

  factory ModioStats.fromJson(Map<String, dynamic>? j) => ModioStats(
        downloadsTotal: j?['downloads_total'] as int? ?? 0,
        downloadsToday: j?['downloads_today'] as int? ?? 0,
        subscribersTotal: j?['subscribers_total'] as int? ?? 0,
        ratingsTotal: j?['ratings_total'] as int? ?? 0,
        ratingsPositive: j?['ratings_positive'] as int? ?? 0,
        ratingsNegative: j?['ratings_negative'] as int? ?? 0,
        ratingsPercentagePositive: j?['ratings_percentage_positive'] as int? ?? 0,
        ratingsWeightedAggregate: (j?['ratings_weighted_aggregate'] as num?)?.toDouble() ?? 0,
        playsTotal: j?['plays_total'] as int? ?? 0,
        modUniqueDownloadsTotal: j?['mod_unique_downloads_total'] as int? ?? 0,
      );
}

class ModioMod {
  const ModioMod({
    required this.id,
    required this.gameId,
    required this.name,
    required this.nameId,
    this.summary = '',
    this.description = '',
    this.descriptionPlaintext = '',
    this.profileUrl = '',
    this.homepageUrl,
    this.status = 1,
    this.visible = 1,
    this.maturityOption = 0,
    this.submittedBy,
    this.dateAdded,
    this.dateUpdated,
    this.dateLive,
    this.logo = const ModioLogo(),
    this.images = const [],
    this.youtubeUrls = const [],
    this.tags = const [],
    this.stats = const ModioStats(),
    this.modfile,
  });

  final int id;
  final int gameId;
  final String name;
  final String nameId;
  final String summary;
  final String description;
  final String descriptionPlaintext;
  final String profileUrl;
  final String? homepageUrl;
  final int status;
  final int visible;
  final int maturityOption;
  final ModioUser? submittedBy;
  final DateTime? dateAdded;
  final DateTime? dateUpdated;
  final DateTime? dateLive;
  final ModioLogo logo;
  final List<ModioMediaImage> images;
  final List<String> youtubeUrls;
  final List<String> tags;
  final ModioStats stats;
  final ModioFile? modfile;

  String get authorName => submittedBy?.shownName ?? '';
  String get authorUsername => submittedBy?.username ?? '';
  String get expectedFolderName => '$authorUsername.$name';
  double get ratingRatio =>
      stats.ratingsTotal > 0 ? stats.ratingsPositive / stats.ratingsTotal : 0;

  factory ModioMod.fromJson(Map<String, dynamic> j) => ModioMod(
        id: j['id'] as int? ?? 0,
        gameId: j['game_id'] as int? ?? 0,
        name: j['name'] as String? ?? '',
        nameId: j['name_id'] as String? ?? '',
        summary: j['summary'] as String? ?? '',
        description: j['description'] as String? ?? '',
        descriptionPlaintext: j['description_plaintext'] as String? ?? '',
        profileUrl: j['profile_url'] as String? ?? '',
        homepageUrl: j['homepage_url'] as String?,
        status: j['status'] as int? ?? 1,
        visible: j['visible'] as int? ?? 1,
        maturityOption: j['maturity_option'] as int? ?? 0,
        submittedBy: j['submitted_by'] is Map<String, dynamic>
            ? ModioUser.fromJson(j['submitted_by'] as Map<String, dynamic>)
            : null,
        dateAdded: _ts(j['date_added']),
        dateUpdated: _ts(j['date_updated']),
        dateLive: _ts(j['date_live']),
        logo: ModioLogo.fromJson(j['logo'] as Map<String, dynamic>?),
        images: [
          for (final i in (j['media'] as Map<String, dynamic>?)?['images'] as List? ?? const [])
            if (i is Map<String, dynamic>) ModioMediaImage.fromJson(i),
        ],
        youtubeUrls: [
          for (final y in (j['media'] as Map<String, dynamic>?)?['youtube'] as List? ?? const [])
            if (y is String) y,
        ],
        tags: [
          for (final t in (j['tags'] as List?) ?? const [])
            if (t is Map<String, dynamic>) t['name'] as String? ?? '',
        ],
        stats: ModioStats.fromJson(j['stats'] as Map<String, dynamic>?),
        modfile: j['modfile'] is Map<String, dynamic>
            ? ModioFile.fromJson(j['modfile'] as Map<String, dynamic>)
            : null,
      );

  static DateTime? _ts(dynamic v) =>
      v is int && v > 0 ? DateTime.fromMillisecondsSinceEpoch(v * 1000) : null;
}

class ModioPage<T> {
  const ModioPage({required this.data, required this.count, required this.total});
  final List<T> data;
  final int count;
  final int total;

  bool get hasMore => data.length < total;
}

class TagGroup {
  const TagGroup({required this.name, required this.tags, this.hidden = false, this.multiple = true});
  final String name;
  final List<String> tags;
  final bool hidden;
  final bool multiple;

  factory TagGroup.fromJson(Map<String, dynamic> j) => TagGroup(
        name: j['name'] as String? ?? '',
        hidden: j['hidden'] as bool? ?? false,
        multiple: j['multiple'] as bool? ?? true,
        tags: [
          for (final t in (j['tags'] as List?) ?? const [])
            if (t is String) t,
        ],
      );
}
