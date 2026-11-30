import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n_ext.dart';
import '../models/app_update.dart';
import '../state/version_store.dart';

class UpdateCheckTile extends StatelessWidget {
  const UpdateCheckTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<VersionStore>();
    final latest = store.latest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.system_update_alt),
          title: Text(l10n.checkForUpdates),
          subtitle: Text(l10n.currentVersion('${store.installed}')),
          trailing: store.checking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          onTap: store.checking ? null : store.check,
        ),
        if (store.result == UpdateCheckResult.upToDate)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.upToDate,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          )
        else if (store.result == UpdateCheckResult.failed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 16,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.updateCheckFailed,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          )
        else if (store.result == UpdateCheckResult.updateAvailable &&
            latest != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.new_releases,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.updateAvailableBanner('${latest.version}'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: () => launchUrl(Uri.parse(latest.url)),
                  child: Text(l10n.viewRelease),
                ),
                TextButton(
                  onPressed: () => launchUrl(Uri.parse(store.releasesUrl)),
                  child: Text(l10n.viewAllReleases),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
