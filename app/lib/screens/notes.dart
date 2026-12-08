import 'package:flutter/material.dart';

import '../l10n.dart';
import '../motion.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(Sp.l, Sp.l, Sp.l, Sp.xl),
        children: [
          Text(tr('Билдирмелер'), style: ts(28, w: FontWeight.w800, ls: -0.8, h: 1.15)),
          const SizedBox(height: 22),
          if (store.myNotes.isEmpty)
            Empty(
              icon: Icons.notifications_none_rounded,
              text: tr('Азырынча тынч'),
              hint: tr('Бул жерде брондор жана жаңылыктар пайда болот'),
            )
          else
            for (final (i, n) in store.myNotes.indexed) ...[
              FadeSlideIn(
                index: i,
                child: OutCard(
                child: Row(
                  children: [
                    IconTile(sportMeta[n.sport]!, size: 48),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr(n.title), style: ts(15, w: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(tr(n.text), style: ts(13, c: AppColors.ink2)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(ago(n.at), style: ts(12, w: FontWeight.w600, c: AppColors.ink2)),
                  ],
                ),
              ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
