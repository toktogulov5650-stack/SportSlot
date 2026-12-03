import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'done.dart';

class VenueScreen extends StatefulWidget {
  final Venue venue;
  final int initialDay;
  const VenueScreen({super.key, required this.venue, this.initialDay = 0});

  @override
  State<VenueScreen> createState() => _VenueScreenState();
}

class _VenueScreenState extends State<VenueScreen> {
  late int day = widget.initialDay;
  List<int> sel = [];

  Venue get v => widget.venue;
  SportMeta get m => sportMeta[v.sport]!;

  void pickDay(int i) => setState(() {
    day = i;
    sel = [];
  });

  void pickHour(int h) {
    final lo = sel.isEmpty ? 0 : sel.first, hi = sel.isEmpty ? 0 : sel.last;
    setState(() {
      if (sel.isEmpty || h < lo - 1 || h > hi + 1) {
        sel = [h];
      } else if (h == lo - 1 || h == hi + 1) {
        if (sel.length >= maxHours) {
          toast(context, tr('Максимум $maxHours часа подряд'));
          return;
        }
        h < lo ? sel.insert(0, h) : sel.add(h);
      } else if (sel.contains(h)) {
        if (sel.length > 1 && (h == lo || h == hi)) {
          sel.remove(h);
        } else {
          sel = [h];
        }
      }
    });
  }

  void openConfirm() {
    final n = sel.length;
    final d = dayAt(day);
    var busy = false;
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('Подтвердите бронь'),
            style: ts(26, w: FontWeight.w800, ls: -0.6),
          ),
          const SizedBox(height: 8),
          KV(tr('Площадка'), v.name),
          KV(tr('Дата'), fmtDate(d)),
          KV(
            tr('Время'),
            '${hh(sel.first)}–${hh(sel.last + 1)} · $n ${hoursWord(n)}',
          ),
          KV(tr('К оплате на месте'), money(v.price * n), last: true),
          const SizedBox(height: 16),
          StatefulBuilder(
            builder: (_, setSheet) => GradBtn(
              text: busy ? tr('Подождите…') : tr('Подтвердить'),
              gradient: m.g,
              glow: m.glow,
              onTap: () async {
                if (busy) return;
                setSheet(() => busy = true);
                final (b, err) = await store.book(v, day, sel);
                if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                if (!mounted) return;
                if (err != null) {
                  toast(context, err);
                  setState(() => sel = []);
                  return;
                }
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DoneScreen(booking: b!, venue: v),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(
              tr('Отмена'),
              style: ts(14, w: FontWeight.w600, c: AppColors.ink2),
            ),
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
        store.ensureSlots(v.id, day);
        final fav = store.favs.contains(v.id);
        final d0 = dayAt(day);
        final free = store.freeCount(v.id, day);
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SquareBtn(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 28,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(tr('Площадка'), style: ts(17, w: FontWeight.w700)),
                    SquareBtn(
                      onTap: () => store.toggleFav(v.id),
                      child: Icon(
                        fav
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: fav ? m.color : AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _hero(),
                const SizedBox(height: 22),
                Sec(
                  tr('Дата'),
                  action: '${monthName(d0.month, monthsNom)} ${d0.year}',
                ),
                const SizedBox(height: 6),
                _dates(),
                Sec(
                  tr('Время'),
                  action: free > 0
                      ? trf('Свободно: {n}', {'n': free})
                      : tr('Мест нет'),
                  actionColor: AppColors.ink2,
                ),
                const SizedBox(height: 14),
                _slots(free),
                const SizedBox(height: 26),
                Text(tr('О площадке'), style: ts(17, w: FontWeight.w700)),
                const SizedBox(height: 12),
                _cats(),
                if (v.phone.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  Text(tr('Контакты'), style: ts(17, w: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _contact(),
                ],
              ],
            ),
          ),
          bottomNavigationBar: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: sel.isEmpty
                ? const SizedBox(width: double.infinity)
                : _bar(),
          ),
        );
      },
    );
  }

