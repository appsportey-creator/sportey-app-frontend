import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (kIsWeb) return;
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      await _plugin.initialize(
        const InitializationSettings(android: androidSettings, iOS: iosSettings),
      );
      _initialized = true;
    } catch (_) {}
  }

  static Future<void> _show({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    try {
      const androidDetails = AndroidNotificationDetails(
        'game_channel',
        'Game Notifications',
        channelDescription: 'Notifications for game matching and confirmations',
        importance: Importance.high,
        priority: Priority.high,
      );
      await _plugin.show(
        id,
        title,
        body,
        const NotificationDetails(
          android: androidDetails,
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (_) {}
  }

  static Future<void> showMatchFound(String sport, String zoneName) => _show(
        id: 1,
        title: 'Match Found!',
        body: 'Players found for your $sport game in $zoneName. Waiting for venue confirmation.',
      );

  static Future<void> showGameConfirmed(String venueName, String dateTime) => _show(
        id: 2,
        title: 'Game Confirmed!',
        body: 'Your game at $venueName on $dateTime is confirmed. See you on the court!',
      );
}
