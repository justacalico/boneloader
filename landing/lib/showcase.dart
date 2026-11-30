import 'package:flutter/material.dart';

class ShowcaseArt extends StatelessWidget {
  final int variant;
  final double height;

  const ShowcaseArt({super.key, required this.variant, this.height = 220});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: _ShowcasePainter(variant, Theme.of(context).colorScheme),
    );
  }
}

class _ShowcasePainter extends CustomPainter {
  final int variant;
  final ColorScheme colors;

  _ShowcasePainter(this.variant, this.colors);

  void _rrect(Canvas canvas, Rect rect, double r, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r)),
      Paint()..color = color,
    );
  }

  void _bone(Canvas canvas, Offset center, double scale, Color color) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.6);
    canvas.scale(scale);
    final paint = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -4, 28, 8),
        const Radius.circular(4),
      ),
      paint,
    );
    for (final x in [-12.0, 12.0]) {
      for (final y in [-5.0, 5.0]) {
        canvas.drawCircle(Offset(x, y), 5.5, paint);
      }
    }
    canvas.restore();
  }

  void _window(Canvas canvas, Size size) {
    final w = size.width;
    _rrect(canvas, Offset.zero & size, 16, colors.surfaceContainerHigh);
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(20.0 + i * 16, 20),
        5,
        Paint()
          ..color = [
            const Color(0xFFFF5F57),
            const Color(0xFFFEBC2E),
            const Color(0xFF28C840),
          ][i],
      );
    }
    _rrect(
      canvas,
      Rect.fromLTWH(w * 0.25, 12, w * 0.5, 16),
      8,
      colors.surfaceContainerHighest,
    );
  }

  void _modCard(Canvas canvas, Rect rect, {bool installed = false}) {
    _rrect(canvas, rect, 8, colors.surfaceContainerHighest);
    final iconRect = Rect.fromLTWH(
      rect.left + 10,
      rect.top + 10,
      rect.width - 20,
      rect.height * 0.42,
    );
    _rrect(canvas, iconRect, 6, colors.primaryContainer);
    _bone(canvas, iconRect.center, iconRect.width / 60, colors.primary);
    final y = iconRect.bottom + 8;
    _rrect(
      canvas,
      Rect.fromLTWH(rect.left + 10, y, rect.width * 0.55, 8),
      4,
      colors.outlineVariant,
    );
    _rrect(
      canvas,
      Rect.fromLTWH(rect.left + 10, y + 13, rect.width * 0.35, 6),
      3,
      colors.outlineVariant.withValues(alpha: 0.6),
    );
    if (installed) {
      canvas.drawCircle(
        Offset(rect.right - 16, rect.bottom - 14),
        7,
        Paint()..color = colors.primary,
      );
      final check = Path()
        ..moveTo(rect.right - 19.5, rect.bottom - 14)
        ..lineTo(rect.right - 17, rect.bottom - 11.5)
        ..lineTo(rect.right - 12.5, rect.bottom - 17);
      canvas.drawPath(
        check,
        Paint()
          ..color = colors.onPrimary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    switch (variant) {
      case 0:
        _window(canvas, size);
        _rrect(
          canvas,
          Rect.fromLTWH(16, 44, 52, h - 60),
          10,
          colors.surfaceContainerHighest,
        );
        for (var i = 0; i < 4; i++) {
          canvas.drawCircle(
            Offset(42, 66.0 + i * 34),
            8,
            Paint()..color = i == 0 ? colors.primary : colors.outlineVariant,
          );
        }
        final cardW = (w - 84 - 32) / 3;
        for (var row = 0; row < 2; row++) {
          for (var col = 0; col < 3; col++) {
            final x = 84 + col * (cardW + 8);
            final y = 44 + row * (h * 0.42);
            _modCard(
              canvas,
              Rect.fromLTWH(x, y, cardW, h * 0.36),
              installed: row == 0 && col == 0,
            );
          }
        }
      case 1:
        _window(canvas, size);
        final hero = Rect.fromLTWH(16, 44, w * 0.58, h - 60);
        _rrect(canvas, hero, 10, colors.surfaceContainerHighest);
        _rrect(
          canvas,
          Rect.fromLTWH(
            hero.left + 12,
            hero.top + 12,
            hero.width - 24,
            hero.height * 0.5,
          ),
          8,
          colors.primaryContainer,
        );
        _bone(
          canvas,
          Offset(hero.center.dx, hero.top + 12 + hero.height * 0.25),
          hero.width / 110,
          colors.primary,
        );
        _rrect(
          canvas,
          Rect.fromLTWH(hero.left + 12, hero.bottom - 52, hero.width * 0.5, 10),
          5,
          colors.outlineVariant,
        );
        _rrect(
          canvas,
          Rect.fromLTWH(hero.left + 12, hero.bottom - 34, hero.width * 0.3, 8),
          4,
          colors.outlineVariant.withValues(alpha: 0.6),
        );
        final dl = Rect.fromLTWH(w * 0.64, 52, w * 0.32, 26);
        for (var i = 0; i < 3; i++) {
          final y = 52.0 + i * 40;
          _rrect(
            canvas,
            Rect.fromLTWH(w * 0.64, y, w * 0.32, 30),
            8,
            colors.surfaceContainerHighest,
          );
          _rrect(
            canvas,
            Rect.fromLTWH(w * 0.66, y + 18, w * 0.28 * (0.35 + i * 0.3), 5),
            2.5,
            colors.primary,
          );
        }
        _rrect(
          canvas,
          Rect.fromLTWH(dl.left, dl.top - 8, dl.width, 0),
          0,
          colors.outlineVariant,
        );
      case 2:
        _window(canvas, size);
        for (var i = 0; i < 4; i++) {
          final y = 50.0 + i * ((h - 70) / 4);
          _rrect(
            canvas,
            Rect.fromLTWH(16, y, w - 32, (h - 86) / 4),
            8,
            colors.surfaceContainerHighest,
          );
          canvas.drawCircle(
            Offset(40, y + (h - 86) / 8),
            12,
            Paint()..color = i == 0 ? colors.primary : colors.primaryContainer,
          );
          if (i == 0) {
            _bone(canvas, Offset(40, y + (h - 86) / 8), 0.45, colors.onPrimary);
          }
          _rrect(
            canvas,
            Rect.fromLTWH(64, y + 8, w * 0.35, 8),
            4,
            colors.outlineVariant,
          );
          _rrect(
            canvas,
            Rect.fromLTWH(64, y + 20, w * 0.22, 6),
            3,
            colors.outlineVariant.withValues(alpha: 0.6),
          );
        }
      default:
        _window(canvas, size);
    }
  }

  @override
  bool shouldRepaint(_ShowcasePainter oldDelegate) =>
      oldDelegate.variant != variant;
}
