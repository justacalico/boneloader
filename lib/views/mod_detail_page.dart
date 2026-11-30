import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n_ext.dart';
import '../models/modio_comment.dart';
import '../models/modio_mod.dart';
import '../services/modio_api.dart';
import '../state/downloads_store.dart';
import '../state/library_store.dart';
import '../state/navigation_store.dart';
import '../state/session_store.dart';
import '../state/subscriptions_store.dart';
import '../utils/format_utils.dart';
import 'app_pages.dart';
import '../widgets/comment_tile.dart';
import '../widgets/modio_image.dart';
import '../widgets/rating_buttons.dart';
import '../widgets/stat_chip.dart';

class ModDetailPage extends StatefulWidget {
  const ModDetailPage({super.key, required this.mod});

  final ModioMod mod;

  @override
  State<ModDetailPage> createState() => _ModDetailPageState();
}

class _ModDetailPageState extends State<ModDetailPage> {
  final _comment = TextEditingController();
  List<ModioComment> _comments = [];
  int _commentsTotal = 0;
  bool _commentsLoading = false;
  bool _commentsError = false;
  int _myRating = 0;
  bool _ratingLoaded = false;
  bool _busy = false;
  int? _replyTo;
  ModioComment? _editing;

  ModioApi get _api => context.read<ModioApi>();
  SessionStore get _session => context.read<SessionStore>();
  SessionStore get _watchSession => context.watch<SessionStore>();

  ModioMod get mod => widget.mod;

