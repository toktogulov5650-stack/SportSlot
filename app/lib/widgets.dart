import 'package:flutter/material.dart';

import 'motion.dart';
import 'sport_art.dart';
import 'theme.dart';

class SquareBtn extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;
  const SquareBtn({super.key, required this.child, this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(color: Color(0x0A1D1F2B), blurRadius: 14, offset: Offset(0, 4))
            ],
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class GradBtn extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final LinearGradient gradient;
  final Color glow;
  final bool expand;
  final double vPad;
  const GradBtn({
    super.key,
    required this.text,
    required this.onTap,
    required this.gradient,
    required this.glow,
    this.expand = true,
    this.vPad = 17,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(vertical: vPad, horizontal: expand ? 0 : 22),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: glow, blurRadius: 24, offset: const Offset(0, 14), spreadRadius: -10)
          ],
        ),
        child: Text(text,
            textAlign: TextAlign.center,
            style: ts(16, w: FontWeight.w700, c: Colors.white)),
      ),
    );
  }
}

class SoftBtn extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const SoftBtn({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            textAlign: TextAlign.center,
            style: ts(16, w: FontWeight.w700)),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color color, light;
  const Tag(this.text, {super.key, required this.color, required this.light});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(color: light, borderRadius: BorderRadius.circular(100)),
      child: Text(text, style: ts(13, w: FontWeight.w600, c: readable(color, light))),
    );
  }
}

class IconTile extends StatelessWidget {
  final SportMeta m;
  final double size;
  const IconTile(this.m, {super.key, this.size = 54});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: m.light,
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Icon(m.icon, color: readable(m.color, m.light, min: 3), size: size * 0.52),
    );
  }
}

/// Пустой экран: мягкая иллюстрация, заголовок, подсказка и при необходимости кнопка действия.
class Empty extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? hint;
  final Widget? action;
  const Empty({super.key, required this.icon, required this.text, this.hint, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: Sp.l),
      child: Column(
        children: [
          SizedBox(
            width: 132,
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: const BoxDecoration(color: AppColors.priLight, shape: BoxShape.circle),
                ),
                Positioned(
                  top: 4,
                  right: 10,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                        color: AppColors.pri.withValues(alpha: 0.18), shape: BoxShape.circle),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 6,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.35), shape: BoxShape.circle),
                  ),
                ),
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(icon, size: 34, color: AppColors.pri),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.l),
          Text(text,
              textAlign: TextAlign.center, style: ts(17, w: FontWeight.w700, ls: -0.2)),
          if (hint != null) ...[
            const SizedBox(height: Sp.s),
            Text(hint!,
                textAlign: TextAlign.center, style: ts(14, c: AppColors.ink2, h: 1.45)),
          ],
          if (action != null) ...[const SizedBox(height: Sp.xl), action!],
        ],
      ),
    );
  }
}

class Sec extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Color? actionColor;
  const Sec(this.title, {super.key, this.action, this.onAction, this.actionColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: ts(17, w: FontWeight.w700, ls: -0.2)),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(action!,
                style: ts(14, c: actionColor ?? AppColors.ink2)),
          ),
      ],
    );
  }
}

class OutCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  const OutCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.line),
          boxShadow: const [
            BoxShadow(color: Color(0x081D1F2B), blurRadius: 20, offset: Offset(0, 6))
          ],
        ),
        child: child,
      ),
    );
  }
}

void showSheet(BuildContext context, Widget Function(BuildContext) builder) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36))),
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                    color: AppColors.line, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            const SizedBox(height: 16),
            builder(c),
          ],
        ),
      ),
    ),
  );
}

class KV extends StatelessWidget {
  final String k, v;
  final bool last;
  const KV(this.k, this.v, {super.key, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: ts(15, c: AppColors.ink2)),
          Flexible(
            child: Text(v,
                textAlign: TextAlign.right,
                style: ts(15, w: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

void toast(BuildContext context, String text) {
  final m = ScaffoldMessenger.of(context);
  m.clearSnackBars();
  m.showSnackBar(SnackBar(
    content: Text(text,
        textAlign: TextAlign.center,
        style: ts(14, w: FontWeight.w600, c: Colors.white)),
    backgroundColor: AppColors.ink,
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.fromLTRB(40, 0, 40, 100),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
    duration: const Duration(milliseconds: 2000),
  ));
}

class AppField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint, prefix;
  final bool obscure;
  final TextInputType? keyboard;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefix,
    this.obscure = false,
    this.keyboard,
    this.maxLength,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ts(13, w: FontWeight.w600, c: AppColors.ink2)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.soft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              if (prefix != null) ...[
                Text(prefix!, style: ts(15, w: FontWeight.w700)),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboard,
                  maxLength: maxLength,
                  onChanged: onChanged,
                  cursorColor: AppColors.pri,
                  style: ts(15, w: FontWeight.w600),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    hintText: hint,
                    hintStyle: ts(15, c: AppColors.ink3),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PickChip extends StatelessWidget {
  final String text;
  final bool on;
  final VoidCallback onTap;
  final LinearGradient? gradient;
  const PickChip(this.text,
      {super.key, required this.on, required this.onTap, this.gradient});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: Sp.l),
        decoration: BoxDecoration(
          gradient: on ? (gradient ?? sportMeta['Футбол']!.g) : null,
          color: on ? null : AppColors.soft,
          borderRadius: BorderRadius.circular(Rd.pill),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(text,
              style: ts(13, w: FontWeight.w600,
                  c: on ? Colors.white : AppColors.ink)),
        ),
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  final List<IconData> icons, outlines;
  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;
  final int? dotIndex;
  const BottomNav({
    super.key,
    required this.icons,
    required this.outlines,
    required this.labels,
    required this.index,
    required this.onTap,
    this.dotIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: List.generate(icons.length, (i) {
              final on = i == index;
              final color = on ? AppColors.pri : AppColors.ink2;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: on,
                  label: labels[i],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(on ? icons[i] : outlines[i], size: 24, color: color),
                            if (dotIndex == i)
                              Positioned(
                                top: -1,
                                right: -3,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: AppColors.orange,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: Sp.xs),
                        Text(labels[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ts(11, w: on ? FontWeight.w700 : FontWeight.w500, c: color)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Фото площадки. Пока оно грузится или если его нет, показывается иллюстрация вида спорта;
/// готовое фото плавно проявляется поверх.
class VenueImage extends StatelessWidget {
  final String? url;
  final String sport;
  final double? height, width;
  final BorderRadius borderRadius;
  VenueImage({
    super.key,
    this.url,
    this.sport = 'Футбол',
    this.height,
    this.width,
    double radius = Rd.l,
    BorderRadius? borderRadius,
  }) : borderRadius = borderRadius ?? BorderRadius.circular(radius);

  @override
  Widget build(BuildContext context) {
    final art = SportArt(sport: sport, height: height, borderRadius: borderRadius);
    if (url == null) return width == null ? art : SizedBox(width: width, child: art);
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: width ?? double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _ArtBackdrop(sport)),
            Image.network(
              url!,
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                child: child,
              ),
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtBackdrop extends CustomPainter {
  final String sport;
  _ArtBackdrop(this.sport);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = (sportMeta[sport] ?? sportMeta['Футбол']!).light);
  }

  @override
  bool shouldRepaint(covariant _ArtBackdrop old) => old.sport != sport;
}
