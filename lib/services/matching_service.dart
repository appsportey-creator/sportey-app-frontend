import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/location_zone.dart';
import '../models/player_availability.dart';
import '../models/match_group.dart';
import '../models/booking_request.dart';
import 'booking_service.dart';
import 'notification_service.dart';

class MatchingService extends ChangeNotifier {
  final List<PlayerAvailability> _availabilities = [];
  final List<MatchGroup> _matchGroups = [];
  final _uuid = const Uuid();

  MatchingService() {
    _seedMockPlayers();
  }

  List<PlayerAvailability> get availabilities => List.unmodifiable(_availabilities);
  List<MatchGroup> get matchGroups => List.unmodifiable(_matchGroups);

  PlayerAvailability? getMyAvailability(String userId) {
    try {
      return _availabilities.lastWhere(
        (a) => a.userId == userId && a.status == AvailabilityStatus.waiting,
      );
    } catch (_) {
      return null;
    }
  }

  MatchGroup? getMyMatchGroup(String userId) {
    try {
      return _matchGroups.lastWhere((g) => g.playerIds.contains(userId));
    } catch (_) {
      return null;
    }
  }

  Future<void> submitAvailability({
    required String userId,
    required String userName,
    required String sport,
    required List<LocationZone> zones,
    required DateTime date,
    required TimeOfDay startTime,
    required int duration,
    required int gameSize,
    required BookingService bookingService,
  }) async {
    // Cancel any existing waiting entry for this user
    for (int i = 0; i < _availabilities.length; i++) {
      if (_availabilities[i].userId == userId &&
          _availabilities[i].status == AvailabilityStatus.waiting) {
        _availabilities[i] = _availabilities[i].copyWith(
          status: AvailabilityStatus.cancelled,
        );
      }
    }

    final availability = PlayerAvailability(
      id: _uuid.v4(),
      userId: userId,
      userName: userName,
      sport: sport,
      zones: zones,
      date: date,
      startTime: startTime,
      duration: duration,
      gameSize: gameSize,
      status: AvailabilityStatus.waiting,
      createdAt: DateTime.now(),
    );

    _availabilities.add(availability);
    notifyListeners();

    await _tryMatch(availability, bookingService);
  }

  Future<void> cancelAvailability(String userId) async {
    for (int i = 0; i < _availabilities.length; i++) {
      if (_availabilities[i].userId == userId &&
          _availabilities[i].status == AvailabilityStatus.waiting) {
        _availabilities[i] = _availabilities[i].copyWith(
          status: AvailabilityStatus.cancelled,
        );
      }
    }
    notifyListeners();
  }

  void onBookingApproved(BookingRequest booking) {
    final idx = _matchGroups.indexWhere((g) => g.bookingRequestId == booking.id);
    if (idx < 0) return;

    _matchGroups[idx] = _matchGroups[idx].copyWith(status: MatchGroupStatus.confirmed);
    notifyListeners();

    final d = booking.date;
    final t = booking.timeSlot;
    final dateStr =
        '${d.day}/${d.month}/${d.year} at ${t.hour}:${t.minute.toString().padLeft(2, '0')}';
    NotificationService.showGameConfirmed(booking.venueName, dateStr);
  }

  Future<void> _tryMatch(
      PlayerAvailability submitted, BookingService bookingService) async {
    final candidates = _availabilities.where((a) =>
        a.id != submitted.id &&
        a.status == AvailabilityStatus.waiting &&
        a.userId != submitted.userId &&
        a.sport == submitted.sport &&
        a.gameSize == submitted.gameSize &&
        _sameDay(a.date, submitted.date) &&
        _zonesOverlap(a.zones, submitted.zones) &&
        _timesOverlap(
            a.startTime, a.duration, submitted.startTime, submitted.duration)).toList();

    final needed = submitted.gameSize - 1;
    if (candidates.length < needed) return;

    final group = [submitted, ...candidates.take(needed)];
    final commonZone = _pickCommonZone(group.map((p) => p.zones).toList());
    final meetTime = _latestStart(group.map((p) => p.startTime).toList());
    final venue = bookingService.findVenueByZoneAndSport(commonZone, submitted.sport);

    final matchId = _uuid.v4();
    final matchGroup = MatchGroup(
      id: matchId,
      playerIds: group.map((p) => p.userId).toList(),
      playerNames: group.map((p) => p.userName).toList(),
      sport: submitted.sport,
      zone: commonZone,
      date: submitted.date,
      time: meetTime,
      duration: submitted.duration,
      gameSize: submitted.gameSize,
      status: MatchGroupStatus.bookingPending,
      venueName: venue?.name,
      createdAt: DateTime.now(),
    );

    _matchGroups.add(matchGroup);

    // Mark all players in the group as matched
    for (final player in group) {
      final idx = _availabilities.indexWhere((a) => a.id == player.id);
      if (idx >= 0) {
        _availabilities[idx] = _availabilities[idx].copyWith(
          status: AvailabilityStatus.matched,
          matchGroupId: matchId,
        );
      }
    }

    // Auto-create the booking request at the venue
    if (venue != null) {
      final booking = bookingService.createGroupBooking(
        matchGroupId: matchId,
        playerNames: group.map((p) => p.userName).toList(),
        venue: venue,
        date: submitted.date,
        time: meetTime,
        duration: submitted.duration,
        sport: submitted.sport,
        playerCount: submitted.gameSize,
      );

      final mgIdx = _matchGroups.indexWhere((g) => g.id == matchId);
      if (mgIdx >= 0) {
        _matchGroups[mgIdx] = _matchGroups[mgIdx].copyWith(
          bookingRequestId: booking.id,
        );
      }
    }

    notifyListeners();
    await NotificationService.showMatchFound(submitted.sport, commonZone.displayName);
  }

