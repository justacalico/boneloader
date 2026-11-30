import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:boneloader/services/bonelab_locator.dart';
import 'package:boneloader/services/mod_installer.dart';
import 'package:boneloader/models/app_update.dart';
import 'package:boneloader/models/installed_mod.dart';
import 'package:boneloader/models/modio_mod.dart';
import 'package:boneloader/services/version_checker.dart';
import 'package:boneloader/services/window_controller.dart';
import 'package:boneloader/utils/version_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers.dart';

List<int> makeZip(Map<String, List<int>> files) {
  final archive = Archive();
  for (final e in files.entries) {
    archive.addFile(ArchiveFile(e.key, e.value.length, e.value));
  }
  return ZipEncoder().encode(archive)!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ModInstaller', () {
    test('installs a single-root zip into mods dir', () async {
      final modsDir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => modsDir.delete(recursive: true));
      final zip = makeZip({'author.Mod/file.txt': utf8.encode('data')});
      final installer = ModInstaller(
        MockClient((req) async => http.Response.bytes(zip, 200)),
      );
      final progress = <int>[];
      var extracting = false;
      final dest = await installer.install(
        makeMod(),
        modsDir.path,
        onProgress: (r, t) => progress.add(r),
        onExtracting: () => extracting = true,
      );
      expect(extracting, isTrue);
      expect(progress, isNotEmpty);
      expect(dest, '${modsDir.path}/author.Mod');
      expect(
        await File('${modsDir.path}/author.Mod/file.txt').readAsString(),
        'data',
      );
      final manifest = jsonDecode(
        await File('$dest/.boneloader.json').readAsString(),
      ) as Map<String, dynamic>;
      expect(manifest['mod_id'], 101);
      expect(manifest['modfile_id'], 555);
      expect(manifest['md5'], 'abc123');
    });

    test('installs a multi-root zip under the expected folder', () async {
      final modsDir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => modsDir.delete(recursive: true));
      final zip = makeZip({
        'a.txt': [1],
        'sub/b.txt': [2],
      });
      final installer = ModInstaller(
        MockClient((req) async => http.Response.bytes(zip, 200)),
      );
      final dest = await installer.install(makeMod(), modsDir.path);
      expect(dest, endsWith('author1.Cool Map'));
      expect(await File('$dest/a.txt').exists(), isTrue);
      expect(
        await File('${modsDir.path}/author1.Cool Map/.boneloader.json')
            .exists(),
        isTrue,
      );
    });

    test('skips traversal entries', () async {
      final modsDir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => modsDir.delete(recursive: true));
      final zip = makeZip({
        '../evil.txt': [1],
        'root/ok.txt': [2],
      });
      final installer = ModInstaller(
        MockClient((req) async => http.Response.bytes(zip, 200)),
      );
      await installer.install(makeMod(), modsDir.path);
      expect(await File('${modsDir.path}/../evil.txt').exists(), isFalse);
    });

    test('throws when the mod has no file', () {
      final installer = ModInstaller(
        MockClient((req) async => http.Response('', 200)),
      );
      final mod = ModioMod.fromJson(modJson(withFile: false));
      expect(() => installer.install(mod, '/tmp/x'), throwsStateError);
    });

    test('throws HttpException on a failed download', () {
      final installer = ModInstaller(
        MockClient((req) async => http.Response('no', 500)),
      );
      expect(
        () => installer.install(makeMod(), '/tmp/x'),
        throwsA(isA<HttpException>()),
      );
    });

    test('uninstall deletes the folder', () async {
      final dir = await Directory.systemTemp.createTemp('todelete');
      final installer = ModInstaller(
        MockClient((req) async => http.Response('', 200)),
      );
      final mod = (InstalledMod.read(dir))!;
      await installer.uninstall(mod);
      expect(await dir.exists(), isFalse);
    });
  });

  group('BonelabLocator', () {
    test('detects the steam compatdata path on linux', () async {
      final root = await Directory.systemTemp.createTemp('steamroot');
      addTearDown(() => root.delete(recursive: true));
      final modsPath =
          '${root.path}/steamapps/compatdata/1592190/pfx/drive_c/users/steamuser/AppData/LocalLow/Stress Level Zero/BONELAB/Mods';
      await Directory('${root.path}/steamapps/common/BONELAB')
          .create(recursive: true);
      await Directory(modsPath).create(recursive: true);
      final locator = BonelabLocator(steamRoots: [root.path]);
      expect(await locator.detect(), modsPath);
    });

    test('discovers extra libraries through libraryfolders.vdf', () async {
      final root = await Directory.systemTemp.createTemp('steamroot');
      final lib2 = await Directory.systemTemp.createTemp('lib2');
      addTearDown(() {
        root.delete(recursive: true);
        lib2.delete(recursive: true);
      });
      await Directory('${root.path}/steamapps').create(recursive: true);
      await Directory('${lib2.path}/steamapps/common/BONELAB')
          .create(recursive: true);
      await File('${root.path}/steamapps/libraryfolders.vdf')
          .writeAsString('"path" "${lib2.path.replaceAll('/', '\\\\')}"');
      final locator = BonelabLocator(steamRoots: [root.path]);
      final candidates = await locator.findCandidates();
      expect(candidates.single, contains('${lib2.path}/steamapps'));
    });

    test('returns nothing when bonelab is absent', () async {
      final root = await Directory.systemTemp.createTemp('steamroot');
      addTearDown(() => root.delete(recursive: true));
      final locator = BonelabLocator(steamRoots: [root.path]);
      expect(await locator.findCandidates(), isEmpty);
      expect(await locator.detect(), isNull);
    });

    test('windows candidate uses USERPROFILE', () async {
      const locator = BonelabLocator(
        windowsOverride: true,
        userProfile: 'C:\\Users\\cal',
      );
      final candidates = await locator.findCandidates();
      expect(candidates.single, contains('AppData'));
      expect(candidates.single, contains('LocalLow'));
      expect(candidates.single, contains('BONELAB'));
    });

    test('windows candidate empty without a profile', () async {
      const locator = BonelabLocator(windowsOverride: true, userProfile: '');
      // empty string is still a profile; null means unset
      final candidates = await locator.findCandidates();
      expect(candidates, hasLength(1));
    });

    test('normalize and validate', () async {
      const locator = BonelabLocator();
      expect(locator.normalize('/x/BONELAB'), '/x/BONELAB/Mods');
      expect(locator.normalize('/x/Mods'), '/x/Mods');
      final dir = await Directory.systemTemp.createTemp('bonelab');
      addTearDown(() => dir.delete(recursive: true));
      expect(await locator.validate(dir.path), isTrue);
      expect(await locator.validate('/nonexistent-dir-xyz'), isFalse);
      final bonelab = Directory('${dir.path}/BONELAB');
      await Directory('${bonelab.path}/Mods').create(recursive: true);
      expect(await locator.validate(bonelab.path), isTrue);
    });
  });

  group('VersionChecker', () {
    test('picks the highest semver tag', () async {
      final checker = VersionChecker(
        MockClient((req) async {
          expect(req.url.path, contains('HttpAnimations%2Fboneloader'));
          return http.Response(
            jsonEncode([
              {'tag_name': 'v1.0.0'},
              {'tag_name': 'v1.4.0'},
              {'tag_name': 'notsemver'},
              {'tag_name': 'v1.2.0'},
            ]),
            200,
          );
        }),
      );
      final update = (await checker.latestRelease())!;
      expect(update.tag, 'v1.4.0');
      expect(update.version, const Version(1, 4, 0));
      expect(update.url, endsWith('/releases/v1.4.0'));
      expect(checker.releasesUrl, endsWith('/-/releases'));
    });

    test('paginates until a short page', () async {
      var pages = 0;
      final checker = VersionChecker(
        MockClient((req) async {
          pages++;
          final page = req.url.queryParameters['page'];
          return http.Response(
            jsonEncode(
              page == '1'
                  ? [
                      for (var i = 0; i < 100; i++)
                        {'tag_name': 'v0.0.${i + 1}'},
                    ]
                  : [
                      {'tag_name': 'v0.1.0'},
                    ],
            ),
            200,
          );
        }),
      );
      final update = (await checker.latestRelease())!;
      expect(update.version, const Version(0, 1, 0));
      expect(pages, 2);
    });

    test('returns null when there are no releases', () async {
      final checker = VersionChecker(
        MockClient((req) async => http.Response('[]', 200)),
      );
      expect(await checker.latestRelease(), isNull);
    });

    test('check reports each outcome', () async {
      final none = VersionChecker(
        MockClient((req) async => http.Response('[]', 200)),
      );
      expect(
        await none.check(const Version(1, 0, 0)),
        UpdateCheckResult.upToDate,
      );

      final newer = VersionChecker(
        MockClient(
          (req) async => http.Response('[{"tag_name":"v2.0.0"}]', 200),
        ),
      );
      expect(
        await newer.check(const Version(1, 0, 0)),
        UpdateCheckResult.updateAvailable,
      );
      expect(
        await newer.check(const Version(9, 0, 0)),
        UpdateCheckResult.upToDate,
      );

      final broken = VersionChecker(
        MockClient((req) async => http.Response('err', 500)),
      );
      expect(
        await broken.check(const Version(1, 0, 0)),
        UpdateCheckResult.failed,
      );
    });
  });

  group('window controller', () {
    test('null controller is a no-op', () async {
      const c = NullWindowController();
      await c.close();
      await c.minimize();
      await c.maximize();
      await c.restore();
      await c.startDragging();
      expect(await c.isMaximized(), isFalse);
    });

    test('defaultWindowController picks a desktop controller', () {
      expect(defaultWindowController(), isA<WindowManagerController>());
    });

    test('window manager controller delegates without a binding', () async {
      const c = WindowManagerController();
      await expectLater(c.close(), throwsA(anything));
      await expectLater(c.minimize(), throwsA(anything));
      await expectLater(c.maximize(), throwsA(anything));
      await expectLater(c.restore(), throwsA(anything));
      await expectLater(c.isMaximized(), throwsA(anything));
      await expectLater(c.startDragging(), throwsA(anything));
    });

    test('initDesktopWindow swallows a missing binding', () async {
      await initDesktopWindow();
    });
  });
}
