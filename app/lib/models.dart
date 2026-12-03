import 'l10n.dart';
import 'config.dart';

const sports = ['Футбол', 'Теннис', 'Волейбол', 'Баскетбол'];
const surfaces = ['Газон', 'Искусств.', 'Паркет', 'Хард'];


class AppUser {
  final String id, name, email, role;
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isOwner => role == 'owner';

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'email': email, 'role': role};

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: '${j['id']}',
        name: j['name'],
        email: j['email'],
        role: j['role'],
      );
}

class NextFree {
  final String date;
  final int hour;
  const NextFree(this.date, this.hour);
}

class Venue {
  final int id;
  String sport, name, addr, surf, cap;
  int price, open, close;
  double rate;
  bool active, favorite;
  NextFree? nextFree;
  String? photoUrl;
  String phone;

  Venue({
    required this.id,
    required this.sport,
    required this.name,
    required this.addr,
    required this.price,
    this.rate = 0,
    this.surf = 'Газон',
    this.cap = '5×5',
    this.open = 10,
    this.close = 22,
    this.active = true,
    this.favorite = false,
    this.nextFree,
    this.photoUrl,
    this.phone = '',
  });

  List<int> get hours => List.generate(close - open, (i) => open + i);
  String get ratingLabel => rate == 0 ? tr('Новая') : '★ $rate';

  factory Venue.fromJson(Map<String, dynamic> j) {
    final nf = j['next_free'] as Map<String, dynamic>?;
    final photo = j['photo_url'] as String?;
    return Venue(
      id: j['id'],
      sport: j['sport'],
      name: j['name'],
      addr: j['address'],
      price: j['price'],
      rate: (j['rating'] as num).toDouble(),
      surf: j['surface'],
      cap: j['capacity'],
      open: j['open_hour'],
      close: j['close_hour'],
      active: j['is_active'],
      favorite: j['is_favorite'] ?? false,
      nextFree: nf == null ? null : NextFree(nf['date'], nf['hour']),
      photoUrl: photo == null ? null : '$apiBaseUrl$photo',
      phone: (j['phone'] as String?) ?? '',
    );
  }
}

class Booking {
  final int id, venueId, price;
  final String code, sport, dk, venueName, userName, userEmail;
  final List<int> hours;
  String status;
  String? cancelledBy;
  String? reason;

  Booking({
    required this.id,
    required this.code,
    required this.venueId,
    required this.venueName,
    required this.sport,
    required this.dk,
    required this.hours,
    required this.price,
    required this.userName,
    required this.userEmail,
    this.status = 'active',
    this.cancelledBy,
    this.reason,
  });

  DateTime get day {
    final p = dk.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  DateTime get start => DateTime(day.year, day.month, day.day, hours.first);
  DateTime get end => DateTime(day.year, day.month, day.day, hours.last + 1);
  bool get upcoming => status == 'active' && end.isAfter(DateTime.now());

  factory Booking.fromJson(Map<String, dynamic> j) {
    final start = j['start_hour'] as int;
    final count = j['hours_count'] as int;
    String? orNull(dynamic v) => (v == null || v == '') ? null : '$v';
    return Booking(
      id: j['id'],
      code: j['code'],
      venueId: j['venue_id'],
      venueName: j['venue_name'],
      sport: j['sport'],
      dk: j['date'],
      hours: List.generate(count, (i) => start + i),
      price: j['price'],
      userName: j['user_name'],
      userEmail: j['user_email'],
      status: j['status'],
      cancelledBy: orNull(j['cancelled_by']),
      reason: orNull(j['reason']),
    );
  }
}

class Note {
  final String title, text, sport;
  final int at;
  bool read;
  Note(this.title, this.text, this.sport, this.at, {this.read = false});

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        j['title'],
        j['text'],
        j['sport'],
        DateTime.parse(j['created_at']).millisecondsSinceEpoch,
        read: j['is_read'],
      );
}
