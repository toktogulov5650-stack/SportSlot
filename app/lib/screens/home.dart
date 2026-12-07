import 'package:flutter/material.dart';

import '../l10n.dart';
import '../motion.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chats.dart';
import 'venue.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String sport = 'Футбол';
  bool favOnly = false;
  String query = '';
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  String get hello {
    final h = DateTime.now().hour;
    if (h < 6) return tr('Доброй ночи');
    if (h < 12) return tr('Доброе утро');
    if (h < 18) return tr('Добрый день');
    return tr('Добрый вечер');
  }

  List<Venue> _filtered() {
    var list = store.activeVenues;
    if (favOnly) {
      list = list.where((v) => store.favs.contains(v.id)).toList();
    } else {
      list = list.where((v) => v.sport == sport).toList();
    }
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where((v) => v.name.toLowerCase().contains(q) || v.addr.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = _filtered();
        final next = store.myBookings.where((b) => b.upcoming).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
        return RefreshIndicator(
          color: AppColors.pri,
          onRefresh: () => store.refreshAll(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$hello, ${store.me?.name ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ts(13, c: AppColors.ink2)),
                        const SizedBox(height: Sp.xs),
                        Text(tr('Найдите площадку'),
                            style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15)),
                      ],
                    ),
                  ),
                  const SizedBox(width: Sp.m),
                  const ChatButton(),
                ],
              ),
              const SizedBox(height: Sp.l),
              _searchField(),
              const SizedBox(height: Sp.m),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final s in sports) ...[
                      PickChip(s,
                          on: s == sport && !favOnly,
                          gradient: sportMeta[s]!.g,
                          onTap: () => setState(() {
                                sport = s;
                                favOnly = false;
                              })),
                      const SizedBox(width: Sp.s),
                    ],
                    PickChip(tr('Избранные'),
                        on: favOnly,
                        gradient: const LinearGradient(
                            colors: [Color(0xFF7C79F8), Color(0xFF5B54F0)]),
                        onTap: () => setState(() => favOnly = !favOnly)),
                  ],
                ),
              ),
              if (next.isNotEmpty) ...[
                const SizedBox(height: Sp.l),
                _NextBooking(next.first),
              ],
              const SizedBox(height: Sp.xl),
              if (store.loading && store.venues.isEmpty)
                const Column(
                  children: [
                    VenueCardSkeleton(),
                    SizedBox(height: Sp.xl),
                    VenueCardSkeleton(),
                  ],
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
                  hint: favOnly
                      ? tr('Нажмите на закладку у площадки, чтобы сохранить её')
                      : tr('Попробуйте другой запрос или вид спорта'),
                )
              else
                for (final (i, v) in list.indexed) ...[
                  FadeSlideIn(index: i, child: _VenueCard(v)),
                  const SizedBox(height: Sp.xl),
                ],
            ],
          ),
        );
      },
    );
  }

  Widget _searchField() => Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: Sp.l),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(Rd.m),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 22, color: AppColors.ink2),
            const SizedBox(width: Sp.s),
            Expanded(
              child: TextField(
                controller: search,
                onChanged: (v) => setState(() => query = v),
                cursorColor: AppColors.pri,
                style: ts(15, w: FontWeight.w500),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: tr('Поиск площадки'),
                  hintStyle: ts(15, c: AppColors.ink3),
                ),
              ),
            ),
            if (query.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() {
                  search.clear();
                  query = '';
                }),
                child: const Icon(Icons.close_rounded, size: 20, color: AppColors.ink2),
              ),
          ],
        ),
      );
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
      onTap: () => store.tab.value = 2,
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

class _VenueCard extends StatelessWidget {
  final Venue v;
  const _VenueCard(this.v);

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[v.sport]!;
    final nf = store.nextFree(v.id);
    final fav = store.favs.contains(v.id);
    return Pressable(
      scale: 0.98,
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => VenueScreen(venue: v))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              VenueImage(url: v.photoUrl, sport: v.sport, height: 168),
              Positioned(
                top: Sp.m,
                right: Sp.m,
                child: GestureDetector(
                  onTap: () {
                    store.toggleFav(v.id);
                    toast(
                        context,
                        store.favs.contains(v.id)
                            ? tr('Добавлено в избранное')
                            : tr('Убрано из избранного'));
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Icon(
                        fav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        size: 20,
                        color: fav ? m.color : AppColors.ink),
                  ),
                ),
              ),
              Positioned(
                left: Sp.m,
                bottom: Sp.m,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(Rd.pill),
                  ),
                  child: Text('${v.price} ${tr('сом/ч')}',
                      style: ts(13, w: FontWeight.w600, c: Colors.white)),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.m),
          Row(
            children: [
              Expanded(
                child: Text(v.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(17, w: FontWeight.w700, ls: -0.2)),
              ),
              const SizedBox(width: Sp.s),
              const Icon(Icons.star_rounded, size: 18, color: AppColors.orange),
              const SizedBox(width: 2),
              Text(v.rate == 0 ? tr('Новая') : '${v.rate}',
                  style: ts(14, w: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: Sp.xs),
          Text(v.addr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(13, c: AppColors.ink2)),
          const SizedBox(height: Sp.s),
          Text(
            nf != null ? trf('Свободно: {n}', {'n': nf}) : tr('Нет мест на неделю'),
            style: ts(13, w: FontWeight.w600,
                c: nf != null ? AppColors.success : AppColors.ink2),
          ),
        ],
      ),
    );
  }
}
