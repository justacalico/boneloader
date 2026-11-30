import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:boneloader/models/app_update.dart';
import 'package:boneloader/models/installed_mod.dart';
import 'package:boneloader/models/modio_mod.dart';
import 'package:boneloader/services/mod_installer.dart';
import 'package:boneloader/services/modio_api.dart';
import 'package:boneloader/services/modio_client.dart';
import 'package:boneloader/services/version_checker.dart';
import 'package:boneloader/state/downloads_store.dart';
import 'package:boneloader/state/library_store.dart';
import 'package:boneloader/state/navigation_store.dart';
import 'package:boneloader/state/session_store.dart';
import 'package:boneloader/state/settings_store.dart';
import 'package:boneloader/state/subscriptions_store.dart';
import 'package:boneloader/state/version_store.dart';
import 'package:boneloader/utils/version_utils.dart';
import 'package:boneloader/views/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

ModioApi api(Future<http.Response> Function(http.Request) fn) =>
    ModioApi(ModioClient(httpClient: MockClient(fn)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsStore', () {
    test('restores and persists all prefs', () async {
      SharedPreferences.setMockInitialValues({
        'bonelab.mods_dir': '/mods',
        'app.locale': 'zh_Hans',
        'app.theme': 'dark',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = SettingsStore(prefs)..restore();
      expect(store.modsDir, '/mods');
      expect(store.locale, const Locale('zh', 'Hans'));
      expect(store.themeMode, ThemeMode.dark);
      expect(store.needsSetup, isFalse);

      await store.setModsDir('/other');
      expect(store.modsDir, '/other');
      expect(prefs.getString('bonelab.mods_dir'), '/other');

      await store.setLocale(const Locale('ga'));
      expect(store.locale, const Locale('ga'));
      expect(prefs.getString('app.locale'), 'ga');

      await store.setLocale(const Locale('en', 'GB'));
      expect(prefs.getString('app.locale'), 'en_GB');

      await store.setLocale(null);
      expect(store.locale, isNull);
      expect(prefs.containsKey('app.locale'), isFalse);

      await store.setThemeMode(ThemeMode.light);
      expect(prefs.getString('app.theme'), 'light');
      await store.setThemeMode(ThemeMode.system);
      expect(store.themeMode, ThemeMode.system);
      expect(prefs.getString('app.theme'), 'system');
    });

    test('defaults when prefs are absent', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = SettingsStore(prefs)..restore();
      expect(store.modsDir, isNull);
      expect(store.needsSetup, isTrue);
      expect(store.locale, isNull);
      expect(store.themeMode, ThemeMode.dark);
    });

    test('skips malformed locale codes', () async {
      SharedPreferences.setMockInitialValues({'app.locale': ''});
      final prefs = await SharedPreferences.getInstance();
      final store = SettingsStore(prefs)..restore();
      expect(store.locale, isNull);
    });
  });

  group('NavigationStore', () {
    test('navigates and opens detail pages', () {
      final store = NavigationStore();
      expect(store.page, AppPage.browse);
      expect(store.openMod, isNull);
      store.goTo(AppPage.library);
      expect(store.page, AppPage.library);
      store.openModDetail(makeMod());
      expect(store.openMod, isNotNull);
      store.closeModDetail();
      expect(store.openMod, isNull);
      expect(store.page, AppPage.library);
      store.openModDetail(makeMod());
      store.goTo(AppPage.settings);
      expect(store.openMod, isNull);
    });
  });

  group('SessionStore', () {
    test('restores a cached session', () async {
      SharedPreferences.setMockInitialValues({
        'modio.access_token': 'tok',
        'modio.user': jsonEncode(makeUser().toJson()),
      });
      final prefs = await SharedPreferences.getInstance();
      final store = SessionStore(
        api((req) async => jsonResponse(userJson())),
        prefs,
      );
      await store.restore();
      expect(store.isSignedIn, isTrue);
      expect(store.user!.username, 'tester');
    });

    test('restores a token without cached user', () async {
      SharedPreferences.setMockInitialValues({'modio.access_token': 'tok'});
      final prefs = await SharedPreferences.getInstance();
      final store = SessionStore(
        api((req) async => jsonResponse(userJson())),
        prefs,
      );
      await store.restore();
      expect(store.isSignedIn, isTrue);
    });

    test('tolerates a corrupt cached user', () async {
      SharedPreferences.setMockInitialValues({
        'modio.access_token': 'tok',
        'modio.user': '{bad',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = SessionStore(
        api((req) async => jsonResponse(userJson())),
        prefs,
      );
      await store.restore();
      expect(store.isSignedIn, isTrue);
    });

    test('clears the session when the token is dead', () async {
      SharedPreferences.setMockInitialValues({'modio.access_token': 'dead'});
      final prefs = await SharedPreferences.getInstance();
      final store = SessionStore(
        api((req) async => http.Response('{}', 401)),
        prefs,
      );
      await store.restore();
      expect(store.isSignedIn, isFalse);
      expect(prefs.getString('modio.access_token'), isNull);
    });

    test('no token means nothing to restore', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = SessionStore(api((req) async => jsonResponse({})), prefs);
      await store.restore();
      expect(store.isSignedIn, isFalse);
    });

    test('email code flow signs in', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = SessionStore(
        api((req) async {
          if (req.url.path.contains('emailrequest')) {
            return jsonResponse({});
          }
          if (req.url.path.contains('emailexchange')) {
            return jsonResponse({'access_token': 'tok'});
          }
          return jsonResponse(userJson());
        }),
        prefs,
      );
      await store.requestCode('a@b.c');
      expect(await store.verifyCode('123'), isTrue);
      expect(store.isSignedIn, isTrue);
      expect(prefs.getString('modio.access_token'), 'tok');
    });

    test('sign in failures surface an error and reset the token', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var fail = true;
      final store = SessionStore(
        api((req) async {
          if (req.url.path.contains('emailexchange')) {
            return fail
                ? http.Response('{}', 403)
                : jsonResponse({'access_token': 'tok'});
          }
          return fail ? http.Response('{}', 401) : jsonResponse(userJson());
        }),
        prefs,
      );
      expect(() => store.verifyCode('x'), throwsA(isA<Exception>()));
      await Future.delayed(Duration.zero);
      expect(store.error, isNotNull);
      expect(() => store.signInWithToken('bad'), throwsA(isA<Exception>()));
      await Future.delayed(Duration.zero);
      expect(prefs.getString('modio.access_token'), isNull);

      fail = false;
      expect(await store.signInWithToken('tok'), isTrue);
      expect(store.isSignedIn, isTrue);
      await store.signOut();
      expect(store.isSignedIn, isFalse);
      expect(store.error, isNull);
    });
  });

  group('LibraryStore', () {
    test('scans a mods dir', () async {
      final dir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => dir.delete(recursive: true));
      await Directory('${dir.path}/b.Mod').create();
      await Directory('${dir.path}/a.Mod').create();
      await File('${dir.path}/b.Mod/.boneloader.json')
          .writeAsString(jsonEncode({'mod_id': 101, 'modfile_id': 1}));
      final store = LibraryStore(dir.path);
      await store.rescan();
      expect(store.mods.map((m) => m.folderName), ['a.Mod', 'b.Mod']);
      expect(store.scanning, isFalse);
    });

    test('tolerates a missing dir', () async {
      final store = LibraryStore('/nowhere-xyz');
      await store.rescan();
      expect(store.mods, isEmpty);
    });

    test('matches by id then name', () async {
      final store = LibraryStore('/x');
      final mod = makeMod();
      store.markInstalled(
        InstalledMod(
          folderName: 'random',
          path: '/x/random',
          modId: mod.id,
          managed: true,
        ),
      );
      expect(store.matchFor(mod)!.path, '/x/random');
      store.markInstalled(
        const InstalledMod(
          folderName: 'author1.Cool Map',
          path: '/x/authormod',
        ),
      );
      final other = makeMod(id: 999);
      expect(store.matchFor(other)!.path, '/x/authormod');
      expect(store.matchFor(makeMod(id: 5, name: 'Nope')), isNull);
    });

    test('reports install status', () async {
      final store = LibraryStore('/x');
      final mod = makeMod();
      expect(store.statusFor(mod), InstallStatus.notInstalled);

      store.markInstalled(
        const InstalledMod(folderName: 'author1.Cool Map', path: '/x/m'),
      );
      expect(store.statusFor(mod), InstallStatus.foreignInstalled);
      store.markRemoved('/x/m');
      expect(store.mods.map((m) => m.path).contains('/x/m'), isFalse);

      store.markInstalled(
        const InstalledMod(
          folderName: 'other',
          path: '/x/o',
          modId: 101,
          modfileId: 555,
          managed: true,
        ),
      );
      expect(store.statusFor(mod), InstallStatus.installed);
      store.markRemoved('/x/o');

      store.markInstalled(
        const InstalledMod(
          folderName: 'older',
          path: '/x/older',
          modId: 101,
          modfileId: 1,
          md5: 'abc123',
          managed: true,
        ),
      );
      expect(store.statusFor(mod), InstallStatus.installed);
      store.markRemoved('/x/older');

      store.markInstalled(
        const InstalledMod(
          folderName: 'old',
          path: '/x/old',
          modId: 101,
          modfileId: 1,
          managed: true,
        ),
      );
      expect(store.statusFor(mod), InstallStatus.updateAvailable);
      store.markRemoved('/x/old');

      final noFile = ModioMod.fromJson(modJson(withFile: false));
      expect(store.statusFor(noFile), InstallStatus.notInstalled);

      store.modsDir = '/new';
      expect(store.modsDir, '/new');
    });
  });

  group('SubscriptionsStore', () {
    test('does nothing signed out', () async {
      final prefs = await SharedPreferences.getInstance();
      final session = SessionStore(api((req) async => jsonResponse({})), prefs);
      final store = SubscriptionsStore(
        api((req) async => jsonResponse({})),
        session,
      );
      await store.refresh();
      expect(store.subs, isEmpty);
    });

    test('refreshes and manages subs', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var signedIn = false;
      final shared = api((req) async {
        if (req.url.path.endsWith('/me')) {
          return signedIn ? jsonResponse(userJson()) : http.Response('{}', 401);
        }
        if (req.method == 'DELETE') return jsonResponse({});
        if (req.url.path.contains('/me/subscribed')) {
          return jsonResponse({
            'data': [modJson()],
            'result_count': 1,
            'result_total': 1,
          });
        }
        return jsonResponse(modJson());
      });
      final session = SessionStore(shared, prefs);
      final store = SubscriptionsStore(shared, session);
      signedIn = true;
      await session.signInWithToken('tok');
      await store.refresh();
      expect(store.subs, hasLength(1));
      expect(store.lastSynced, isNotNull);
      expect(store.isSubscribed(101), isTrue);
      expect(store.isSubscribed(1), isFalse);

      final extra = makeMod(id: 202, name: 'New Mod');
      await store.subscribe(extra);
      expect(store.isSubscribed(202), isTrue);
      await store.subscribe(extra);
      expect(store.subs.where((m) => m.id == 202), hasLength(1));

      await store.unsubscribe(202);
      expect(store.isSubscribed(202), isFalse);

      store.clear();
      expect(store.subs, isEmpty);
      expect(store.lastSynced, isNull);
    });

    test('surfaces refresh errors', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final session = SessionStore(
        api((req) async => jsonResponse(userJson())),
        prefs,
      );
      await session.signInWithToken('tok');
      final store = SubscriptionsStore(
        api((req) async => http.Response('{}', 500)),
        session,
      );
      await store.refresh();
      expect(store.error, isNotNull);
      expect(store.loading, isFalse);
    });
  });

  group('DownloadsStore', () {
    test('runs queued tasks through the installer', () async {
      final dir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => dir.delete(recursive: true));
      final library = LibraryStore(dir.path);
      final zip = zipBytes();
      final installer = ModInstaller(
        MockClient((req) async => http.Response.bytes(zip, 200)),
      );
      final store = DownloadsStore(installer, library);
      final mod = makeMod();
      store.enqueue(mod);
      store.enqueue(mod);
      await Future.doWhile(() async {
        await Future.delayed(const Duration(milliseconds: 10));
        return store.tasks.first.state != TaskState.done &&
            store.tasks.first.state != TaskState.failed;
      });
      expect(store.tasks, hasLength(1));
      expect(store.tasks.first.state, TaskState.done);
      expect(store.tasks.first.progress, greaterThan(0));
      expect(store.activeCount, 0);
      store.clearFinished();
      expect(store.tasks, isEmpty);
    });

    test('marks failures and clears them', () async {
      final dir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => dir.delete(recursive: true));
      final library = LibraryStore(dir.path);
      final installer = ModInstaller(
        MockClient((req) async => http.Response('no', 500)),
      );
      final store = DownloadsStore(installer, library);
      store.enqueueAll([makeMod(), makeMod(id: 2, name: 'Second')]);
      await Future.doWhile(() async {
        await Future.delayed(const Duration(milliseconds: 10));
        return store.tasks.any(
          (t) =>
              t.state == TaskState.queued || t.state == TaskState.downloading,
        );
      });
      expect(store.tasks.every((t) => t.state == TaskState.failed), isTrue);
      expect(store.tasks.first.error, isNotNull);
      store.clearFinished();
      expect(store.tasks, isEmpty);
    });
  });

  group('VersionStore', () {
    test('dedupes concurrent checks and caches the result', () async {
      final checker = VersionChecker(
        MockClient(
          (req) async => http.Response('[{"tag_name":"v9.9.9"}]', 200),
        ),
      );
      final store = VersionStore(
        checker,
        info: PackageInfo(
          appName: 'x',
          packageName: 'y',
          version: '1.0.0',
          buildNumber: '1',
          buildSignature: '',
        ),
      );
      expect(store.installed, const Version(1, 0, 0));
      final a = store.check();
      final b = store.check();
      expect(identical(a, b), isTrue);
      await a;
      await b;
      expect(store.result, UpdateCheckResult.updateAvailable);
      expect(store.latest!.version, const Version(9, 9, 9));
      expect(store.releasesUrl, contains('releases'));
      await store.check();
    });

    test('handles missing PackageInfo and failures', () async {
      final broken = VersionChecker(
        MockClient((req) async => http.Response('x', 500)),
      );
      final store = VersionStore(broken);
      expect(store.installed, const Version(0, 0, 0));
      await store.check();
      expect(store.result, UpdateCheckResult.failed);
    });
  });
}

List<int> zipBytes() {
  final archive = Archive();
  archive.addFile(ArchiveFile('root/x.txt', 1, [0]));
  return ZipEncoder().encode(archive)!;
}
