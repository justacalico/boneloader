import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../models/modio_mod.dart';
import '../services/modio_api.dart';
import '../state/navigation_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/mod_card.dart';

class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {
  final _search = TextEditingController();
  ModSort _sort = ModSort.popular;
  final Set<String> _tags = {};
  List<TagGroup> _tagGroups = [];
  List<ModioMod> _mods = [];
  int _total = 0;
  bool _loading = false;
  bool _loadingTags = false;
  Object? _error;
  bool _filtersOpen = false;
  bool _searched = false;

  static const _pageSize = 24;

  ModioApi get _api => context.read<ModioApi>();

  @override
  void initState() {
    super.initState();
    _load();
    _loadTags();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _api.getMods(
        query: _search.text.trim(),
        sort: _sort,
        tags: _tags.toList(),
        limit: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _mods = page.data;
        _total = page.total;
        _searched = true;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loading = true);
    try {
      final page = await _api.getMods(
        query: _search.text.trim(),
        sort: _sort,
        tags: _tags.toList(),
        limit: _pageSize,
        offset: _mods.length,
      );
      if (!mounted) return;
      setState(() {
        _mods = [..._mods, ...page.data];
        _total = page.total;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadTags() async {
    setState(() => _loadingTags = true);
    try {
      final groups = await _api.getTagGroups();
      if (mounted) setState(() => _tagGroups = groups);
    } catch (_) {
      // filters stay hidden when tag groups cannot load
    } finally {
      if (mounted) setState(() => _loadingTags = false);
    }
  }

  String _sortLabel(ModSort s) {
    final l10n = context.l10n;
    return switch (s) {
      ModSort.trending => l10n.sortTrending,
      ModSort.popular => l10n.sortPopular,
      ModSort.newest => l10n.sortNewest,
      ModSort.updated => l10n.sortUpdated,
      ModSort.downloads => l10n.sortDownloads,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              _load();
                            },
                          ),
                  ),
                  onSubmitted: (_) => _load(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.filters,
                isSelected: _filtersOpen,
                icon: const Icon(Icons.filter_list),
                onPressed: () => setState(() => _filtersOpen = !_filtersOpen),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              children: [
                for (final s in ModSort.values)
                  ChoiceChip(
                    label: Text(_sortLabel(s)),
                    selected: _sort == s,
                    onSelected: (_) {
                      setState(() => _sort = s);
                      _load();
                    },
                  ),
              ],
            ),
          ),
        ),
        if (_filtersOpen) _filtersPanel(l10n),
        Expanded(child: _body(l10n)),
      ],
    );
  }

  Widget _filtersPanel(AppLocalizations l10n) {
    if (_loadingTags) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final g in _tagGroups)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.name,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final t in g.tags)
                          FilterChip(
                            label: Text(t),
                            selected: _tags.contains(t),
                            onSelected: (sel) {
                              setState(() {
                                if (sel) {
                                  if (!g.multiple) {
                                    _tags.removeWhere(g.tags.contains);
                                  }
                                  _tags.add(t);
                                } else {
                                  _tags.remove(t);
                                }
                              });
                              _load();
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            if (_tags.isNotEmpty)
              TextButton.icon(
                onPressed: () {
                  setState(_tags.clear);
                  _load();
                },
                icon: const Icon(Icons.clear_all, size: 16),
                label: Text(l10n.clearFilters),
              ),
          ],
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading && _mods.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _mods.isEmpty) {
      return ErrorState(message: l10n.somethingWrong, onRetry: _load);
    }
    if (_searched && _mods.isEmpty) {
      return EmptyState(icon: Icons.search_off, title: l10n.noResults);
    }
    return ListView(
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final cols = (c.maxWidth / 220).floor().clamp(1, 6);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: _mods.length,
              itemBuilder: (context, i) => ModCard(
                mod: _mods[i],
                onTap: () =>
                    context.read<NavigationStore>().openModDetail(_mods[i]),
              ),
            );
          },
        ),
        if (_mods.length < _total)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Center(
              child: _loading
                  ? const CircularProgressIndicator()
                  : FilledButton.tonal(
                      onPressed: _loadMore,
                      child: Text(l10n.loadMore),
                    ),
            ),
          ),
      ],
    );
  }
}
