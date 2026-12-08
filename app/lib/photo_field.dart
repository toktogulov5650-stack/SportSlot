import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'l10n.dart';
import 'theme.dart';

/// Выбор фото из галереи: пустая плитка «Добавить фото» или превью с кнопками «Заменить» и «Убрать».
/// Фото сжимается при выборе, сервер принимает JPG, PNG и WebP до 5 МБ.
class PhotoField extends StatelessWidget {
  final Uint8List? bytes;
  final String? url;
  final ValueChanged<Uint8List?> onChanged;
  final double height;
  const PhotoField({
    super.key,
    required this.bytes,
    required this.onChanged,
    this.url,
    this.height = 170,
  });

  Future<void> _pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 78,
    );
    if (file == null) return;
    onChanged(await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    if (bytes == null && url == null) {
      return GestureDetector(
        onTap: _pick,
        child: Container(
          height: 120,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.soft,
            borderRadius: BorderRadius.circular(Rd.l),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_photo_alternate_outlined,
                size: 30,
                color: AppColors.ink2,
              ),
              const SizedBox(height: Sp.s),
              Text(
                tr('Сүрөт кошуу'),
                style: ts(14, w: FontWeight.w700, c: AppColors.ink2),
              ),
              const SizedBox(height: 2),
              Text(
                tr('JPG, PNG же WebP, 5 МБга чейин'),
                style: ts(12, c: AppColors.ink2),
              ),
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(Rd.l),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            bytes != null
                ? Image.memory(bytes!, fit: BoxFit.cover)
                : Image.network(
                    url!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(color: AppColors.soft),
                  ),
            Positioned(
              right: Sp.s + 2,
              bottom: Sp.s + 2,
              child: Row(
                children: [
                  _pill(tr('Алмаштыруу'), Icons.edit_rounded, _pick),
                  const SizedBox(width: Sp.s),
                  _pill(
                    tr('Алып салуу'),
                    Icons.delete_outline_rounded,
                    () => onChanged(null),
                  ),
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
            borderRadius: BorderRadius.circular(Rd.pill),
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
}
