# Sportey - Sports Venue Booking System

A Flutter-based sports venue booking system with two apps:
- **User App**: For players to search venues and book time slots
- **Client App**: For venue organizers to manage bookings and availability

## Features

### User App (Player)
- **Search & Filter**: Find venues by sport type, location, and availability
- **Book Venues**: Select date, time slot, duration, and number of players
- **Manage Bookings**: View pending, approved, and cancelled bookings
- **Profile Management**: Update player details and preferences

### Client App (Venue Organizer)
- **Dashboard**: Overview of pending requests, approvals, and statistics
- **Request Management**: Approve or reject booking requests
- **Venue Management**: View and manage venue details, operating hours, and amenities
- **Analytics**: Track bookings by sport, approval rates, and recent activity
- **Profile Management**: Update organization details

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   ├── booking_request.dart     # Booking request model
│   ├── user_model.dart          # User model (player/organizer)
│   └── venue.dart               # Venue and time slot models
├── services/
│   ├── auth_service.dart        # Authentication and user management
│   └── booking_service.dart     # Booking and venue management
└── screens/
    ├── splash_screen.dart       # App splash screen
    ├── auth/
    │   └── login_screen.dart    # Login and registration
    ├── user/
    │   ├── user_dashboard.dart  # User home screen
    │   ├── venue_search_screen.dart  # Venue search with filters
    │   ├── booking_form_screen.dart  # Booking form
    │   ├── my_bookings_screen.dart   # User's bookings
    │   └── user_profile_screen.dart  # User profile
    └── client/
        ├── client_dashboard.dart     # Organizer home screen
        ├── requests_screen.dart      # Booking requests management
        ├── venue_management_screen.dart  # Venue details
        ├── client_analytics_screen.dart  # Analytics and stats
        └── client_profile_screen.dart    # Organizer profile
```

## Getting Started

### Prerequisites
- Flutter SDK (3.10.7 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. Clone the repository:
```bash
git clone https://github.com/appsportey-creator/sportey-app-frontend.git
cd sportey-app-frontend
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Demo Accounts

The app includes demo accounts for testing:
- **Player**: player@demo.com
- **Organizer**: organizer@demo.com

(Any password works for demo)

## How to Use

### As a Player (User App)
1. Log in or register as a player
2. Browse venues on the search screen
3. Filter by sport type (Badminton, Tennis, etc.)
4. Select a venue and tap "Book Now"
5. Choose date, time slot, duration, and number of players
6. Submit booking request
7. Track booking status in "My Bookings"

### As a Venue Organizer (Client App)
1. Log in or register as an organizer
2. View pending booking requests on the dashboard
3. Review request details (date, time, sport, players)
4. Approve or reject requests
5. View analytics and booking statistics
6. Manage venue information

## Dependencies

- `provider`: State management
- `google_fonts`: Typography
- `uuid`: Unique ID generation
- `intl`: Internationalization and formatting
- `shared_preferences`: Local storage (for future use)

## Architecture

The app follows a clean architecture pattern:
- **Models**: Data structures (User, Venue, BookingRequest)
- **Services**: Business logic and data management (AuthService, BookingService)
- **Screens**: UI components organized by user type (user/, client/)
- **State Management**: Provider pattern for reactive UI updates

## Future Enhancements

- Backend integration (Firebase/REST API)
- Real-time notifications
- Payment integration
- Calendar sync
- Multi-venue support for organizers
- Advanced analytics and reporting
- Push notifications

## License

This project is for demonstration purposes.