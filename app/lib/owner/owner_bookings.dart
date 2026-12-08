import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../motion.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

const cancelReasons = [
  'Ремонт площадки',
  'Плохая погода',
  'Техническая причина',
  'Другое',
];

void askOwnerCancel(BuildContext context, Booking b) {
  var reason = cancelReasons.first;
  showSheet(context, (sheetCtx) {
    return StatefulBuilder(
      builder: (_, setS) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Бронь жокко чыгарылсынбы?'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 10),
          Text(
            '${b.userName} · ${b.venueName}, ${fmtDate(b.day)}, '
            '${hh(b.hours.first)}–${hh(b.hours.last + 1)}. ${tr('Кардар себеби менен билдирме алат.')}',
            style: ts(14, c: AppColors.ink2, h: 1.6),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in cancelReasons)
                PickChip(tr(r),
                    on: reason == r,
                    gradient: sportMeta['Баскетбол']!.g,
                    onTap: () => setS(() => reason = r)),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () async {
              Navigator.pop(sheetCtx);
              final err = await store.cancelByOwner(b, reason);
              if (!context.mounted) return;
              toast(context, err ?? tr('Бронь жокко чыгарылды, кардарга билдирилди'));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFF8A8F), Color(0xFFEF4D55)]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x80EF4D55),
                      blurRadius: 24,
                      offset: Offset(0, 14),
                      spreadRadius: -10)
                ],
              ),
              child: Text(tr('Ооба, жокко чыгаруу'),
                  textAlign: TextAlign.center,
                  style: ts(16, w: FontWeight.w700, c: Colors.white)),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Калтыруу'), style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
          ),
        ],
      ),
    );
  });
}

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key});

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  bool upcoming = true;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final all = store.ownerBookings;
        final upCount = all.where((b) => b.upcoming).length;
        final items = all.where((b) => b.upcoming == upcoming).toList()
          ..sort((a, b) => upcoming
              ? a.start.compareTo(b.start)
              : b.start.compareTo(a.start));
        return ListView(
          padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
          children: [
            Text(tr('Брондор'), style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.soft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  _tab('${tr('Алдыдагылар')}${upCount > 0 ? ' · $upCount' : ''}', true),
                  _tab(tr('Тарых'), false),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (items.isEmpty)
              Empty(
                icon: Icons.receipt_long_outlined,
                text: upcoming ? tr('Алдыдагы брондор жок') : tr('Тарых бош'),
              )
            else
              for (final (i, b) in items.indexed) ...[
                FadeSlideIn(index: i, child: _card(b)),
                const SizedBox(height: 14),
              ],
          ],
        );
      },
    );
  }

  Widget _tab(String text, bool value) {
    final on = upcoming == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => upcoming = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: on ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: on
                ? const [
                    BoxShadow(
                        color: Color(0x141D1F2B),
                        blurRadius: 12,
                        offset: Offset(0, 4))
                  ]
                : null,
          ),
          child: Center(
            child: Text(text,
                style: ts(14, w: FontWeight.w700,
                    c: on ? AppColors.ink : AppColors.ink2)),
          ),
        ),
      ),
    );
  }

  Widget _card(Booking b) {
    final m = sportMeta[b.sport]!;
    final n = b.hours.length;
    final up = b.upcoming;
    final cancelled = b.status == 'cancelled';
    final label = cancelled
        ? (b.cancelledBy == 'owner' ? tr('Сиз жокко чыгардыңыз') : tr('Кардар жокко чыгарды'))
        : up
            ? tr('Активдүү')
            : tr('Аякталды');
    final accent = readable(m.color, m.light, min: 3);
    return OutCard(
      padding: const EdgeInsets.all(Sp.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: up ? m.light : AppColors.soft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(b.userName.characters.first.toUpperCase(),
                      style: ts(17, w: FontWeight.w800, c: up ? accent : AppColors.ink2)),
                ),
              ),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ts(16, w: FontWeight.w700,
                            c: up ? AppColors.ink : AppColors.ink2)),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: b.userEmail));
                        toast(context, tr('Email көчүрүлдү'));
                      },
                      child: Text(b.userEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(13, c: AppColors.ink2)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Sp.s),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: 5),
                decoration: BoxDecoration(
                  color: up
                      ? AppColors.successBg
                      : cancelled
                          ? AppColors.dangerBg
                          : AppColors.soft,
                  borderRadius: BorderRadius.circular(Rd.pill),
                ),
                child: Text(label,
                    style: ts(12, w: FontWeight.w700,
                        c: up
                            ? AppColors.success
                            : cancelled
                                ? AppColors.danger
                                : AppColors.ink2)),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Sp.m),
            child: Divider(height: 1, color: AppColors.line),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fmtDate(b.day), style: ts(15, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${hh(b.hours.first)}–${hh(b.hours.last + 1)} · $n ${hoursWord(n)}',
                        style: ts(13, c: AppColors.ink2)),
                  ],
                ),
              ),
              Text(money(b.price), style: ts(17, w: FontWeight.w800, ls: -0.3)),
            ],
          ),
          const SizedBox(height: Sp.m),
          Row(
            children: [
              Icon(m.icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text('${b.venueName} · ${b.code}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(13, c: AppColors.ink2)),
              ),
              if (up)
                GestureDetector(
                  onTap: () => askOwnerCancel(context, b),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.l, vertical: Sp.s),
                    decoration: BoxDecoration(
                      color: AppColors.dangerBg,
                      borderRadius: BorderRadius.circular(Rd.pill),
                    ),
                    child: Text(tr('Жокко чыгаруу'),
                        style: ts(13, w: FontWeight.w700, c: AppColors.danger)),
                  ),
                ),
            ],
          ),
          if (cancelled && b.reason != null) ...[
            const SizedBox(height: Sp.s),
            Text('${tr('Себеби: ')}${tr(b.reason!)}', style: ts(12, c: AppColors.ink2)),
          ],
        ],
      ),
    );
  }
}
