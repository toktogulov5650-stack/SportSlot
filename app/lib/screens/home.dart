import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'venue.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String sport = 'Футбол';
  bool favOnly = false;

  String get hello {
    final h = DateTime.now().hour;
    if (h < 6) return tr('Доброй ночи');
    if (h < 12) return tr('Доброе утро');
    if (h < 18) return tr('Добрый день');
    return tr('Добрый вечер');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        var list = store.activeVenues;
        if (favOnly) {
          list = list.where((v) => store.favs.contains(v.id)).toList();
        } else {
          list = list.where((v) => v.sport == sport).toList();
        }
        final title = favOnly ? tr('Избранное') : '${tr('Площадки')} · ${sport.toLowerCase()}';

        final next = store.myBookings.where((b) => b.upcoming).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
        return RefreshIndicator(
          color: AppColors.pri,
          onRefresh: () => store.refreshAll(),
          child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          children: [
            Text(hello, style: ts(34, w: FontWeight.w800, ls: -1, h: 1.08)),
            Text(store.me?.name ?? '', style: ts(34, w: FontWeight.w300, ls: -1, h: 1.08)),
            if (next.isNotEmpty) ...[
              const SizedBox(height: 22),
              _NextBooking(next.first),
              const SizedBox(height: 4),
            ] else
              const SizedBox(height: 8),
            SizedBox(
              height: 232,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                padding: const EdgeInsets.only(top: 14, bottom: 34),
                itemCount: sports.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) => _SportCard(
                  name: sports[i],
                  active: sports[i] == sport && !favOnly,
                  onTap: () => setState(() {
                    sport = sports[i];
                    favOnly = false;
                  }),
                ),
              ),
            ),
            Sec(
              title,
              action: favOnly ? tr('Все') : tr('Избранные'),
              actionColor: favOnly ? AppColors.pri : AppColors.ink3,
              onAction: () => setState(() => favOnly = !favOnly),
            ),
            const SizedBox(height: 16),
            if (store.loading && store.venues.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(
                  child: CircularProgressIndicator(
                      color: AppColors.pri, strokeWidth: 3),
                ),
              )
            else if (list.isEmpty && store.error != null)
              Empty(
                icon: Icons.cloud_off_rounded,
                text: store.error!,
                action: GradBtn(
                  text: tr('Повторить'),
                  gradient: sportMeta['Футбол']!.g,
                  glow: sportMeta['Футбол']!.glow,
                  expand: false,
                  vPad: 12,
                  onTap: () => store.refreshAll(),
                ),
              )
            else if (list.isEmpty)
              Empty(
                icon: Icons.search_rounded,
                text: favOnly ? tr('В избранном пока пусто') : tr('Ничего не найдено'),
              )
            else
              for (final v in list) ...[
                _VenueCard(v),
                const SizedBox(height: 14),
              ],
          ],
          ),
        );
      },
    );
  }
}

class _NextBooking extends StatelessWidget {
  final Booking b;
  const _NextBooking(this.b);

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[b.sport]!;
    final today = b.dk == dkOf(dayAt(0));
    final tomorrow = b.dk == dkOf(dayAt(1));
    final when = today ? tr('Сегодня') : tomorrow ? tr('Завтра') : fmtDate(b.day);
    return GestureDetector(
      onTap: () => store.tab.value = 1,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: m.g,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
                color: m.glow,
                blurRadius: 28,
                offset: const Offset(0, 16),
                spreadRadius: -10)
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(m.icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Ближайшая бронь'),
                      style: ts(12, c: Colors.white.withValues(alpha: 0.85))),
                  const SizedBox(height: 2),
                  Text(b.venueName,
                      style: ts(16, w: FontWeight.w700, c: Colors.white)),
                  Text('$when · ${hh(b.hours.first)}–${hh(b.hours.last + 1)}',
                      style: ts(13, c: Colors.white.withValues(alpha: 0.92))),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 26),
          ],
        ),
      ),
    );
  }
}

class _SportCard extends StatelessWidget {
  final String name;
  final bool active;
  final VoidCallback onTap;
  const _SportCard({required this.name, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[name]!;
    final n = store.activeVenues.where((v) => v.sport == name).length;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: active ? 1 : 0.95,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: active ? 1 : 0.82,
          duration: const Duration(milliseconds: 300),
          child: Container(
            width: 152,
            height: 188,
            decoration: BoxDecoration(
              gradient: m.g,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: m.glow,
                  blurRadius: active ? 34 : 24,
                  offset: Offset(0, active ? 18 : 10),
                  spreadRadius: active ? -8 : -10,
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(
                children: [
                  Positioned(
                    right: -26,
                    bottom: -26,
                    child: Icon(m.icon,
                        size: 124, color: Colors.white.withValues(alpha: 0.35)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: ts(13, c: Colors.white.withValues(alpha: 0.92))),
                        const SizedBox(height: 6),
                        Text('$n',
                            style: ts(34, w: FontWeight.w800, c: Colors.white, ls: -1)),
                        Text(n == 1 ? tr('площадка') : tr('площадки'),
                            style: ts(13, c: Colors.white.withValues(alpha: 0.92))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VenueCard extends StatelessWidget {
  final Venue v;
  const _VenueCard(this.v);

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[v.sport]!;
    final nf = store.nextFree(v.id);
    final fav = store.favs.contains(v.id);
    return OutCard(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => VenueScreen(venue: v))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (v.photoUrl != null) ...[
            VenueImage(url: v.photoUrl!, height: 150, radius: 20),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              IconTile(m),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(v.name, style: ts(16, w: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text('${v.addr} · ${v.ratingLabel}',
                        style: ts(13, c: AppColors.ink2)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  store.toggleFav(v.id);
                  toast(context, store.favs.contains(v.id)
                      ? tr('Добавлено в избранное')
                      : tr('Убрано из избранного'));
                },
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(fav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: fav ? m.color : AppColors.ink3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Tag(nf != null ? trf('Свободно: {n}', {'n': nf}) : tr('Нет мест на неделю'),
                  color: m.color, light: m.light),
              Tag('${v.price} ${tr('сом/ч')}', color: m.color, light: m.light),
            ],
          ),
        ],
      ),
    );
  }
}
