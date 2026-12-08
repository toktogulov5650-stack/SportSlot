import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';
import 'api.dart';
import 'models.dart';

const maxHours = 4;
const cancelBeforeMin = 60;

const monthsGen = [
  'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
  'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'
];
const monthsNom = [
  'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
  'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
];
const weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

DateTime dayAt(int offset) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day + offset);
}

String dkOf(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
String fmtDate(DateTime d) => dateLabel(d, monthsGen);
String hh(int h) => '${h.toString().padLeft(2, '0')}:00';
String money(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return '$b сом';
}

String hoursWord(int n) => hoursWordFor(n);

String normEmail(String input) => input.trim().toLowerCase();

bool isValidEmail(String e) =>
    RegExp(r'^[a-z0-9._%+\-]+@[a-z0-9.\-]+\.[a-z]{2,}$').hasMatch(e);

String ago(int ms) =>
    agoLabel(((DateTime.now().millisecondsSinceEpoch - ms) / 60000).round());

enum SlotState { past, free, blocked, booked }

class SlotInfo {
  final int hour;
  final SlotState state;
  final int? bookingId;
  final String? userName;
  const SlotInfo(this.hour, this.state, this.bookingId, this.userName);

  factory SlotInfo.fromJson(Map<String, dynamic> j) => SlotInfo(
        j['hour'],
        switch (j['state']) {
          'free' => SlotState.free,
          'booked' => SlotState.booked,
          'blocked' => SlotState.blocked,
          _ => SlotState.past,
        },
        j['booking_id'],
        j['user_name'],
      );
}

class AppStore extends ChangeNotifier {
  static const _sessionKey = 'sportslot.session';

  final tab = ValueNotifier<int>(0);
  final api = Api();

  AppUser? me;
  bool booting = true;
  bool loading = false;
  String? error;

  List<Venue> venues = [];

  List<Booking> bookings = [];
  List<Note> notes = [];
  List<Tournament> tournaments = [];
  List<Chat> chats = [];
  OwnerStats? ownerStats;
  Timer? _chatTimer;

  final Map<String, List<SlotInfo>> _slots = {};
  final Set<String> _loadingSlots = {};

  Venue? venue(int id) {
    for (final v in venues) {
      if (v.id == id) return v;
    }
    return null;
  }

  List<Venue> get activeVenues => venues.where((v) => v.active).toList();
  List<Venue> get ownerVenues => (me?.isOwner ?? false) ? venues : [];
  List<Booking> get myBookings => bookings;
  List<Booking> get ownerBookings => bookings;
  Set<int> get favs => venues.where((v) => v.favorite).map((v) => v.id).toSet();
  List<Note> get myNotes => notes;
  bool get unread => notes.any((n) => !n.read);
  int get chatUnread => chats.fold<int>(0, (s, c) => s + c.unread);

  Booking? bookingById(int? id) {
    for (final b in bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  String? nextFree(int venueId) {
    final nf = venue(venueId)?.nextFree;
    if (nf == null) return null;
    final d = DateTime.parse(nf.date);
    final diff = DateTime(d.year, d.month, d.day).difference(dayAt(0)).inDays;
    final label = diff == 0 ? tr('Сегодня') : diff == 1 ? tr('Завтра') : fmtDate(d);
    return '$label ${hh(nf.hour)}';
  }

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_sessionKey);
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        api.token = j['token'] as String;
        me = AppUser.fromJson(j['user'] as Map<String, dynamic>);
      }
    } catch (_) {}
    booting = false;
    notifyListeners();
    if (me != null) {
      unawaited(refreshAll());
      _startChatPolling();
    }
  }

  Future<void> _saveSession() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _sessionKey, jsonEncode({'token': api.token, 'user': me!.toJson()}));
    } catch (_) {}
  }

  Future<void> _startSession(dynamic r) async {
    api.token = r['token'] as String;
    me = AppUser.fromJson(r['user'] as Map<String, dynamic>);
    tab.value = 0;
    venues = [];
    bookings = [];
    notes = [];
    _slots.clear();
    error = null;
    await _saveSession();
    notifyListeners();
    unawaited(refreshAll());
    _startChatPolling();
  }

  Future<void> logout() async {
    _chatTimer?.cancel();
    _chatTimer = null;
    chats = [];
    api.token = null;
    me = null;
    ownerStats = null;
    tournaments = [];
    venues = [];
    bookings = [];
    notes = [];
    _slots.clear();
    error = null;
    tab.value = 0;
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_sessionKey);
    } catch (_) {}
    notifyListeners();
  }

  String? checkRegistration(String name, String emailInput, String password) {
    if (name.trim().length < 2) return tr('Введите имя');
    if (!isValidEmail(normEmail(emailInput))) return tr('Введите корректный email');
    if (password.length < 6) return tr('Пароль — минимум 6 символов');
    return null;
  }

  Future<String?> login(String emailInput, String password) async {
    try {
      final r = await api.post('/auth/login/', {
        'email': normEmail(emailInput),
        'password': password,
      });
      await _startSession(r);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> register(
      String name, String emailInput, String password, String role) async {
    final err = checkRegistration(name, emailInput, password);
    if (err != null) return err;
    try {
      final r = await api.post('/auth/register/', {
        'name': name.trim(),
        'email': normEmail(emailInput),
        'password': password,
        'role': role,
      });
      await _startSession(r);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<void> refreshAll({bool quiet = false}) async {
    if (me == null) return;
    if (!quiet) {
      loading = true;
      error = null;
      notifyListeners();
    }
    try {
      final results = await Future.wait([
        api.get(me!.isOwner ? '/owner/venues/' : '/venues/'),
        api.get('/bookings/'),
        api.get('/notifications/'),
        api.get(me!.isOwner ? '/owner/tournaments/' : '/tournaments/'),
      ]);
      venues = (results[0] as List)
          .map((e) => Venue.fromJson(e as Map<String, dynamic>))
          .toList();
      bookings = (results[1] as List)
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
      notes = (results[2] as List)
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList();
      tournaments = (results[3] as List)
          .map((e) => Tournament.fromJson(e as Map<String, dynamic>))
          .toList();
      error = null;
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await logout();
        return;
      }
      error = e.message;
    }
    if (me?.isOwner ?? false) await _loadOwnerStats();
    loading = false;
    notifyListeners();
  }

  /// Цифры владельца считает сервер. Если запрос не удался, на экране остаются прочерки.
  Future<void> _loadOwnerStats() async {
    try {
      final r = await api.get('/owner/stats/');
      ownerStats = OwnerStats.fromJson(r as Map<String, dynamic>);
    } on ApiException {
      ownerStats = null;
    }
  }

  // ---------------------------------------------------------------- чат
  void _startChatPolling() {
    _chatTimer?.cancel();
    unawaited(refreshChats());
    _chatTimer = Timer.periodic(const Duration(seconds: 10), (_) => refreshChats());
  }

  Future<void> refreshChats() async {
    if (me == null) return;
    try {
      final r = await api.get('/chats/') as List;
      chats = r.map((e) => Chat.fromJson(e as Map<String, dynamic>)).toList();
      notifyListeners();
    } on ApiException catch (e) {
      if (e.unauthorized) await logout();
    }
  }

  /// Игрок открывает беседу с владельцем площадки. Возвращает номер беседы.
  Future<(Chat?, String?)> openChat(Venue v) async {
    try {
      final r = await api.post('/chats/', {'venue': v.id});
      return (Chat.fromJson(r as Map<String, dynamic>), null);
    } on ApiException catch (e) {
      return (null, e.message);
    }
  }

  Future<List<ChatMessage>> fetchMessages(int chatId, {int after = 0}) async {
    final r = await api.get('/chats/$chatId/messages/${after > 0 ? '?after=$after' : ''}');
    return ((r['messages'] as List?) ?? const [])
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<(ChatMessage?, String?)> sendMessage(int chatId, String text) async {
    try {
      final r = await api.post('/chats/$chatId/messages/', {'text': text});
      unawaited(refreshChats());
      return (ChatMessage.fromJson(r as Map<String, dynamic>), null);
    } on ApiException catch (e) {
      return (null, e.message);
    }
  }

  // ---------------------------------------------------------------- турниры
  Tournament? tournamentById(int id) {
    for (final t in tournaments) {
      if (t.id == id) return t;
    }
    return null;
  }

  void _putTournament(Tournament t) {
    final i = tournaments.indexWhere((x) => x.id == t.id);
    if (i >= 0) {
      tournaments[i] = t;
    } else {
      tournaments.insert(0, t);
    }
  }

  Future<(Tournament?, String?)> _tournamentCall(Future<dynamic> Function() call) async {
    try {
      final t = Tournament.fromJson(await call() as Map<String, dynamic>);
      _putTournament(t);
      notifyListeners();
      return (t, null);
    } on ApiException catch (e) {
      return (null, e.message);
    }
  }

  /// Подробности турнира вместе со списком участников.
  Future<void> loadTournament(int id) async {
    await _tournamentCall(() => api.get('/tournaments/$id/'));
  }

  Future<(Tournament?, String?)> joinTournament(Tournament t) =>
      _tournamentCall(() => api.post('/tournaments/${t.id}/join/'));

  Future<(Tournament?, String?)> leaveTournament(Tournament t) =>
      _tournamentCall(() => api.post('/tournaments/${t.id}/leave/'));

  Future<(Tournament?, String?)> cancelTournament(Tournament t) async {
    final r = await _tournamentCall(() => api.post('/owner/tournaments/${t.id}/cancel/'));
    if (r.$1 != null) _slots.clear();
    return r;
  }

  Future<(Tournament?, String?)> createTournament(Map<String, dynamic> data) async {
    final r = await _tournamentCall(() => api.post('/owner/tournaments/', data));
    if (r.$1 != null) _slots.clear();
    return r;
  }

  Future<String?> uploadTournamentPhoto(Tournament t, Uint8List bytes) async =>
      (await _tournamentCall(() =>
              api.post('/owner/tournaments/${t.id}/photo/', {'image': base64Encode(bytes)})))
          .$2;

  Future<String?> deleteTournamentPhoto(Tournament t) async =>
      (await _tournamentCall(() => api.delete('/owner/tournaments/${t.id}/photo/'))).$2;

  void _afterChange() {
    _slots.clear();
    notifyListeners();
    unawaited(refreshAll(quiet: true));
  }

  String _slotKey(int venueId, int dayOffset) =>
      '$venueId|${dkOf(dayAt(dayOffset))}';

  bool hasSlots(int venueId, int dayOffset) =>
      _slots.containsKey(_slotKey(venueId, dayOffset));

  void ensureSlots(int venueId, int dayOffset) {
    final key = _slotKey(venueId, dayOffset);
    if (_slots.containsKey(key) || _loadingSlots.contains(key)) return;
    unawaited(loadSlots(venueId, dayOffset));
  }

  Future<void> loadSlots(int venueId, int dayOffset) async {
    final key = _slotKey(venueId, dayOffset);
    _loadingSlots.add(key);
    try {
      final r = await api.get(
          '/venues/$venueId/slots/?date=${dkOf(dayAt(dayOffset))}');
      _slots[key] = (r['slots'] as List)
          .map((e) => SlotInfo.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      error = e.message;
      _slots[key] = [];
    }
    _loadingSlots.remove(key);
    notifyListeners();
  }

  SlotInfo? slotInfo(int venueId, int dayOffset, int hour) {
    final list = _slots[_slotKey(venueId, dayOffset)];
    if (list == null) return null;
    for (final s in list) {
      if (s.hour == hour) return s;
    }
    return null;
  }

  SlotState slotState(int venueId, int dayOffset, int hour) =>
      slotInfo(venueId, dayOffset, hour)?.state ?? SlotState.past;

  bool isBusy(int venueId, int dayOffset, int hour) =>
      slotState(venueId, dayOffset, hour) != SlotState.free;

  int freeCount(int venueId, int dayOffset) =>
      (_slots[_slotKey(venueId, dayOffset)] ?? [])
          .where((s) => s.state == SlotState.free)
          .length;

  Future<void> toggleFav(int id) async {
    final v = venue(id);
    if (v == null) return;
    v.favorite = !v.favorite;
    notifyListeners();
    try {
      final r = await api.post('/venues/$id/favorite/');
      v.favorite = r['is_favorite'] as bool;
    } on ApiException {
      v.favorite = !v.favorite;
    }
    notifyListeners();
  }

  void markRead() {
    if (!unread) return;
    for (final n in notes) {
      n.read = true;
    }
    notifyListeners();
    api.post('/notifications/read/').catchError((_) {});
  }

  Future<(Booking?, String?)> book(
      Venue v, int dayOffset, List<int> hours) async {
    try {
      final r = await api.post('/bookings/', {
        'venue': v.id,
        'date': dkOf(dayAt(dayOffset)),
        'hours': hours,
      });
      final b = Booking.fromJson(r as Map<String, dynamic>);
      bookings.insert(0, b);
      _afterChange();
      return (b, null);
    } on ApiException catch (e) {
      _slots.remove(_slotKey(v.id, dayOffset));
      notifyListeners();
      return (null, e.message);
    }
  }

  void _replaceBooking(Booking b) {
    final i = bookings.indexWhere((x) => x.id == b.id);
    if (i >= 0) bookings[i] = b;
  }

  Future<String?> cancelByUser(Booking b) => _cancel(b, {});

  Future<String?> cancelByOwner(Booking b, String reason) =>
      _cancel(b, {'reason': reason});

  Future<String?> _cancel(Booking b, Map<String, dynamic> body) async {
    try {
      final r = await api.post('/bookings/${b.id}/cancel/', body);
      _replaceBooking(Booking.fromJson(r as Map<String, dynamic>));
      _afterChange();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<(Venue?, String?)> saveVenue(
      Venue? existing, Map<String, dynamic> data) async {
    try {
      final Venue saved;
      if (existing == null) {
        final r = await api.post('/owner/venues/', data);
        saved = Venue.fromJson(r as Map<String, dynamic>);
        venues.add(saved);
      } else {
        final r = await api.patch('/owner/venues/${existing.id}/', data);
        saved = Venue.fromJson(r as Map<String, dynamic>);
        final i = venues.indexWhere((v) => v.id == existing.id);
        if (i >= 0) venues[i] = saved;
      }
      _slots.clear();
      notifyListeners();
      return (saved, null);
    } on ApiException catch (e) {
      return (null, e.message);
    }
  }

  Future<String?> setVenueActive(Venue v, bool on) async =>
      (await saveVenue(v, {'is_active': on})).$2;

  Future<String?> uploadVenuePhoto(Venue v, Uint8List bytes) async {
    try {
      final r = await api.post(
          '/owner/venues/${v.id}/photo/', {'image': base64Encode(bytes)});
      _replaceVenue(Venue.fromJson(r as Map<String, dynamic>));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> deleteVenuePhoto(Venue v) async {
    try {
      final r = await api.delete('/owner/venues/${v.id}/photo/');
      _replaceVenue(Venue.fromJson(r as Map<String, dynamic>));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  void _replaceVenue(Venue updated) {
    final i = venues.indexWhere((v) => v.id == updated.id);
    if (i >= 0) venues[i] = updated;
    notifyListeners();
  }

  Future<String?> deleteVenue(Venue v) async {
    try {
      await api.delete('/owner/venues/${v.id}/');
      venues.removeWhere((x) => x.id == v.id);
      bookings.removeWhere((b) => b.venueId == v.id);
      _slots.clear();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> toggleBlock(Venue v, int dayOffset, int hour) async {
    try {
      await api.post('/owner/venues/${v.id}/block/', {
        'date': dkOf(dayAt(dayOffset)),
        'hour': hour,
      });
      await loadSlots(v.id, dayOffset);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}

final store = AppStore();
