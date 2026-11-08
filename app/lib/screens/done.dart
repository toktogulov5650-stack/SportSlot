import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class DoneScreen extends StatelessWidget {
  final Booking booking;
  final Venue venue;
  const DoneScreen({super.key, required this.booking, required this.venue});

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[venue.sport]!;
    final n = booking.hours.length;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.4, end: 1),
                duration: const Duration(milliseconds: 550),
                curve: Curves.elasticOut,
                builder: (_, s, child) => Transform.scale(scale: s, child: child),
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: m.g,
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: [
                      BoxShadow(color: m.glow, blurRadius: 34, offset: const Offset(0, 20), spreadRadius: -10)
                    ],
                  ),
                  child: const Icon(Icons.check_rounded, size: 48, color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
              Text('Забронировано', style: ts(30, w: FontWeight.w800, ls: -0.8)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  children: [
                    KV('Код брони', booking.code),
                    KV('Площадка', venue.name),
                    KV('Когда',
                        '${fmtDate(booking.day)}, ${hh(booking.hours.first)}–${hh(booking.hours.last + 1)}'),
                    KV('Продолжительность', '$n ${hoursWord(n)}'),
                    KV('Сумма', money(booking.price), last: true),
                  ],
                ),
              ),
              const Spacer(),
              GradBtn(
                text: 'Мои брони',
                gradient: m.g,
                glow: m.glow,
                onTap: () {
                  store.tab.value = 1;
                  Navigator.popUntil(context, (r) => r.isFirst);
                },
              ),
              const SizedBox(height: 12),
              SoftBtn(
                text: 'На главную',
                onTap: () {
                  store.tab.value = 0;
                  Navigator.popUntil(context, (r) => r.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
