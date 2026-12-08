import 'package:flutter/material.dart';

import '../l10n.dart';
import '../motion.dart';
import '../models.dart';
import '../screens/chats.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'venue_form.dart';

class OwnerVenuesScreen extends StatelessWidget {
  const OwnerVenuesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = store.ownerVenues;
        final s = store.ownerStats;
        final stats = [
          (tr('Аянтча'), s == null ? '—' : '${s.venuesActive}/${s.venuesTotal}', ''),
          (tr('Бүгүн'), s == null ? '—' : '${s.today}', ''),
          (
            tr('7 күндө'),
            s == null ? '—' : money(s.weekRevenue).replaceAll(' сом', ''),
            s == null ? '' : tr('сом')
          ),
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(tr('Менин аянтчаларым'),
                            maxLines: 1,
                            softWrap: false,
                            style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Sp.m),
                const ChatButton(),
                const SizedBox(width: Sp.s),
                Semantics(
                  button: true,
                  label: tr('Аянтча кошуу'),
                  child: GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const VenueFormScreen())),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: sportMeta['Футбол']!.g,
                        borderRadius: BorderRadius.circular(Rd.l),
                      ),
                      child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
                    ),
                  ),
                ),
              ],
            ),
            if (store.loading && list.isEmpty) ...[
              // Пока данные не пришли, показываем «скелет», а не приглашение добавить площадку.
              const SizedBox(height: Sp.l),
              const Skeleton(height: 96, radius: Rd.l),
              const SizedBox(height: Sp.xl),
              const VenueCardSkeleton(),
              const SizedBox(height: Sp.xl),
              const VenueCardSkeleton(),
            ] else ...[
              if (list.isNotEmpty) ...[
                const SizedBox(height: Sp.l),
                _statsBar(stats),
                const SizedBox(height: Sp.xl),
                const _TodaySection(),
              ],
              const SizedBox(height: Sp.xl),
              if (list.isEmpty)
                _Onboarding(
                  onAdd: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const VenueFormScreen())),
                )
              else ...[
                Sec(tr('Бардык аянтчалар')),
                const SizedBox(height: Sp.m),
                for (final (i, v) in list.indexed) ...[
                  FadeSlideIn(index: i, child: _OwnerVenueCard(v)),
                  const SizedBox(height: Sp.xl),
                ],
              ],
            ],
          ],
        );
      },
    );
  }

  /// Три числа в одной спокойной плашке: площадки, брони сегодня, доход за 7 дней.
  Widget _statsBar(List<(String, String, String)> stats) => Container(
        padding: const EdgeInsets.symmetric(vertical: Sp.l, horizontal: Sp.s),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(Rd.l),
        ),
        child: Row(
          children: [
            for (var i = 0; i < stats.length; i++) ...[
              if (i > 0) Container(width: 1, height: 36, color: AppColors.line),
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(stats[i].$2,
                              style: ts(24, w: FontWeight.w800, ls: -0.6)),
                          if (stats[i].$3.isNotEmpty) ...[
                            const SizedBox(width: Sp.xs),
                            Text(stats[i].$3, style: ts(13, c: AppColors.ink2)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: Sp.xs),
                    Text(stats[i].$1, style: ts(12, c: AppColors.ink2)),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
}

/// «Сегодня»: ближайшая бронь и остальные брони дня.
class _TodaySection extends StatelessWidget {
  const _TodaySection();

  String _relative(Booking b, DateTime now) {
    if (!b.start.isAfter(now)) return tr('Азыр болууда');
    final min = b.start.difference(now).inMinutes;
    if (min < 60) return trf('{n} мүн кийин', {'n': min < 1 ? 1 : min});
    return trf('{n} саат кийин', {'n': (min / 60).round()});
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayKey = dkOf(dayAt(0));
    final todays = store.ownerBookings
        .where((b) => b.status == 'active' && b.dk == todayKey)
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final upcoming = todays.where((b) => b.end.isAfter(now)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Sec(tr('Бүгүн'),
            action: tr('Жадыбал'),
            actionColor: AppColors.pri,
            onAction: () => store.tab.value = 1),
        const SizedBox(height: Sp.m),
        if (upcoming.isEmpty)
          _quiet(todays.isEmpty ? tr('Бүгүн брондор жок') : tr('Бүгүн башка брондор жок'))
        else ...[
          _next(upcoming.first, now),
          for (final b in upcoming.skip(1).take(2)) _row(b),
        ],
      ],
    );
  }

  Widget _quiet(String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Sp.l),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(Rd.l),
        ),
        child: Row(
          children: [
            const Icon(Icons.event_available_rounded, color: AppColors.ink2, size: 22),
            const SizedBox(width: Sp.m),
            Expanded(child: Text(text, style: ts(14, w: FontWeight.w600, c: AppColors.ink2))),
          ],
        ),
      );

  Widget _next(Booking b, DateTime now) {
    final m = sportMeta[b.sport]!;
    final n = b.hours.length;
    final live = !b.start.isAfter(now);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Sp.l),
      decoration: BoxDecoration(color: m.light, borderRadius: BorderRadius.circular(Rd.l)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: live ? AppColors.success : readable(m.color, m.light, min: 3),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(_relative(b, now),
                        style: ts(12, w: FontWeight.w700, c: readable(m.color, m.light))),
                  ],
                ),
                const SizedBox(height: Sp.xs),
                Text('${hh(b.hours.first)}–${hh(b.hours.last + 1)}',
                    style: ts(26, w: FontWeight.w800, ls: -0.6)),
                const SizedBox(height: Sp.xs),
                Text('${b.userName} · ${b.venueName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(14, c: AppColors.ink2)),
              ],
            ),
          ),
          const SizedBox(width: Sp.m),
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Center(
              child: Text('$n ${hoursWord(n)}',
                  textAlign: TextAlign.center,
                  style: ts(11, w: FontWeight.w700, c: readable(m.color, Colors.white), h: 1.1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(Booking b) => Padding(
        padding: const EdgeInsets.only(top: Sp.m),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              child: Text('${hh(b.hours.first)}–${hh(b.hours.last + 1)}',
                  style: ts(14, w: FontWeight.w700)),
            ),
            Expanded(
              child: Text('${b.userName} · ${b.venueName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(14, c: AppColors.ink2)),
            ),
          ],
        ),
      );
}

