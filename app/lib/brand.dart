import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'models.dart';
import 'theme.dart';

/// Знак SportSlot: мяч на фиолетовой плитке. Рисуется кодом, поэтому одинаково чёткий на любом размере.
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MarkPainter()),
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final tile = RRect.fromRectAndRadius(
        Offset.zero & size, Radius.circular(s * 0.27));
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B85FF), Color(0xFF5850F0)],
        ).createShader(Offset.zero & size),
    );

    final c = Offset(s / 2, s / 2);
    final r = s * 0.30;
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawCircle(c, r, line);

    final pr = r * 0.40;
    final pent = Path();
    final spokes = Path();
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * math.pi / 5;
      final p = Offset(c.dx + pr * math.sin(a), c.dy - pr * math.cos(a));
      final q = Offset(c.dx + r * math.sin(a), c.dy - r * math.cos(a));
      i == 0 ? pent.moveTo(p.dx, p.dy) : pent.lineTo(p.dx, p.dy);
      spokes
        ..moveTo(p.dx, p.dy)
        ..lineTo(q.dx, q.dy);
    }
    pent.close();
    canvas.drawPath(pent, Paint()..color = Colors.white);
    canvas.drawPath(spokes, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Название «SportSlot»: Sport тёмным, Slot фирменным цветом.
class BrandWordmark extends StatelessWidget {
  final double size;
  const BrandWordmark({super.key, this.size = 26});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Sport', style: ts(size, w: FontWeight.w800, ls: -size * 0.03)),
          TextSpan(
              text: 'Slot',
              style: ts(size, w: FontWeight.w800, ls: -size * 0.03, c: AppColors.pri)),
        ],
      ),
    );
  }
}

/// Шапка экранов входа: знак, название, слоган и четыре вида спорта.
class BrandHeader extends StatelessWidget {
  final bool compact;
  const BrandHeader({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            BrandMark(size: compact ? 44 : 56),
            const SizedBox(width: Sp.m),
            BrandWordmark(size: compact ? 24 : 30),
          ],
        ),
        if (!compact) ...[
          const SizedBox(height: Sp.m),
          Text(tr('Спорт аянтчалары бир жерде'),
              style: ts(15, c: AppColors.ink2, h: 1.4)),
          const SizedBox(height: Sp.l),
          Row(
            children: [
              for (final name in sports) ...[
                _SportDot(sportMeta[name]!),
                const SizedBox(width: Sp.s),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _SportDot extends StatelessWidget {
  final SportMeta m;
  const _SportDot(this.m);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: m.light, shape: BoxShape.circle),
      child: Icon(m.icon, size: 22, color: readable(m.color, m.light, min: 3)),
    );
  }
}
