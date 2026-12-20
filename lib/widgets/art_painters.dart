import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../data/models.dart';

/// كل الرسومات هنا مرسومة على شبكة (viewBox) زي الـ SVG بالظبط
/// وبتتكبّر حسب المساحة المتاحة.
abstract class _GridPainter extends CustomPainter {
  const _GridPainter(this.grid);

  final Size grid;

  void paintGrid(Canvas canvas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / grid.width, size.height / grid.height);
    paintGrid(canvas);
    canvas.restore();
  }
}

Paint _fill(Color c, [double opacity = 1]) => Paint()
  ..color = c.withValues(alpha: c.a * opacity)
  ..style = PaintingStyle.fill
  ..isAntiAlias = true;

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

RRect _rr(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

Path _poly(List<Offset> pts, {bool close = true}) {
  final p = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (final o in pts.skip(1)) {
    p.lineTo(o.dx, o.dy);
  }
  if (close) p.close();
  return p;
}

/// علامة + صغيرة (مستخدمة على العلب).
Path _plus(double x, double y) => _poly([
  Offset(x, y),
  Offset(x + 4, y),
  Offset(x + 4, y + 3),
  Offset(x + 7, y + 3),
  Offset(x + 7, y + 7),
  Offset(x + 4, y + 7),
  Offset(x + 4, y + 10),
  Offset(x, y + 10),
  Offset(x, y + 7),
  Offset(x - 3, y + 7),
  Offset(x - 3, y + 3),
  Offset(x, y + 3),
]);

// ===================================================================
// رسمة المنتج/القسم
// ===================================================================
class ProductArt extends StatelessWidget {
  const ProductArt({
    super.key,
    required this.kind,
    required this.color,
    this.size = 66,
  });

  final ArtKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _ProductArtPainter(kind, color),
      ),
    );
  }
}

class _ProductArtPainter extends _GridPainter {
  const _ProductArtPainter(this.kind, this.fg) : super(const Size(64, 64));

  final ArtKind kind;
  final Color fg;

  @override
  void paintGrid(Canvas canvas) {
    final white = Colors.white;
    switch (kind) {
      case ArtKind.box:
        canvas.drawRRect(_rr(12, 16, 40, 34, 5), _fill(fg));
        canvas.drawRect(const Rect.fromLTWH(12, 26, 40, 12), _fill(white, .88));
        canvas.drawPath(_plus(30, 27), _fill(fg));
      case ArtKind.bottle:
        canvas.drawRRect(_rr(24, 8, 16, 8, 2), _fill(fg));
        canvas.drawRRect(_rr(18, 16, 28, 40, 8), _fill(fg, .9));
        canvas.drawRect(const Rect.fromLTWH(18, 28, 28, 14), _fill(white, .88));
        canvas.drawCircle(const Offset(32, 35), 3.5, _fill(fg));
      case ArtKind.tube:
        canvas.drawPath(
          _poly(const [
            Offset(20, 10),
            Offset(44, 10),
            Offset(40, 50),
            Offset(24, 50),
          ]),
          _fill(fg),
        );
        canvas.drawRRect(_rr(26, 50, 12, 7, 2), _fill(fg, .7));
        canvas.drawRect(const Rect.fromLTWH(22, 22, 20, 10), _fill(white, .88));
      case ArtKind.device:
        canvas.drawRRect(_rr(12, 14, 40, 36, 8), _fill(fg));
        canvas.drawRRect(_rr(18, 20, 28, 14, 3), _fill(white, .92));
        canvas.drawPath(
          _poly(const [
            Offset(21, 27),
            Offset(26, 27),
            Offset(28, 23),
            Offset(31, 31),
            Offset(33, 27),
            Offset(42, 27),
          ], close: false),
          _stroke(fg, 2.2),
        );
        canvas.drawCircle(const Offset(24, 42), 3, _fill(white));
        canvas.drawCircle(const Offset(40, 42), 3, _fill(white));
      case ArtKind.baby:
        canvas.drawRRect(_rr(26, 6, 12, 8, 3), _fill(fg, .7));
        final p = Path()
          ..moveTo(24, 14)
          ..lineTo(40, 14)
          ..lineTo(40, 20)
          ..lineTo(44, 26)
          ..lineTo(44, 54)
          ..arcToPoint(const Offset(40, 58), radius: const Radius.circular(4))
          ..lineTo(24, 58)
          ..arcToPoint(const Offset(20, 54), radius: const Radius.circular(4))
          ..lineTo(20, 26)
          ..lineTo(24, 20)
          ..close();
        canvas.drawPath(p, _fill(fg));
        final line = _stroke(white, 2.5);
        for (final y in const [32.0, 40.0, 48.0]) {
          canvas.drawLine(Offset(26, y), Offset(32, y), line);
        }
      case ArtKind.all:
        canvas.drawRRect(_rr(10, 10, 19, 19, 6), _fill(fg));
        canvas.drawRRect(_rr(35, 10, 19, 19, 6), _fill(fg, .55));
        canvas.drawRRect(_rr(10, 35, 19, 19, 6), _fill(fg, .55));
        canvas.drawRRect(_rr(35, 35, 19, 19, 6), _fill(fg));
    }
  }