  @override
  void initState() {
    super.initState();
    _loadComments();
    _loadMyRating();
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() {
      _commentsLoading = true;
      _commentsError = false;
    });
    try {
      final page = await _api.getComments(mod.id);
      if (mounted) {
        setState(() {
          _comments = page.data;
          _commentsTotal = page.total;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _commentsError = true);
    } finally {
      if (mounted) setState(() => _commentsLoading = false);
    }
  }

  Future<void> _loadMyRating() async {
    if (!_session.isSignedIn) return;
    try {
      final r = await _api.getMyRating(mod.id);
      if (mounted) {
        setState(() {
          _myRating = r;
          _ratingLoaded = true;
        });
      }
    } catch (_) {
      // unrated on failure
    }
  }

  Future<void> _rate(int rating) async {
    final l10n = context.l10n;
    if (!_session.isSignedIn) {
      _snack(l10n.signInRequired);
      return;
    }
    setState(() => _busy = true);
    try {
      await _api.rateMod(mod.id, rating);
      if (mounted) setState(() => _myRating = rating);
    } catch (_) {
      if (mounted) _snack(l10n.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleSubscribe(SubscriptionsStore subs) async {
    final l10n = context.l10n;
    if (!_session.isSignedIn) {
      _snack(l10n.signInRequired);
      return;
    }
    setState(() => _busy = true);
    try {
      if (subs.isSubscribed(mod.id)) {
        await subs.unsubscribe(mod.id);
      } else {
        await subs.subscribe(mod);
      }
    } catch (_) {
      if (mounted) _snack(l10n.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download() async {
    final l10n = context.l10n;
    final library = context.read<LibraryStore>();
    if (library.modsDir.isEmpty) {
      _snack(l10n.modsDirMissing);
      return;
    }
    context.read<DownloadsStore>().enqueue(mod);
    context.read<NavigationStore>().goTo(AppPage.downloads);
  }

  Future<void> _postComment() async {
    final l10n = context.l10n;
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    try {
      if (_editing != null) {
        await _api.updateComment(mod.id, _editing!.id, text);
      } else {
        await _api.addComment(mod.id, text, replyId: _replyTo);
      }
      _comment.clear();
      if (mounted) {
        setState(() {
          _replyTo = null;
          _editing = null;
        });
      }
      await _loadComments();
    } catch (_) {
      if (mounted) _snack(l10n.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteComment(ModioComment c) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteComment),
        content: Text(l10n.deleteCommentConfirm),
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
    if (ok != true) return;
    try {
      await _api.deleteComment(mod.id, c.id);
      await _loadComments();
    } catch (_) {
      if (mounted) _snack(l10n.somethingWrong);
    }
  }

  Future<void> _rateComment(ModioComment c, int karma) async {
    final l10n = context.l10n;
    // coverage:ignore-start
    if (!_session.isSignedIn) {
      _snack(l10n.signInRequired);
      return;
    }
    // coverage:ignore-end
    try {
      await _api.rateComment(mod.id, c.id, karma);
    } catch (_) {
      if (mounted) _snack(l10n.somethingWrong);
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subs = context.watch<SubscriptionsStore>();
    final library = context.watch<LibraryStore>();
    final status = library.statusFor(mod);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: l10n.back,
              onPressed: () => context.read<NavigationStore>().closeModDetail(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                mod.name,
                style: Theme.of(context).textTheme.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: l10n.viewOnModio,
              icon: const Icon(Icons.open_in_new),
              onPressed: () => launchUrl(Uri.parse(mod.profileUrl)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _header(l10n, subs, status),
        const SizedBox(height: 16),
        _actionRow(l10n, subs, status),
        const SizedBox(height: 16),
        _media(l10n),
        _description(l10n),
        const SizedBox(height: 16),
        _commentsSection(l10n),
      ],
    );
  }

  Widget _header(
    AppLocalizations l10n,
    SubscriptionsStore subs,
    InstallStatus status,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 160,
            height: 90,
            child: ModioImage(
              url: mod.logo.hero,
              fit: BoxFit.cover,
              iconSize: 40,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.byAuthor(mod.authorName),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatChip(
                    icon: Icons.download,
                    label: l10n.downloadsCount(
                      formatCount(mod.stats.downloadsTotal),
                    ),
                  ),
                  StatChip(
                    icon: Icons.group,
                    label: l10n.subscribersCount(
                      formatCount(mod.stats.subscribersTotal),
                    ),
                  ),
                  StatChip(
                    icon: Icons.thumb_up_outlined,
                    label: l10n.ratingSummary(
                      (mod.ratingRatio * 100).toStringAsFixed(0),
                      formatCount(mod.stats.ratingsTotal),
                    ),
                  ),
                  if (mod.modfile != null)
                    StatChip(
                      icon: Icons.storage,
                      label: l10n.fileSize(formatBytes(mod.modfile!.filesize)),
                    ),
                ],
              ),
              if (mod.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final t in mod.tags)
                      Chip(
                        label: Text(t),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionRow(
    AppLocalizations l10n,
    SubscriptionsStore subs,
    InstallStatus status,
  ) {
    final subscribed = subs.isSubscribed(mod.id);
    final canDownload = mod.modfile?.binaryUrl != null;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: _busy ? null : () => _toggleSubscribe(subs),
          icon: Icon(subscribed ? Icons.check : Icons.add),
          label: Text(subscribed ? l10n.unsubscribe : l10n.subscribe),
        ),
        FilledButton.tonalIcon(
          onPressed: canDownload && !_busy ? _download : null,
          icon: const Icon(Icons.download),
          label: Text(_installLabel(l10n, status)),
        ),
        RatingButtons(current: _myRating, onRate: _rate, busy: _busy),
        if (_ratingLoaded && _myRating != 0)
          Text(
            _myRating == 1 ? l10n.thumbsUp : l10n.thumbsDown,
            style: Theme.of(context).textTheme.labelSmall,
          ),
      ],
    );
  }

  String _installLabel(AppLocalizations l10n, InstallStatus status) =>
      switch (status) {
        InstallStatus.installed => l10n.installed,
        InstallStatus.updateAvailable => l10n.updateAvailable,
        InstallStatus.foreignInstalled => l10n.installed,
        InstallStatus.notInstalled => l10n.download,
      };

  Widget _media(AppLocalizations l10n) {
    if (mod.images.isEmpty) return const SizedBox();
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: mod.images.length,
        separatorBuilder: (context, i) => const SizedBox(width: 8),
        itemBuilder: (context, i) => ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ModioImage(
            url: mod.images[i].thumb320 ?? mod.images[i].original,
            fit: BoxFit.cover,
            iconSize: 32,
          ),
        ),
      ),
    );
  }

  Widget _description(AppLocalizations l10n) {
    final body = mod.descriptionPlaintext.isNotEmpty
        ? mod.descriptionPlaintext
        : mod.summary;
    final changelog = mod.modfile?.changelog;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (body.isNotEmpty) ...[
          Text(
            l10n.descriptionLabel,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(body),
        ],
        if (changelog != null && changelog.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(l10n.changelog, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(changelog),
        ],
        if (mod.dateLive != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.releasedOn(formatDate(mod.dateLive)),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        if (mod.dateUpdated != null)
          Text(
            l10n.updatedOn(formatDate(mod.dateUpdated)),
            style: Theme.of(context).textTheme.labelSmall,
          ),
      ],
    );
  }

  Widget _commentsSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.commentsCount('$_commentsTotal'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (_watchSession.isSignedIn) _commentBox(l10n),
        const SizedBox(height: 8),
        if (_commentsLoading)
          const Center(child: CircularProgressIndicator())
        else if (_commentsError)
          Center(
            child: TextButton(
              onPressed: _loadComments,
              child: Text(l10n.retry),
            ),
          )
        else if (_comments.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(l10n.noComments)),
          )
        else
          for (final c in _comments) _commentTile(c, l10n),
      ],
    );
  }

  Widget _commentTile(ModioComment c, AppLocalizations l10n) {
    final mine = _watchSession.user?.id == c.user?.id;
    return CommentTile(
      comment: c,
      isMine: mine,
      onReply: _watchSession.isSignedIn
          ? () => setState(() => _replyTo = c.id)
          : null,
      onEdit: mine
          ? () => setState(() {
              _editing = c;
              _comment.text = c.content;
            })
          : null,
      onDelete: mine ? () => _deleteComment(c) : null,
      onKarma: _watchSession.isSignedIn ? (k) => _rateComment(c, k) : null,
    );
  }

  Widget _commentBox(AppLocalizations l10n) {
    final replying = _replyTo != null
        ? _comments.where((c) => c.id == _replyTo).firstOrNull
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (replying != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: InputChip(
              label: Text(l10n.replyingTo(replying.user?.shownName ?? '')),
              onDeleted: () => setState(() => _replyTo = null),
            ),
          ),
        if (_editing != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: InputChip(
              label: Text(l10n.editComment),
              onDeleted: () => setState(() {
                _editing = null;
                _comment.clear();
              }),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _comment,
                decoration: InputDecoration(hintText: l10n.commentHint),
                onSubmitted: (_) => _postComment(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _busy ? null : _postComment,
              child: Text(l10n.postComment),
            ),
          ],
        ),
      ],
    );
  }
}
