import 'dart:io';

import 'package:boneloader/services/bonelab_locator.dart';
import 'package:boneloader/views/browse_page.dart';
import 'package:boneloader/views/downloads_page.dart';
import 'package:boneloader/views/library_page.dart';
import 'package:boneloader/views/mod_detail_page.dart';
import 'package:boneloader/views/settings_page.dart';
import 'package:boneloader/views/setup_page.dart';
import 'package:boneloader/views/shell/app_shell.dart';
import 'package:boneloader/views/shell/side_bar.dart';
import 'package:boneloader/views/shell/top_bar.dart';
import 'package:boneloader/views/subscriptions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'harness.dart';
import 'helpers.dart';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    mockUrlLauncher();
  });

  group('BrowsePage', () {
    testWidgets('loads mods and opens a detail', (t) async {
      final bed = await pumpBed(t, const Scaffold(body: BrowsePage()));
      await t.pumpAndSettle();
      expect(find.text('Cool Map'), findsWidgets);
      await t.tap(find.text('Cool Map').first);
      await t.pump();
      expect(bed.nav.openMod, isNotNull);
    });

    testWidgets('shows the error state and retries', (t) async {
      var fail = true;
      final client = MockClient(
        (req) async =>
            http.Response(fail ? '{}' : jsonFor(req), fail ? 500 : 200),
      );
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(const Scaffold(body: BrowsePage())));
      await t.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
      fail = false;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.text('Cool Map'), findsWidgets);
    });

    testWidgets('shows the empty state for no results', (t) async {
      final client = MockClient(
        (req) async => http.Response(
          req.url.path.contains('taggroups')
              ? '{"data":[]}'
              : '{"data":[],"result_count":0,"result_total":0}',
          200,
        ),
      );
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(const Scaffold(body: BrowsePage())));
      await t.pumpAndSettle();
      expect(find.text('No mods found'), findsOneWidget);
    });

    testWidgets('searches, sorts and filters', (t) async {
      await pumpBed(t, const Scaffold(body: BrowsePage()));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'bone');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.clear));
      await t.pumpAndSettle();

      await t.tap(find.text('Newest'));
      await t.pumpAndSettle();
      await t.tap(find.text('Trending'));
      await t.pumpAndSettle();
      await t.tap(find.text('Recently updated'));
      await t.pumpAndSettle();
      await t.tap(find.text('Most downloaded'));
      await t.pumpAndSettle();

      await t.tap(find.byIcon(Icons.filter_list));
      await t.pumpAndSettle();
      expect(find.text('Category'), findsOneWidget);
      await t.tap(find.text('Map'));
      await t.pumpAndSettle();
      await t.tap(find.text('Map'));
      await t.pumpAndSettle();
      await t.tap(find.text('A'));
      await t.pumpAndSettle();
      await t.tap(find.text('B'));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.filter_list));
      await t.pumpAndSettle();
    });

    testWidgets('golden', (t) async {
      await pumpBed(t, const Scaffold(body: BrowsePage()));
      await t.pumpAndSettle();
      await expectLater(
        find.byType(BrowsePage),
        matchesGoldenFile('goldens/browse.png'),
      );
    });
  });

  group('LibraryPage', () {
    testWidgets('lists installed mods and uninstalls one', (t) async {
      final dir = (await t.runAsync(() async {
        final d = await Directory.systemTemp.createTemp('mods');
        await Directory('${d.path}/author.Mod').create();
        await File('${d.path}/author.Mod/.boneloader.json')
            .writeAsString('{"mod_id":1,"modfile_id":2}');
        return d;
      }))!;
      addTearDown(() => dir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        const Scaffold(body: LibraryPage()),
        modsDir: dir.path,
      );
      await settleIo(t, () => !bed.library.scanning);
      await t.pumpAndSettle();
      expect(find.text('author.Mod'), findsOneWidget);
      expect(find.textContaining('Managed by Boneloader'), findsOneWidget);

      await t.tap(find.byIcon(Icons.delete_outline).first);
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.text('author.Mod'), findsOneWidget);

      await t.tap(find.byIcon(Icons.delete_outline).first);
      await t.pumpAndSettle();
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      await settleIo(t, () => !bed.library.scanning);
      await t.pumpAndSettle();
      expect(
        await t.runAsync(() => Directory('${dir.path}/author.Mod').exists()),
        isFalse,
      );

      await t.tap(find.text('Rescan'));
      await settleIo(t, () => !bed.library.scanning);
      await t.pumpAndSettle();
      expect(find.text('No mods installed yet'), findsOneWidget);
    });

    testWidgets('sync requires sign-in, then enqueues', (t) async {
      final dir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('mods'),
      ))!;
      addTearDown(() => dir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        const Scaffold(body: LibraryPage()),
        modsDir: dir.path,
      );
      await settleIo(t, () => !bed.library.scanning);
      await t.pumpAndSettle();
      await t.tap(find.text('Sync subscriptions'));
      await t.pump();
      expect(find.text('Sign in to do this'), findsOneWidget);

      await bed.session.signInWithToken('tok');
      await t.pump();
      await t.tap(find.text('Sync subscriptions'));
      await t.pump();
      expect(bed.downloads.tasks, isNotEmpty);
      await settleIo(
        t,
        () => bed.downloads.activeCount == 0 && !bed.library.scanning,
      );
      await t.pumpAndSettle();
      expect(find.text('Everything is up to date'), findsNothing);
    });
  });

  group('SubscriptionsPage', () {
    testWidgets('shows the sign-in card when signed out', (t) async {
      await pumpBed(t, const Scaffold(body: SubscriptionsPage()));
      await t.pumpAndSettle();
      expect(find.text('Sign in to mod.io'), findsOneWidget);
      expect(find.text('Email code'), findsOneWidget);
    });

    testWidgets('lists subs with a sync banner', (t) async {
      final bed = await pumpBed(t, const Scaffold(body: SubscriptionsPage()));
      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();
      expect(find.text('Cool Map'), findsOneWidget);
      expect(find.textContaining('missing'), findsOneWidget);
      await t.tap(find.text('Download all'));
      await t.pump();
      expect(bed.downloads.tasks, isNotEmpty);
      await settleIo(
        t,
        () => bed.downloads.activeCount == 0 && !bed.library.scanning,
      );

      await t.tap(find.text('Refresh'));
      await t.pumpAndSettle();
      expect(find.textContaining('Last synced'), findsOneWidget);
    });

    testWidgets('sub card navigates and enqueues', (t) async {
      final bed = await pumpBed(t, const Scaffold(body: SubscriptionsPage()));
      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.download).first);
      await t.pump();
      expect(bed.downloads.tasks, isNotEmpty);
      await settleIo(
        t,
        () => bed.downloads.activeCount == 0 && !bed.library.scanning,
      );
      bed.downloads.clearFinished();
      await t.tap(find.text('Cool Map').first);
      await t.pump();
      expect(bed.nav.openMod, isNotNull);
    });

    testWidgets('shows error then empty states', (t) async {
      var mode = 'fail';
      final client = MockClient((req) async {
        final subs = req.url.path.contains('/me/subscribed');
        return http.Response(
          !subs
              ? jsonFor(req)
              : mode == 'fail'
              ? '{}'
              : '{"data":[],"result_count":0,"result_total":0}',
          subs && mode == 'fail' ? 500 : 200,
        );
      });
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(const Scaffold(body: SubscriptionsPage())));
      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();
      expect(find.text('Something went wrong'), findsOneWidget);
      mode = 'empty';
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.text('No subscriptions'), findsOneWidget);
    });

    testWidgets('golden', (t) async {
      final bed = await pumpBed(t, const Scaffold(body: SubscriptionsPage()));
      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();
      await expectLater(
        find.byType(SubscriptionsPage),
        matchesGoldenFile('goldens/subscriptions.png'),
      );
    });
  });

  group('DownloadsPage', () {
    testWidgets('shows tasks then clears finished', (t) async {
      final dir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('mods'),
      ))!;
      addTearDown(() => dir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        const Scaffold(body: DownloadsPage()),
        modsDir: dir.path,
      );
      await t.pumpAndSettle();
      expect(find.text('Nothing downloading'), findsOneWidget);

      bed.downloads.enqueue(makeMod());
      await t.pump();
      await settleIo(
        t,
        () => bed.downloads.activeCount == 0 && !bed.library.scanning,
      );
      await t.pumpAndSettle();
      expect(find.text('Cool Map'), findsOneWidget);
      await t.tap(find.text('Clear finished'));
      await t.pump();
      expect(find.text('Nothing downloading'), findsOneWidget);
    });
  });

  group('SettingsPage', () {
    testWidgets('renders all sections and changes settings', (t) async {
      final pickedDir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('picked'),
      ))!;
      addTearDown(() => pickedDir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        Scaffold(body: SettingsPage(pickFolder: () async => pickedDir.path)),
      );
      await t.pumpAndSettle();
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Updates'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);

      await t.ensureVisible(find.text('Change…'));
      await t.pump();
      await t.tap(find.text('Change…'));
      await settleIo(t, () => bed.settings.modsDir != null);
      await t.pumpAndSettle();
      expect(bed.settings.modsDir, pickedDir.path);
      expect(find.text('Folder updated'), findsOneWidget);
      expect(bed.library.modsDir, pickedDir.path);

      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();
      expect(find.textContaining('Signed in as'), findsOneWidget);
      await t.ensureVisible(find.text('Sign out'));
      await t.tap(find.text('Sign out'));
      await t.pumpAndSettle();
      expect(find.text('Sign in to mod.io'), findsNothing);
      expect(bed.session.isSignedIn, isFalse);

      await t.tap(find.byIcon(Icons.contrast));
      await t.pumpAndSettle();
      await t.tap(find.text('Dark').last);
      await t.pumpAndSettle();
      expect(bed.settings.themeMode, ThemeMode.dark);
    });

    testWidgets('check-for-updates flow', (t) async {
      await pumpBed(t, const Scaffold(body: SettingsPage()));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Check for updates'));
      await t.tap(find.text('Check for updates'));
      await t.pumpAndSettle();
      expect(find.textContaining('up to date'), findsOneWidget);
    });

    testWidgets('golden', (t) async {
      await pumpBed(t, const Scaffold(body: SettingsPage()));
      await t.pumpAndSettle();
      await expectLater(
        find.byType(SettingsPage),
        matchesGoldenFile('goldens/settings.png'),
      );
    });
  });

  group('SetupPage', () {
    testWidgets('detects nothing and accepts a manual path', (t) async {
      final dir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('mods'),
      ))!;
      addTearDown(() => dir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        SetupPage(
          locator: const BonelabLocator(steamRoots: ['/nonexistent']),
          pickFolder: () async => dir.path,
        ),
      );
      await settleIo(t, () => t.any(find.textContaining('Could not find')));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not find'), findsOneWidget);
      await t.enterText(find.byType(TextField), dir.path);
      await t.pump();
      await t.tap(find.text('Continue'));
      await settleIo(t, () => bed.settings.modsDir != null);
      await t.pumpAndSettle();
      expect(bed.settings.modsDir, dir.path);
      expect(bed.library.modsDir, dir.path);
    });

    testWidgets('detects an install and browses', (t) async {
      final (root, picked) = (await t.runAsync(() async {
        final r = await Directory.systemTemp.createTemp('steam');
        final mods =
            '${r.path}/steamapps/compatdata/1592190/pfx/drive_c/users/steamuser/AppData/LocalLow/Stress Level Zero/BONELAB/Mods';
        await Directory('${r.path}/steamapps/common/BONELAB')
            .create(recursive: true);
        await Directory(mods).create(recursive: true);
        return (r, await Directory.systemTemp.createTemp('picked'));
      }))!;
      addTearDown(() {
        root.delete(recursive: true);
        picked.delete(recursive: true);
      });
      await pumpBed(
        t,
        SetupPage(
          locator: BonelabLocator(steamRoots: [root.path]),
          pickFolder: () async => picked.path,
        ),
      );
      await settleIo(t, () => t.any(find.text('Found your Mods folder')));
      await t.pumpAndSettle();
      expect(find.text('Found your Mods folder'), findsOneWidget);

      await t.tap(find.text('Browse…'));
      await settleIo(t, () => t.any(find.text('Continue')));
      await t.pumpAndSettle();
      expect(find.text('Continue'), findsOneWidget);

      final cancelled = await pumpBed(
        t,
        SetupPage(
          locator: const BonelabLocator(steamRoots: ['/none']),
          pickFolder: () async => null,
        ),
      );
      await settleIo(t, () => t.any(find.textContaining('Could not find')));
      await t.tap(find.text('Browse…'));
      await t.pumpAndSettle();
      expect(cancelled.settings.modsDir, isNull);
    });

    testWidgets('golden', (t) async {
      await pumpBed(
        t,
        const SetupPage(locator: BonelabLocator(steamRoots: ['/nonexistent'])),
      );
      await settleIo(t, () => t.any(find.textContaining('Could not find')));
      await t.pumpAndSettle();
      await expectLater(
        find.byType(SetupPage),
        matchesGoldenFile('goldens/setup.png'),
      );
    });
  });

  group('ModDetailPage', () {
    testWidgets('shows the mod, comments and actions', (t) async {
      final dir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('mods'),
      ))!;
      addTearDown(() => dir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        Scaffold(body: ModDetailPage(mod: makeMod())),
        modsDir: dir.path,
      );
      await t.pumpAndSettle();
      expect(find.text('Cool Map'), findsWidgets);
      expect(find.text('Subscribe'), findsOneWidget);
      expect(find.text('Great mod!'), findsOneWidget);

      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Subscribe'));
      await t.tap(find.text('Subscribe'));
      await t.pumpAndSettle();
      expect(find.text('Unsubscribe'), findsOneWidget);
      expect(bed.subs.isSubscribed(101), isTrue);
      await t.ensureVisible(find.text('Unsubscribe'));
      await t.tap(find.text('Unsubscribe'));
      await t.pumpAndSettle();
      expect(bed.subs.isSubscribed(101), isFalse);

      await t.ensureVisible(find.text('Download'));
      await t.tap(find.text('Download'));
      await t.pump();
      expect(bed.downloads.tasks, isNotEmpty);
      await settleIo(
        t,
        () => bed.downloads.activeCount == 0 && !bed.library.scanning,
      );
      await t.pumpAndSettle();
    });

    testWidgets('posts, replies, edits and deletes comments', (t) async {
      final posted = <String>[];
      final client = MockClient((req) async {
        if (req.method == 'POST' &&
            req.url.path.contains('comments') &&
            !req.url.path.contains('karma')) {
          posted.add(req.bodyFields['content'] ?? '');
          return http.Response(jsonFor(req), 200);
        }
        return http.Response(jsonFor(req), 200);
      });
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      t.view.physicalSize = const Size(1400, 1000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        bed.wrap(Scaffold(body: ModDetailPage(mod: makeMod()))),
      );
      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();

      await t.ensureVisible(find.text('Reply'));
      await t.tap(find.text('Reply'));
      await t.pump();
      await t.enterText(find.byType(TextField).last, 'nice one');
      await t.ensureVisible(find.text('Post'));
      await t.tap(find.text('Post'));
      await t.pumpAndSettle();
      expect(posted, ['nice one']);

      await t.ensureVisible(find.text('Edit'));
      await t.tap(find.text('Edit'));
      await t.pump();
      await t.enterText(find.byType(TextField).last, 'changed');
      await t.ensureVisible(find.text('Post'));
      await t.tap(find.text('Post'));
      await t.pumpAndSettle();

      await t.ensureVisible(find.text('Delete'));
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Delete'));
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();

      await t.ensureVisible(find.byIcon(Icons.thumb_up_outlined).first);
      await t.tap(find.byIcon(Icons.thumb_up_outlined).first);
      await t.pumpAndSettle();
      await t.ensureVisible(find.byIcon(Icons.arrow_upward).first);
      await t.tap(find.byIcon(Icons.arrow_upward).first);
      await t.pumpAndSettle();
    });

    testWidgets('handles comment load failure', (t) async {
      var fail = true;
      final client = MockClient(
        (req) async => http.Response(
          req.url.path.contains('comments')
              ? (fail ? '' : jsonFor(req))
              : jsonFor(req),
          req.url.path.contains('comments') && fail ? 500 : 200,
        ),
      );
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      t.view.physicalSize = const Size(1400, 1000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        bed.wrap(Scaffold(body: ModDetailPage(mod: makeMod()))),
      );
      await t.pumpAndSettle();
      expect(find.text('Retry'), findsWidgets);
      fail = false;
      await t.ensureVisible(find.text('Retry'));
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.text('Great mod!'), findsOneWidget);
    });

    testWidgets('golden', (t) async {
      await pumpBed(t, Scaffold(body: ModDetailPage(mod: makeMod())));
      await t.pumpAndSettle();
      await expectLater(
        find.byType(ModDetailPage),
        matchesGoldenFile('goldens/mod_detail.png'),
      );
    });
  });

  group('AppShell', () {
    testWidgets('wide layout shows the sidebar and swaps pages', (t) async {
      final dir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('mods'),
      ))!;
      addTearDown(() => dir.delete(recursive: true));
      final window = FakeWindowController();
      final bed = await pumpBed(
        t,
        AppShell(window: window, showTopBar: true),
        modsDir: dir.path,
      );
      await t.pumpAndSettle();
      expect(find.byType(TopBar), findsOneWidget);
      expect(find.byType(SideBar), findsOneWidget);

      await t.tap(find.text('Settings'));
      await t.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);
      await t.tap(find.text('Library'));
      await settleIo(t, () => !bed.library.scanning);
      await t.pumpAndSettle();
      expect(find.byType(LibraryPage), findsOneWidget);
      await t.tap(find.text('Downloads'));
      await t.pumpAndSettle();
      expect(find.byType(DownloadsPage), findsOneWidget);
      await t.tap(find.text('Subscriptions'));
      await t.pumpAndSettle();
      expect(find.byType(SubscriptionsPage), findsOneWidget);
      await t.tap(find.text('Browse'));
      await t.pumpAndSettle();
      expect(find.byType(BrowsePage), findsOneWidget);

      bed.nav.openModDetail(makeMod());
      await t.pumpAndSettle();
      expect(find.byType(ModDetailPage), findsOneWidget);
      bed.nav.closeModDetail();
      await t.pumpAndSettle();
      expect(find.byType(BrowsePage), findsOneWidget);
    });

    testWidgets('narrow layout uses the drawer', (t) async {
      final window = FakeWindowController();
      await pumpBed(t, AppShell(window: window), size: const Size(600, 800));
      await t.pumpAndSettle();
      expect(find.byType(SideBar), findsNothing);
      expect(find.byType(TopBar), findsOneWidget);
      await t.tap(find.byIcon(Icons.menu));
      await t.pumpAndSettle();
      await t.tap(find.text('Downloads'));
      await t.pumpAndSettle();
      expect(find.byType(DownloadsPage), findsOneWidget);
    });

    testWidgets('golden', (t) async {
      final window = FakeWindowController();
      await pumpBed(t, AppShell(window: window, showTopBar: true));
      await t.pumpAndSettle();
      await expectLater(
        find.byType(AppShell),
        matchesGoldenFile('goldens/app_shell.png'),
      );
    });

    testWidgets('golden dark zh', (t) async {
      final window = FakeWindowController();
      await pumpBed(
        t,
        AppShell(window: window, showTopBar: true),
        brightness: Brightness.dark,
        locale: const Locale('zh', 'Hans'),
      );
      await t.pumpAndSettle();
      await expectLater(
        find.byType(AppShell),
        matchesGoldenFile('goldens/app_shell_dark_zh.png'),
      );
    });
  });
}
