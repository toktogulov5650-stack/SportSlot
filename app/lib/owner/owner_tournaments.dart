import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../motion.dart';
import '../models.dart';
import '../photo_field.dart';
import '../screens/tournaments.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Вкладка «Турнирлер» у владельца: свои турниры и кнопка «создать».
class OwnerTournamentsScreen extends StatelessWidget {
  const OwnerTournamentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.tournaments;
        final noVenues = store.ownerVenues.isEmpty;
        final m = sportMeta['Футбол']!;
        return RefreshIndicator(
          onRefresh: () => store.refreshAll(quiet: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('Турнирлер'),
                    style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15),
                  ),
                  GestureDetector(
                    onTap: noVenues
                        ? () => toast(context, tr('Адегенде аянтча кошуңуз'))
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TournamentFormScreen(),
                            ),
                          ),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: m.g,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: m.glow,
                            blurRadius: 22,
                            offset: const Offset(0, 12),
                            spreadRadius: -6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (items.isEmpty)
                Empty(
                  icon: Icons.emoji_events_outlined,
                  text: noVenues
                      ? tr('Адегенде аянтча кошуңуз')
                      : tr('Азырынча турнирлер жок'),
                  hint: noVenues
                      ? null
                      : tr('Биринчи турнирди «+» баскычы менен түзүңүз'),
                )
              else
                for (final (i, t) in items.indexed) ...[
                  FadeSlideIn(
                    index: i,
                    child: TournamentCard(
                      t,
                      onTap: () => openTournament(context, t.id),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
            ],
          ),
        );
      },
    );
  }
}

class TournamentFormScreen extends StatefulWidget {
  const TournamentFormScreen({super.key});

  @override
  State<TournamentFormScreen> createState() => _TournamentFormScreenState();
}

class _TournamentFormScreenState extends State<TournamentFormScreen> {
  final title = TextEditingController();
  final desc = TextEditingController();
  final fee = TextEditingController(text: '0');
  final maxPlayers = TextEditingController(text: '10');
  late Venue venue = store.ownerVenues.first;
  late DateTime date = dayAt(1);
  late int start = venue.open;
  int count = 2;
  Uint8List? photo;
  String? error;
  bool saving = false;

  @override
  void dispose() {
    title.dispose();
    desc.dispose();
    fee.dispose();
    maxPlayers.dispose();
    super.dispose();
  }

  int get maxStart => venue.close - 1;
  int get maxCount => (venue.close - start).clamp(1, 8);

  void pickVenue(Venue v) => setState(() {
    venue = v;
    start = start.clamp(v.open, v.close - 1);
    count = count.clamp(1, (v.close - start).clamp(1, 8));
  });

  Future<void> pickDate() async {
    final now = dayAt(0);
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (d != null) setState(() => date = d);
  }

  Future<void> save() async {
    if (saving) return;
    final fe = int.tryParse(fee.text.trim().isEmpty ? '0' : fee.text.trim());
    final mp = int.tryParse(maxPlayers.text.trim());
    String? err;
    if (title.text.trim().length < 3) {
      err = tr('Турнирдин аталышын киргизиңиз');
    } else if (fe == null || fe < 0) {
      err = tr('Катышуу акысын киргизиңиз');
    } else if (mp == null || mp < 2 || mp > 200) {
      err = tr('Катышуучу 2ден 200гө чейин болушу керек');
    }
    if (err != null) {
      setState(() => error = err);
      return;
    }
    setState(() {
      error = null;
      saving = true;
    });
    final (t, serverError) = await store.createTournament({
      'venue': venue.id,
      'title': title.text.trim(),
      'description': desc.text.trim(),
      'date': dkOf(date),
      'start_hour': start,
      'hours_count': count,
      'fee': fe,
      'max_players': mp,
    });
    if (!mounted) return;
    if (t == null) {
      setState(() {
        saving = false;
        error = serverError;
      });
      return;
    }
    final photoError = photo == null
        ? null
        : await store.uploadTournamentPhoto(t, photo!);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          photoError == null
              ? tr('Турнир түзүлдү')
              : trf('Турнир түзүлдү, бирок сүрөт жүктөлгөн жок: {e}', {
                  'e': photoError,
                }),
          textAlign: TextAlign.center,
          style: ts(14, w: FontWeight.w600, c: Colors.white),
        ),
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(40, 0, 40, 100),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[venue.sport]!;
    return Scaffold(
      body: SafeArea(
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
                Text(tr('Жаңы турнир'), style: ts(17, w: FontWeight.w700)),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              tr('Аянтча'),
              style: ts(13, w: FontWeight.w600, c: AppColors.ink2),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in store.ownerVenues)
                  PickChip(
                    v.name,
                    on: venue.id == v.id,
                    gradient: sportMeta[v.sport]!.g,
                    onTap: () => pickVenue(v),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              tr('Турнирдин сүрөтү'),
              style: ts(13, w: FontWeight.w600, c: AppColors.ink2),
            ),
            const SizedBox(height: 8),
            PhotoField(
              bytes: photo,
              onChanged: (b) => setState(() => photo = b),
            ),
            const SizedBox(height: 16),
            AppField(
              controller: title,
              label: tr('Турнирдин аталышы'),
              hint: tr('Мисалы, Жазгы кубок'),
              maxLength: 100,
            ),
            const SizedBox(height: 16),
            AppField(
              controller: desc,
              label: tr('Сүрөттөмө'),
              hint: tr('Эрежелер, байгелер, формат'),
              maxLength: 300,
            ),
            const SizedBox(height: 16),
            Text(
              tr('Күнү'),
              style: ts(13, w: FontWeight.w600, c: AppColors.ink2),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.soft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 20,
                      color: m.color,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${fmtDate(date)} ${date.year}',
                      style: ts(15, w: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _stepper(
                    tr('Башталышы'),
                    hh(start),
                    start > venue.open,
                    start < maxStart,
                    (d) => setState(() {
                      start += d;
                      count = count.clamp(1, maxCount);
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _stepper(
                    tr('Узактыгы'),
                    '$count ${hoursWord(count)}',
                    count > 1,
                    count < maxCount,
                    (d) => setState(() => count += d),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppField(
                    controller: fee,
                    label: tr('Катышуу акысы'),
                    prefix: tr('сом'),
                    keyboard: TextInputType.number,
                    maxLength: 7,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppField(
                    controller: maxPlayers,
                    label: tr('Катышуучулар'),
                    keyboard: TextInputType.number,
                    maxLength: 3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              tr('Турнирдин убактысы кадимки брондоо үчүн жабылат.'),
              style: ts(12, c: AppColors.ink2, h: 1.5),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error!,
                style: ts(13, w: FontWeight.w600, c: AppColors.danger),
              ),
            ],
            const SizedBox(height: 22),
            GradBtn(
              text: saving ? tr('Күтө туруңуз…') : tr('Турнир түзүү'),
              gradient: m.g,
              glow: m.glow,
              onTap: save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepper(
    String label,
    String value,
    bool canMinus,
    bool canPlus,
    ValueChanged<int> on,
  ) {
    Widget round(IconData icon, VoidCallback? onTap) => GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 20,
          color: onTap == null ? AppColors.ink3 : AppColors.ink,
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          round(Icons.remove_rounded, canMinus ? () => on(-1) : null),
          Expanded(
            child: Column(
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(11, c: AppColors.ink2),
                ),
                Text(value, style: ts(14, w: FontWeight.w800)),
              ],
            ),
          ),
          round(Icons.add_rounded, canPlus ? () => on(1) : null),
        ],
      ),
    );
  }
}
