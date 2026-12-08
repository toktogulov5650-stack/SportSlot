import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Иллюстрация вида спорта: разметка поля или корта и мяч. Показывается на карточках площадок,
/// пока нет фото или пока оно загружается. Рисуется кодом, поэтому чёткая на любом размере.
class SportArt extends StatelessWidget {
  final String sport;
  final double? height;
  final BorderRadius borderRadius;
  const SportArt({
    super.key,
    required this.sport,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(Rd.l)),
  });

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[sport] ?? sportMeta['Футбол']!;
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _ArtPainter(sport, m)),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  final String sport;
  final SportMeta m;
  _ArtPainter(this.sport, this.m);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = m.light);

    // мягкие круги на фоне, чтобы заливка не была плоской
    canvas.drawCircle(Offset(w * 0.86, h * 0.12), h * 0.75,
        Paint()..color = m.color.withValues(alpha: 0.07));
    canvas.drawCircle(Offset(w * 0.06, h * 1.0), h * 0.55,
        Paint()..color = m.color.withValues(alpha: 0.06));

    final ink = readable(m.color, m.light, min: 3);
    final line = Paint()
      ..color = m.color.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, h * 0.012)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (sport) {
      case 'Теннис':
        _tennis(canvas, w, h, line, ink);
      case 'Волейбол':
        _volley(canvas, w, h, line, ink);
      case 'Баскетбол':
        _basket(canvas, w, h, line, ink);
      case 'Бильярд':
        _billiards(canvas, w, h, line, ink);
      default:
        _football(canvas, w, h, line, ink);
    }
  }

  // ---------------------------------------------------------------- поля и корты

  void _football(Canvas c, double w, double h, Paint line, Color ink) {
    final r = Rect.fromLTRB(w * 0.06, h * 0.12, w * 0.94, h * 0.88);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(Rd.s)), line);
    c.drawLine(Offset(w / 2, r.top), Offset(w / 2, r.bottom), line);
    c.drawCircle(Offset(w / 2, h / 2), h * 0.2, line);
    for (final left in [true, false]) {
      final x = left ? r.left : r.right;
      final dir = left ? 1.0 : -1.0;
      c.drawRect(
          Rect.fromLTRB(math.min(x, x + dir * w * 0.14), h * 0.28, math.max(x, x + dir * w * 0.14), h * 0.72),
          line);
      c.drawRect(
          Rect.fromLTRB(math.min(x, x + dir * w * 0.05), h * 0.42, math.max(x, x + dir * w * 0.05), h * 0.58),
          line);
    }
    _ball(c, Offset(w * 0.5, h * 0.5), h * 0.17, ink, _Seam.soccer);
  }

  void _tennis(Canvas c, double w, double h, Paint line, Color ink) {
    final r = Rect.fromLTRB(w * 0.1, h * 0.12, w * 0.9, h * 0.88);
    c.drawRect(r, line);
    // боковые линии одиночной игры
    c.drawLine(Offset(r.left, h * 0.26), Offset(r.right, h * 0.26), line);
    c.drawLine(Offset(r.left, h * 0.74), Offset(r.right, h * 0.74), line);
    // сетка
    final net = Paint()
      ..color = m.color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = line.strokeWidth * 1.8
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(w / 2, r.top - h * 0.04), Offset(w / 2, r.bottom + h * 0.04), net);
    // линии подачи
    final sl = w * 0.2;
    c.drawLine(Offset(w / 2 - sl, h * 0.26), Offset(w / 2 - sl, h * 0.74), line);
    c.drawLine(Offset(w / 2 + sl, h * 0.26), Offset(w / 2 + sl, h * 0.74), line);
    c.drawLine(Offset(w / 2 - sl, h / 2), Offset(w / 2 + sl, h / 2), line);
    _ball(c, Offset(w * 0.5 + sl * 1.35, h * 0.34), h * 0.12, ink, _Seam.tennis);
  }

  void _volley(Canvas c, double w, double h, Paint line, Color ink) {
    final r = Rect.fromLTRB(w * 0.1, h * 0.12, w * 0.9, h * 0.88);
    c.drawRect(r, line);
    // сетка: тонкая штриховка вдоль центральной линии
    final mesh = Paint()
      ..color = m.color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = line.strokeWidth * 0.7;
    final nx = w / 2;
    for (var i = 0; i < 9; i++) {
      final y = r.top - h * 0.04 + (r.height + h * 0.08) * i / 8;
      c.drawLine(Offset(nx - w * 0.012, y), Offset(nx + w * 0.012, y), mesh);
    }
    final net = Paint()
      ..color = m.color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = line.strokeWidth * 1.8
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(nx, r.top - h * 0.04), Offset(nx, r.bottom + h * 0.04), net);
    c.drawCircle(Offset(nx, r.top - h * 0.04), h * 0.02, Paint()..color = m.color.withValues(alpha: 0.7));
    c.drawCircle(Offset(nx, r.bottom + h * 0.04), h * 0.02, Paint()..color = m.color.withValues(alpha: 0.7));
    // линии атаки
    c.drawLine(Offset(nx - w * 0.17, r.top), Offset(nx - w * 0.17, r.bottom), line);
    c.drawLine(Offset(nx + w * 0.17, r.top), Offset(nx + w * 0.17, r.bottom), line);
    _ball(c, Offset(nx + w * 0.27, h * 0.5), h * 0.16, ink, _Seam.volley);
  }

  void _basket(Canvas c, double w, double h, Paint line, Color ink) {
    final r = Rect.fromLTRB(w * 0.06, h * 0.12, w * 0.94, h * 0.88);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(Rd.s)), line);
    final hoop = Offset(r.right - w * 0.1, h / 2);
    // щит и кольцо
    final board = Paint()
      ..color = m.color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = line.strokeWidth * 2
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(r.right - w * 0.04, h * 0.4), Offset(r.right - w * 0.04, h * 0.6), board);
    c.drawCircle(hoop, h * 0.045, board..strokeWidth = line.strokeWidth * 1.4);
    // «краска» и дуга штрафного
    final keyLeft = r.right - w * 0.3;
    c.drawRect(Rect.fromLTRB(keyLeft, h * 0.34, r.right, h * 0.66), line);
    c.drawArc(Rect.fromCircle(center: Offset(keyLeft, h / 2), radius: h * 0.16), math.pi / 2, math.pi, false, line);
    // трёхочковая дуга
    c.drawArc(Rect.fromCircle(center: hoop, radius: h * 0.4), math.pi * 0.62, math.pi * 0.76, false, line);
    _ball(c, Offset(w * 0.3, h * 0.55), h * 0.16, ink, _Seam.basket);
  }

  void _billiards(Canvas c, double w, double h, Paint line, Color ink) {
    final r = Rect.fromLTRB(w * 0.08, h * 0.14, w * 0.92, h * 0.86);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(Rd.m)), line);
    // лузы: четыре угла и две средние
    final pocket = Paint()..color = m.color.withValues(alpha: 0.5);
    final pr = h * 0.04;
    for (final p in [
      r.topLeft, r.topRight, r.bottomLeft, r.bottomRight,
      Offset(w / 2, r.top), Offset(w / 2, r.bottom),
    ]) {
      c.drawCircle(p, pr, pocket);
    }
    // линия «дома» и точка пирамиды
    c.drawLine(Offset(w * 0.3, r.top + h * 0.04), Offset(w * 0.3, r.bottom - h * 0.04), line);
    final dot = Paint()..color = m.color.withValues(alpha: 0.5);
    c.drawCircle(Offset(w * 0.66, h * 0.5), h * 0.014, dot);
    // шары: пирамида справа и биток слева
    final br = h * 0.07;
    final ox = w * 0.66;
    for (var col = 0; col < 3; col++) {
      for (var row = 0; row <= col; row++) {
        final x = ox + col * br * 1.75;
        final y = h * 0.5 + (row - col / 2) * br * 2.05;
        _ball(c, Offset(x, y), br, ink, _Seam.billiard);
      }
    }
    _ball(c, Offset(w * 0.2, h * 0.5), br, ink, _Seam.billiard);
  }

  // ---------------------------------------------------------------- мячи

  void _ball(Canvas c, Offset o, double r, Color ink, _Seam seam) {
    // тень под мячом
    c.drawOval(Rect.fromCenter(center: o.translate(r * 0.1, r * 1.05), width: r * 1.7, height: r * 0.32),
        Paint()..color = ink.withValues(alpha: 0.16));
    c.drawCircle(o, r, Paint()..color = Colors.white);
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawCircle(o, r, stroke);
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)));
    switch (seam) {
      case _Seam.soccer:
        final pr = r * 0.4;
        final pent = Path();
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5;
          final p = Offset(o.dx + pr * math.sin(a), o.dy - pr * math.cos(a));
          i == 0 ? pent.moveTo(p.dx, p.dy) : pent.lineTo(p.dx, p.dy);
          c.drawLine(p, Offset(o.dx + r * math.sin(a), o.dy - r * math.cos(a)), stroke);
        }
        pent.close();
        c.drawPath(pent, Paint()..color = ink);
      case _Seam.tennis:
        c.drawArc(Rect.fromCircle(center: o.translate(-r * 1.25, 0), radius: r * 1.0), -0.9, 1.8, false, stroke);
        c.drawArc(Rect.fromCircle(center: o.translate(r * 1.25, 0), radius: r * 1.0), math.pi - 0.9, 1.8, false, stroke);
      case _Seam.volley:
        c.drawArc(Rect.fromCircle(center: o.translate(0, -r * 1.2), radius: r * 1.1), 0.5, 2.1, false, stroke);
        c.drawArc(Rect.fromCircle(center: o.translate(-r * 1.1, r * 0.7), radius: r * 1.1), -1.1, 1.5, false, stroke);
        c.drawArc(Rect.fromCircle(center: o.translate(r * 1.1, r * 0.7), radius: r * 1.1), math.pi - 0.4, 1.5, false, stroke);
      case _Seam.billiard:
        c.drawCircle(o, r * 0.42, stroke);
      case _Seam.basket:
        c.drawLine(Offset(o.dx, o.dy - r), Offset(o.dx, o.dy + r), stroke);
        c.drawLine(Offset(o.dx - r, o.dy), Offset(o.dx + r, o.dy), stroke);
        c.drawArc(Rect.fromCircle(center: o.translate(-r * 1.15, 0), radius: r * 0.95), -0.95, 1.9, false, stroke);
        c.drawArc(Rect.fromCircle(center: o.translate(r * 1.15, 0), radius: r * 0.95), math.pi - 0.95, 1.9, false, stroke);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) => old.sport != sport;
}

enum _Seam { soccer, tennis, volley, basket, billiard }
