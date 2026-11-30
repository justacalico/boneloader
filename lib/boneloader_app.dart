import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/generated/app_localizations.dart';
import 'services/bonelab_locator.dart';
import 'services/mod_installer.dart';
import 'services/modio_api.dart';
import 'services/modio_client.dart';
import 'services/version_checker.dart';
import 'services/window_controller.dart';
import 'state/downloads_store.dart';
import 'state/library_store.dart';
import 'state/navigation_store.dart';
import 'state/session_store.dart';
import 'state/settings_store.dart';
import 'state/subscriptions_store.dart';
import 'state/version_store.dart';
import 'theme/app_theme.dart';
import 'views/setup_page.dart';
import 'views/shell/app_shell.dart';

class BoneloaderApp extends StatelessWidget {
  const BoneloaderApp({
    super.key,
    required this.prefs,
    this.httpClient,
    this.window,
    this.packageInfo,
    this.showTopBar,
    this.filePickerResult,
    this.locator,
  });

  final SharedPreferences prefs;
  final http.Client? httpClient;
  final WindowController? window;
  final PackageInfo? packageInfo;
  final bool? showTopBar;
  final Future<String?> Function()? filePickerResult;
  final BonelabLocator? locator;

  static Future<BoneloaderApp> bootstrap() async => BoneloaderApp(
    prefs: await SharedPreferences.getInstance(),
    httpClient: http.Client(),
    window: defaultWindowController(),
    packageInfo: await PackageInfo.fromPlatform(),
  );

  @override
  Widget build(BuildContext context) {
    final httpClient = this.httpClient ?? http.Client();
    final client = ModioClient(httpClient: httpClient);
    final api = ModioApi(client);
    final settings = SettingsStore(prefs)..restore();
    return MultiProvider(
      providers: [
        Provider<ModioApi>.value(value: api),
        Provider<ModInstaller>.value(value: ModInstaller(httpClient)),
        Provider<VersionChecker>.value(value: VersionChecker(httpClient)),
        Provider<BonelabLocator>.value(
          value: locator ?? const BonelabLocator(),
        ),
        ChangeNotifierProvider<SettingsStore>.value(value: settings),
        ChangeNotifierProvider<SessionStore>(
          create: (_) => SessionStore(api, prefs)..restore(),
        ),
        ChangeNotifierProvider<NavigationStore>(
          create: (_) => NavigationStore(),
        ),
        ChangeNotifierProvider<LibraryStore>(
          create: (_) => LibraryStore(settings.modsDir ?? ''),
        ),
        ChangeNotifierProvider<DownloadsStore>(
          create: (c) =>
              DownloadsStore(c.read<ModInstaller>(), c.read<LibraryStore>()),
        ),
        ChangeNotifierProvider<SubscriptionsStore>(
          create: (c) =>
              SubscriptionsStore(c.read<ModioApi>(), c.read<SessionStore>()),
        ),
        ChangeNotifierProvider<VersionStore>(
          create: (c) =>
              VersionStore(c.read<VersionChecker>(), info: packageInfo),
        ),
      ],
      child: Builder(
        builder: (context) {
          final settings = context.watch<SettingsStore>();
          return MaterialApp(
            title: 'Boneloader',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: settings.needsSetup
                ? SetupPage(
                    locator: context.read<BonelabLocator>(),
                    pickFolder: filePickerResult,
                  )
                : AppShell(
                    window: window ?? const NullWindowController(),
                    showTopBar: showTopBar,
                  ),
          );
        },
      ),
    );
  }
}
