import 'package:flutter/material.dart';

import '../l10n/l10n_ext.dart';

class RatingButtons extends StatelessWidget {
  const RatingButtons({
    super.key,
    required this.current,
    required this.onRate,
    this.busy = false,
  });

  final int current;
  final ValueChanged<int> onRate;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RateButton(
          icon: current == 1 ? Icons.thumb_up : Icons.thumb_up_outlined,
          tooltip: l10n.thumbsUp,
          active: current == 1,
          busy: busy,
          onPressed: () => onRate(current == 1 ? 0 : 1),
        ),
        const SizedBox(width: 4),
        _RateButton(
          icon: current == -1 ? Icons.thumb_down : Icons.thumb_down_outlined,
          tooltip: l10n.thumbsDown,
          active: current == -1,
          busy: busy,
          onPressed: () => onRate(current == -1 ? 0 : -1),
        ),
      ],
    );
  }
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.busy,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: busy ? null : onPressed,
    icon: Icon(
      icon,
      color: active ? Theme.of(context).colorScheme.primary : null,
    ),
  );
}
