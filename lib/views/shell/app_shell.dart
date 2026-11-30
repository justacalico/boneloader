import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n_ext.dart';
import '../../services/window_controller.dart';
import '../../state/navigation_store.dart';
import '../app_pages.dart';
import '../browse_page.dart';
import '../downloads_page.dart';
import '../library_page.dart';
import '../mod_detail_page.dart';
import '../settings_page.dart';
import '../subscriptions_page.dart';
import 'side_bar.dart';
import 'top_bar.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.window, this.showTopBar});

  final WindowController window;
  final bool? showTopBar;

  static bool get isDesktop =>
      !kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS);

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationStore>();
    final topBar = showTopBar ?? isDesktop;
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return Scaffold(
      drawer: wide ? null : Drawer(child: _DrawerContent(nav: nav)),
      body: Column(
        children: [
          if (topBar) TopBar(window: window),
          Expanded(
            child: Row(
              children: [
                if (wide) SideBar(selected: nav.page, onSelect: nav.goTo),
                if (!wide)
                  Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                Expanded(child: _content(nav)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(NavigationStore nav) {
    final mod = nav.openMod;
    if (mod != null) return ModDetailPage(mod: mod);
    return switch (nav.page) {
      AppPage.browse => const BrowsePage(),
      AppPage.library => const LibraryPage(),
      AppPage.subscriptions => const SubscriptionsPage(),
      AppPage.downloads => const DownloadsPage(),
      AppPage.settings => const SettingsPage(),
    };
  }
}

class _DrawerContent extends StatelessWidget {
  const _DrawerContent({required this.nav});

  final NavigationStore nav;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.zero,
    children: [
      for (final page in AppPage.values) _DrawerRow(page: page, nav: nav),
    ],
  );
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({required this.page, required this.nav});

  final AppPage page;
  final NavigationStore nav;

  @override
  Widget build(BuildContext context) {
    final l10n = _labels(context);
    final (icon, label) = switch (page) {
      AppPage.browse => (Icons.explore_outlined, l10n.$1),
      AppPage.library => (Icons.inventory_2_outlined, l10n.$2),
      AppPage.subscriptions => (Icons.subscriptions_outlined, l10n.$3),
      AppPage.downloads => (Icons.downloading, l10n.$4),
      AppPage.settings => (Icons.settings_outlined, l10n.$5),
    };
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(label),
      selected: page == nav.page,
      onTap: () {
        nav.goTo(page);
        Scaffold.of(context).closeDrawer();
      },
    );
  }

  (String, String, String, String, String) _labels(BuildContext context) {
    final l = context.l10n;
    return (
      l.navBrowse,
      l.navLibrary,
      l.navSubscriptions,
      l.navDownloads,
      l.navSettings,
    );
  }
}
