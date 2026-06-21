import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum BookingStatus { pending, approved, rejected, cancelled }

class BookingRequest {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String venueId;
  final String venueName;
  final String venueLocation;
  final DateTime date;
  final TimeOfDay timeSlot;
  final int duration; // in hours
  final String sportType;
  final int numberOfPlayers;
  final String? notes;
  final BookingStatus status;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final String? matchGroupId;

  BookingRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.venueId,
    required this.venueName,
    required this.venueLocation,
    required this.date,
    required this.timeSlot,
    required this.duration,
    required this.sportType,
    required this.numberOfPlayers,
    this.notes,
    this.status = BookingStatus.pending,
    required this.createdAt,
    this.respondedAt,
    this.matchGroupId,
  });

  factory BookingRequest.create({
    required String userId,
    required String userName,
    required String userPhone,
    required String venueId,
    required String venueName,
    required String venueLocation,
    required DateTime date,
    required TimeOfDay timeSlot,
    required int duration,
    required String sportType,
    required int numberOfPlayers,
    String? notes,
    String? matchGroupId,
  }) {
    return BookingRequest(
      id: const Uuid().v4(),
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      venueId: venueId,
      venueName: venueName,
      venueLocation: venueLocation,
      date: date,
      timeSlot: timeSlot,
      duration: duration,
      sportType: sportType,
      numberOfPlayers: numberOfPlayers,
      notes: notes,
      matchGroupId: matchGroupId,
      createdAt: DateTime.now(),
    );
  }

  BookingRequest copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userPhone,
    String? venueId,
    String? venueName,
    String? venueLocation,
    DateTime? date,
    TimeOfDay? timeSlot,
    int? duration,
    String? sportType,
    int? numberOfPlayers,
    String? notes,
    BookingStatus? status,
    DateTime? createdAt,
    DateTime? respondedAt,
    String? matchGroupId,
  }) {
    return BookingRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      venueId: venueId ?? this.venueId,
      venueName: venueName ?? this.venueName,
      venueLocation: venueLocation ?? this.venueLocation,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      duration: duration ?? this.duration,
      sportType: sportType ?? this.sportType,
      numberOfPlayers: numberOfPlayers ?? this.numberOfPlayers,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      matchGroupId: matchGroupId ?? this.matchGroupId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'venueId': venueId,
      'venueName': venueName,
      'venueLocation': venueLocation,
      'date': date.toIso8601String(),
      'timeSlotHour': timeSlot.hour,
      'timeSlotMinute': timeSlot.minute,
      'duration': duration,
      'sportType': sportType,
      'numberOfPlayers': numberOfPlayers,
      'notes': notes,
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'respondedAt': respondedAt?.toIso8601String(),
      'matchGroupId': matchGroupId,
    };
  }

  factory BookingRequest.fromJson(Map<String, dynamic> json) {
    return BookingRequest(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      userPhone: json['userPhone'],
      venueId: json['venueId'],
      venueName: json['venueName'],
      venueLocation: json['venueLocation'],
      date: DateTime.parse(json['date']),
      timeSlot: TimeOfDay(hour: json['timeSlotHour'], minute: json['timeSlotMinute']),
      duration: json['duration'],
      sportType: json['sportType'],
      numberOfPlayers: json['numberOfPlayers'],
      notes: json['notes'],
      status: BookingStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      respondedAt: json['respondedAt'] != null ? DateTime.parse(json['respondedAt']) : null,
      matchGroupId: json['matchGroupId'],
    );
  }
}