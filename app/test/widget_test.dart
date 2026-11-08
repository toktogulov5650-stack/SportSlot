import 'package:flutter_test/flutter_test.dart';
import 'package:sportslot/models.dart';
import 'package:sportslot/store.dart';


void main() {
  test('площадка разбирается из ответа сервера', () {
    final v = Venue.fromJson({
      'id': 1, 'sport': 'Футбол', 'name': 'Green Arena', 'address': 'ул. Спортивная, 10',
      'price': 1200, 'rating': 4.9, 'surface': 'Газон', 'capacity': '10×10',
      'open_hour': 10, 'close_hour': 22, 'is_active': true, 'is_favorite': true,
      'next_free': {'date': '2026-10-30', 'hour': 16},
    });
    expect(v.addr, 'ул. Спортивная, 10');
    expect(v.hours.length, 12);
    expect(v.favorite, isTrue);
    expect(v.nextFree!.hour, 16);
    expect(v.ratingLabel, '★ 4.9');
  });

  test('новая площадка без рейтинга и свободного времени', () {
    final v = Venue.fromJson({
      'id': 2, 'sport': 'Теннис', 'name': 'Корт', 'address': 'ул. 1', 'price': 900,
      'rating': 0, 'surface': 'Хард', 'capacity': '2–4', 'open_hour': 9, 'close_hour': 21,
      'is_active': true, 'next_free': null,
    });
    expect(v.ratingLabel, 'Новая');
    expect(v.nextFree, isNull);
    expect(v.favorite, isFalse);
  });

  test('бронь на несколько часов превращается в список часов', () {
    final b = Booking.fromJson({
      'id': 5, 'code': 'SS-1234', 'venue_id': 1, 'venue_name': 'Green Arena', 'sport': 'Футбол',
      'date': '2026-10-30', 'start_hour': 18, 'hours_count': 3, 'price': 3600,
      'status': 'active', 'cancelled_by': '', 'reason': '', 'user_name': 'Айбек',
      'user_email': 'aibek@gmail.com',
    });
    expect(b.hours, [18, 19, 20]);
    expect(b.end.hour, 21);
    expect(b.cancelledBy, isNull);
    expect(b.venueName, 'Green Arena');
  });

  test('отменённая владельцем бронь хранит причину', () {
    final b = Booking.fromJson({
      'id': 6, 'code': 'SS-1', 'venue_id': 1, 'venue_name': 'A', 'sport': 'Футбол',
      'date': '2026-10-30', 'start_hour': 10, 'hours_count': 1, 'price': 1000,
      'status': 'cancelled', 'cancelled_by': 'owner', 'reason': 'Ремонт площадки',
      'user_name': 'Айбек', 'user_email': 'a@gmail.com',
    });
    expect(b.cancelledBy, 'owner');
    expect(b.reason, 'Ремонт площадки');
    expect(b.upcoming, isFalse);
  });

  test('уведомление и пользователь', () {
    final n = Note.fromJson({
      'id': 1, 'title': 'Бронь подтверждена', 'text': 'Green Arena', 'sport': 'Футбол',
      'is_read': false, 'created_at': '2026-10-29T10:00:00+06:00',
    });
    expect(n.read, isFalse);
    final u = AppUser.fromJson({'id': 3, 'name': 'Руслан', 'email': 'r@gmail.com', 'role': 'owner'});
    expect(u.isOwner, isTrue);
    expect(u.id, '3');
  });

  test('часы дня разбираются со статусами', () {
    expect(SlotInfo.fromJson({'hour': 10, 'state': 'free'}).state, SlotState.free);
    expect(SlotInfo.fromJson({'hour': 11, 'state': 'booked', 'booking_id': 4}).bookingId, 4);
    expect(SlotInfo.fromJson({'hour': 12, 'state': 'blocked'}).state, SlotState.blocked);
    expect(SlotInfo.fromJson({'hour': 13, 'state': 'past'}).state, SlotState.past);
  });

  test('проверка регистрации на устройстве', () {
    final s = AppStore();
    expect(s.checkRegistration('А', 'a@gmail.com', '123456'), isNotNull);
    expect(s.checkRegistration('Аня', 'не-email', '123456'), isNotNull);
    expect(s.checkRegistration('Аня', 'anya@gmail.com', '123'), isNotNull);
    expect(s.checkRegistration('Аня', ' Anya@Gmail.com ', '123456'), isNull);
  });

  test('email приводится к нижнему регистру, деньги и часы форматируются', () {
    expect(normEmail('  Aibek@Gmail.COM '), 'aibek@gmail.com');
    expect(money(1200), '1 200 сом');
    expect(hoursWord(1), 'час');
    expect(hoursWord(3), 'часа');
    expect(hh(9), '09:00');
  });
}
