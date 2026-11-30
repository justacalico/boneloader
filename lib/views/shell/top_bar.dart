import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../services/window_controller.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({super.key, required this.window, this.title});

  final WindowController window;
  final String? title;

  static const barHeight = 40.0;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: barHeight,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Row(children: [
        const SizedBox(width: 10),
        _TrafficLights(window: window),
        const SizedBox(width: 12),
        Expanded(
          child: _DragArea(
            window: window,
            child: Text(
              title ?? context.l10n.appTitle,
              style: Theme.of(context).textTheme.labelLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ]),
    );
  }
}

class _DragArea extends StatelessWidget {
  const _DragArea({required this.window, required this.child});

  final WindowController window;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (_) => window.startDragging(),
        onDoubleTap: () async {
          if (await window.isMaximized()) {
            await window.restore();
          } else {
            await window.maximize();
          }
        },
        child: Align(alignment: Alignment.centerLeft, child: child),
      );
}

class _TrafficLights extends StatefulWidget {
  const _TrafficLights({required this.window});

  final WindowController window;

  @override
  State<_TrafficLights> createState() => _TrafficLightsState();
}

class _TrafficLightsState extends State<_TrafficLights> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Row(children: [
          _Light(
            color: const Color(0xFFFF5F57),
            glyph: Icons.close,
            showGlyph: _hover,
            onTap: widget.window.close,
          ),
          _Light(
            color: const Color(0xFFFEBC2E),
            glyph: Icons.remove,
            showGlyph: _hover,
            onTap: widget.window.minimize,
          ),
          _Light(
            color: const Color(0xFF28C840),
            glyph: Icons.add,
            showGlyph: _hover,
            onTap: widget.window.maximize,
          ),
        ]),
      );
}

class _Light extends StatelessWidget {
  const _Light({
    required this.color,
    required this.glyph,
    required this.showGlyph,
    required this.onTap,
  });

  final Color color;
  final IconData glyph;
  final bool showGlyph;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => onTap(),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: showGlyph
                ? Icon(glyph, size: 9, color: Colors.black87)
                : null,
          ),
        ),
      );
}
