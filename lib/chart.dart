import 'package:flutter/material.dart';

import 'format.dart';
import 'models.dart';
import 'theme.dart';

/// Line chart with the safe band shaded: "is it OK?" is answered by where the line sits.
class TempChart extends StatelessWidget {
  final List<Point> points;
  final double min, max;
  final double height;
  const TempChart({super.key, required this.points, required this.min, required this.max, this.height = 220});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    if (points.length < 2) {
      return SizedBox(height: height, child: Center(child: Text('Not enough readings yet', style: TextStyle(color: p.sub))));
    }
    return Semantics(
      label: 'Temperature chart, latest ${points.last.v.toStringAsFixed(1)} degrees',
      child: SizedBox(height: height, width: double.infinity, child: CustomPaint(painter: _P(points, min, max, p))),
    );
  }
}

class _P extends CustomPainter {
  final List<Point> pts;
  final double min, max;
  final Pal p;
  _P(this.pts, this.min, this.max, this.p);

  @override
  void paint(Canvas c, Size s) {
    const l = 36.0, r = 12.0, t = 12.0, b = 24.0;
    final vs = pts.map((e) => e.v);
    final lo = [min, ...vs].reduce((a, b) => a < b ? a : b) - 1;
    final hi = [max, ...vs].reduce((a, b) => a > b ? a : b) + 1;
    final t0 = pts.first.t.millisecondsSinceEpoch, t1 = pts.last.t.millisecondsSinceEpoch;
    double x(DateTime d) => l + (d.millisecondsSinceEpoch - t0) / (t1 - t0).clamp(1, 1 << 62) * (s.width - l - r);
    double y(double v) => t + (1 - (v - lo) / (hi - lo)) * (s.height - t - b);

    c.drawRect(Rect.fromLTRB(l, y(max), s.width - r, y(min)), Paint()..color = p.band);
    final dash = Paint()..color = p.ok..strokeWidth = 1;
    for (final v in [min, max]) {
      for (double dx = l; dx < s.width - r; dx += 8) {
        c.drawLine(Offset(dx, y(v)), Offset((dx + 4).clamp(0, s.width - r), y(v)), dash);
      }
      _text(c, '${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 1)}°', Offset(l - 6, y(v) - 7), p.sub, 11, right: true);
    }

    // Break the line where readings are missing instead of drawing a false connection.
    final gaps = <int>[
      for (var i = 1; i < pts.length; i++) pts[i].t.difference(pts[i - 1].t).inMilliseconds,
    ]..sort();
    final maxGap = (gaps.isEmpty ? 60000 : gaps[gaps.length ~/ 2]) * 3;
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final o = Offset(x(pts[i].t), y(pts[i].v));
      final broken = i == 0 || pts[i].t.difference(pts[i - 1].t).inMilliseconds > maxGap;
      broken ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    c.drawPath(path, Paint()..color = p.navy..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round);

    final last = pts.last;
    final out = last.v > max || last.v < min;
    final o = Offset(x(last.t), y(last.v));
    c.drawCircle(o, 8, Paint()..color = p.card);
    c.drawCircle(o, 6, Paint()..color = out ? p.exc : p.gold);
    _text(c, clock(pts.first.t), Offset(l, s.height - 16), p.sub, 11);
    _text(c, clock(last.t), Offset(s.width - r, s.height - 16), p.sub, 11, right: true);
  }

  void _text(Canvas c, String t, Offset at, Color col, double size, {bool right = false}) {
    final tp = TextPainter(text: TextSpan(text: t, style: TextStyle(color: col, fontSize: size)), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, right ? at.translate(-tp.width, 0) : at);
  }

  @override
  bool shouldRepaint(_P o) => o.pts != pts || o.p != p;
}
