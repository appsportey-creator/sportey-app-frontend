import 'package:flutter/material.dart';
import '../models/booking_request.dart';
import '../models/venue.dart';
import '../models/location_zone.dart';

class BookingService extends ChangeNotifier {
  final List<Venue> _venues = [
    Venue.create(
      name: 'Downtown Athletics Hub',
      address: '123 King St W',
      city: 'Toronto',
      state: 'ON',
      zipCode: 'M5H 1A1',
      phone: '416-555-0101',
      description: 'Premier sports facility in the heart of downtown Toronto',
      sportsOffered: ['Badminton', 'Tennis', 'Basketball'],
      totalCourts: 6,
      locationZone: LocationZone.downtown,
      operatingHours: {
        'monday': {'open': '06:00', 'close': '22:00'},
        'tuesday': {'open': '06:00', 'close': '22:00'},
        'wednesday': {'open': '06:00', 'close': '22:00'},
        'thursday': {'open': '06:00', 'close': '22:00'},
        'friday': {'open': '06:00', 'close': '23:00'},
        'saturday': {'open': '07:00', 'close': '23:00'},
        'sunday': {'open': '07:00', 'close': '21:00'},
      },
      amenities: ['Parking', 'Showers', 'Cafe', 'Equipment Rental'],
    ),
    Venue.create(
      name: 'North York Sports Centre',
      address: '456 Yonge St',
      city: 'North York',
      state: 'ON',
      zipCode: 'M2N 5M1',
      phone: '416-555-0102',
      description: 'Modern sports complex serving North York communities',
      sportsOffered: ['Badminton', 'Volleyball', 'Tennis'],
      totalCourts: 5,
      locationZone: LocationZone.northYork,
      operatingHours: {
        'monday': {'open': '07:00', 'close': '21:00'},
        'tuesday': {'open': '07:00', 'close': '21:00'},
        'wednesday': {'open': '07:00', 'close': '21:00'},
        'thursday': {'open': '07:00', 'close': '21:00'},
        'friday': {'open': '07:00', 'close': '22:00'},
        'saturday': {'open': '08:00', 'close': '22:00'},
        'sunday': {'open': '08:00', 'close': '20:00'},
      },
      amenities: ['Parking', 'Showers', 'Snack Bar'],
    ),
    Venue.create(
      name: 'Scarborough Racquet Club',
      address: '789 Kingston Rd',
      city: 'Scarborough',
      state: 'ON',
      zipCode: 'M1K 1P4',
      phone: '416-555-0103',
      description: 'Scarborough\'s favourite racquet sports destination',
      sportsOffered: ['Badminton', 'Tennis', 'Squash'],
      totalCourts: 8,
      locationZone: LocationZone.scarborough,
      operatingHours: {
        'monday': {'open': '06:00', 'close': '22:00'},
        'tuesday': {'open': '06:00', 'close': '22:00'},
        'wednesday': {'open': '06:00', 'close': '22:00'},
        'thursday': {'open': '06:00', 'close': '22:00'},
        'friday': {'open': '06:00', 'close': '22:00'},
        'saturday': {'open': '07:00', 'close': '22:00'},
        'sunday': {'open': '07:00', 'close': '20:00'},
      },
      amenities: ['Parking', 'Showers', 'Pro Shop', 'Equipment Rental'],
    ),
    Venue.create(
      name: 'Etobicoke Community Sports',
      address: '321 The Queensway',
      city: 'Etobicoke',
      state: 'ON',
      zipCode: 'M8Y 1J2',
      phone: '416-555-0104',
      description: 'Community-run sports facility in Etobicoke',
      sportsOffered: ['Basketball', 'Volleyball', 'Badminton'],
      totalCourts: 4,
      locationZone: LocationZone.etobicoke,
      operatingHours: {
        'monday': {'open': '08:00', 'close': '21:00'},
        'tuesday': {'open': '08:00', 'close': '21:00'},
        'wednesday': {'open': '08:00', 'close': '21:00'},
        'thursday': {'open': '08:00', 'close': '21:00'},
        'friday': {'open': '08:00', 'close': '22:00'},
        'saturday': {'open': '09:00', 'close': '21:00'},
        'sunday': {'open': '09:00', 'close': '19:00'},
      },
      amenities: ['Parking', 'Water Fountains', 'Locker Rooms'],
    ),
    Venue.create(
      name: 'Markham Athletic Complex',
      address: '555 Hwy 7 E',
      city: 'Markham',
      state: 'ON',
      zipCode: 'L3R 0M5',
      phone: '905-555-0105',
      description: 'State-of-the-art sports complex in Markham',
      sportsOffered: ['Badminton', 'Tennis', 'Volleyball', 'Squash'],
      totalCourts: 10,
      locationZone: LocationZone.markham,
      operatingHours: {
        'monday': {'open': '06:00', 'close': '23:00'},
        'tuesday': {'open': '06:00', 'close': '23:00'},
        'wednesday': {'open': '06:00', 'close': '23:00'},
        'thursday': {'open': '06:00', 'close': '23:00'},
        'friday': {'open': '06:00', 'close': '23:00'},
        'saturday': {'open': '07:00', 'close': '23:00'},
        'sunday': {'open': '07:00', 'close': '22:00'},
      },
      amenities: ['Parking', 'Showers', 'Cafe', 'Equipment Rental', 'Pro Shop'],
    ),
  ];

