import 'package:flutter/material.dart';

import '../l10n.dart';
import '../screens/profile.dart';
import '../store.dart';
import '../widgets.dart';
import 'owner_bookings.dart';
import 'owner_schedule.dart';
import 'owner_tournaments.dart';
import 'owner_venues.dart';

class OwnerShell extends StatelessWidget {
  const OwnerShell({super.key});

  static const _pages = [
    OwnerVenuesScreen(),
    OwnerScheduleScreen(),
    OwnerBookingsScreen(),
    OwnerTournamentsScreen(),
    ProfileScreen(),
  ];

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
              Icons.storefront_rounded,
              Icons.event_available_rounded,
              Icons.receipt_long_rounded,
              Icons.emoji_events_rounded,
              Icons.person_rounded,
            ],
            outlines: const [
              Icons.storefront_outlined,
              Icons.event_available_outlined,
              Icons.receipt_long_outlined,
              Icons.emoji_events_outlined,
              Icons.person_outline_rounded,
            ],
            labels: [
              tr('Аянтчалар'),
              tr('Жадыбал'),
              tr('Брондор'),
              tr('Турнирлер'),
              tr('Профиль'),
            ],
            index: tab,
            dotIndex: store.unread ? 2 : null,
            onTap: (i) {
              store.tab.value = i;
              if (i == 2) store.markRead();
            },
          ),
        );
      },
    );
  }
}
