import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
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
        final active = list.where((v) => v.active).length;
        final stats = [
          (tr('Площадок'), '$active/${list.length}', sportMeta['Футбол']!),
          (tr('Сегодня'), '${store.ownerTodayCount}', sportMeta['Теннис']!),
          (tr('За 7 дней'), money(store.ownerWeekRevenue).replaceAll(' сом', ''),
              sportMeta['Волейбол']!),
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(tr('Мои площадки'),
                          style: ts(32, w: FontWeight.w800, ls: -0.8, h: 1.0)),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const VenueFormScreen())),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: sportMeta['Футбол']!.g,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                            color: sportMeta['Футбол']!.glow,
                            blurRadius: 22,
                            offset: const Offset(0, 12),
                            spreadRadius: -6)
                      ],
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
                  ),
                ),
              ],
            ),
            if (list.isNotEmpty) ...[
              const SizedBox(height: 22),
              Row(
                children: [
                  for (var i = 0; i < stats.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _stat(stats[i].$1, stats[i].$2, stats[i].$3)),
                  ],
                ],
              ),
            ],
            const SizedBox(height: 26),
            if (list.isEmpty)
              _Onboarding(
                onAdd: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const VenueFormScreen())),
              )
            else ...[
              Sec(tr('Все площадки')),
              const SizedBox(height: 16),
              for (final v in list) ...[
                _OwnerVenueCard(v),
                const SizedBox(height: 14),
              ],
            ],
          ],
        );
      },
    );
  }

  Widget _stat(String label, String value, SportMeta m) => Container(
        padding: const EdgeInsets.all(14),
        height: 92,
        decoration: BoxDecoration(
          gradient: m.g,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: m.glow,
                blurRadius: 24,
                offset: const Offset(0, 14),
                spreadRadius: -10)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: ts(12, c: Colors.white.withValues(alpha: 0.9))),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: ts(26, w: FontWeight.w800, c: Colors.white, ls: -0.6)),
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
      (tr('Добавьте площадку'), tr('Название, адрес, цена за час'), 'Футбол', Icons.add_business_rounded),
      (tr('Настройте расписание'), tr('Рабочие часы и закрытые слоты'), 'Теннис', Icons.event_available_rounded),
      (tr('Принимайте брони'), tr('Игроки бронируют, вы управляете'), 'Волейбол', Icons.receipt_long_rounded),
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
                      child: Text(tr('Начните принимать брони'),
                          style: ts(26, w: FontWeight.w800, c: Colors.white, ls: -0.7, h: 1.15)),
                    ),
                    const SizedBox(height: 8),
                    Text(tr('Добавьте первую площадку, и игроки смогут её забронировать.'),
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
                            Text(tr('Добавить площадку'),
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
        Sec(tr('Как это работает')),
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

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[v.sport]!;
    final ahead = store.bookings
        .where((b) => b.venueId == v.id && b.upcoming)
        .length;
    return Opacity(
      opacity: v.active ? 1 : 0.6,
      child: OutCard(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => VenueFormScreen(venue: v))),
        child: Column(
          children: [
            Row(
              children: [
                if (v.photoUrl != null)
                  VenueImage(url: v.photoUrl!, height: 54, width: 54, radius: 18)
                else
                  IconTile(m),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.name, style: ts(16, w: FontWeight.w700)),
                      const SizedBox(height: 3),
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
                  activeTrackColor: m.color,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.ink3,
                  trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
                  onChanged: (on) async {
                    final err = await store.setVenueActive(v, on);
                    if (!context.mounted) return;
                    toast(context,
                        err ?? (on ? tr('Площадка видна игрокам') : tr('Площадка скрыта')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Tag('${v.price} ${tr('сом/ч')}', color: m.color, light: m.light),
                  Tag('${hh(v.open)}–${hh(v.close)}', color: m.color, light: m.light),
                  Tag(trf('Броней впереди: {n}', {'n': ahead}), color: m.color, light: m.light),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