  void _seedMockPlayers() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final nextSat = _nextWeekday(DateTime.saturday);
    final nextSun = _nextWeekday(DateTime.sunday);

    _availabilities.addAll([
      // Badminton singles (2-player) — Downtown, tomorrow afternoon
      PlayerAvailability(
        id: 'mock_1',
        userId: 'mock_player_1',
        userName: 'Alex Chen',
        sport: 'Badminton',
        zones: [LocationZone.downtown, LocationZone.northYork],
        date: tomorrow,
        startTime: const TimeOfDay(hour: 14, minute: 0),
        duration: 1,
        gameSize: 2,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      // Badminton doubles (4-player) — Scarborough, next Saturday
      PlayerAvailability(
        id: 'mock_2',
        userId: 'mock_player_2',
        userName: 'Sarah Kim',
        sport: 'Badminton',
        zones: [LocationZone.scarborough, LocationZone.markham],
        date: nextSat,
        startTime: const TimeOfDay(hour: 10, minute: 0),
        duration: 2,
        gameSize: 4,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      PlayerAvailability(
        id: 'mock_3',
        userId: 'mock_player_3',
        userName: 'David Patel',
        sport: 'Badminton',
        zones: [LocationZone.scarborough, LocationZone.eastYork],
        date: nextSat,
        startTime: const TimeOfDay(hour: 10, minute: 0),
        duration: 2,
        gameSize: 4,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      PlayerAvailability(
        id: 'mock_4',
        userId: 'mock_player_4',
        userName: 'Priya Singh',
        sport: 'Badminton',
        zones: [LocationZone.scarborough],
        date: nextSat,
        startTime: const TimeOfDay(hour: 10, minute: 0),
        duration: 2,
        gameSize: 4,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
      // Tennis singles (2-player) — North York, tomorrow evening
      PlayerAvailability(
        id: 'mock_5',
        userId: 'mock_player_5',
        userName: 'James Wilson',
        sport: 'Tennis',
        zones: [LocationZone.northYork, LocationZone.downtown],
        date: tomorrow,
        startTime: const TimeOfDay(hour: 17, minute: 0),
        duration: 1,
        gameSize: 2,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      // Volleyball doubles (4-player) — Etobicoke, next Sunday
      PlayerAvailability(
        id: 'mock_6',
        userId: 'mock_player_6',
        userName: 'Mei Zhang',
        sport: 'Volleyball',
        zones: [LocationZone.etobicoke, LocationZone.mississauga],
        date: nextSun,
        startTime: const TimeOfDay(hour: 11, minute: 0),
        duration: 2,
        gameSize: 4,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      ),
      PlayerAvailability(
        id: 'mock_7',
        userId: 'mock_player_7',
        userName: 'Carlos Rivera',
        sport: 'Volleyball',
        zones: [LocationZone.etobicoke],
        date: nextSun,
        startTime: const TimeOfDay(hour: 11, minute: 0),
        duration: 2,
        gameSize: 4,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 40)),
      ),
      PlayerAvailability(
        id: 'mock_8',
        userId: 'mock_player_8',
        userName: 'Lisa Thompson',
        sport: 'Volleyball',
        zones: [LocationZone.etobicoke, LocationZone.brampton],
        date: nextSun,
        startTime: const TimeOfDay(hour: 11, minute: 0),
        duration: 2,
        gameSize: 4,
        status: AvailabilityStatus.waiting,
        createdAt: DateTime.now().subtract(const Duration(minutes: 35)),
      ),
    ]);
  }

  DateTime _nextWeekday(int weekday) {
    var date = DateTime.now().add(const Duration(days: 1));
    while (date.weekday != weekday) {
      date = date.add(const Duration(days: 1));
    }
    return date;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _zonesOverlap(List<LocationZone> a, List<LocationZone> b) =>
      a.any(b.contains);

  bool _timesOverlap(TimeOfDay s1, int d1, TimeOfDay s2, int d2) {
    final start1 = s1.hour * 60 + s1.minute;
    final end1 = start1 + d1 * 60;
    final start2 = s2.hour * 60 + s2.minute;
    final end2 = start2 + d2 * 60;
    return start1 < end2 && start2 < end1;
  }

  LocationZone _pickCommonZone(List<List<LocationZone>> lists) {
    for (final zone in lists[0]) {
      if (lists.every((l) => l.contains(zone))) return zone;
    }
    // Fallback: first zone the submitting player listed
    return lists[0][0];
  }

  TimeOfDay _latestStart(List<TimeOfDay> times) {
    int maxMin = 0;
    for (final t in times) {
      final m = t.hour * 60 + t.minute;
      if (m > maxMin) maxMin = m;
    }
    return TimeOfDay(hour: maxMin ~/ 60, minute: maxMin % 60);
  }
}
