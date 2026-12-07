import 'package:flutter/material.dart';

import '../l10n.dart';
import '../links.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Экран после брони: «билет» с кодом и действия (календарь, маршрут, звонок).
class DoneScreen extends StatelessWidget {
  final Booking booking;
  final Venue venue;
  const DoneScreen({super.key, required this.booking, required this.venue});

  Future<void> _go(BuildContext context, Uri uri) async {
    final ok = await openUrl(uri);
    if (!ok && context.mounted) toast(context, tr('Не удалось открыть'));
  }

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[venue.sport]!;
    final n = booking.hours.length;
    final accent = readable(m.color, m.light, min: 3);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Sp.l, Sp.xl, Sp.l, Sp.l),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1),
                      duration: const Duration(milliseconds: 550),
                      curve: Curves.elasticOut,
                      builder: (_, s, child) => Transform.scale(scale: s, child: child),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(gradient: m.g, shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded, size: 40, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: Sp.l),
                    Text(tr('Забронировано'), style: ts(28, w: FontWeight.w800, ls: -0.8)),
                    const SizedBox(height: Sp.xl),
                    _ticket(m, accent, n),
                    const SizedBox(height: Sp.l),
                    Row(
                      children: [
                        _action(Icons.event_rounded, tr('Добавить в календарь'), accent, m.light,
                            () => _go(
                                context,
                                calendarUri(
                                  title: '${venue.name} · ${venue.sport}',
                                  start: booking.start,
                                  end: booking.end,
                                  location: venue.addr,
                                  details: '${tr('Код брони')}: ${booking.code}',
                                ))),
                        const SizedBox(width: Sp.s),
                        _action(Icons.directions_rounded, tr('Маршрут'), accent, m.light,
                            () => _go(context, mapsUri(venue.addr))),
                        if (venue.phone.isNotEmpty) ...[
                          const SizedBox(width: Sp.s),
                          _action(Icons.call_rounded, tr('Позвонить'), accent, m.light,
                              () => _go(context, Uri(scheme: 'tel', path: venue.phone))),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.l, Sp.s, Sp.l, Sp.l),
              child: Column(
                children: [
                  GradBtn(
                    text: tr('Мои брони'),
                    gradient: m.g,
                    glow: m.glow,
                    onTap: () {
                      store.tab.value = 2;
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                  ),
                  const SizedBox(height: Sp.m),
                  SoftBtn(
                    text: tr('На главную'),
                    onTap: () {
                      store.tab.value = 0;
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ticket(SportMeta m, Color accent, int n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(Rd.xl),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Sp.l),
            child: Row(
              children: [
                IconTile(m, size: 48),
                const SizedBox(width: Sp.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(venue.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(18, w: FontWeight.w800, ls: -0.3)),
                      const SizedBox(height: 2),
                      Text(venue.addr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: ts(13, c: AppColors.ink2, h: 1.35)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const _Dashes(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.l, vertical: Sp.l),
            child: Row(
              children: [
                _cell(tr('Дата'), fmtDate(booking.day)),
                _cell(tr('Время'), '${hh(booking.hours.first)}–${hh(booking.hours.last + 1)}'),
                _cell(tr('Продолжительность'), '$n ${hoursWord(n)}'),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(Sp.l, 0, Sp.l, Sp.l),
            padding: const EdgeInsets.symmetric(vertical: Sp.l),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(Rd.l),
            ),
            child: Column(
              children: [
                Text(tr('Код брони'), style: ts(12, c: AppColors.ink2)),
                const SizedBox(height: Sp.xs),
                Text(booking.code,
                    style: ts(30, w: FontWeight.w800, ls: 1.5)),
                const SizedBox(height: Sp.xs),
                Text('${tr('Сумма')}: ${money(booking.price)}',
                    style: ts(14, w: FontWeight.w600, c: accent)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(12, c: AppColors.ink2)),
            const SizedBox(height: 2),
            Text(value, style: ts(15, w: FontWeight.w700, h: 1.3)),
          ],
        ),
      );

  Widget _action(IconData icon, String text, Color accent, Color bg, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: Sp.m, horizontal: Sp.xs),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Rd.l)),
          child: Column(
            children: [
              Icon(icon, size: 24, color: accent),
              const SizedBox(height: Sp.xs),
              Text(text,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: ts(12, w: FontWeight.w700, c: accent, h: 1.25)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Пунктирная линия-разделитель билета.
class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final count = (c.maxWidth / 10).floor();
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < count; i++)
            Container(width: 5, height: 1.5, color: AppColors.line),
        ],
      );
    });
  }
}
