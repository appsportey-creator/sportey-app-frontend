import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'location_zone.dart';

class Venue {
  final String id;
  final String name;
  final String address;
  final String city;
  final String state;
  final String zipCode;
  final String phone;
  final String? description;
  final List<String> sportsOffered;
  final int totalCourts;
  final Map<String, dynamic> operatingHours;
  final double rating;
  final int totalReviews;
  final List<String> amenities;
  final List<TimeSlot> availableSlots;
  final bool isActive;
  final DateTime createdAt;
  final LocationZone locationZone;

  Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.phone,
    this.description,
    required this.sportsOffered,
    required this.totalCourts,
    required this.operatingHours,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.amenities = const [],
    this.availableSlots = const [],
    this.isActive = true,
    required this.createdAt,
    this.locationZone = LocationZone.downtown,
  });

  factory Venue.create({
    required String name,
    required String address,
    required String city,
    required String state,
    required String zipCode,
    required String phone,
    String? description,
    required List<String> sportsOffered,
    required int totalCourts,
    required Map<String, dynamic> operatingHours,
    List<String> amenities = const [],
    LocationZone locationZone = LocationZone.downtown,
  }) {
    return Venue(
      id: const Uuid().v4(),
      name: name,
      address: address,
      city: city,
      state: state,
      zipCode: zipCode,
      phone: phone,
      description: description,
      sportsOffered: sportsOffered,
      totalCourts: totalCourts,
      operatingHours: operatingHours,
      amenities: amenities,
      locationZone: locationZone,
      createdAt: DateTime.now(),
    );
  }

  Venue copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    String? state,
    String? zipCode,
    String? phone,
    String? description,
    List<String>? sportsOffered,
    int? totalCourts,
    Map<String, dynamic>? operatingHours,
    double? rating,
    int? totalReviews,
    List<String>? amenities,
    List<TimeSlot>? availableSlots,
    bool? isActive,
    DateTime? createdAt,
    LocationZone? locationZone,
  }) {
    return Venue(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      phone: phone ?? this.phone,
      description: description ?? this.description,
      sportsOffered: sportsOffered ?? this.sportsOffered,
      totalCourts: totalCourts ?? this.totalCourts,
      operatingHours: operatingHours ?? this.operatingHours,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      amenities: amenities ?? this.amenities,
      availableSlots: availableSlots ?? this.availableSlots,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      locationZone: locationZone ?? this.locationZone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'phone': phone,
      'description': description,
      'sportsOffered': sportsOffered,
      'totalCourts': totalCourts,
      'operatingHours': operatingHours,
      'rating': rating,
      'totalReviews': totalReviews,
      'amenities': amenities,
      'availableSlots': availableSlots.map((slot) => slot.toJson()).toList(),
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'locationZone': locationZone.name,
    };
  }

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      zipCode: json['zipCode'],
      phone: json['phone'],
      description: json['description'],
      sportsOffered: List<String>.from(json['sportsOffered'] ?? []),
      totalCourts: json['totalCourts'] ?? 1,
      operatingHours: Map<String, dynamic>.from(json['operatingHours'] ?? {}),
      rating: (json['rating'] ?? 0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      amenities: List<String>.from(json['amenities'] ?? []),
      availableSlots: (json['availableSlots'] as List<dynamic>?)
              ?.map((slot) => TimeSlot.fromJson(slot))
              .toList() ??
          [],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      locationZone: LocationZone.values.firstWhere(
        (z) => z.name == json['locationZone'],
        orElse: () => LocationZone.downtown,
      ),
    );
  }
}

class TimeSlot {
  final String id;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String sportType;
  final int courtNumber;
  final bool isBooked;
  final String? bookedBy;
  final bool isBlocked;
  final double pricePerHour;

  TimeSlot({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.sportType,
    required this.courtNumber,
    this.isBooked = false,
    this.bookedBy,
    this.isBlocked = false,
    required this.pricePerHour,
  });

  factory TimeSlot.create({
    required DateTime date,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required String sportType,
    required int courtNumber,
    required double pricePerHour,
  }) {
    return TimeSlot(
      id: const Uuid().v4(),
      date: date,
      startTime: startTime,
      endTime: endTime,
      sportType: sportType,
      courtNumber: courtNumber,
      pricePerHour: pricePerHour,
    );
  }

  TimeSlot copyWith({
    String? id,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? sportType,
    int? courtNumber,
    bool? isBooked,
    String? bookedBy,
    double? pricePerHour,
  }) {
    return TimeSlot(
      id: id ?? this.id,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      sportType: sportType ?? this.sportType,
      courtNumber: courtNumber ?? this.courtNumber,
      isBooked: isBooked ?? this.isBooked,
      bookedBy: bookedBy ?? this.bookedBy,
      pricePerHour: pricePerHour ?? this.pricePerHour,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'startTimeHour': startTime.hour,
      'startTimeMinute': startTime.minute,
      'endTimeHour': endTime.hour,
      'endTimeMinute': endTime.minute,
      'sportType': sportType,
      'courtNumber': courtNumber,
      'isBooked': isBooked,
      'bookedBy': bookedBy,
      'pricePerHour': pricePerHour,
    };
  }

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id'],
      date: DateTime.parse(json['date']),
      startTime: TimeOfDay(hour: json['startTimeHour'], minute: json['startTimeMinute']),
      endTime: TimeOfDay(hour: json['endTimeHour'], minute: json['endTimeMinute']),
      sportType: json['sportType'],
      courtNumber: json['courtNumber'],
      isBooked: json['isBooked'] ?? false,
      bookedBy: json['bookedBy'],
      pricePerHour: (json['pricePerHour'] ?? 0).toDouble(),
    );
  }
}