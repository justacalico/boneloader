import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';
import '../models/modio_mod.dart';
import '../utils/format_utils.dart';
import 'modio_image.dart';
import 'stat_chip.dart';

class ModCard extends StatelessWidget {
  const ModCard({super.key, required this.mod, required this.onTap});

  final ModioMod mod;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ModioImage(
                    url: mod.logo.card,
                    fit: BoxFit.cover,
                    iconSize: 48,
                  ),
                  if (mod.maturityOption > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Tooltip(
                        message: l10n.matureContent,
                        child: Icon(
                          Icons.explicit,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatChip(
                        icon: Icons.download,
                        label: formatCount(mod.stats.downloadsTotal),
                      ),
                      StatChip(
                        icon: Icons.thumb_up_outlined,
                        label: '${(mod.ratingRatio * 100).toStringAsFixed(0)}%',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
