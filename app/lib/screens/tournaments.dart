import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n.dart';
import '../motion.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

String tournamentWhen(Tournament t) =>
    '${fmtDate(t.day)} · ${hh(t.startHour)}–${hh(t.startHour + t.hoursCount)}';

String feeLabel(int fee) => fee == 0 ? tr('Акысыз') : money(fee);

/// Вкладка «Турнирлер» у игрока: предстоящие турниры на всех площадках.
class TournamentsScreen extends StatelessWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.tournaments;
        return RefreshIndicator(
          onRefresh: () => store.refreshAll(quiet: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
            children: [
              Text(
                tr('Турнирлер'),
                style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15),
              ),
              const SizedBox(height: 22),
              if (items.isEmpty)
                Empty(
                  icon: Icons.emoji_events_outlined,
                  text: tr('Азырынча турнирлер жок'),
                  hint: tr('Жаңы турнирлер ушул жерде пайда болот'),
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

void openTournament(BuildContext context, int id) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => TournamentScreen(id)),
  );
}

class TournamentCard extends StatelessWidget {
  final Tournament t;
  final VoidCallback onTap;
  const TournamentCard(this.t, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[t.sport]!;
    final status = t.cancelled
        ? tr('Турнир жокко чыгарылды')
        : t.finished
        ? tr('Турнир аяктады')
        : null;
    return OutCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (t.photoUrl != null) ...[
            VenueImage(
              url: t.photoUrl,
              sport: t.sport,
              height: 140,
              radius: Rd.m,
            ),
            const SizedBox(height: Sp.m),
          ],
          _body(m, status),
        ],
      ),
    );
  }

  Widget _body(SportMeta m, String? status) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(m),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ts(16, w: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                '${t.venueName} · ${tournamentWhen(t)}',
                style: ts(13, c: AppColors.ink2, h: 1.4),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Tag(
                    '${t.playersCount}/${t.maxPlayers}',
                    color: m.color,
                    light: m.light,
                  ),
                  Tag(feeLabel(t.fee), color: m.color, light: m.light),
                  if (status != null)
                    Tag(
                      status,
                      color: AppColors.danger,
                      light: AppColors.dangerBg,
                    )
                  else if (t.joined)
                    Tag(
                      tr('Сиз катталгансыз'),
                      color: AppColors.success,
                      light: const Color(0xFFE3F8EC),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Страница турнира: общая для игрока (записаться) и владельца (отменить).
class TournamentScreen extends StatefulWidget {
  final int id;
  const TournamentScreen(this.id, {super.key});

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> {
  bool busy = false;

  @override
  void initState() {
    super.initState();
    store.loadTournament(widget.id);
  }

  Future<void> _join(Tournament t) async {
    if (busy) return;
    setState(() => busy = true);
    final (_, err) = await store.joinTournament(t);
    if (!mounted) return;
    setState(() => busy = false);
    toast(context, err ?? tr('Сиз турнирге катталдыңыз'));
  }

  Future<void> _leave(Tournament t) async {
    if (busy) return;
    setState(() => busy = true);
    final (_, err) = await store.leaveTournament(t);
    if (!mounted) return;
    setState(() => busy = false);
    toast(context, err ?? tr('Сиз турнирден чыктыңыз'));
  }

  Future<void> _pickPhoto(Tournament t) async {
    if (busy) return;
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 78,
    );
    if (file == null) return;
    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() => busy = true);
    final err = await store.uploadTournamentPhoto(t, bytes);
    if (!mounted) return;
    setState(() => busy = false);
    if (err != null) toast(context, err);
  }

  Future<void> _removePhoto(Tournament t) async {
    if (busy) return;
    setState(() => busy = true);
    final err = await store.deleteTournamentPhoto(t);
    if (!mounted) return;
    setState(() => busy = false);
    if (err != null) toast(context, err);
  }

  Widget _photoBtn(String text, IconData icon, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.soft,
            borderRadius: BorderRadius.circular(Rd.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.ink),
              const SizedBox(width: 6),
              Text(text, style: ts(12, w: FontWeight.w700)),
            ],
          ),
        ),
      );

  void _askCancel(Tournament t) {
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('Турнир жокко чыгарылсынбы?'),
            style: ts(26, w: FontWeight.w800, ls: -0.6),
          ),
          const SizedBox(height: 10),
          Text(
            '${t.title}, ${tournamentWhen(t)}. '
            '${tr('Катталгандардын баарына билдирме барат, аянтчанын убактысы кайра бош болот.')}',
            style: ts(14, c: AppColors.ink2, h: 1.6),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () async {
              Navigator.pop(sheetCtx);
              final (_, err) = await store.cancelTournament(t);
              if (mounted) toast(context, err ?? tr('Турнир жокко чыгарылды'));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF8A8F), Color(0xFFEF4D55)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  tr('Ооба, жокко чыгаруу'),
                  style: ts(16, w: FontWeight.w700, c: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(
              tr('Калтыруу'),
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
        final t = store.tournamentById(widget.id);
        if (t == null) {
          return Scaffold(
            body: Center(child: Text(tr('Турнир табылган жок'), style: ts(15))),
          );
        }
        final m = sportMeta[t.sport]!;
        final owner = store.me?.isOwner ?? false;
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
                    Text(tr('Турнир'), style: ts(17, w: FontWeight.w700)),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 22),
                Stack(
                  children: [
                    VenueImage(url: t.photoUrl, sport: t.sport, height: 168),
                    Positioned(
                      left: Sp.m,
                      bottom: Sp.m,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Sp.m,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(Rd.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.emoji_events_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tr('Турнир'),
                              style: ts(
                                13,
                                w: FontWeight.w600,
                                c: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (owner && !t.cancelled && !t.finished) ...[
                  const SizedBox(height: Sp.s),
                  Row(
                    children: [
                      _photoBtn(
                        t.photoUrl == null
                            ? tr('Сүрөт кошуу')
                            : tr('Алмаштыруу'),
                        Icons.add_photo_alternate_outlined,
                        () => _pickPhoto(t),
                      ),
                      if (t.photoUrl != null) ...[
                        const SizedBox(width: Sp.s),
                        _photoBtn(
                          tr('Алып салуу'),
                          Icons.delete_outline_rounded,
                          () => _removePhoto(t),
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: Sp.m),
                Text(
                  t.title,
                  style: ts(26, w: FontWeight.w800, ls: -0.6, h: 1.2),
                ),
                const SizedBox(height: Sp.xs),
                Text(
                  '${t.venueName} · ${t.venueAddr}',
                  style: ts(14, c: AppColors.ink2, h: 1.4),
                ),
                const SizedBox(height: Sp.l),
                OutCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      KV(tr('Аянтча'), t.venueName),
                      KV(tr('Күнү'), fmtDate(t.day)),
                      KV(
                        tr('Убакыт'),
                        '${hh(t.startHour)}–${hh(t.startHour + t.hoursCount)}',
                      ),
                      KV(tr('Катышуу акысы'), feeLabel(t.fee)),
                      KV(
                        tr('Катышуучулар'),
                        '${t.playersCount}/${t.maxPlayers}',
                        last: true,
                      ),
                    ],
                  ),
                ),
                if (t.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(t.description, style: ts(14, c: AppColors.ink2, h: 1.6)),
                ],
                const SizedBox(height: 24),
                Sec(
                  tr('Катышуучулар'),
                  action: '${t.playersCount}/${t.maxPlayers}',
                ),
                const SizedBox(height: 12),
                if (t.players.isEmpty)
                  Text(
                    tr('Азырынча эч ким катталган жок'),
                    style: ts(14, c: AppColors.ink2),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in t.players)
                        Tag(p, color: m.color, light: m.light),
                    ],
                  ),
                const SizedBox(height: 28),
                _action(t, m, owner),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _action(Tournament t, SportMeta m, bool owner) {
    if (t.cancelled || t.finished) {
      return _inactive(
        t.cancelled ? tr('Турнир жокко чыгарылды') : tr('Турнир аяктады'),
      );
    }
    if (owner) {
      return SoftBtn(text: tr('Турнирди жокко чыгаруу'), onTap: () => _askCancel(t));
    }
    if (t.joined) {
      return SoftBtn(
        text: busy ? tr('Күтө туруңуз…') : tr('Турнирден чыгуу'),
        onTap: () => _leave(t),
      );
    }
    if (t.isFull) return _inactive(tr('Орун жок'));
    return GradBtn(
      text: busy ? tr('Күтө туруңуз…') : tr('Катышуу'),
      gradient: m.g,
      glow: m.glow,
      onTap: () => _join(t),
    );
  }

  Widget _inactive(String text) => Container(
    padding: const EdgeInsets.symmetric(vertical: 17),
    decoration: BoxDecoration(
      color: AppColors.soft,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: ts(16, w: FontWeight.w700, c: AppColors.ink3),
    ),
  );
}
