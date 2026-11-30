import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../app_pages.dart';

class SideBar extends StatelessWidget {
  const SideBar({super.key, required this.selected, required this.onSelect});

  final AppPage selected;
  final ValueChanged<AppPage> onSelect;

  static const width = 240.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <(AppPage, IconData, String)>[
      (AppPage.browse, Icons.explore_outlined, l10n.navBrowse),
      (AppPage.library, Icons.inventory_2_outlined, l10n.navLibrary),
      (
        AppPage.subscriptions,
        Icons.subscriptions_outlined,
        l10n.navSubscriptions,
      ),
      (AppPage.downloads, Icons.downloading, l10n.navDownloads),
      (AppPage.settings, Icons.settings_outlined, l10n.navSettings),
    ];
    return Container(
      width: width,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: SafeArea(
        left: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            children: [
              for (final (page, icon, label) in items)
                _SideBarRow(
                  icon: icon,
                  label: label,
                  selected: page == selected,
                  onTap: () => onSelect(page),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideBarRow extends StatelessWidget {
  const _SideBarRow({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        child: ListTile(
          dense: true,
          leading: Icon(icon, size: 20),
          title: Text(label),
          selected: selected,
          selectedTileColor: scheme.secondaryContainer,
          selectedColor: scheme.onSecondaryContainer,
          hoverColor: scheme.surfaceContainerHighest,
          shape: const StadiumBorder(),
          onTap: onTap,
        ),
      ),
    );
  }
}
