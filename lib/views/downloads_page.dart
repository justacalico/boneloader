import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../state/downloads_store.dart';
import '../utils/format_utils.dart';
import '../widgets/empty_state.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  String _stateLabel(AppLocalizations l10n, TaskState s) => switch (s) {
    TaskState.queued => l10n.taskQueued,
    TaskState.downloading => l10n.taskDownloading,
    TaskState.extracting => l10n.taskExtracting,
    TaskState.done => l10n.taskDone,
    TaskState.failed => l10n.taskFailed,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<DownloadsStore>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.navDownloads,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (store.tasks.any(
                (t) => t.state == TaskState.done || t.state == TaskState.failed,
              ))
                TextButton.icon(
                  onPressed: store.clearFinished,
                  icon: const Icon(Icons.clear_all, size: 18),
                  label: Text(l10n.clearFinished),
                ),
            ],
          ),
        ),
        Expanded(
          child: store.tasks.isEmpty
              ? EmptyState(
                  icon: Icons.downloading,
                  title: l10n.downloadsEmpty,
                  subtitle: l10n.downloadsEmptyHint,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: store.tasks.length,
                  itemBuilder: (context, i) {
                    final t = store.tasks[i];
                    return Card(
                      child: ListTile(
                        leading: _icon(t.state),
                        title: Text(
                          t.mod.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_stateLabel(l10n, t.state)),
                            if (t.state == TaskState.downloading)
                              LinearProgressIndicator(
                                value: t.total > 0 ? t.progress : null,
                              ),
                            if (t.state == TaskState.downloading && t.total > 0)
                              Text(
                                '${formatBytes(t.received)} / ${formatBytes(t.total)}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            if (t.state == TaskState.failed && t.error != null)
                              Text(
                                '${t.error}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _icon(TaskState s) => switch (s) {
    TaskState.queued => const Icon(Icons.schedule),
    TaskState.downloading => const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
    TaskState.extracting => const Icon(Icons.unarchive_outlined),
    TaskState.done => const Icon(Icons.check_circle, color: Colors.green),
    TaskState.failed => const Icon(Icons.error, color: Colors.red),
  };
}
