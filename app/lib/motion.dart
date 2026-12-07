import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Отключены ли анимации в системе (доступность). Тогда всё показываем сразу.
bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Нажимаемый элемент: слегка уменьшается под пальцем и даёт лёгкую вибрацию.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  const Pressable({super.key, required this.child, this.onTap, this.scale = 0.97, this.haptic = true});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool down = false;

  void _set(bool v) {
    if (widget.onTap != null && down != v) setState(() => down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: () {
        if (widget.haptic) HapticFeedback.selectionClick();
        widget.onTap!();
      },
      child: AnimatedScale(
        scale: down && !reduceMotion(context) ? widget.scale : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Плавное появление снизу. Элементы списка с разным [index] появляются по очереди.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final Animation<double> curve = CurvedAnimation(parent: c, curve: Curves.easeOutCubic);
  bool started = false;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: widget.index.clamp(0, 8) * 45);
    Future.delayed(delay, () {
      if (mounted) {
        started = true;
        c.forward();
      }
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return widget.child;
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(curve),
        child: widget.child,
      ),
    );
  }
}

/// Серый «скелетон» на месте контента, пока он загружается: мягко мерцает.
class Skeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  const Skeleton({super.key, this.width, required this.height, this.radius = Rd.m});

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return AnimatedBuilder(
      animation: c,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(AppColors.soft, const Color(0xFFE6E8F1), still ? 0.5 : Curves.easeInOut.transform(c.value)),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Заготовка карточки площадки на время загрузки списка.
class VenueCardSkeleton extends StatelessWidget {
  const VenueCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeleton(height: 168, radius: Rd.l),
        SizedBox(height: Sp.m),
        Row(
          children: [
            Skeleton(width: 150, height: 18, radius: 6),
            Spacer(),
            Skeleton(width: 40, height: 18, radius: 6),
          ],
        ),
        SizedBox(height: Sp.s),
        Skeleton(width: 220, height: 13, radius: 6),
        SizedBox(height: Sp.s),
        Skeleton(width: 110, height: 13, radius: 6),
      ],
    );
  }
}

/// Заготовка сетки часов.
class SlotsSkeleton extends StatelessWidget {
  const SlotsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Sp.s + 2,
      runSpacing: Sp.s + 2,
      children: List.generate(
          10, (_) => const Skeleton(width: 70, height: 44, radius: Rd.m)),
    );
  }
}
