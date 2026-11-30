import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n_ext.dart';
import '../state/settings_store.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsStore>();
    final options = <(Locale?, String)>[
      (null, l10n.systemDefault),
      (const Locale('en', 'GB'), l10n.traditionalEnglish),
      (const Locale('zh', 'Hans'), '简体中文'),
      (const Locale('ru'), 'Русский'),
      (const Locale('ga'), 'Gaeilge'),
    ];
    return ListTile(
      leading: const Icon(Icons.translate),
      title: Text(l10n.language),
      trailing: DropdownButton<Locale?>(
        value: settings.locale,
        underline: const SizedBox(),
        items: [
          for (final (locale, label) in options)
            DropdownMenuItem(value: locale, child: Text(label)),
        ],
        onChanged: (l) => settings.setLocale(l),
      ),
    );
  }
}