  @override
  bool shouldRepaint(covariant _ProductArtPainter old) =>
      old.kind != kind || old.fg != fg;
}

// ===================================================================
// اللوجو: صليب طبي + نبض
// ===================================================================
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 74});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _LogoPainter()),
  );
}

class _LogoPainter extends _GridPainter {
  const _LogoPainter() : super(const Size(64, 64));

  @override
  void paintGrid(Canvas canvas) {
    final blue = _fill(AppColors.primary);
    canvas.drawRRect(_rr(22, 6, 20, 52, 2), blue);
    canvas.drawRRect(_rr(6, 22, 52, 20, 2), blue);
    canvas.drawPath(
      _poly(const [
        Offset(13, 32),
        Offset(22, 32),
        Offset(26, 25),
        Offset(32, 39),
        Offset(36, 32),
        Offset(51, 32),
      ], close: false),
      _stroke(Colors.white, 3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===================================================================
// كبسولة (نصين لونين)
// ===================================================================
class CapsuleArt extends StatelessWidget {
  const CapsuleArt({super.key, this.width = 52});

  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width / 2),
    painter: const _CapsulePainter(),
  );
}

class _CapsulePainter extends _GridPainter {
  const _CapsulePainter() : super(const Size(52, 26));

  @override
  void paintGrid(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        1,
        1,
        26,
        25,
        topLeft: const Radius.circular(12),
        bottomLeft: const Radius.circular(12),
      ),
      _fill(AppColors.primary),
    );
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        26,
        1,
        51,
        25,
        topRight: const Radius.circular(12),
        bottomRight: const Radius.circular(12),
      ),
      _fill(AppColors.sky),
    );
    final hl = Path()
      ..moveTo(9, 8)
      ..quadraticBezierTo(10, 5, 14, 5);
    canvas.drawPath(hl, _stroke(Colors.white.withValues(alpha: .7), 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===================================================================
// زجاجة دوا صغيرة (للزينة)
// ===================================================================
class MiniBottleArt extends StatelessWidget {
  const MiniBottleArt({
    super.key,
    this.width = 40,
    this.cap = AppColors.primary,
    this.body = AppColors.sky3,
    this.label = Colors.white,
    this.cross = AppColors.primary,
  });

  final double width;
  final Color cap;
  final Color body;
  final Color label;
  final Color cross;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * 52 / 40),
    painter: _MiniBottlePainter(cap, body, label, cross),
  );
}

class _MiniBottlePainter extends _GridPainter {
  const _MiniBottlePainter(this.cap, this.body, this.label, this.cross)
    : super(const Size(40, 52));

  final Color cap;
  final Color body;
  final Color label;
  final Color cross;

  @override
  void paintGrid(Canvas canvas) {
    canvas.drawRRect(_rr(12, 2, 16, 8, 2), _fill(cap));
    canvas.drawRRect(_rr(5, 10, 30, 40, 9), _fill(body));
    canvas.drawRect(const Rect.fromLTWH(5, 22, 30, 14), _fill(label, .9));
    canvas.drawPath(_plus(18, 25), _fill(cross));
  }

  @override
  bool shouldRepaint(covariant _MiniBottlePainter old) =>
      old.cap != cap ||
      old.body != body ||
      old.label != label ||
      old.cross != cross;
}

// ===================================================================
// قرص دوا (دايرة بخط في النص)
// ===================================================================
class PillArt extends StatelessWidget {
  const PillArt({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _PillPainter());
}

class _PillPainter extends _GridPainter {
  const _PillPainter() : super(const Size(38, 38));

