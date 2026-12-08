import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../amenities.dart';
import '../l10n.dart';
import '../models.dart';
import '../sport_art.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

const _caps = ['2–4', '5×5', '6×6', '7×7', '10×10', '11×11'];

class VenueFormScreen extends StatefulWidget {
  final Venue? venue;
  const VenueFormScreen({super.key, this.venue});

  @override
  State<VenueFormScreen> createState() => _VenueFormScreenState();
}

class _VenueFormScreenState extends State<VenueFormScreen> {
  late final name = TextEditingController(text: widget.venue?.name ?? '');
  late final addr = TextEditingController(text: widget.venue?.addr ?? '');
  late final phone = TextEditingController(text: widget.venue?.phone ?? '');
  late final price =
      TextEditingController(text: widget.venue?.price.toString() ?? '');
  late String sport = widget.venue?.sport ?? 'Футбол';
  late String surf = widget.venue?.surf ?? 'Газон';
  late String cap = widget.venue?.cap ?? '5×5';
  late final Set<String> amenities = {...?widget.venue?.amenities};
  late int open = widget.venue?.open ?? 10;
  late int close = widget.venue?.close ?? 22;
  String? error;

  bool get edit => widget.venue != null;

  @override
  void dispose() {
    name.dispose();
    addr.dispose();
    phone.dispose();
    price.dispose();
    super.dispose();
  }

  bool saving = false;
  Uint8List? newPhoto;
  bool removePhoto = false;

  String? get currentPhotoUrl => removePhoto ? null : widget.venue?.photoUrl;

