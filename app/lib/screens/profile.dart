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
            ('${store.ownerVenues.length}', tr('Площадок')),
            ('$all', tr('Броней')),
            (money(store.ownerWeekRevenue).replaceAll(' сом', ''), tr('За неделю')),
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
            ('${done.length}', tr('Броней')),
            ('$hours', tr('Часов')),
            (fav, tr('Любимый')),
          ];
        }

        final favCount = store.favs.length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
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
                    title: tr('Личные данные'),
                    subtitle: tr('Имя, email, роль'),
                    tint: sportMeta['Футбол']!,
                    onTap: () => _personal(context, u.name, u.email, owner),
                  ),
                  _Row(
                    icon: owner ? Icons.storefront_rounded : Icons.bookmark_border_rounded,
                    title: owner ? tr('Мои площадки') : tr('Избранное'),
                    subtitle: owner
                        ? trf('Всего площадок: {n}', {'n': store.ownerVenues.length})
                        : (favCount == 0 ? tr('Пока пусто') : trf('Сохранено: {n}', {'n': favCount})),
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
                    title: tr('Помощь'),
                    subtitle: tr('Как всё работает'),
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
                    Text(tr('Выйти'),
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
    return Container(
      padding: const EdgeInsets.all(20),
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
              right: -40,
              top: -40,
              child: Icon(m.icon,
                  size: 170, color: Colors.white.withValues(alpha: 0.16)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Center(
                        child: Text(name.characters.first.toUpperCase(),
                            style: ts(28, w: FontWeight.w800, c: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ts(22, w: FontWeight.w800, c: Colors.white, ls: -0.5)),
                          const SizedBox(height: 2),
                          Text(email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ts(13, c: Colors.white.withValues(alpha: 0.9))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(owner ? tr('Владелец площадок') : tr('Игрок'),
                      style: ts(12, w: FontWeight.w700, c: Colors.white)),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < stats.length; i++) ...[
                        if (i > 0)
                          Container(
                              width: 1,
                              height: 30,
                              color: Colors.white.withValues(alpha: 0.28)),
                        Expanded(
                          child: Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(stats[i].$1,
                                    style: ts(22, w: FontWeight.w800, c: Colors.white, ls: -0.5)),
                              ),
                              const SizedBox(height: 2),
                              Text(stats[i].$2,
                                  style: ts(12, c: Colors.white.withValues(alpha: 0.88))),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
      ),
    );
  }

  void _personal(BuildContext context, String name, String email, bool owner) {
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Личные данные'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 8),
          KV(tr('Имя'), name),
          KV('Email', email),
          KV(tr('Роль'), owner ? tr('Владелец площадок') : tr('Игрок'), last: true),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Закрыть'),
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
          Text(tr('Избранное'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 14),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                tr('Пока пусто. Нажмите на закладку рядом с площадкой, чтобы сохранить её.'),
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
            child: Text(tr('Закрыть'),
                style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
          ),
        ],
      );
    });
  }

  void _help(BuildContext context, bool owner) {
    final tips = owner
        ? [
            tr('Добавьте площадку на вкладке «Площадки» и задайте рабочие часы.'),
            tr('В «Расписании» нажмите на свободный час, чтобы закрыть его для броней.'),
            tr('Отменить бронь клиента можно с причиной, он получит уведомление.'),
          ]
        : [
            tr('Выберите вид спорта, площадку, день и время, затем нажмите «Забронировать».'),
            tr('Можно выбрать до 4 часов подряд.'),
            tr('Бронь отменяется не позже чем за час до начала.'),
            tr('Если данные не обновились, потяните главный экран вниз.'),
          ];
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Как всё работает'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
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
            child: Text(tr('Понятно'),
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
