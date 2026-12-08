import 'l10n.dart';
import 'config.dart';

const sports = ['Футбол', 'Теннис', 'Волейбол', 'Баскетбол', 'Бильярд'];
const surfaces = ['Газон', 'Искусств.', 'Паркет', 'Хард', 'Сукно'];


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
  List<String> amenities;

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
    this.amenities = const [],
  });

  List<int> get hours => List.generate(close - open, (i) => open + i);
  String get ratingLabel => rate == 0 ? tr('Жаңы') : '★ $rate';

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
      amenities: ((j['amenities'] as List?) ?? const []).map((e) => '$e').toList(),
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


class Tournament {
  final int id, venueId, startHour, hoursCount, fee, maxPlayers;
  final String title, description, sport, venueName, venueAddr, venuePhone, dk, status;
  final bool finished;
  final String? photoUrl;
  int playersCount;
  bool joined;
  List<String> players;

  Tournament({
    required this.id,
    required this.title,
    required this.description,
    required this.sport,
    required this.venueId,
    required this.venueName,
    required this.venueAddr,
    required this.venuePhone,
    required this.dk,
    required this.startHour,
    required this.hoursCount,
    required this.fee,
    required this.maxPlayers,
    required this.status,
    required this.finished,
    this.photoUrl,
    this.playersCount = 0,
    this.joined = false,
    this.players = const [],
  });

  factory Tournament.fromJson(Map<String, dynamic> j) => Tournament(
        id: j['id'],
        title: j['title'],
        description: j['description'] ?? '',
        sport: j['sport'],
        venueId: j['venue_id'],
        venueName: j['venue_name'],
        venueAddr: j['venue_address'] ?? '',
        venuePhone: j['venue_phone'] ?? '',
        dk: j['date'],
        startHour: j['start_hour'],
        hoursCount: j['hours_count'],
        fee: j['fee'],
        maxPlayers: j['max_players'],
        status: j['status'],
        finished: j['is_finished'] ?? false,
        photoUrl: j['photo_url'] == null ? null : '$apiBaseUrl${j['photo_url']}',
        playersCount: j['players_count'] ?? 0,
        joined: j['joined'] ?? false,
        players: ((j['players'] as List?) ?? const []).map((e) => '$e').toList(),
      );

  DateTime get day {
    final p = dk.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  bool get cancelled => status == 'cancelled';
  bool get isOpen => !cancelled && !finished;
  bool get isFull => playersCount >= maxPlayers;
}


/// Беседа в списке чатов.
class Chat {
  final int id, venueId;
  final String venueName, sport, title, subtitle;
  String lastText;
  DateTime lastAt;
  bool lastMine;
  int unread;

  Chat({
    required this.id,
    required this.venueId,
    required this.venueName,
    required this.sport,
    required this.title,
    required this.subtitle,
    required this.lastText,
    required this.lastAt,
    required this.lastMine,
    required this.unread,
  });

  factory Chat.fromJson(Map<String, dynamic> j) => Chat(
        id: j['id'],
        venueId: j['venue_id'],
        venueName: j['venue_name'],
        sport: j['sport'],
        title: j['title'],
        subtitle: j['subtitle'] ?? '',
        lastText: j['last_text'] ?? '',
        lastAt: DateTime.parse(j['last_at']).toLocal(),
        lastMine: j['last_mine'] ?? false,
        unread: j['unread'] ?? 0,
      );
}

class ChatMessage {
  final int id;
  final String text;
  final bool mine;
  final DateTime at;
  ChatMessage(this.id, this.text, this.mine, this.at);

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        j['id'],
        j['text'],
        j['mine'] ?? false,
        DateTime.parse(j['created_at']).toLocal(),
      );
}

/// Цифры главного экрана владельца. Считает сервер (адрес /owner/stats/).
class OwnerStats {
  final int venuesTotal, venuesActive, today, weekRevenue;
  const OwnerStats({
    required this.venuesTotal,
    required this.venuesActive,
    required this.today,
    required this.weekRevenue,
  });

  factory OwnerStats.fromJson(Map<String, dynamic> j) => OwnerStats(
        venuesTotal: j['venues_total'],
        venuesActive: j['venues_active'],
        today: j['today'],
        weekRevenue: j['week_revenue'],
      );
}
