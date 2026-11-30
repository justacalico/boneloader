import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:boneloader/boneloader_app.dart';
import 'package:boneloader/models/installed_mod.dart';
import 'package:boneloader/models/modio_mod.dart';
import 'package:boneloader/services/bonelab_locator.dart';
import 'package:boneloader/services/mod_installer.dart';
import 'package:boneloader/state/downloads_store.dart';
import 'package:boneloader/state/library_store.dart';
import 'package:boneloader/state/session_store.dart';
import 'package:boneloader/state/subscriptions_store.dart';
import 'package:boneloader/state/version_store.dart';
import 'package:boneloader/utils/version_utils.dart';
import 'package:boneloader/views/browse_page.dart';
import 'package:boneloader/views/library_page.dart';
import 'package:boneloader/views/mod_detail_page.dart';
import 'package:boneloader/views/settings_page.dart';
import 'package:boneloader/views/shell/app_shell.dart';
import 'package:boneloader/views/shell/top_bar.dart';
import 'package:boneloader/views/subscriptions_page.dart';
import 'package:boneloader/widgets/language_selector.dart';
import 'package:boneloader/widgets/rating_buttons.dart';
import 'package:boneloader/widgets/sign_in_form.dart';
import 'package:boneloader/widgets/update_check_tile.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'harness.dart';
import 'helpers.dart';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    mockUrlLauncher();
  });

  group('models', () {
    test('Version compares pre-releases', () {
      final alpha = Version.tryParse('1.0.0-alpha')!;
      final beta = Version.tryParse('1.0.0-beta')!;
      final release = Version.tryParse('1.0.0')!;
      expect(alpha < beta, isTrue);
      expect(alpha < release, isTrue);
      expect(release > beta, isTrue);
      expect(alpha > Version.tryParse('1.0.0-alpha')!, isFalse);
      expect(alpha == Version.tryParse('1.0.0-alpha')!, isTrue);
    });

    test('InstalledMod.read returns null when manifest unreadable', () async {
      final dir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => dir.delete(recursive: true));
      final mod = await Directory('${dir.path}/a.Mod').create();
      final manifest = await File('${mod.path}/.boneloader.json')
          .writeAsString('{}');
      await Process.run('chmod', ['000', manifest.path]);
      addTearDown(() => Process.run('chmod', ['644', manifest.path]));
      expect(InstalledMod.read(mod), isNull);
    });
  });

  group('services', () {
    test('BonelabLocator uses default steam roots', () async {
      const locator = BonelabLocator();
      final candidates = await locator.findCandidates();
      expect(candidates, isA<List<String>>());
    });

    test('ModInstaller writes directory entries from the zip', () async {
      final archive = Archive();
      archive.addFile(ArchiveFile('root/dir/', 0, Uint8List(0)));
      archive.addFile(
        ArchiveFile('root/dir/x.txt', 1, Uint8List.fromList([65])),
      );
      final zip = ZipEncoder().encode(archive)!;
      final client = MockClient((req) async => http.Response.bytes(zip, 200));
      final dir = await Directory.systemTemp.createTemp('mods');
      addTearDown(() => dir.delete(recursive: true));
      final path = await ModInstaller(client).install(makeMod(), dir.path);
      expect(await File('$path/dir/x.txt').exists(), isTrue);
    });

    test('SettingsStore persists dark theme', () async {
      await TestBed.initPrefs(const {});
      final settings = TestBed(modsDir: '').settings;
      await settings.setThemeMode(ThemeMode.dark);
      expect(TestBed.prefs.getString('app.theme'), 'dark');
      await settings.setThemeMode(ThemeMode.light);
      expect(TestBed.prefs.getString('app.theme'), 'light');
    });
  });

  group('widgets', () {
    testWidgets('TopBar size and hover glyphs', (t) async {
      final topBar = TopBar(window: FakeWindowController());
      expect(topBar.preferredSize.height, TopBar.barHeight);
      await pumpBed(t, Scaffold(body: TopBar(window: FakeWindowController())));
      final gesture = await t.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(
        t.getTopLeft(find.byType(TopBar)) + const Offset(20, 20),
      );
      await t.pump();
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byIcon(Icons.remove), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      await gesture.moveTo(Offset.zero);
      await t.pump();
    });

    testWidgets('LanguageSelector builds directly', (t) async {
      await pumpBed(t, Scaffold(body: LanguageSelector()));
      await t.pumpAndSettle();
      expect(find.byType(LanguageSelector), findsOneWidget);
    });

    testWidgets('SignInForm errors and submits via keyboard', (t) async {
      final client = MockClient((req) async {
        if (req.url.path.contains('emailrequest')) {
          return http.Response('{}', 500);
        }
        return http.Response('{}', 500);
      });
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(Scaffold(body: SignInForm())));
      await t.pumpAndSettle();

      await t.enterText(find.byType(TextField).first, 'a@b.com');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.textContaining('Sign-in failed'), findsOneWidget);
    });

    testWidgets('SignInForm code and token failures', (t) async {
      final client = MockClient((req) async => http.Response('{}', 500));
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(Scaffold(body: SignInForm())));
      await t.pumpAndSettle();

      await t.enterText(find.byType(TextField).first, 'a@b.com');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.textContaining('Sign-in failed'), findsOneWidget);

      await t.tap(find.text('Access token'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'tok');
      await t.pump();
      await t.tap(find.text('Sign in'));
      await t.pumpAndSettle();
      expect(find.textContaining('Sign-in failed'), findsOneWidget);
    });

    testWidgets('SignInForm sends and verifies a code by keyboard', (t) async {
      final client = MockClient(
        (req) async => http.Response(
          '{}',
          req.url.path.contains('emailexchange') ? 500 : 200,
        ),
      );
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(Scaffold(body: SignInForm())));
      await t.pumpAndSettle();

      await t.enterText(find.byType(TextField).first, 'a@b.com');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.textContaining('a@b.com'), findsWidgets);

      await t.enterText(find.byType(TextField).last, '123456');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.textContaining('Sign-in failed'), findsOneWidget);
    });

    testWidgets('UpdateCheckTile failure and update states', (t) async {
      final client = MockClient((req) async => http.Response('{}', 500));
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(Scaffold(body: UpdateCheckTile())));
      await t.pumpAndSettle();
      await t.tap(find.text('Check for updates'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not check'), findsOneWidget);
    });

    testWidgets('UpdateCheckTile shows release and links', (t) async {
      final client = MockClient(
        (req) async => http.Response('[{"tag_name":"v9.9.9"}]', 200),
      );
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(Scaffold(body: UpdateCheckTile())));
      await t.pumpAndSettle();
      await t.tap(find.text('Check for updates'));
      await t.pumpAndSettle();
      expect(find.textContaining('9.9.9'), findsOneWidget);
      await t.tap(find.text('View release'));
      await t.pump();
      await t.tap(find.text('All releases'));
      await t.pump();
    });
  });

  group('app shell', () {
    testWidgets('BoneloaderApp creates all providers', (t) async {
      final dir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('mods'),
      ))!;
      addTearDown(() => dir.delete(recursive: true));
      await TestBed.initPrefs({'bonelab.mods_dir': dir.path});
      final client = MockClient(
        (req) async => http.Response(jsonFor(req), 200),
      );
      await t.pumpWidget(
        BoneloaderApp(
          prefs: TestBed.prefs,
          httpClient: client,
          window: FakeWindowController(),
          showTopBar: false,
        ),
      );
      await t.pumpAndSettle();
      final ctx = t.element(find.byType(AppShell));
      expect(ctx.read<SessionStore>(), isNotNull);
      expect(ctx.read<LibraryStore>(), isNotNull);
      expect(ctx.read<DownloadsStore>(), isNotNull);
      expect(ctx.read<SubscriptionsStore>(), isNotNull);
      expect(ctx.read<VersionStore>(), isNotNull);
    });
  });

  group('page extras', () {
    testWidgets('SettingsPage theme dropdown changes mode', (t) async {
      final bed = await pumpBed(t, const Scaffold(body: SettingsPage()));
      await t.pumpAndSettle();
      await t.tap(find.text('Dark'));
      await t.pumpAndSettle();
      await t.tap(find.text('Light').last);
      await t.pumpAndSettle();
      expect(bed.settings.themeMode, ThemeMode.light);
    });

    testWidgets('BrowsePage loads more and clears filters', (t) async {
      final client = MockClient(
        (req) async => http.Response(
          req.url.path.contains('taggroups')
              ? '{"data":[{"name":"Category","multiple":true,"tags":["Map"]}]}'
              : req.url.path.endsWith('/mods')
              ? jsonEncode({
                  'data': [modJson(), modJson(id: 102, name: 'Second Mod')],
                  'result_count': 2,
                  'result_total': 9,
                })
              : jsonFor(req),
          200,
        ),
      );
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(const Scaffold(body: BrowsePage())));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.filter_list));
      await t.pumpAndSettle();
      await t.tap(find.text('Map'));
      await t.pumpAndSettle();
      await t.tap(find.text('Clear filters'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Load more'));
      await t.tap(find.text('Load more'));
      await t.pumpAndSettle();
      expect(find.text('Cool Map'), findsWidgets);
    });

    testWidgets('BrowsePage load more failure keeps the list', (t) async {
      final client = MockClient(
        (req) async => http.Response(
          req.url.queryParameters['_offset'] == '0'
              ? jsonEncode({
                  'data': [modJson()],
                  'result_count': 1,
                  'result_total': 9,
                })
              : '{}',
          req.url.queryParameters['_offset'] == '0' ? 200 : 500,
        ),
      );
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      await t.pumpWidget(bed.wrap(const Scaffold(body: BrowsePage())));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Load more'));
      await t.tap(find.text('Load more'));
      await t.pumpAndSettle();
      expect(find.text('Cool Map'), findsOneWidget);
    });

    testWidgets('LibraryPage sync shows all-up-to-date', (t) async {
      final dir = (await t.runAsync(() async {
        final d = await Directory.systemTemp.createTemp('mods');
        await Directory('${d.path}/author.Mod').create();
        await File('${d.path}/author.Mod/.boneloader.json')
            .writeAsString('{"mod_id":101,"modfile_id":555}');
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
      await bed.session.signInWithToken('tok');
      await t.pump();
      await t.tap(find.text('Sync subscriptions'));
      await t.pumpAndSettle();
      expect(find.text('Everything is up to date'), findsOneWidget);
    });

    testWidgets('LibraryPage marks foreign mods', (t) async {
      final dir = (await t.runAsync(() async {
        final d = await Directory.systemTemp.createTemp('mods');
        await Directory('${d.path}/foreign.Mod').create();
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
      expect(find.text('foreign.Mod'), findsOneWidget);
      expect(find.byIcon(Icons.folder_outlined), findsOneWidget);
    });

    testWidgets('SubscriptionsPage shows all-up-to-date card', (t) async {
      final dir = (await t.runAsync(() async {
        final d = await Directory.systemTemp.createTemp('mods');
        await Directory('${d.path}/author.Mod').create();
        await File('${d.path}/author.Mod/.boneloader.json')
            .writeAsString('{"mod_id":101,"modfile_id":555}');
        return d;
      }))!;
      addTearDown(() => dir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        const Scaffold(body: SubscriptionsPage()),
        modsDir: dir.path,
      );
      await bed.library.rescan();
      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();
      expect(find.text('Everything is up to date'), findsOneWidget);
    });

    testWidgets('ModDetailPage rates, navigates and uses all controls', (
      t,
    ) async {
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

      await t.ensureVisible(find.text('Subscribe'));
      await t.tap(find.text('Subscribe'));
      await t.pumpAndSettle();
      expect(find.text('Sign in to do this'), findsOneWidget);

      final rateUp = find.descendant(
        of: find.byType(RatingButtons),
        matching: find.byIcon(Icons.thumb_up_outlined),
      );
      await t.ensureVisible(rateUp);
      await t.tap(rateUp);
      await t.pump();

      await t.ensureVisible(find.text('Download'));
      await t.tap(find.text('Download'));
      await t.pump();

      await bed.session.signInWithToken('tok');
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        bed.wrap(Scaffold(body: ModDetailPage(mod: makeMod()))),
      );
      await t.pumpAndSettle();
      expect(find.text('Thumbs up'), findsOneWidget);

      await t.ensureVisible(find.byIcon(Icons.thumb_down_outlined));
      await t.tap(find.byIcon(Icons.thumb_down_outlined));
      await t.pumpAndSettle();
      expect(find.text('Thumbs down'), findsOneWidget);

      await t.ensureVisible(find.byIcon(Icons.open_in_new));
      await t.tap(find.byIcon(Icons.open_in_new));
      await t.pump();

      await t.ensureVisible(find.byIcon(Icons.arrow_back));
      await t.tap(find.byIcon(Icons.arrow_back));
      await t.pump();
      expect(bed.nav.openMod, isNull);
    });

    testWidgets('ModDetailPage comment chips and submit', (t) async {
      final dir = (await t.runAsync(
        () => Directory.systemTemp.createTemp('mods'),
      ))!;
      addTearDown(() => dir.delete(recursive: true));
      final bed = await pumpBed(
        t,
        Scaffold(body: ModDetailPage(mod: makeMod())),
        modsDir: dir.path,
      );
      await bed.session.signInWithToken('tok');
      await t.pumpAndSettle();

      await t.ensureVisible(find.text('Reply'));
      await t.tap(find.text('Reply'));
      await t.pump();
      expect(find.textContaining('Replying to'), findsOneWidget);
      await t.tap(find.byIcon(Icons.clear).first);
      await t.pump();

      await t.ensureVisible(find.text('Edit'));
      await t.tap(find.text('Edit'));
      await t.pump();
      await t.tap(find.byIcon(Icons.clear).first);
      await t.pump();

      await t.ensureVisible(find.byType(TextField).last);
      await t.enterText(find.byType(TextField).last, 'via keyboard');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
    });

    testWidgets('ModDetailPage error snackbars', (t) async {
      final client = MockClient((req) async {
        if (req.method != 'GET') return http.Response('{}', 500);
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

      await t.tap(find.text('Subscribe'));
      await t.pumpAndSettle();
      expect(find.text('Something went wrong'), findsOneWidget);

      final rateUp = find.descendant(
        of: find.byType(RatingButtons),
        matching: find.byIcon(Icons.thumb_up_outlined),
      );
      await t.ensureVisible(rateUp);
      await t.tap(rateUp);
      await t.pumpAndSettle();

      await t.enterText(find.byType(TextField).last, 'oops');
      await t.tap(find.text('Post'));
      await t.pumpAndSettle();

      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();

      final karma = find.byIcon(Icons.arrow_upward).first;
      await t.ensureVisible(karma);
      await t.tap(karma);
      await t.pumpAndSettle();
      expect(find.text('Something went wrong'), findsWidgets);
    });

    testWidgets('ModDetailPage empty comments and summary fallback', (t) async {
      final client = MockClient((req) async {
        if (req.url.path.contains('comments')) {
          return http.Response(
            '{"data":[],"result_count":0,"result_total":0}',
            200,
          );
        }
        return http.Response(jsonFor(req), 200);
      });
      await TestBed.initPrefs(const {});
      final bed = TestBed(httpClient: client);
      final sparse = modJson(id: 9, name: 'Sparse')
        ..['description'] = ''
        ..['description_plaintext'] = ''
        ..['summary'] = 'short';
      final media = sparse['media'] as Map<String, dynamic>;
      final shots = (media['images'] as List).cast<Object>();
      media['images'] = [...shots, shots.first];
      await t.pumpWidget(
        bed.wrap(Scaffold(body: ModDetailPage(mod: ModioMod.fromJson(sparse)))),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('No comments yet'), findsOneWidget);
      expect(find.text('short'), findsOneWidget);

      await t.ensureVisible(find.text('Download'));
      await t.tap(find.text('Download'));
      await t.pump();
      expect(find.textContaining('BONELAB Mods folder'), findsOneWidget);
    });
  });
}
