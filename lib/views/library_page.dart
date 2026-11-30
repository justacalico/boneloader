import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../models/installed_mod.dart';
import '../services/mod_installer.dart';
import '../state/downloads_store.dart';
import '../state/library_store.dart';
import '../state/session_store.dart';
import '../state/subscriptions_store.dart';
import '../utils/format_utils.dart';
import '../widgets/empty_state.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryStore>().rescan();
    });
  }

  Future<void> _syncAll() async {
    final l10n = context.l10n;
    final session = context.read<SessionStore>();
    final subs = context.read<SubscriptionsStore>();
    if (!session.isSignedIn) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.signInRequired)));
      return;
    }
    await subs.refresh();
    if (!mounted) return;
    final library = context.read<LibraryStore>();
    final wanted = subs.subs
        .where((m) => library.statusFor(m) != InstallStatus.installed)
        .toList();
    if (wanted.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.allUpToDate)));
      return;
    }
    context.read<DownloadsStore>().enqueueAll(wanted);
  }

  Future<void> _uninstall(InstalledMod mod) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.uninstall),
        content: Text(l10n.uninstallConfirm(mod.folderName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<ModInstaller>().uninstall(mod);
    if (mounted) context.read<LibraryStore>().markRemoved(mod.path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final library = context.watch<LibraryStore>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.installedMods,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: _syncAll,
                icon: const Icon(Icons.sync, size: 18),
                label: Text(l10n.downloadAllSubs),
              ),
              const SizedBox(width: 4),
              TextButton.icon(
                onPressed: library.scanning ? null : library.rescan,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l10n.scanMods),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.downloadAllSubsDesc,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _body(l10n, library)),
      ],
    );
  }

  Widget _body(AppLocalizations l10n, LibraryStore library) {
    if (library.scanning && library.mods.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (library.mods.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n.libraryEmpty,
        subtitle: l10n.libraryEmptyHint,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: library.mods.length,
      itemBuilder: (context, i) {
        final m = library.mods[i];
        return Card(
          child: ListTile(
            leading: Icon(
              m.managed ? Icons.verified_outlined : Icons.folder_outlined,
              color: m.managed
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
            ),
            title: Text(m.folderName, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${formatBytes(m.size)} · '
              '${m.managed ? l10n.managedByBoneloader : l10n.externalMod}'
              '${m.modified != null ? ' · ${l10n.updatedOn(formatDate(m.modified))}' : ''}',
            ),
            trailing: IconButton(
              tooltip: l10n.uninstall,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _uninstall(m),
            ),
          ),
        );
      },
    );
  }
}