  final List<BookingRequest> _bookingRequests = [];
  final Map<String, Set<String>> _blockedSlotIds = {};

  List<Venue> get venues => _venues;
  List<BookingRequest> get bookingRequests => _bookingRequests;

  List<Venue> getVenuesBySport(String sport) =>
      _venues.where((v) => v.sportsOffered.contains(sport)).toList();

  List<Venue> getVenuesByCity(String city) =>
      _venues.where((v) => v.city.toLowerCase() == city.toLowerCase()).toList();

  List<Venue> searchVenues({String? sport, String? city, String? location}) {
    return _venues.where((venue) {
      if (sport != null && !venue.sportsOffered.contains(sport)) return false;
      if (city != null && venue.city.toLowerCase() != city.toLowerCase()) return false;
      if (location != null &&
          !venue.name.toLowerCase().contains(location.toLowerCase()) &&
          !venue.address.toLowerCase().contains(location.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  Venue? findVenueByZoneAndSport(LocationZone zone, String sport) {
    try {
      return _venues.firstWhere(
        (v) => v.locationZone == zone && v.sportsOffered.contains(sport) && v.isActive,
      );
    } catch (_) {
      // Fallback: find any venue that offers the sport
      try {
        return _venues.firstWhere((v) => v.sportsOffered.contains(sport) && v.isActive);
      } catch (_) {
        return null;
      }
    }
  }

  List<TimeSlot> getAvailableSlots(Venue venue, DateTime date, String sportType) {
    final dayName = _getDayName(date);
    final hours = venue.operatingHours[dayName.toLowerCase()];
    if (hours == null) return [];

    final openTime = _parseTime(hours['open']);
    final closeTime = _parseTime(hours['close']);
    final slots = <TimeSlot>[];
    var currentTime = openTime;

    final approvedForDay = _bookingRequests.where((r) =>
        r.venueId == venue.id &&
        r.sportType == sportType &&
        r.status == BookingStatus.approved &&
        _sameDay(r.date, date)).toList();

    while (currentTime.hour < closeTime.hour) {
      final endTime = TimeOfDay(hour: currentTime.hour + 1, minute: currentTime.minute);

      final conflicting = approvedForDay.where(
          (r) => _rangesOverlap(currentTime, 1, r.timeSlot, r.duration));
      final conflictingBooking = conflicting.isEmpty ? null : conflicting.first;

      final slotId = _slotId(venue.id, date, currentTime.hour);

      slots.add(TimeSlot(
        id: slotId,
        date: date,
        startTime: currentTime,
        endTime: endTime,
        sportType: sportType,
        courtNumber: 1,
        isBooked: conflictingBooking != null,
        bookedBy: conflictingBooking?.userName,
        isBlocked: isSlotBlocked(venue.id, slotId),
        pricePerHour: 25.0,
      ));

      currentTime = endTime;
    }

    return slots;
  }

  /// Whether [duration] hours starting at [start] are free of bookings, blocks,
  /// and the venue's closing time for the given [date]/[sportType].
  bool isRangeAvailable(
      Venue venue, DateTime date, String sportType, TimeOfDay start, int duration) {
    final dayName = _getDayName(date);
    final hours = venue.operatingHours[dayName.toLowerCase()];
    if (hours == null) return false;

    final closeTime = _parseTime(hours['close']);
    final startMin = start.hour * 60 + start.minute;
    final endMin = startMin + duration * 60;
    if (endMin > closeTime.hour * 60 + closeTime.minute) return false;

    final slots = getAvailableSlots(venue, date, sportType);
    for (final slot in slots) {
      if (!slot.isBooked && !slot.isBlocked) continue;
      final slotStart = slot.startTime.hour * 60 + slot.startTime.minute;
      final slotEnd = slotStart + 60;
      if (slotStart < endMin && startMin < slotEnd) return false;
    }
    return true;
  }

  bool isSlotBlocked(String venueId, String slotId) =>
      _blockedSlotIds[venueId]?.contains(slotId) ?? false;

  void toggleSlotBlock(String venueId, String slotId) {
    final set = _blockedSlotIds.putIfAbsent(venueId, () => {});
    if (!set.remove(slotId)) set.add(slotId);
    notifyListeners();
  }

  String _slotId(String venueId, DateTime date, int hour) =>
      '${venueId}_${date.year}-${date.month}-${date.day}_$hour';

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _rangesOverlap(TimeOfDay s1, int d1, TimeOfDay s2, int d2) {
    final start1 = s1.hour * 60 + s1.minute;
    final end1 = start1 + d1 * 60;
    final start2 = s2.hour * 60 + s2.minute;
    final end2 = start2 + d2 * 60;
    return start1 < end2 && start2 < end1;
  }

  BookingRequest createBookingRequest({
    required String userId,
    required String userName,
    required String userPhone,
    required String venueId,
    required DateTime date,
    required TimeOfDay timeSlot,
    required int duration,
    required String sportType,
    required int numberOfPlayers,
    String? notes,
  }) {
    final venue = _venues.firstWhere(
      (v) => v.id == venueId,
      orElse: () => _venues.first,
    );

    final request = BookingRequest.create(
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      venueId: venueId,
      venueName: venue.name,
      venueLocation: '${venue.address}, ${venue.city}',
      date: date,
      timeSlot: timeSlot,
      duration: duration,
      sportType: sportType,
      numberOfPlayers: numberOfPlayers,
      notes: notes,
    );

    _bookingRequests.add(request);
    notifyListeners();
    return request;
  }

  BookingRequest createGroupBooking({
    required String matchGroupId,
    required List<String> playerNames,
    required Venue venue,
    required DateTime date,
    required TimeOfDay time,
    required int duration,
    required String sport,
    required int playerCount,
  }) {
    final request = BookingRequest.create(
      userId: 'group_$matchGroupId',
      userName: playerNames.join(', '),
      userPhone: 'Group Booking',
      venueId: venue.id,
      venueName: venue.name,
      venueLocation: '${venue.address}, ${venue.city}',
      date: date,
      timeSlot: time,
      duration: duration,
      sportType: sport,
      numberOfPlayers: playerCount,
      notes: 'Auto-matched group booking — $playerCount players',
      matchGroupId: matchGroupId,
    );

    _bookingRequests.add(request);
    notifyListeners();
    return request;
  }

  List<BookingRequest> getUserBookingRequests(String userId) =>
      _bookingRequests.where((r) => r.userId == userId).toList();

  List<BookingRequest> getPendingRequestsForVenue(String venueId) =>
      _bookingRequests
          .where((r) => r.venueId == venueId && r.status == BookingStatus.pending)
          .toList();

  List<BookingRequest> getVenueBookingRequests(String venueId) =>
      _bookingRequests.where((r) => r.venueId == venueId).toList();

  BookingRequest? getBookingForSlot(
      String venueId, DateTime date, String sportType, TimeOfDay slotStart) {
    for (final r in _bookingRequests) {
      if (r.venueId == venueId &&
          r.sportType == sportType &&
          r.status == BookingStatus.approved &&
          _sameDay(r.date, date) &&
          _rangesOverlap(slotStart, 1, r.timeSlot, r.duration)) {
        return r;
      }
    }
    return null;
  }

  BookingRequest? getBookingById(String id) {
    try {
      return _bookingRequests.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  BookingRequest? approveBookingRequest(String requestId) {
    final index = _bookingRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return null;

    final updated = _bookingRequests[index].copyWith(
      status: BookingStatus.approved,
      respondedAt: DateTime.now(),
    );

    _bookingRequests[index] = updated;
    notifyListeners();
    return updated;
  }

  BookingRequest? rejectBookingRequest(String requestId) {
    final index = _bookingRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return null;

    final updated = _bookingRequests[index].copyWith(
      status: BookingStatus.rejected,
      respondedAt: DateTime.now(),
    );

    _bookingRequests[index] = updated;
    notifyListeners();
    return updated;
  }

  BookingRequest? cancelBookingRequest(String requestId) {
    final index = _bookingRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return null;

    final request = _bookingRequests[index];
    if (request.status != BookingStatus.pending &&
        request.status != BookingStatus.approved) {
      return null;
    }

    final updated = _bookingRequests[index].copyWith(
      status: BookingStatus.cancelled,
      respondedAt: DateTime.now(),
    );

    _bookingRequests[index] = updated;
    notifyListeners();
    return updated;
  }

  String _getDayName(DateTime date) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    return days[date.weekday - 1];
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }
}
