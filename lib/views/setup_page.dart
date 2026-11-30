import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n_ext.dart';
import '../services/bonelab_locator.dart';
import '../state/library_store.dart';
import '../state/settings_store.dart';

class SetupPage extends StatefulWidget {
  const SetupPage({
    super.key,
    this.locator = const BonelabLocator(),
    this.pickFolder,
  });

  final BonelabLocator locator;
  final Future<String?> Function()? pickFolder;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final _path = TextEditingController();
  bool _detecting = true;
  bool _found = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _detect();
  }

  @override
  void dispose() {
    _path.dispose();
    super.dispose();
  }

  Future<void> _detect() async {
    final found = await widget.locator.detect();
    if (!mounted) return;
    setState(() {
      _detecting = false;
      _found = found != null;
      if (found != null) _path.text = found;
    });
  }

  Future<void> _browse() async {
    final picked = widget.pickFolder != null
        ? await widget.pickFolder!()
        // coverage:ignore-start
        : await FilePicker.platform.getDirectoryPath();
    // coverage:ignore-end
    if (picked == null || !mounted) return;
    setState(() {
      _path.text = widget.locator.normalize(picked);
      _found = true;
    });
  }

  Future<void> _continue() async {
    final dir = widget.locator.normalize(_path.text.trim());
    if (dir.isEmpty) return;
    setState(() => _saving = true);
    await context.read<SettingsStore>().setModsDir(dir);
    if (mounted) {
      context.read<LibraryStore>().modsDir = dir;
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            margin: const EdgeInsets.all(32),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.videogame_asset,
                    size: 56,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.setupTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.setupSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  if (_detecting) ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(
                      l10n.detectingPath,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Icon(
                          _found ? Icons.check_circle : Icons.warning_amber,
                          color: _found
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _found ? l10n.pathFound : l10n.pathNotFound,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _path,
                            decoration: InputDecoration(
                              labelText: l10n.modsFolderLabel,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _browse,
                          child: Text(l10n.browseForFolder),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _saving || _path.text.trim().isEmpty
                          ? null
                          : _continue,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(l10n.continueLabel),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
