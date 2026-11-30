import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../models/modio_mod.dart';
import '../state/downloads_store.dart';
import '../state/library_store.dart';
import '../state/navigation_store.dart';
import '../state/session_store.dart';
import '../state/subscriptions_store.dart';
import '../utils/format_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/sign_in_form.dart';

class SubscriptionsPage extends StatefulWidget {
  const SubscriptionsPage({super.key});

  @override
  State<SubscriptionsPage> createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends State<SubscriptionsPage> {
  bool _kick = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<SessionStore>();
    final subs = context.watch<SubscriptionsStore>();
    if (session.isSignedIn && !_kick) {
      _kick = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => subs.refresh());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.navSubscriptions,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (subs.lastSynced != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    l10n.lastSynced(formatDateTime(subs.lastSynced)),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              TextButton.icon(
                onPressed: session.isSignedIn && !subs.loading
                    ? () => subs.refresh()
                    : null,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l10n.syncSubscriptions),
              ),
            ],
          ),
        ),
        Expanded(child: _body(l10n, session, subs)),
      ],
    );
  }

  Widget _body(
    AppLocalizations l10n,
    SessionStore session,
    SubscriptionsStore subs,
  ) {
    if (!session.isSignedIn) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.signInTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.signInSubtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const SignInForm(),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (subs.loading && subs.subs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (subs.error != null && subs.subs.isEmpty) {
      return ErrorState(message: l10n.somethingWrong, onRetry: subs.refresh);
    }
    if (subs.subs.isEmpty) {
      return EmptyState(
        icon: Icons.subscriptions_outlined,
        title: l10n.subscriptionsEmpty,
        subtitle: l10n.subscriptionsEmptyHint,
      );
    }
    final library = context.watch<LibraryStore>();
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _SyncBanner(subs: subs, library: library),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: subs.subs.length,
          itemBuilder: (context, i) {
            final mod = subs.subs[i];
            return _SubCard(mod: mod, status: library.statusFor(mod));
          },
        ),
      ],
    );
  }
}

class _SyncBanner extends StatelessWidget {
  const _SyncBanner({required this.subs, required this.library});

  final SubscriptionsStore subs;
  final LibraryStore library;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final missing = subs.subs
        .where((m) => library.statusFor(m) == InstallStatus.notInstalled)
        .length;
    final updates = subs.subs
        .where((m) => library.statusFor(m) == InstallStatus.updateAvailable)
        .length;
    if (missing == 0 && updates == 0) {
      return Card(
        child: ListTile(
          leading: Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(l10n.allUpToDate),
        ),
      );
    }
    final parts = <String>[
      if (missing > 0) l10n.missingCount(missing),
      if (updates > 0) l10n.updatesCount(updates),
    ];
    return Card(
      child: ListTile(
        leading: const Icon(Icons.cloud_download_outlined),
        title: Text(l10n.downloadAllSubs),
        subtitle: Text(parts.join(' · ')),
        trailing: FilledButton(
          onPressed: () {
            final wanted = subs.subs
                .where((m) => library.statusFor(m) != InstallStatus.installed)
                .toList();
            context.read<DownloadsStore>().enqueueAll(wanted);
          },
          child: Text(l10n.downloadAll),
        ),
      ),
    );
  }
}

class _SubCard extends StatelessWidget {
  const _SubCard({required this.mod, required this.status});

  final ModioMod mod;
  final InstallStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (status) {
      InstallStatus.installed => l10n.installed,
      InstallStatus.updateAvailable => l10n.updateAvailable,
      InstallStatus.foreignInstalled => l10n.installed,
      InstallStatus.notInstalled => l10n.notInstalled,
    };
    final color = switch (status) {
      InstallStatus.installed => Theme.of(context).colorScheme.primary,
      InstallStatus.updateAvailable => Theme.of(context).colorScheme.tertiary,
      InstallStatus.foreignInstalled => Theme.of(context).colorScheme.outline,
      InstallStatus.notInstalled => Theme.of(context).colorScheme.outline,
    };
    return Card(
      child: InkWell(
        onTap: () => context.read<NavigationStore>().openModDetail(mod),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mod.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                l10n.byAuthor(mod.authorName),
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(Icons.circle, size: 8, color: color),
                  const SizedBox(width: 6),
                  Text(label, style: Theme.of(context).textTheme.labelSmall),
                  const Spacer(),
                  if (status != InstallStatus.installed)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.download,
                      icon: const Icon(Icons.download, size: 18),
                      onPressed: () =>
                          context.read<DownloadsStore>().enqueue(mod),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
