import 'package:flutter/material.dart';

import 'l10n.dart';
import 'screens/home.dart';
import 'screens/mine.dart';
import 'screens/notes.dart';
import 'screens/profile.dart';
import 'screens/tournaments.dart';
import 'store.dart';
import 'widgets.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _pages = [HomeScreen(), TournamentsScreen(), MineScreen(), NotesScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([store, store.tab]),
      builder: (context, _) {
        final tab = store.tab.value;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: IndexedStack(index: tab, children: _pages),
          ),
          bottomNavigationBar: BottomNav(
            icons: const [
              Icons.home_rounded,
              Icons.emoji_events_rounded,
              Icons.calendar_month_rounded,
              Icons.notifications_rounded,
              Icons.person_rounded,
            ],
            outlines: const [
              Icons.home_outlined,
              Icons.emoji_events_outlined,
              Icons.calendar_month_outlined,
              Icons.notifications_none_rounded,
              Icons.person_outline_rounded,
            ],
            labels: [
              tr('Главная'),
              tr('Турниры'),
              tr('Бронь'),
              tr('Оповещения'),
              tr('Профиль'),
            ],
            index: tab,
            dotIndex: store.unread ? 3 : null,
            onTap: (i) {
              store.tab.value = i;
              if (i == 3) store.markRead();
            },
          ),
        );
      },
    );
  }
}
