import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'owner_bookings.dart';

class OwnerScheduleScreen extends StatefulWidget {
  const OwnerScheduleScreen({super.key});

  @override
  State<OwnerScheduleScreen> createState() => _OwnerScheduleScreenState();
}

class _OwnerScheduleScreenState extends State<OwnerScheduleScreen> {
  int? venueId;
  int day = 0;

  void showBooking(Booking b) {
    final m = sportMeta[b.sport]!;
    showSheet(context, (sheetCtx) {
      final n = b.hours.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${tr('Бронь')} ${b.code}', style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 8),
          KV(tr('Клиент'), b.userName),
          KV('Email', b.userEmail),
          KV(tr('Время'),
              '${hh(b.hours.first)}–${hh(b.hours.last + 1)} · $n ${hoursWord(n)}'),
          KV(tr('Сумма'), money(b.price), last: true),
          const SizedBox(height: 16),
          GradBtn(
            text: tr('Отменить бронь'),
            gradient: const LinearGradient(
                colors: [Color(0xFFFF8A8F), Color(0xFFEF4D55)]),
            glow: const Color(0x80EF4D55),
            onTap: () {
              Navigator.pop(sheetCtx);
              askOwnerCancel(context, b);
            },
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Закрыть'),
                style: ts(14, w: FontWeight.w600, c: m.color)),
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = store.ownerVenues;
        if (list.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
            children: [
              Text(tr('Расписание'), style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15)),
              Empty(
                icon: Icons.event_busy_outlined,
                text: tr('Сначала добавьте площадку'),
              ),
            ],
          );
        }
        final v = list.firstWhere((x) => x.id == venueId, orElse: () => list.first);
        final m = sportMeta[v.sport]!;
        store.ensureSlots(v.id, day);
        final loaded = store.hasSlots(v.id, day);
        var booked = 0, blocked = 0, free = 0;
        for (final h in v.hours) {
          switch (store.slotState(v.id, day, h)) {
            case SlotState.booked:
              booked++;
            case SlotState.blocked:
              blocked++;
            case SlotState.free:
              free++;
            case SlotState.past:
              break;
          }
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
          children: [
            Text(tr('Расписание'), style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15)),
            const SizedBox(height: 18),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => PickChip(list[i].name,
                    on: list[i].id == v.id,
                    gradient: sportMeta[list[i].sport]!.g,
                    onTap: () => setState(() => venueId = list[i].id)),
              ),
            ),
            const SizedBox(height: 18),
            _dates(m),
            Row(
              children: [
                _stat(tr('Занято'), '$booked', m.color),
                const SizedBox(width: 10),
                _stat(tr('Закрыто'), '$blocked', AppColors.ink2),
                const SizedBox(width: 10),
                _stat(tr('Свободно'), '$free', AppColors.success),
              ],
            ),
            const SizedBox(height: 22),
            if (!v.active)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.soft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(tr('Площадка скрыта от игроков. Включите её на вкладке «Площадки».'),
                    style: ts(13, c: AppColors.ink2)),
              ),
            if (!loaded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(
                      color: AppColors.pri, strokeWidth: 3),
                ),
              )
            else
              LayoutBuilder(builder: (context, c) {
                final w = (c.maxWidth - 30) / 4;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final h in v.hours) _slot(v, h, w, m),
                  ],
                );
              }),
            const SizedBox(height: 18),
            Text(tr('Нажмите на свободный час, чтобы закрыть его (ремонт, личная игра). Нажмите на занятый, чтобы увидеть бронь.'),
                style: ts(12, c: AppColors.ink2, h: 1.5)),
          ],
        );
      },
    );
  }

  Widget _stat(String label, String value, Color c) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: ts(12, c: AppColors.ink2)),
              Text(value, style: ts(22, w: FontWeight.w800, c: c, ls: -0.5)),
            ],
          ),
        ),
      );

  Widget _dates(SportMeta m) => SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.only(top: 8),
          itemCount: 14,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (_, i) {
            final d = dayAt(i);
            final on = i == day;
            return GestureDetector(
              onTap: () => setState(() => day = i),
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: 58,
                  height: on ? 92 : 70,
                  decoration: BoxDecoration(
                    gradient: on ? m.g : null,
                    color: on ? null : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: on ? null : Border.all(color: AppColors.line),
                    boxShadow: on
                        ? [
                            BoxShadow(
                                color: m.glow,
                                blurRadius: 26,
                                offset: const Offset(0, 14),
                                spreadRadius: -8)
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${d.day}',
                          style: ts(19, w: FontWeight.w700,
                              c: on ? Colors.white : AppColors.ink)),
                      Text(i == 0 ? tr('Сег') : weekdayName(d.weekday, weekdays),
                          style: ts(12, w: FontWeight.w600,
                              c: on ? Colors.white.withValues(alpha: 0.85) : AppColors.ink2)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _slot(Venue v, int h, double w, SportMeta m) {
    final info = store.slotInfo(v.id, day, h);
    final st = info?.state ?? SlotState.past;
    final clientName = info?.userName ?? tr('Занято');
    Color bg;
    Color fg;
    Widget? sub;
    switch (st) {
      case SlotState.free:
        bg = Colors.white;
        fg = AppColors.ink;
      case SlotState.booked:
        bg = m.light;
        fg = m.color;
        sub = Text(clientName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(10, w: FontWeight.w600, c: m.color));
      case SlotState.blocked:
        bg = AppColors.soft;
        fg = AppColors.ink2;
        sub = const Icon(Icons.lock_rounded, size: 12, color: AppColors.ink2);
      case SlotState.past:
        bg = AppColors.soft;
        fg = AppColors.ink3;
    }
    return GestureDetector(
      onTap: switch (st) {
        SlotState.free || SlotState.blocked => () async {
            final err = await store.toggleBlock(v, day, h);
            if (!mounted) return;
            toast(context,
                err ?? (st == SlotState.free ? tr('Час закрыт для броней') : tr('Час снова открыт')));
          },
        SlotState.booked => () {
            final b = store.bookingById(info?.bookingId);
            if (b == null) {
              toast(context, tr('Потяните вниз на вкладке «Брони», чтобы обновить данные'));
              return;
            }
            showBooking(b);
          },
        SlotState.past => null,
      },
      child: Container(
        width: w,
        height: 62,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: st == SlotState.free ? Border.all(color: AppColors.line) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(hh(h),
                style: ts(14, w: FontWeight.w700, c: fg).copyWith(
                    decoration:
                        st == SlotState.past ? TextDecoration.lineThrough : null)),
            if (sub != null) ...[const SizedBox(height: 2), sub],
          ],
        ),
      ),
    );
  }
}
