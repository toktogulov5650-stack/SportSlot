import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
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
          Text(tr('Отменить бронь?'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 10),
          Text(
            '${b.userName} · ${b.venueName}, ${fmtDate(b.day)}, '
            '${hh(b.hours.first)}–${hh(b.hours.last + 1)}. ${tr('Клиент получит уведомление с причиной.')}',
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
              toast(context, err ?? tr('Бронь отменена, клиент уведомлён'));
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
              child: Text(tr('Да, отменить'),
                  textAlign: TextAlign.center,
                  style: ts(16, w: FontWeight.w700, c: Colors.white)),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Оставить'), style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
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
          padding: const EdgeInsets.fromLTRB(22, 40, 22, 24),
          children: [
            Text(tr('Брони'), style: ts(34, w: FontWeight.w800, ls: -1)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.soft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  _tab('${tr('Предстоящие')}${upCount > 0 ? ' · $upCount' : ''}', true),
                  _tab(tr('История'), false),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (items.isEmpty)
              Empty(
                icon: Icons.receipt_long_outlined,
                text: upcoming ? tr('Предстоящих броней нет') : tr('История пуста'),
              )
            else
              for (final b in items) ...[
                _card(b),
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
        ? (b.cancelledBy == 'owner' ? tr('Отменена вами') : tr('Отменил клиент'))
        : up
            ? tr('Активна')
            : tr('Завершена');
    return OutCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: up ? m.g : null,
                  color: up ? null : AppColors.soft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(b.userName.characters.first.toUpperCase(),
                      style: ts(20, w: FontWeight.w800,
                          c: up ? Colors.white : AppColors.ink2)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.userName,
                        style: ts(16, w: FontWeight.w700,
                            c: up ? AppColors.ink : AppColors.ink2)),
                    const SizedBox(height: 3),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: b.userEmail));
                        toast(context, tr('Email скопирован'));
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.mail_outline_rounded,
                              size: 13, color: AppColors.ink2),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(b.userEmail,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ts(13, c: AppColors.ink2)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: up
                      ? AppColors.successBg
                      : cancelled
                          ? AppColors.dangerBg
                          : AppColors.soft,
                  borderRadius: BorderRadius.circular(100),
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
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(m.icon, color: m.color, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${b.venueName} · ${fmtDate(b.day)}, ${hh(b.hours.first)}–${hh(b.hours.last + 1)} · $n ${hoursWord(n)}',
                    style: ts(13, w: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          if (cancelled && b.reason != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('${tr('Причина: ')}${tr(b.reason!)}',
                  style: ts(12, c: AppColors.ink2)),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Tag(b.code, color: m.color, light: m.light),
                    Tag(money(b.price), color: m.color, light: m.light),
                  ],
                ),
              ),
              if (up)
                GestureDetector(
                  onTap: () => askOwnerCancel(context, b),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppColors.dangerBg,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(tr('Отменить'),
                        style: ts(13, w: FontWeight.w700, c: AppColors.danger)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
