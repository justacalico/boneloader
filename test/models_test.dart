import 'dart:convert';
import 'dart:io';

import 'package:boneloader/models/app_update.dart';
import 'package:boneloader/models/installed_mod.dart';
import 'package:boneloader/models/modio_comment.dart';
import 'package:boneloader/models/modio_mod.dart';
import 'package:boneloader/models/modio_user.dart';
import 'package:boneloader/utils/format_utils.dart';
import 'package:boneloader/utils/version_utils.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('ModioMod', () {
    test('parses a full mod payload', () {
      final mod = ModioMod.fromJson(modJson());
      expect(mod.id, 101);
      expect(mod.gameId, 3809);
      expect(mod.name, 'Cool Map');
      expect(mod.summary, contains('summary'));
      expect(mod.descriptionPlaintext, isNotEmpty);
      expect(mod.homepageUrl, 'https://example.com');
      expect(mod.submittedBy!.username, 'author1');
      expect(mod.authorName, 'Test User');
      expect(mod.authorUsername, 'author1');
      expect(mod.expectedFolderName, 'author1.Cool Map');
      expect(mod.dateAdded, isNotNull);
      expect(mod.dateUpdated, isNotNull);
      expect(mod.dateLive, isNotNull);
      expect(mod.logo.card, 'https://img.mod.io/logo640.png');
      expect(mod.logo.hero, 'https://img.mod.io/logo1280.png');
      expect(mod.images, hasLength(1));
      expect(mod.images.first.thumb320, contains('320'));
      expect(mod.youtubeUrls, ['https://youtube.com/watch?v=x']);
      expect(mod.tags, ['Map', 'Fun']);
      expect(mod.stats.downloadsTotal, 1234);
      expect(mod.stats.ratingsWeightedAggregate, 0.75);
      expect(mod.ratingRatio, 0.8);
      expect(mod.modfile!.id, 555);
      expect(mod.modfile!.md5, 'abc123');
      expect(mod.modfile!.binaryUrl, contains('coolmap.zip'));
      expect(mod.modfile!.platforms, ['windows', 'linux']);
    });

    test('tolerates a sparse payload', () {
      final mod = ModioMod.fromJson({'id': 5, 'name': 'Bare'});
      expect(mod.id, 5);
      expect(mod.submittedBy, isNull);
      expect(mod.authorName, '');
      expect(mod.logo.card, isNull);
      expect(mod.logo.hero, isNull);
      expect(mod.images, isEmpty);
      expect(mod.tags, isEmpty);
      expect(mod.modfile, isNull);
      expect(mod.ratingRatio, 0);
      expect(mod.dateAdded, isNull);
    });

    test('logo falls back across thumbs', () {
      expect(const ModioLogo(original: 'o').card, 'o');
      expect(const ModioLogo(original: 'o').hero, 'o');
      expect(const ModioLogo(original: 'o', thumb320: 't').card, 't');
      expect(const ModioLogo(original: 'o', thumb640: 's').hero, 's');
    });

    test('ModioPage hasMore', () {
      const full = ModioPage<int>(data: [1], count: 1, total: 1);
      const partial = ModioPage<int>(data: [1], count: 1, total: 5);
      expect(full.hasMore, isFalse);
      expect(partial.hasMore, isTrue);
    });

    test('TagGroup fromJson', () {
      final g = TagGroup.fromJson({
        'name': 'Type',
        'hidden': true,
        'multiple': false,
        'tags': ['a', 'b'],
      });
      expect(g.name, 'Type');
      expect(g.hidden, isTrue);
      expect(g.multiple, isFalse);
      expect(g.tags, ['a', 'b']);
      final empty = TagGroup.fromJson({});
      expect(empty.tags, isEmpty);
      expect(empty.multiple, isTrue);
    });
  });

  group('ModioUser', () {
    test('parses and serialises', () {
      final user = ModioUser.fromJson(userJson());
      expect(user.id, 42);
      expect(user.shownName, 'Test User');
      final bare = ModioUser.fromJson({'id': 1, 'username': 'x'});
      expect(bare.shownName, 'x');
      expect(bare.avatarUrl, isNull);
      final j = user.toJson();
      final round = ModioUser.fromJson(j);
      expect(round.username, user.username);
      expect(round.dateJoined, user.dateJoined);
    });
  });

  group('ModioComment', () {
    test('parses and computes depth', () {
      final c = ModioComment.fromJson(commentJson());
      expect(c.karma, 3);
      expect(c.depth, 1);
      final deep = ModioComment.fromJson({
        'id': 2,
        'mod_id': 101,
        'thread_position': '01.02.03',
        'resource_id': 5,
      });
      expect(deep.depth, 3);
      expect(deep.user, isNull);
      expect(deep.dateAdded, isNull);
    });
  });

  group('InstalledMod', () {
    test('reads a managed folder', () async {
      final dir = await Directory.systemTemp.createTemp('blmod');
      addTearDown(() => dir.delete(recursive: true));
      await File('${dir.path}/file.txt').writeAsString('hello');
      await File('${dir.path}/.boneloader.json').writeAsString(
        jsonEncode({
          'mod_id': 7,
          'modfile_id': 9,
          'md5': 'deadbeef',
          'installed_at': 1700000000,
        }),
      );
      final m = (InstalledMod.read(dir))!;
      expect(m.managed, isTrue);
      expect(m.modId, 7);
      expect(m.modfileId, 9);
      expect(m.md5, 'deadbeef');
      expect(m.installedAt, isNotNull);
      expect(m.size, greaterThanOrEqualTo(5));
      expect(m.modified, isNotNull);
    });

    test('reads an unmanaged folder and bad manifests', () async {
      final dir = await Directory.systemTemp.createTemp('blmod2');
      addTearDown(() => dir.delete(recursive: true));
      final plain = (InstalledMod.read(dir))!;
      expect(plain.managed, isFalse);
      expect(plain.size, 0);
      await File('${dir.path}/.boneloader.json').writeAsString('{nope');
      expect(InstalledMod.read(dir), isNull);
    });
  });

  group('Version', () {
    test('parses semver and v-prefixes', () {
      expect(Version.tryParse('v1.2.3'), const Version(1, 2, 3));
      expect(Version.tryParse('V2.0.0'), const Version(2, 0, 0));
      expect(Version.tryParse(' 1.0.1 '), const Version(1, 0, 1));
      expect(
        Version.tryParse('1.2.3-beta.1'),
        const Version(1, 2, 3, 'beta.1'),
      );
      expect(Version.tryParse('1.2.3+build'), const Version(1, 2, 3));
      expect(Version.tryParse('junk'), isNull);
      expect(Version.tryParse('1.2'), isNull);
      expect(() => Version.parse('junk'), throwsFormatException);
    });

    test('compares and orders', () {
      final a = Version.parse('1.0.0');
      final b = Version.parse('1.0.1');
      final c = Version.parse('1.1.0');
      final d = Version.parse('2.0.0');
      final pre = Version.parse('1.0.0-rc');
      expect(a < b, isTrue);
      expect(b < c, isTrue);
      expect(c < d, isTrue);
      expect(d > c, isTrue);
      expect(pre < a, isTrue);
      expect(a > pre, isTrue);
      expect(a == const Version(1, 0, 0), isTrue);
      expect(a == Version.parse('1.0.0-other'), isFalse);
      expect(a.compareTo(const Version(1, 0, 0)), 0);
      expect(pre.compareTo(Version.parse('1.0.0-rc')), 0);
      expect(a.hashCode, const Version(1, 0, 0).hashCode);
      expect('${Version.parse('1.2.3-rc.1')}', '1.2.3-rc.1');
      expect('$a', '1.0.0');
    });
  });

  group('format utils', () {
    test('formatBytes', () {
      expect(formatBytes(512), '512 B');
      expect(formatBytes(2048), '2.0 KB');
      expect(formatBytes(5 * 1024 * 1024), '5.0 MB');
      expect(formatBytes(200 * 1024), '200 KB');
      expect(formatBytes(3 * 1024 * 1024 * 1024), '3.0 GB');
      expect(formatBytes(9 * 1024 * 1024 * 1024 * 1024), '9.0 TB');
    });

    test('formatCount', () {
      expect(formatCount(999), '999');
      expect(formatCount(1500), '1.5K');
      expect(formatCount(15000), '15K');
      expect(formatCount(2500000), '2.5M');
    });

    test('dates', () {
      final d = DateTime(2024, 3, 9, 7, 5);
      expect(formatDate(d), '2024-03-09');
      expect(formatDate(null), '');
      expect(formatDateTime(d), '2024-03-09 07:05');
      expect(formatDateTime(null), '');
    });

    test('normalizeFolderName', () {
      expect(normalizeFolderName('Author.Cool Map!'), 'authorcoolmap');
    });
  });

  test('AppUpdate holds fields', () {
    const u = AppUpdate(
      tag: 'v1.2.3',
      version: Version(1, 2, 3),
      url: 'https://x',
    );
    expect(u.tag, 'v1.2.3');
    expect(u.version, const Version(1, 2, 3));
    expect(UpdateCheckResult.values, hasLength(3));
  });
}