  Widget _hero() => Container(
    height: 176,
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
    child: ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: Stack(
        children: [
          if (v.photoUrl != null) ...[
            Positioned.fill(
              child: Image.network(
                v.photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.62),
                    ],
                  ),
                ),
              ),
            ),
          ] else
            Positioned(
              right: -30,
              top: -20,
              child: Icon(
                m.icon,
                size: 170,
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
          Positioned(
            top: 18,
            left: 22,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '${v.price} ${tr('сом/ч')}',
                style: ts(13, w: FontWeight.w700, c: Colors.white),
              ),
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.name,
                  style: ts(28, w: FontWeight.w800, c: Colors.white, ls: -0.8),
                ),
                const SizedBox(height: 4),
                Text(
                  '${v.addr} · ${v.ratingLabel}',
                  style: ts(13, c: Colors.white.withValues(alpha: 0.92)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _dates() => SizedBox(
    height: 130,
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
          onTap: () => pickDay(i),
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: 58,
              height: on ? 98 : 72,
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
                          spreadRadius: -8,
                        ),
                      ]
                    : null,
              ),
              child: Opacity(
                opacity: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${d.day}',
                      style: ts(
                        19,
                        w: FontWeight.w700,
                        c: on ? Colors.white : AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      i == 0 ? tr('Сег') : weekdayName(d.weekday, weekdays),
                      style: ts(
                        12,
                        w: FontWeight.w600,
                        c: on
                            ? Colors.white.withValues(alpha: 0.85)
                            : AppColors.ink2,
                      ),
                    ),
                    if (on) ...[
                      const SizedBox(height: 6),
                      const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _slots(int free) {
    if (!store.hasSlots(v.id, day)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.pri,
            strokeWidth: 3,
          ),
        ),
      );
    }
    if (free == 0) {
      return Empty(
        icon: Icons.event_busy_rounded,
        text: tr('На этот день всё занято'),
        action: GradBtn(
          text: tr('Следующий день'),
          gradient: m.g,
          glow: m.glow,
          expand: false,
          vPad: 12,
          onTap: day < 13 ? () => pickDay(day + 1) : null,
        ),
      );
    }
    final groups = [
      (tr('Утро'), 0, 12),
      (tr('День'), 12, 17),
      (tr('Вечер'), 17, 25),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 30) / 4;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (name, a, b) in groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 10),
                child: Text(
                  name.toUpperCase(),
                  style: ts(12, w: FontWeight.w700, c: AppColors.ink2, ls: 0.4),
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final h in v.hours.where((h) => h >= a && h < b))
                    _slot(h, w),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _slot(int h, double w) {
    final busy = store.isBusy(v.id, day, h);
    final on = sel.contains(h);
    return GestureDetector(
      onTap: busy ? null : () => pickHour(h),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: w,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: on ? m.g : null,
          color: on ? null : (busy ? AppColors.soft : Colors.white),
          borderRadius: BorderRadius.circular(18),
          border: on || busy ? null : Border.all(color: AppColors.line),
          boxShadow: on
              ? [
                  BoxShadow(
                    color: m.glow,
                    blurRadius: 22,
                    offset: const Offset(0, 12),
                    spreadRadius: -8,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            hh(h),
            style: ts(
              14,
              w: FontWeight.w600,
              c: on ? Colors.white : (busy ? AppColors.ink3 : AppColors.ink),
            ).copyWith(decoration: busy ? TextDecoration.lineThrough : null),
          ),
        ),
      ),
    );
  }

  /// +996700123456 -> +996 700 123 456
  String _prettyPhone(String p) {
    final m = RegExp(r'^\+996(\d{3})(\d{3})(\d{3})$').firstMatch(p);
    return m == null ? p : '+996 ${m[1]} ${m[2]} ${m[3]}';
  }

  Future<void> _open(Uri uri) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && mounted) toast(context, tr('Не удалось открыть приложение'));
  }

  Widget _contact() {
    final digits = v.phone.replaceAll(RegExp(r'\D'), '');
    final m = sportMeta[v.sport]!;

    Widget button(
      String text,
      IconData icon,
      VoidCallback onTap, {
      required Color bg,
      required Color fg,
    }) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    text,
                    overflow: TextOverflow.ellipsis,
                    style: ts(14, w: FontWeight.w700, c: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return OutCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_prettyPhone(v.phone), style: ts(18, w: FontWeight.w800)),
          const SizedBox(height: 14),
          Row(
            children: [
              button(
                tr('Позвонить'),
                Icons.call_rounded,
                () => _open(Uri(scheme: 'tel', path: '+$digits')),
                bg: m.color,
                fg: Colors.white,
              ),
              const SizedBox(width: 10),
              button(
                tr('Написать в WhatsApp'),
                Icons.chat_rounded,
                () => _open(Uri.parse('https://wa.me/$digits')),
                bg: const Color(0xFFE7F8EE),
                fg: const Color(0xFF1B9E55),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cats() {
    final items = [
      (
        tr('Покрытие'),
        tr(v.surf),
        0.85,
        const Color(0xFF6259F2),
        Icons.waves_rounded,
      ),
      (
        tr('Работает'),
        '${hh(v.open)}–${hh(v.close)}',
        0.7,
        const Color(0xFFFF7A1A),
        Icons.schedule_rounded,
      ),
      (tr('Формат'), v.cap, 0.6, const Color(0xFFF0A00C), Icons.groups_rounded),
      (
        tr('Рейтинг'),
        v.rate == 0 ? tr('Пока нет') : trf('{n} из 5', {'n': v.rate}),
        v.rate / 5,
        const Color(0xFFEE4D79),
        Icons.star_rounded,
      ),
    ];
    return SizedBox(
      height: 142,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final (t, s, p, c, ic) = items[i];
          return Container(
            width: 136,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A1D1F2B),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  child: Icon(ic, size: 18, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(t, style: ts(13, w: FontWeight.w700)),
                Text(s, style: ts(13, c: AppColors.ink2)),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: p,
                    minHeight: 3,
                    backgroundColor: AppColors.line,
                    color: c,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _bar() {
    final n = sel.length;
    return Container(
      padding: EdgeInsets.fromLTRB(
        22,
        16,
        22,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${fmtDate(dayAt(day))} · ${hh(sel.first)}–${hh(sel.last + 1)}',
                style: ts(12, c: AppColors.ink2),
              ),
              Text(
                money(v.price * n),
                style: ts(20, w: FontWeight.w800, ls: -0.4),
              ),
              Text(
                '$n ${hoursWord(n)}',
                style: ts(12, w: FontWeight.w700, c: m.color),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GradBtn(
              text: tr('Забронировать'),
              gradient: m.g,
              glow: m.glow,
              onTap: openConfirm,
            ),
          ),
        ],
      ),
    );
  }
}
