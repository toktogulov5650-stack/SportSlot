import 'package:flutter/material.dart';

import '../l10n.dart';
import '../motion.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'venue.dart';

class MineScreen extends StatefulWidget {
  const MineScreen({super.key});

  @override
  State<MineScreen> createState() => _MineScreenState();
}

class _MineScreenState extends State<MineScreen> {
  bool active = true;

  void askCancel(Booking b) {
    final mins = b.start.difference(DateTime.now()).inMinutes;
    if (mins < cancelBeforeMin) {
      toast(context, tr('Башталганга чейин кеминде 1 саат мурун гана жокко чыгарууга болот'));
      return;
    }
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Бронь жокко чыгарылсынбы?'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 10),
          Text(
            '${b.venueName}, ${fmtDate(b.day)}, ${hh(b.hours.first)}–${hh(b.hours.last + 1)}. '
            '${tr('Убакыт башкалар үчүн кайра жеткиликтүү болот.')}',
            style: ts(14, c: AppColors.ink2, h: 1.6),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () async {
              Navigator.pop(sheetCtx);
              final err = await store.cancelByUser(b);
              if (mounted) toast(context, err ?? tr('Бронь жокко чыгарылды'));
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
              child: Center(
                  child: Text(tr('Ооба, жокко чыгаруу'),
                      style: ts(16, w: FontWeight.w700, c: Colors.white))),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Калтыруу'), style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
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
        final upcomingCount = store.myBookings.where((b) => b.upcoming).length;
        final items = store.myBookings.where((b) => b.upcoming == active).toList()
          ..sort((a, b) => active
              ? a.start.compareTo(b.start)
              : b.start.compareTo(a.start));
        return ListView(
          padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
          children: [
            Text(tr('Менин брондорум'), style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.soft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  _tab('${tr('Активдүү')}${upcomingCount > 0 ? ' · $upcomingCount' : ''}', true),
                  _tab(tr('Тарых'), false),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (items.isEmpty)
              Empty(
                icon: Icons.calendar_month_outlined,
                text: active ? tr('Активдүү брондор жок') : tr('Тарых бош'),
                hint: active ? tr('Аянтчаны бир мүнөттө брондой аласыз') : null,
                action: active
                    ? GradBtn(
                        text: tr('Аянтча издөө'),
                        gradient: sportMeta['Футбол']!.g,
                        glow: sportMeta['Футбол']!.glow,
                        expand: false,
                        vPad: 12,
                        onTap: () => store.tab.value = 0,
                      )
                    : null,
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
    final on = active == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => active = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: on ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: on
                ? const [BoxShadow(color: Color(0x141D1F2B), blurRadius: 12, offset: Offset(0, 4))]
                : null,
          ),
          child: Center(
              child: Text(text,
                  style: ts(14, w: FontWeight.w700,
                      c: on ? AppColors.ink : AppColors.ink2))),
        ),
      ),
    );
  }

  Widget _card(Booking b) {
    final m = sportMeta[b.sport]!;
    final n = b.hours.length;
    final up = b.upcoming;
    final cancelled = b.status == 'cancelled';
    final label = cancelled ? tr('Жокко чыгарылган') : up ? tr('Активдүү') : tr('Аякталды');
    return OutCard(
      child: Column(
        children: [
          Row(
            children: [
              IconTile(m),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.venueName,
                        style: ts(16, w: FontWeight.w700,
                            c: up ? AppColors.ink : AppColors.ink2)),
                    const SizedBox(height: 3),
                    Text(fmtDate(b.day), style: ts(13, c: AppColors.ink2)),
                    Text('${hh(b.hours.first)}–${hh(b.hours.last + 1)} · $n ${hoursWord(n)}',
                        style: ts(13, c: AppColors.ink2)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: up ? AppColors.successBg : AppColors.soft,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(label,
                    style: ts(12, w: FontWeight.w700,
                        c: up ? AppColors.success : AppColors.ink2)),
              ),
            ],
          ),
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
              GestureDetector(
                onTap: up
                    ? () => askCancel(b)
                    : () {
                        final v = store.venue(b.venueId);
                        if (v == null) {
                          toast(context, tr('Аянтча азыр жеткиликсиз'));
                          return;
                        }
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => VenueScreen(venue: v)));
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(
                    color: up ? AppColors.dangerBg : m.light,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(up ? tr('Жокко чыгаруу') : tr('Кайталоо'),
                      style: ts(13, w: FontWeight.w700,
                          c: up ? AppColors.danger : m.color)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
