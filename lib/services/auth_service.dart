import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  UserModel? _currentUser;
  final List<UserModel> _users = [];

  // Mock users for demo
  final List<UserModel> _mockUsers = [
    UserModel.createPlayer(
      email: 'player@demo.com',
      name: 'Demo Player',
      phone: '555-1234',
      skillLevel: 'Intermediate',
      preferredSports: ['Badminton', 'Tennis'],
    ),
    UserModel.createOrganizer(
      email: 'organizer@demo.com',
      name: 'Demo Organizer',
      phone: '555-5678',
      organizationName: 'Downtown Sports Complex',
      venueId: 'venue_1',
    ),
  ];

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  List<UserModel> get users => _users;

  // Initialize with mock users
  AuthService() {
    _users.addAll(_mockUsers);
  }

  // Register a new user
  Future<UserModel?> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required UserType userType,
    String? organizationName,
    String? skillLevel,
  }) async {
    // Check if email already exists
    if (_users.any((u) => u.email == email)) {
      return null; // Email already registered
    }

    UserModel newUser;
    if (userType == UserType.player) {
      newUser = UserModel.createPlayer(
        email: email,
        name: name,
        phone: phone,
        skillLevel: skillLevel,
      );
    } else {
      newUser = UserModel.createOrganizer(
        email: email,
        name: name,
        phone: phone,
        organizationName: organizationName ?? name,
      );
    }

    _users.add(newUser);
    _currentUser = newUser;
    notifyListeners();
    return newUser;
  }

  // Login user
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    // For demo, we'll just check if email exists
    // In real app, you would verify password
    final user = _users.firstWhere(
      (u) => u.email == email,
      orElse: () => UserModel(
        id: '',
        email: '',
        name: '',
        phone: '',
        userType: UserType.player,
        createdAt: DateTime.now(),
      ),
    );

    if (user.id.isEmpty) {
      return null; // User not found
    }

    _currentUser = user;
    notifyListeners();
    return user;
  }

  // Login with mock credentials (for quick testing)
  Future<UserModel?> loginAsDemoUser(UserType userType) async {
    final user = _mockUsers.firstWhere(
      (u) => u.userType == userType,
      orElse: () => _mockUsers.first,
    );

    _currentUser = user;
    notifyListeners();
    return user;
  }

  // Logout
  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }

  // Update user profile
  Future<UserModel?> updateProfile({
    String? name,
    String? phone,
    String? skillLevel,
    List<String>? preferredSports,
  }) async {
    if (_currentUser == null) return null;

    _currentUser = _currentUser!.copyWith(
      name: name ?? _currentUser!.name,
      phone: phone ?? _currentUser!.phone,
      skillLevel: skillLevel ?? _currentUser!.skillLevel,
      preferredSports: preferredSports ?? _currentUser!.preferredSports,
    );

    // Update in users list
    final index = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (index != -1) {
      _users[index] = _currentUser!;
    }

    notifyListeners();
    return _currentUser;
  }

  // Get user by ID
  UserModel? getUserById(String userId) {
    try {
      return _users.firstWhere((u) => u.id == userId);
    } catch (e) {
      return null;
    }
  }
}