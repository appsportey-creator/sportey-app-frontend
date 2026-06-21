import 'package:uuid/uuid.dart';

enum UserType { player, organizer }

class UserModel {
  final String id;
  final String email;
  final String name;
  final String phone;
  final UserType userType;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool isActive;
  
  // Player specific fields
  final String? skillLevel; // Beginner, Intermediate, Advanced
  final List<String> preferredSports;
  final List<String> favoriteVenues;
  
  // Organizer specific fields
  final String? organizationName;
  final String? venueId; // For organizers managing a specific venue
  final String? businessLicense;
  
  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.userType,
    this.profileImageUrl,
    required this.createdAt,
    this.lastLogin,
    this.isActive = true,
    this.skillLevel,
    this.preferredSports = const [],
    this.favoriteVenues = const [],
    this.organizationName,
    this.venueId,
    this.businessLicense,
  });

  factory UserModel.createPlayer({
    required String email,
    required String name,
    required String phone,
    String? profileImageUrl,
    String? skillLevel,
    List<String> preferredSports = const [],
  }) {
    return UserModel(
      id: const Uuid().v4(),
      email: email,
      name: name,
      phone: phone,
      userType: UserType.player,
      profileImageUrl: profileImageUrl,
      createdAt: DateTime.now(),
      skillLevel: skillLevel,
      preferredSports: preferredSports,
    );
  }

  factory UserModel.createOrganizer({
    required String email,
    required String name,
    required String phone,
    required String organizationName,
    String? profileImageUrl,
    String? venueId,
    String? businessLicense,
  }) {
    return UserModel(
      id: const Uuid().v4(),
      email: email,
      name: name,
      phone: phone,
      userType: UserType.organizer,
      profileImageUrl: profileImageUrl,
      createdAt: DateTime.now(),
      organizationName: organizationName,
      venueId: venueId,
      businessLicense: businessLicense,
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    UserType? userType,
    String? profileImageUrl,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
    String? skillLevel,
    List<String>? preferredSports,
    List<String>? favoriteVenues,
    String? organizationName,
    String? venueId,
    String? businessLicense,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
      skillLevel: skillLevel ?? this.skillLevel,
      preferredSports: preferredSports ?? this.preferredSports,
      favoriteVenues: favoriteVenues ?? this.favoriteVenues,
      organizationName: organizationName ?? this.organizationName,
      venueId: venueId ?? this.venueId,
      businessLicense: businessLicense ?? this.businessLicense,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phone': phone,
      'userType': userType.toString().split('.').last,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
      'isActive': isActive,
      'skillLevel': skillLevel,
      'preferredSports': preferredSports,
      'favoriteVenues': favoriteVenues,
      'organizationName': organizationName,
      'venueId': venueId,
      'businessLicense': businessLicense,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      phone: json['phone'],
      userType: UserType.values.firstWhere(
        (e) => e.toString().split('.').last == json['userType'],
        orElse: () => UserType.player,
      ),
      profileImageUrl: json['profileImageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      isActive: json['isActive'] ?? true,
      skillLevel: json['skillLevel'],
      preferredSports: List<String>.from(json['preferredSports'] ?? []),
      favoriteVenues: List<String>.from(json['favoriteVenues'] ?? []),
      organizationName: json['organizationName'],
      venueId: json['venueId'],
      businessLicense: json['businessLicense'],
    );
  }
}