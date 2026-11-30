import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/modio_comment.dart';
import '../utils/format_utils.dart';
import 'modio_image.dart';

class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onKarma,
    this.isMine = false,
  });

  final ModioComment comment;
  final VoidCallback? onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<int>? onKarma;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(left: (comment.depth - 1) * 24.0, bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: ModioImage(
                        url: comment.user?.avatarUrl,
                        fit: BoxFit.cover,
                        iconSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      comment.user?.shownName ?? '',
                      style: Theme.of(context).textTheme.labelLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    formatDate(comment.dateAdded),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(comment.content),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (onKarma != null) ...[
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      tooltip: l10n.thumbsUp,
                      onPressed: () => onKarma!(1),
                      icon: const Icon(Icons.arrow_upward),
                    ),
                    Text(
                      '${comment.karma}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      tooltip: l10n.thumbsDown,
                      onPressed: () => onKarma!(-1),
                      icon: const Icon(Icons.arrow_downward),
                    ),
                  ],
                  const Spacer(),
                  if (onReply != null)
                    TextButton(onPressed: onReply, child: Text(l10n.reply)),
                  if (isMine && onEdit != null)
                    TextButton(
                      onPressed: onEdit,
                      child: Text(l10n.editComment),
                    ),
                  if (isMine && onDelete != null)
                    TextButton(
                      onPressed: onDelete,
                      child: Text(l10n.deleteComment),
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