  @override
  void paintGrid(Canvas canvas) {
    canvas.drawCircle(const Offset(19, 19), 16, _fill(Colors.white));
    canvas.drawCircle(const Offset(19, 19), 16, _stroke(AppColors.sky, 3));
    canvas.drawLine(
      const Offset(8, 19),
      const Offset(30, 19),
      _stroke(AppColors.sky, 3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===================================================================
// علامة + للزينة
// ===================================================================
class PlusArt extends StatelessWidget {
  const PlusArt({super.key, this.size = 22, this.color = AppColors.sky2});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _PlusPainter(color));
}

class _PlusPainter extends _GridPainter {
  const _PlusPainter(this.color) : super(const Size(22, 22));

  final Color color;

  @override
  void paintGrid(Canvas canvas) {
    canvas.drawPath(
      _poly(const [
        Offset(8, 2),
        Offset(14, 2),
        Offset(14, 8),
        Offset(20, 8),
        Offset(20, 14),
        Offset(14, 14),
        Offset(14, 20),
        Offset(8, 20),
        Offset(8, 14),
        Offset(2, 14),
        Offset(2, 8),
        Offset(8, 8),
      ]),
      _fill(color),
    );
  }

  @override
  bool shouldRepaint(covariant _PlusPainter old) => old.color != color;
}

// ===================================================================
// صورة المستخدم (أفاتار مرسوم)
// ===================================================================
class AvatarArt extends StatelessWidget {
  const AvatarArt({super.key, this.size = 46});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _AvatarPainter());
}

class _AvatarPainter extends _GridPainter {
  const _AvatarPainter() : super(const Size(46, 46));

  @override
  void paintGrid(Canvas canvas) {
    final blue = _fill(AppColors.primary);
    canvas.drawCircle(const Offset(23, 18), 8, blue);
    final body = Path()
      ..moveTo(7, 46)
      ..cubicTo(8.5, 37, 15, 32, 23, 32)
      ..cubicTo(31, 32, 37.5, 37, 39, 46)
      ..close();
    canvas.drawPath(body, blue);
    final hair = Path()
      ..moveTo(15, 16)
      ..cubicTo(15, 10, 19, 7, 23, 7)
      ..cubicTo(27, 7, 31, 10, 31, 15)
      ..cubicTo(28, 13, 23, 12, 15, 16)
      ..close();
    canvas.drawPath(hair, _fill(AppColors.ink));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===================================================================
// دايرة متقطعة (حوالين اللوجو في السبلاش)
// ===================================================================
class DashedCirclePainter extends CustomPainter {
  const DashedCirclePainter({
    this.color = AppColors.sky2,
    this.strokeWidth = 2,
    this.dash = 7,
    this.gap = 6,
  });

  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - strokeWidth / 2;
    final c = size.center(Offset.zero);
    final circ = 2 * math.pi * r;
    final count = (circ / (dash + gap)).floor();
    final step = 2 * math.pi / count;
    final sweep = step * dash / (dash + gap);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rect = Rect.fromCircle(center: c, radius: r);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(rect, i * step, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DashedCirclePainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

// ===================================================================
// برواز متقطع بزوايا مدورة (كارت الروشتة)
// ===================================================================
class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({
    this.color = AppColors.sky2,
    this.radius = 22,
    this.strokeWidth = 1.5,
    this.dash = 6,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final ui.PathMetric m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter old) =>
      old.color != color || old.radius != radius;
}

// ===================================================================
// خط النبض المتحرك (السبلاش)
// ===================================================================
class HeartbeatPainter extends CustomPainter {
  const HeartbeatPainter(this.progress);

  /// من 0 لـ 1 (دورة كاملة).
  final double progress;

  static final Path _path = _poly(const [
    Offset(0, 20),
    Offset(70, 20),
    Offset(78, 6),
    Offset(88, 34),
    Offset(98, 10),
    Offset(106, 20),
    Offset(220, 20),
  ], close: false);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 220, size.height / 40);
    final metric = _path.computeMetrics().first;
    final len = metric.length;
    double start;
    double end;
    if (progress < 0.55) {
      final e = Curves.easeInOut.transform(progress / 0.55);
      start = 0;
      end = len * e;
    } else {
      final e = Curves.easeInOut.transform((progress - 0.55) / 0.45);
      start = len * e;
      end = len;
    }
    if (end > start) {
      canvas.drawPath(
        metric.extractPath(start, end),
        _stroke(AppColors.primary, 3),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HeartbeatPainter old) =>
      old.progress != progress;
}
