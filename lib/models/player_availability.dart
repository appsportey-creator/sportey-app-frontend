import 'package:flutter/material.dart';
import 'location_zone.dart';

enum AvailabilityStatus { waiting, matched, cancelled }

class PlayerAvailability {
  final String id;
  final String userId;
  final String userName;
  final String sport;
  final List<LocationZone> zones;
  final DateTime date;
  final TimeOfDay startTime;
  final int duration;
  final int gameSize; // 2 = singles, 4 = doubles
  final AvailabilityStatus status;
  final String? matchGroupId;
  final DateTime createdAt;

  const PlayerAvailability({
    required this.id,
    required this.userId,
    required this.userName,
    required this.sport,
    required this.zones,
    required this.date,
    required this.startTime,
    required this.duration,
    required this.gameSize,
    this.status = AvailabilityStatus.waiting,
    this.matchGroupId,
    required this.createdAt,
  });

  PlayerAvailability copyWith({
    String? id,
    String? userId,
    String? userName,
    String? sport,
    List<LocationZone>? zones,
    DateTime? date,
    TimeOfDay? startTime,
    int? duration,
    int? gameSize,
    AvailabilityStatus? status,
    String? matchGroupId,
    DateTime? createdAt,
  }) {
    return PlayerAvailability(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      sport: sport ?? this.sport,
      zones: zones ?? this.zones,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      duration: duration ?? this.duration,
      gameSize: gameSize ?? this.gameSize,
      status: status ?? this.status,
      matchGroupId: matchGroupId ?? this.matchGroupId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