  Future<void> pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 78,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      newPhoto = bytes;
      removePhoto = false;
    });
  }

  void clearPhoto() => setState(() {
        newPhoto = null;
        removePhoto = widget.venue?.photoUrl != null;
      });

  Future<void> save() async {
    if (saving) return;
    final p = int.tryParse(price.text.trim());
    String? err;
    if (name.text.trim().length < 2) {
      err = tr('Аянтчанын аталышын киргизиңиз');
    } else if (addr.text.trim().length < 3) {
      err = tr('Дарегин киргизиңиз');
    } else if (phone.text.replaceAll(RegExp(r'\D'), '').length < 9) {
      err = tr('Телефон номерин киргизиңиз');
    } else if (p == null || p < 100 || p > 100000) {
      err = tr('Саатына баасы — 100дөн 100 000 сомго чейин');
    } else if (close <= open) {
      err = tr('Жабылуу убактысы ачылуу убактысынан кийин болушу керек');
    }
    if (err != null) {
      setState(() => error = err);
      return;
    }
    setState(() {
      error = null;
      saving = true;
    });
    final (saved, serverError) = await store.saveVenue(widget.venue, {
      'name': name.text.trim(),
      'sport': sport,
      'address': addr.text.trim(),
      'phone': phone.text.trim(),
      'price': p,
      'surface': surf,
      'capacity': cap,
      'amenities': amenities.toList(),
      'open_hour': open,
      'close_hour': close,
    });
    if (!mounted) return;
    if (serverError != null || saved == null) {
      setState(() {
        saving = false;
        error = serverError;
      });
      return;
    }
    String? photoError;
    if (newPhoto != null) {
      photoError = await store.uploadVenuePhoto(saved, newPhoto!);
    } else if (removePhoto && saved.photoUrl != null) {
      photoError = await store.deleteVenuePhoto(saved);
    }
    if (!mounted) return;
    final msg = photoError != null
        ? trf('Аянтча сакталды, бирок сүрөт жүктөлгөн жок: {e}', {'e': photoError})
        : (edit ? tr('Өзгөртүүлөр сакталды') : tr('Аянтча кошулду'));
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(
      content: Text(msg,
          textAlign: TextAlign.center,
          style: ts(14, w: FontWeight.w600, c: Colors.white)),
      backgroundColor: AppColors.ink,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(40, 0, 40, 100),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      duration: const Duration(milliseconds: 2000),
    ));
  }

  void askDelete() {
    final v = widget.venue!;
    showSheet(context, (sheetCtx) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Аянтча өчүрүлсүнбү?'), style: ts(26, w: FontWeight.w800, ls: -0.6)),
          const SizedBox(height: 10),
          Text(trf('«{name}» жана ал боюнча бардык брондордун тарыхы калыбына келтирилбестен өчүрүлөт.', {'name': v.name}),
              style: ts(14, c: AppColors.ink2, h: 1.6)),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () async {
              Navigator.pop(sheetCtx);
              final err = await store.deleteVenue(v);
              if (!mounted) return;
              if (err != null) {
                toast(context, err);
              } else {
                Navigator.pop(context);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFF8A8F), Color(0xFFEF4D55)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(tr('Ооба, өчүрүү'),
                  textAlign: TextAlign.center,
                  style: ts(16, w: FontWeight.w700, c: Colors.white)),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(sheetCtx),
            child: Text(tr('Калтыруу'), style: ts(14, w: FontWeight.w600, c: AppColors.ink2)),
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[sport]!;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SquareBtn(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.chevron_left_rounded,
                      size: 28, color: AppColors.ink),
                ),
                Text(edit ? tr('Түзөтүү') : tr('Жаңы аянтча'),
                    style: ts(17, w: FontWeight.w700)),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 22),
            Stack(
              children: [
                SportArt(sport: sport, height: 132),
                Positioned(
                  left: Sp.m,
                  right: Sp.m,
                  bottom: Sp.m,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ListenableBuilder(
                      listenable: name,
                      builder: (_, _) => Container(
                        constraints: const BoxConstraints(maxWidth: 280),
                        padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(Rd.pill),
                        ),
                        child: Text(
                          name.text.trim().isEmpty ? tr('Аянтчанын аталышы') : name.text.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(13, w: FontWeight.w600, c: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            AppField(controller: name, label: tr('Аталышы'), hint: tr('Мисалы, Green Arena')),
            const SizedBox(height: 16),
            Text(tr('Спорт түрү'), style: ts(13, w: FontWeight.w600, c: AppColors.ink2)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in sports)
                  PickChip(s,
                      on: sport == s,
                      gradient: sportMeta[s]!.g,
                      onTap: () => setState(() => sport = s)),
              ],
            ),
            const SizedBox(height: 16),
            AppField(controller: addr, label: tr('Дареги'), hint: tr('Көчө, үй')),
            const SizedBox(height: 16),
            AppField(
              controller: phone,
              label: tr('Байланыш телефону'),
              hint: '+996 700 123 456',
              keyboard: TextInputType.phone,
              maxLength: 20,
            ),
            const SizedBox(height: 16),
            AppField(
              controller: price,
              label: tr('Саатына баасы'),
              prefix: tr('сом'),
              hint: '1200',
              keyboard: TextInputType.number,
              maxLength: 6,
            ),
            const SizedBox(height: 16),
            Text(tr('Иш убактысы'), style: ts(13, w: FontWeight.w600, c: AppColors.ink2)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _stepper(tr('Ачылышы'), open, 6, 20,
                      (v) => setState(() {
                            open = v;
                            if (close <= open) close = open + 1;
                          })),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _stepper(tr('Жабылышы'), close, open + 1, 24,
                      (v) => setState(() => close = v)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(tr('Каптама'), style: ts(13, w: FontWeight.w600, c: AppColors.ink2)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in surfaces)
                  PickChip(tr(s),
                      on: surf == s,
                      gradient: m.g,
                      onTap: () => setState(() => surf = s)),
              ],
            ),
            const SizedBox(height: 16),
            Text(tr('Оюн форматы'), style: ts(13, w: FontWeight.w600, c: AppColors.ink2)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _caps)
                  PickChip(s,
                      on: cap == s,
                      gradient: m.g,
                      onTap: () => setState(() => cap = s)),
              ],
            ),
            const SizedBox(height: 16),
            Text(tr('Ыңгайлуулуктар'), style: ts(13, w: FontWeight.w600, c: AppColors.ink2)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in amenityKeys)
                  PickChip(tr(amenityMeta[k]!.$2),
                      on: amenities.contains(k),
                      gradient: m.g,
                      onTap: () => setState(() {
                            amenities.contains(k) ? amenities.remove(k) : amenities.add(k);
                          })),
              ],
            ),
            const SizedBox(height: 16),
            Text(tr('Аянтчанын сүрөтү'), style: ts(13, w: FontWeight.w600, c: AppColors.ink2)),
            const SizedBox(height: 10),
            _photoBlock(),
            if (error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.danger, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(error!,
                          style: ts(13, w: FontWeight.w600, c: AppColors.danger)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            GradBtn(
              text: saving
                  ? tr('Күтө туруңуз…')
                  : (edit ? tr('Сактоо') : tr('Аянтча кошуу')),
              gradient: m.g,
              glow: m.glow,
              onTap: save,
            ),
            if (edit) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: askDelete,
                  child: Text(tr('Аянтчаны өчүрүү'),
                      style: ts(14, w: FontWeight.w700, c: AppColors.danger)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _photoBlock() {
    final url = currentPhotoUrl;
    if (newPhoto == null && url == null) {
      return GestureDetector(
        onTap: pickPhoto,
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.soft,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_photo_alternate_outlined,
                  size: 30, color: AppColors.ink2),
              const SizedBox(height: 8),
              Text(tr('Сүрөт кошуу'),
                  style: ts(14, w: FontWeight.w700, c: AppColors.ink2)),
              const SizedBox(height: 2),
              Text(tr('JPG, PNG же WebP, 5 МБга чейин'), style: ts(12, c: AppColors.ink2)),
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 190,
        child: Stack(
          fit: StackFit.expand,
          children: [
            newPhoto != null
                ? Image.memory(newPhoto!, fit: BoxFit.cover)
                : Image.network(
                    url!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(color: AppColors.soft),
                  ),
            Positioned(
              right: 10,
              bottom: 10,
              child: Row(
                children: [
                  _pill(tr('Алмаштыруу'), Icons.edit_rounded, pickPhoto),
                  const SizedBox(width: 8),
                  _pill(tr('Алып салуу'), Icons.delete_outline_rounded, clearPhoto),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, IconData icon, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.ink),
              const SizedBox(width: 6),
              Text(text, style: ts(12, w: FontWeight.w700)),
            ],
          ),
        ),
      );

  Widget _stepper(String label, int value, int min, int max, ValueChanged<int> on) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _round(Icons.remove_rounded, value > min ? () => on(value - 1) : null),
          Expanded(
            child: Column(
              children: [
                Text(label, style: ts(11, c: AppColors.ink2)),
                Text(hh(value), style: ts(15, w: FontWeight.w800)),
              ],
            ),
          ),
          _round(Icons.add_rounded, value < max ? () => on(value + 1) : null),
        ],
      ),
    );
  }

  Widget _round(IconData icon, VoidCallback? onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon,
              size: 20, color: onTap == null ? AppColors.ink3 : AppColors.ink),
        ),
      );
}
