import 'package:flutter/material.dart';
import 'location_zone.dart';

enum MatchGroupStatus { bookingPending, confirmed, cancelled }

class MatchGroup {
  final String id;
  final List<String> playerIds;
  final List<String> playerNames;
  final String sport;
  final LocationZone zone;
  final DateTime date;
  final TimeOfDay time;
  final int duration;
  final int gameSize;
  final MatchGroupStatus status;
  final String? bookingRequestId;
  final String? venueName;
  final DateTime createdAt;

  const MatchGroup({
    required this.id,
    required this.playerIds,
    required this.playerNames,
    required this.sport,
    required this.zone,
    required this.date,
    required this.time,
    required this.duration,
    required this.gameSize,
    required this.status,
    this.bookingRequestId,
    this.venueName,
    required this.createdAt,
  });

  MatchGroup copyWith({
    String? id,
    List<String>? playerIds,
    List<String>? playerNames,
    String? sport,
    LocationZone? zone,
    DateTime? date,
    TimeOfDay? time,
    int? duration,
    int? gameSize,
    MatchGroupStatus? status,
    String? bookingRequestId,
    String? venueName,
    DateTime? createdAt,
  }) {
    return MatchGroup(
      id: id ?? this.id,
      playerIds: playerIds ?? this.playerIds,
      playerNames: playerNames ?? this.playerNames,
      sport: sport ?? this.sport,
      zone: zone ?? this.zone,
      date: date ?? this.date,
      time: time ?? this.time,
      duration: duration ?? this.duration,
      gameSize: gameSize ?? this.gameSize,
      status: status ?? this.status,
      bookingRequestId: bookingRequestId ?? this.bookingRequestId,
      venueName: venueName ?? this.venueName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
