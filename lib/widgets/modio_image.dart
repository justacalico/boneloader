import 'package:flutter/material.dart';

class ModioImage extends StatelessWidget {
  const ModioImage({
    super.key,
    this.url,
    this.fit = BoxFit.cover,
    this.iconSize = 32,
  });

  final String? url;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final u = url;
    final fallback = _Placeholder(iconSize: iconSize);
    if (u == null || u.isEmpty) return fallback;
    return Image.network(
      u,
      fit: fit,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.iconSize});
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Center(
      child: Icon(
        Icons.extension,
        size: iconSize,
        color: Theme.of(context).colorScheme.outline,
      ),
    ),
  );
}
