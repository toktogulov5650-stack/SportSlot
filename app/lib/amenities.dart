import 'package:flutter/material.dart';

/// Удобства площадки: ключ (его хранит сервер), значок и русский текст-ключ перевода.
const amenityKeys = ['parking', 'shower', 'lockers', 'lighting', 'cafe', 'wifi', 'seats', 'rental'];

const amenityMeta = <String, (IconData, String)>{
  'parking': (Icons.local_parking_rounded, 'Парковка'),
  'shower': (Icons.shower_rounded, 'Душ'),
  'lockers': (Icons.checkroom_rounded, 'Раздевалка'),
  'lighting': (Icons.lightbulb_outline_rounded, 'Освещение'),
  'cafe': (Icons.local_cafe_outlined, 'Кафе'),
  'wifi': (Icons.wifi_rounded, 'Wi-Fi'),
  'seats': (Icons.event_seat_outlined, 'Трибуна'),
  'rental': (Icons.sports_handball_rounded, 'Прокат инвентаря'),
};
