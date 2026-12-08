import 'package:flutter/material.dart';

import '../l10n.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final u = store.me;
        if (u == null) return const SizedBox.shrink();
        final owner = u.isOwner;
        final m = sportMeta[owner ? 'Теннис' : 'Футбол']!;

        final List<(String, String)> stats;
        if (owner) {
          final all = store.ownerBookings.where((b) => b.status == 'active').length;
          stats = [
            ('${store.ownerVenues.length}', tr('Аянтча')),
            ('$all', tr('Бронь')),
            (
              store.ownerStats == null
                  ? '—'
                  : money(store.ownerStats!.weekRevenue).replaceAll(' сом', ''),
              tr('Жуманын ичинде')
            ),
          ];
        } else {
          final done = store.myBookings.where((b) => b.status == 'active').toList();
          final hours = done.fold<int>(0, (s, b) => s + b.hours.length);
          final cnt = <String, int>{};
          for (final b in done) {
            cnt[b.sport] = (cnt[b.sport] ?? 0) + 1;
          }
          final fav = cnt.isEmpty
              ? '—'
              : (cnt.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
                  .first
                  .key;
          stats = [
            ('${done.length}', tr('Бронь')),
            ('$hours', tr('Саат')),
            (fav, tr('Сүйүктүү')),
          ];
        }

        final favCount = store.favs.length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(Sp.l, Sp.xl, Sp.l, Sp.xl),
          children: [
            _hero(u.name, u.email, owner, m, stats),
            const SizedBox(height: 22),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x081D1F2B),
                      blurRadius: 20,
                      offset: Offset(0, 6)),
                ],
              ),
              child: Column(
                children: [
                  _Row(
                    icon: Icons.person_outline_rounded,
                    title: tr('Жеке маалыматтар'),
                    subtitle: tr('Аты, email, ролу'),
                    tint: sportMeta['Футбол']!,
                    onTap: () => _personal(context, u.name, u.email, owner),
                  ),
                  _Row(
                    icon: owner ? Icons.storefront_rounded : Icons.bookmark_border_rounded,
                    title: owner ? tr('Менин аянтчаларым') : tr('Тандалмалар'),
                    subtitle: owner
                        ? trf('Жалпы аянтчалар: {n}', {'n': store.ownerVenues.length})
                        : (favCount == 0 ? tr('Азырынча бош') : trf('Сакталган: {n}', {'n': favCount})),
                    tint: sportMeta['Теннис']!,
                    onTap: () {
                      if (owner) {
                        store.tab.value = 0;
                      } else {
                        _favorites(context);
                      }
                    },
                  ),
                  _Row(
                    icon: Icons.help_outline_rounded,
                    title: tr('Жардам'),
                    subtitle: tr('Баары кантип иштейт'),
                    tint: sportMeta['Волейбол']!,
                    last: true,
                    onTap: () => _help(context, owner),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 64),
            GestureDetector(
              onTap: () => store.logout(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout_rounded,
                        size: 20, color: AppColors.danger),
                    const SizedBox(width: 8),
                    Text(tr('Чыгуу'),
                        style: ts(15, w: FontWeight.w700, c: AppColors.danger)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _hero(String name, String email, bool owner, SportMeta m,
      List<(String, String)> stats) {
    final accent = readable(m.color, m.light, min: 4.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: m.light, shape: BoxShape.circle),
              child: Center(
                child: Text(name.characters.first.toUpperCase(),
                    style: ts(26, w: FontWeight.w800, c: readable(m.color, m.light, min: 3))),
              ),
            ),
            const SizedBox(width: Sp.l),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(22, w: FontWeight.w800, ls: -0.5)),
                  const SizedBox(height: 2),
                  Text(email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(14, c: AppColors.ink2)),
                  const SizedBox(height: Sp.s),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: 4),
                    decoration: BoxDecoration(
                      color: m.light,
                      borderRadius: BorderRadius.circular(Rd.pill),
                    ),
                    child: Text(owner ? tr('Аянтчалардын ээси') : tr('Оюнчу'),
                        style: ts(12, w: FontWeight.w700, c: accent)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Sp.l),
        Container(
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
                        child: Text(stats[i].$1,
                            style: ts(22, w: FontWeight.w800, ls: -0.5)),
                      ),
                      const SizedBox(height: Sp.xs),
                      Text(stats[i].$2, style: ts(12, c: AppColors.ink2)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _personal(BuildContext context, String name, String email, bool owner) {
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Жеке маалыматтар'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 8),
          KV(tr('Аты'), name),
          KV('Email', email),
          KV(tr('Ролу'), owner ? tr('Аянтчалардын ээси') : tr('Оюнчу'), last: true),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Жабуу'),
                style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
          ),
        ],
      );
    });
  }

  void _favorites(BuildContext context) {
    final list = store.venues.where((v) => v.favorite).toList();
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Тандалмалар'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 14),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                tr('Азырынча бош. Сактоо үчүн аянтчанын жанындагы белгини басыңыз.'),
                style: ts(14, c: AppColors.ink2, h: 1.6),
              ),
            )
          else
            for (final v in list) ...[
              Row(
                children: [
                  IconTile(sportMeta[v.sport]!, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.name, style: ts(15, w: FontWeight.w700)),
                        Text(v.addr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ts(12, c: AppColors.ink2)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Жабуу'),
                style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
          ),
        ],
      );
    });
  }

  void _help(BuildContext context, bool owner) {
    final tips = owner
        ? [
            tr('«Аянтчалар» өтмөгүндө аянтча кошуп, иш сааттарын коюңуз.'),
            tr('«Жадыбалда» бош саатты басып, аны брондоо үчүн жабыңыз.'),
            tr('Кардардын бронун себеби менен жокко чыгарууга болот, ал билдирме алат.'),
          ]
        : [
            tr('Спорт түрүн, аянтчаны, күндү жана убакытты тандап, андан соң «Брондоо» баскычын басыңыз.'),
            tr('Катары менен 4 саатка чейин тандоого болот.'),
            tr('Бронду башталганга чейин кеминде бир саат мурун жокко чыгарууга болот.'),
            tr('Эгер маалымат жаңыланбаса, башкы экранды ылдый тартыңыз.'),
          ];
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Баары кантип иштейт'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 14),
          for (final t in tips) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 7, right: 12),
                  decoration: const BoxDecoration(
                      color: AppColors.pri, shape: BoxShape.circle),
                ),
                Expanded(child: Text(t, style: ts(14, h: 1.6))),
              ],
            ),
            const SizedBox(height: 8),
          ],
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Түшүндүм'),
                style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
          ),
        ],
      );
    });
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final SportMeta tint;
  final VoidCallback onTap;
  final bool last;
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tint.light,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, size: 22, color: tint.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ts(15, w: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: ts(12, c: AppColors.ink2)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.ink3),
          ],
        ),
      ),
    );
  }
}
