import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n_ext.dart';
import '../state/library_store.dart';
import '../state/session_store.dart';
import '../state/settings_store.dart';
import '../widgets/language_selector.dart';
import '../widgets/sign_in_form.dart';
import '../widgets/update_check_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.pickFolder});

  final Future<String?> Function()? pickFolder;

  Future<void> _pick(BuildContext context) async {
    final l10n = context.l10n;
    final picked = pickFolder != null
        ? await pickFolder!()
        // coverage:ignore-start
        : await FilePicker.platform.getDirectoryPath();
    // coverage:ignore-end
    if (picked == null || !context.mounted) return;
    await context.read<SettingsStore>().setModsDir(picked);
    if (context.mounted) {
      context.read<LibraryStore>().modsDir = picked;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.folderSet)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsStore>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Section(title: l10n.account, child: _AccountCard()),
        _Section(title: l10n.settingsTitle, child: _prefs(context, settings)),
        _Section(title: l10n.updatesSection, child: const UpdateCheckTile()),
        _Section(title: l10n.about, child: _about(context)),
      ],
    );
  }

  Widget _prefs(BuildContext context, SettingsStore settings) {
    final l10n = context.l10n;
    return Column(
      children: [
        const LanguageSelector(),
        ListTile(
          leading: const Icon(Icons.contrast),
          title: Text(l10n.appearance),
          trailing: DropdownButton<ThemeMode>(
            value: settings.themeMode,
            underline: const SizedBox(),
            items: [
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text(l10n.themeSystem),
              ),
              DropdownMenuItem(
                value: ThemeMode.light,
                child: Text(l10n.themeLight),
              ),
              DropdownMenuItem(
                value: ThemeMode.dark,
                child: Text(l10n.themeDark),
              ),
            ],
            onChanged: (m) {
              if (m != null) settings.setThemeMode(m);
            },
          ),
        ),
        ListTile(
          leading: const Icon(Icons.folder_open),
          title: Text(l10n.bonelabFolder),
          subtitle: Text(
            settings.modsDir ?? '',
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: TextButton(
            onPressed: () => _pick(context),
            child: Text(l10n.changeFolder),
          ),
        ),
      ],
    );
  }

  Widget _about(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(l10n.aboutBody, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class _AccountCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<SessionStore>();
    final user = session.user;
    if (user == null) {
      return const Padding(padding: EdgeInsets.all(16), child: SignInForm());
    }
    return ListTile(
      leading: const Icon(Icons.account_circle_outlined),
      title: Text(l10n.signedInAs(user.shownName)),
      subtitle: user.profileUrl != null ? Text(user.profileUrl!) : null,
      trailing: TextButton(
        onPressed: session.signOut,
        child: Text(l10n.signOut),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
        child: Text(title, style: Theme.of(context).textTheme.titleSmall),
      ),
      Card(child: child),
    ],
  );
}