class _Onboarding extends StatelessWidget {
  final VoidCallback onAdd;
  const _Onboarding({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final m = sportMeta['Футбол']!;
    final steps = [
      (tr('Аянтча кошуңуз'), tr('Аталышы, дареги, саатына баасы'), 'Футбол', Icons.add_business_rounded),
      (tr('Жадыбалды тууралаңыз'), tr('Иш сааттары жана жабык убакыттар'), 'Теннис', Icons.event_available_rounded),
      (tr('Брондорду кабыл алыңыз'), tr('Оюнчулар брондойт, сиз башкарасыз'), 'Волейбол', Icons.receipt_long_rounded),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: m.g,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: m.glow,
                blurRadius: 36,
                offset: const Offset(0, 20),
                spreadRadius: -12,
              ),
            ],
          ),
          child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  right: -26,
                  bottom: -34,
                  child: Icon(Icons.storefront_rounded,
                      size: 150, color: Colors.white.withValues(alpha: 0.16)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 40),
                      child: Text(tr('Брондорду кабыл ала баштаңыз'),
                          style: ts(26, w: FontWeight.w800, c: Colors.white, ls: -0.7, h: 1.15)),
                    ),
                    const SizedBox(height: 8),
                    Text(tr('Биринчи аянтчаңызды кошуңуз, оюнчулар аны брондой алышат.'),
                        style: ts(13, c: Colors.white.withValues(alpha: 0.9), h: 1.5)),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded, size: 20, color: m.color),
                            const SizedBox(width: 6),
                            Text(tr('Аянтча кошуу'),
                                style: ts(14, w: FontWeight.w800, c: m.color)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ),
        const SizedBox(height: 26),
        Sec(tr('Бул кантип иштейт')),
        const SizedBox(height: 14),
        for (var i = 0; i < steps.length; i++) ...[
          _step(i + 1, steps[i]),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _step(int n, (String, String, String, IconData) s) {
    final m = sportMeta[s.$3]!;
    return OutCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: m.light,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(s.$4, color: m.color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.$1, style: ts(15, w: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(s.$2, style: ts(13, c: AppColors.ink2)),
              ],
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(gradient: m.g, shape: BoxShape.circle),
            child: Center(
              child: Text('$n', style: ts(13, w: FontWeight.w800, c: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerVenueCard extends StatelessWidget {
  final Venue v;
  const _OwnerVenueCard(this.v);

  Widget _fact(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.ink2),
          const SizedBox(width: Sp.xs),
          Text(text, style: ts(13, c: AppColors.ink2)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final ahead = store.bookings.where((b) => b.venueId == v.id && b.upcoming).length;
    return Opacity(
      opacity: v.active ? 1 : 0.65,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => VenueFormScreen(venue: v))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                VenueImage(url: v.photoUrl, sport: v.sport, height: 132),
                Positioned(
                  top: Sp.m,
                  left: Sp.m,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(Rd.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: v.active ? AppColors.success : AppColors.ink3,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(v.active ? tr('Көрүнөт') : tr('Жашырылган'),
                            style: ts(12, w: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: Sp.m,
                  bottom: Sp.m,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(Rd.pill),
                    ),
                    child: Text('${v.price} ${tr('сом/саат')}',
                        style: ts(13, w: FontWeight.w600, c: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sp.m),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(17, w: FontWeight.w700, ls: -0.2)),
                      const SizedBox(height: Sp.xs),
                      Text(v.addr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(13, c: AppColors.ink2)),
                    ],
                  ),
                ),
                Switch(
                  value: v.active,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.pri,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.ink3,
                  trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
                  onChanged: (on) async {
                    final err = await store.setVenueActive(v, on);
                    if (!context.mounted) return;
                    toast(context,
                        err ?? (on ? tr('Аянтча оюнчуларга көрүнөт') : tr('Аянтча жашырылган')));
                  },
                ),
              ],
            ),
            const SizedBox(height: Sp.s),
            Wrap(
              spacing: Sp.l,
              runSpacing: Sp.s,
              children: [
                _fact(Icons.schedule_rounded, '${hh(v.open)}–${hh(v.close)}'),
                _fact(Icons.event_available_rounded, trf('Брондор: {n}', {'n': ahead})),
                _fact(Icons.star_rounded, v.rate == 0 ? tr('Жаңы') : '${v.rate}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
