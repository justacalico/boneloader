import 'package:boneloader/boneloader_app.dart';
import 'package:boneloader/l10n/generated/app_localizations.dart';
import 'package:boneloader/services/bonelab_locator.dart';
import 'package:boneloader/l10n/generated/app_localizations_en.dart';
import 'package:boneloader/l10n/generated/app_localizations_ga.dart';
import 'package:boneloader/l10n/generated/app_localizations_ru.dart';
import 'package:boneloader/l10n/generated/app_localizations_zh.dart';
import 'package:boneloader/main.dart' as app;
import 'package:boneloader/views/settings_page.dart';
import 'package:boneloader/views/setup_page.dart';
import 'package:boneloader/views/shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'harness.dart';
import 'helpers.dart';

void main() {
  setUpAll(() async {
    await loadTestFonts();
    mockPackageInfo();
    mockUrlLauncher();
  });

  testWidgets('shows setup on first run', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = const Size(1200, 800);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      BoneloaderApp(
        prefs: prefs,
        locator: const BonelabLocator(steamRoots: ['/nonexistent-xyz']),
      ),
    );
    await t.pump();
    expect(find.byType(SetupPage), findsOneWidget);
  });

  testWidgets('shows the shell once configured', (t) async {
    SharedPreferences.setMockInitialValues({'bonelab.mods_dir': '/mods'});
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = const Size(1200, 800);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      BoneloaderApp(
        prefs: prefs,
        window: FakeWindowController(),
        packageInfo: PackageInfo(
          appName: 'Boneloader',
          packageName: 'x',
          version: '1.0.0',
          buildNumber: '1',
          buildSignature: '',
        ),
        showTopBar: true,
        filePickerResult: () async => '/tmp',
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('bootstrap builds the app', (t) async {
    SharedPreferences.setMockInitialValues({'bonelab.mods_dir': '/mods'});
    final widget = await BoneloaderApp.bootstrap();
    t.view.physicalSize = const Size(1200, 800);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(widget);
    await t.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);
  });

  test('main is the entrypoint', () {
    expect(app.main, isA<Function>());
  });

  group('localizations', () {
    test('supported locales and delegate', () async {
      expect(
        AppLocalizations.supportedLocales.map((l) => l.languageCode),
        containsAll(['en', 'zh', 'ru', 'ga']),
      );
      expect(
        await AppLocalizations.delegate.load(const Locale('en', 'GB')),
        isA<AppLocalizations>(),
      );
      expect(AppLocalizations.delegate.isSupported(const Locale('ru')), isTrue);
      expect(
        AppLocalizations.delegate.shouldReload(AppLocalizations.delegate),
        isFalse,
      );
    });

    test('each locale resolves strings', () {
      expect(AppLocalizationsEn().appTitle, 'Boneloader');
      expect(AppLocalizationsEnGb().appTitle, 'Boneloader');
      expect(AppLocalizationsZh().appTitle.isNotEmpty, isTrue);
      expect(AppLocalizationsZhHans().appTitle.isNotEmpty, isTrue);
      expect(AppLocalizationsRu().appTitle.isNotEmpty, isTrue);
      expect(AppLocalizationsGa().appTitle.isNotEmpty, isTrue);
      expect(AppLocalizationsRu().navBrowse.isNotEmpty, isTrue);
      expect(AppLocalizationsGa().navBrowse.isNotEmpty, isTrue);
    });
  });

  testWidgets('non-english locales render translated strings', (t) async {
    await pumpBed(
      t,
      const Scaffold(body: SettingsPage()),
      locale: const Locale('ru'),
    );
    await t.pumpAndSettle();
    expect(find.text('Account'), findsNothing);

    await pumpBed(
      t,
      const Scaffold(body: SettingsPage()),
      locale: const Locale('zh', 'Hans'),
    );
    await t.pumpAndSettle();
    expect(find.text('Account'), findsNothing);

    await pumpBed(
      t,
      const Scaffold(body: SettingsPage()),
      locale: const Locale('ga'),
    );
    await t.pumpAndSettle();
    expect(find.text('Account'), findsNothing);
  });
}
