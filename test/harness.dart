import 'dart:convert';

import 'package:boneloader/l10n/generated/app_localizations.dart';
import 'package:boneloader/services/bonelab_locator.dart';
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
import 'package:boneloader/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

class TestBed {
  TestBed({http.Client? httpClient, this.modsDir = ''})
    : httpClient = httpClient ?? _defaultClient(),
      api = ModioApi(ModioClient(httpClient: httpClient ?? _defaultClient())),
      settings = SettingsStore(_prefsInstance!)..restore();

  static http.Client _defaultClient() => MockClient(
    (req) async =>
        http.Response(jsonFor(req), req.url.path.contains('boom') ? 500 : 200),
  );

  static SharedPreferences? _prefsInstance;
  static SharedPreferences get prefs => _prefsInstance!;

  static Future<void> initPrefs(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    _prefsInstance = await SharedPreferences.getInstance();
  }

  final http.Client httpClient;
  final ModioApi api;
  final SettingsStore settings;
  final String modsDir;

  late final session = SessionStore(api, prefs);
  late final nav = NavigationStore();
  late final library = LibraryStore(modsDir);
  late final downloads = DownloadsStore(ModInstaller(httpClient), library);
  late final subs = SubscriptionsStore(
    api,
    session,
    now: () => DateTime(2024, 6, 15, 10, 30),
  );
  late final version = VersionStore(
    VersionChecker(httpClient),
    info: PackageInfo(
      appName: 'Boneloader',
      packageName: 'gitlab.httpanimations.boneloader',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    ),
  );

  Widget wrap(
    Widget child, {
    Locale? locale,
    Brightness brightness = Brightness.light,
  }) {
    return MultiProvider(
      providers: [
        Provider<ModioApi>.value(value: api),
        Provider<ModInstaller>.value(value: ModInstaller(httpClient)),
        Provider<VersionChecker>.value(value: VersionChecker(httpClient)),
        Provider<BonelabLocator>.value(value: const BonelabLocator()),
        ChangeNotifierProvider<SettingsStore>.value(value: settings),
        ChangeNotifierProvider<SessionStore>.value(value: session),
        ChangeNotifierProvider<NavigationStore>.value(value: nav),
        ChangeNotifierProvider<LibraryStore>.value(value: library),
        ChangeNotifierProvider<DownloadsStore>.value(value: downloads),
        ChangeNotifierProvider<SubscriptionsStore>.value(value: subs),
        ChangeNotifierProvider<VersionStore>.value(value: version),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        locale: locale ?? const Locale('en', 'GB'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    );
  }
}

Future<TestBed> pumpBed(
  WidgetTester tester,
  Widget child, {
  Map<String, Object> prefs = const {},
  String modsDir = '',
  Locale? locale,
  Brightness brightness = Brightness.light,
  Size size = const Size(1200, 800),
}) async {
  await TestBed.initPrefs(prefs);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final bed = TestBed(modsDir: modsDir);
  await tester.pumpWidget(
    bed.wrap(child, locale: locale, brightness: brightness),
  );
  return bed;
}

String jsonFor(http.Request req) {
  final path = req.url.path;
  if (path.contains('releases')) return '[]';
  if (path.contains('emailrequest')) return '{}';
  if (path.contains('emailexchange')) {
    return '{"access_token":"tok","date_expires":1899999999}';
  }
  if (path.endsWith('/me')) {
    return toJson(userJson());
  }
  if (path.contains('/me/subscribed')) {
    return toJson({
      'data': [modJson()],
      'result_count': 1,
      'result_total': 1,
    });
  }
  if (path.contains('/me/ratings')) {
    return toJson({
      'data': [
        {'rating': 1},
      ],
    });
  }
  if (path.contains('taggroups')) {
    return toJson({
      'data': [
        {
          'name': 'Category',
          'multiple': true,
          'tags': ['Map', 'Weapon'],
        },
        {
          'name': 'Solo',
          'multiple': false,
          'tags': ['A', 'B'],
        },
      ],
    });
  }
  if (path.contains('comments')) {
    return toJson({
      'data': [commentJson()],
      'result_count': 1,
      'result_total': 1,
    });
  }
  if (path.contains('/mods/')) {
    return toJson(modJson());
  }
  if (path.contains('/mods')) {
    return toJson({
      'data': [modJson(), modJson(id: 102, name: 'Second Mod')],
      'result_count': 2,
      'result_total': 2,
    });
  }
  return toJson({});
}

String toJson(Object o) => (o is String) ? o : _encode(o);
String _encode(Object o) => jsonEncode(o);

Future<void> loadTestFonts() => loadAppFonts();

Future<void> pumpIo(WidgetTester t) async {
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 10)),
  );
  await t.pump();
}

Future<void> settleIo(WidgetTester t, bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await t.pump();
  }
}
