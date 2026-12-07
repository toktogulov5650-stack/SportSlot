import 'package:url_launcher/url_launcher.dart';

/// Открывает ссылку во внешнем приложении или браузере. false, если не получилось.
Future<bool> openUrl(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Поиск адреса на карте.
Uri mapsUri(String address) => Uri.https(
    'www.google.com', '/maps/search/', {'api': '1', 'query': address});

/// Событие для календаря Google: время местное, без часового пояса.
Uri calendarUri({
  required String title,
  required DateTime start,
  required DateTime end,
  String location = '',
  String details = '',
}) {
  String stamp(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}'
      'T${d.hour.toString().padLeft(2, '0')}${d.minute.toString().padLeft(2, '0')}00';
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': title,
    'dates': '${stamp(start)}/${stamp(end)}',
    'location': location,
    'details': details,
  });
}
