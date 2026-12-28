import 'dart:math';

import 'package:flutter/material.dart';

import 'quest_rules.dart';

/// Pip, a sprout with a pocket. Drawn in code, so it stays sharp at any size and is original
/// work owned by this project. The launcher icon is made from the same drawing.
class Pip extends StatelessWidget {
  const Pip({super.key, this.size = 160, this.happy = false, this.outfit});

  final double size;
  final bool happy;
  final Outfit? outfit;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: PipPainter(happy: happy, outfit: outfit),
    ),
  );
}

/// One small hop when Pip appears, skipped when the phone asks for less motion.
class HoppingPip extends StatelessWidget {
  const HoppingPip({super.key, required this.pip});

  final Pip pip;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 600),
    curve: Curves.easeOutCubic,
    builder: (_, t, child) => Transform.translate(
      offset: Offset(0, -pip.size * 0.08 * sin(t * pi)),
      child: child,
    ),
    child: pip,
  );
}

class PipPainter extends CustomPainter {
  const PipPainter({this.happy = false, this.outfit, this.mono});

  final bool happy;
  final Outfit? outfit;

  /// Draws a flat silhouette in this colour, for Android's themed icons.
  final Color? mono;

  static const _body = Color(0xFFF3EFFF);
  static const _shade = Color(0xFFDCD4FF);
  static const _ink = Color(0xFF29205D);
  static const _leaf = Color(0xFF5FCFA6);
  static const _leafDark = Color(0xFF2E9C78);
  static const _violet = Color(0xFF6E59E0);
  static const _coral = Color(0xFFF08BA0);
  static const _gold = Color(0xFFF2B84B);

  /// Everything is drawn on a 100 by 100 board.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    if (outfit == Outfit.cape) _cape(canvas);
    _sprout(canvas);

    final body = Path()
      ..moveTo(50, 32)
      ..cubicTo(71, 32, 83, 46, 83, 65)
      ..cubicTo(83, 85, 70, 94, 50, 94)
      ..cubicTo(30, 94, 17, 85, 17, 65)
      ..cubicTo(17, 46, 29, 32, 50, 32)
      ..close();
    canvas.drawPath(body, _fill(mono ?? _body));
    _pocket(canvas, body);
    _face(canvas);
    switch (outfit) {
      case Outfit.scarf:
        _scarf(canvas);
      case Outfit.glasses:
        _glasses(canvas);
      case Outfit.cap:
        _cap(canvas);
      case Outfit.cape:
        canvas.drawCircle(const Offset(50, 72), 4, _fill(_gold));
      case null:
    }
    canvas.restore();
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _sprout(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(50, 36)
        ..quadraticBezierTo(49, 28, 50, 20),
      _line(mono ?? _leafDark, 4),
    );
    final left = Path()
      ..moveTo(50, 23)
      ..cubicTo(42, 25, 30, 21, 27, 8)
      ..cubicTo(41, 5, 50, 12, 50, 23)
      ..close();
    final right = Path()
      ..moveTo(50, 21)
      ..cubicTo(50, 9, 60, 1, 76, 5)
      ..cubicTo(75, 19, 62, 26, 50, 21)
      ..close();
    canvas
      ..drawPath(left, _fill(mono ?? _leafDark))
      ..drawPath(right, _fill(mono ?? _leaf));
  }

  void _pocket(Canvas canvas, Path body) {
    final pocket = Path()
      ..moveTo(33, 73)
      ..lineTo(67, 73)
      ..lineTo(66, 82)
      ..quadraticBezierTo(64, 89, 50, 89)
      ..quadraticBezierTo(36, 89, 34, 82)
      ..close();
    if (mono != null) {
      // Cut out, so the pocket still reads in one colour.
      canvas.drawPath(pocket, _line(_ink, 3)..blendMode = BlendMode.dstOut);
      return;
    }
    canvas
      ..drawPath(pocket, _fill(_shade))
      ..drawLine(const Offset(33, 73), const Offset(67, 73), _line(_violet, 3));
  }

  void _face(Canvas canvas) {
    Paint ink(double width) => mono == null
        ? _line(_ink, width)
        : (_line(_ink, width)..blendMode = BlendMode.dstOut);
    if (happy) {
      for (final x in [37.0, 63.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 5, 56)
            ..quadraticBezierTo(x, 49, x + 5, 56),
          ink(3),
        );
      }
    } else {
      for (final x in [37.0, 63.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 54), width: 8, height: 10),
          ink(1)..style = PaintingStyle.fill,
        );
        if (mono == null) {
          canvas.drawCircle(Offset(x + 1.6, 51.6), 1.5, _fill(Colors.white));
        }
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(44.5, 60)
        ..quadraticBezierTo(50, happy ? 68 : 65.5, 55.5, 60),
      ink(2.8),
    );
    if (mono == null) {
      for (final x in [28.5, 71.5]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 61), width: 8, height: 5),
          _fill(_coral.withValues(alpha: 0.6)),
        );
      }
    }
  }

  void _scarf(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(60, 71)
          ..lineTo(70, 71)
          ..lineTo(73, 88)
          ..lineTo(63, 89)
          ..close(),
        _fill(const Color(0xFFD96A83)),
      )
      ..drawPath(
        Path()
          ..moveTo(18.5, 66)
          ..quadraticBezierTo(50, 80, 81.5, 66),
        _line(_coral, 8)..strokeCap = StrokeCap.butt,
      );
  }

  void _glasses(Canvas canvas) {
    final frame = _line(_violet, 2.6);
    for (final x in [37.0, 63.0]) {
      canvas.drawCircle(Offset(x, 54), 10, frame);
    }
    canvas
      ..drawLine(const Offset(47, 53), const Offset(53, 53), frame)
      ..drawLine(const Offset(27, 53), const Offset(19, 51), frame)
      ..drawLine(const Offset(73, 53), const Offset(81, 51), frame);
  }

  void _cap(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(26, 42)
          ..cubicTo(29, 24, 71, 24, 74, 42)
          ..quadraticBezierTo(50, 36, 26, 42)
          ..close(),
        _fill(_gold),
      )
      ..drawPath(
        Path()
          ..moveTo(52, 38.5)
          ..quadraticBezierTo(80, 37, 90, 46),
        _line(const Color(0xFFD9962A), 5),
      );
  }

  void _cape(Canvas canvas) => canvas.drawPath(
    Path()
      ..moveTo(30, 44)
      ..cubicTo(12, 60, 8, 80, 5, 95)
      ..quadraticBezierTo(50, 99, 95, 95)
      ..cubicTo(92, 80, 88, 60, 70, 44)
      ..close(),
    _fill(_violet),
  );

  @override
  bool shouldRepaint(PipPainter old) =>
      old.happy != happy || old.outfit != outfit || old.mono != mono;
}
