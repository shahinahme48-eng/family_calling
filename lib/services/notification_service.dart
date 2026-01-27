import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:developer' as developer;

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // Request permission
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      developer.log(
        'User granted permission for notifications',
        name: 'NotificationService',
      );

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        developer.log(
          'Got a message whilst in the foreground!',
          name: 'NotificationService',
        );
        developer.log(
          'Message data: ${message.data}',
          name: 'NotificationService',
        );

        if (message.notification != null) {
          developer.log(
            'Message also contained a notification: ${message.notification}',
            name: 'NotificationService',
          );
          _showNotificationDialog(
            message.notification!.title ?? 'New Message',
            message.notification!.body ?? '',
          );
        }
      });

      // Handle background messages
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        developer.log(
          'A new onMessageOpenedApp event was published!',
          name: 'NotificationService',
        );
        _handleNotificationTap(message);
      });

      // Get token for sending notifications to this device
      String? token = await _firebaseMessaging.getToken();
      developer.log('FCM Token: $token', name: 'NotificationService');
    } else {
      developer.log(
        'User declined or has not yet granted permission',
        name: 'NotificationService',
      );
    }
  }

  static void _showNotificationDialog(String title, String message) {
    // This will be called from the main app
  }

  static void _handleNotificationTap(RemoteMessage message) {
    developer.log(
      'Notification tapped: ${message.data}',
      name: 'NotificationService',
    );
  }

  static Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  static Future<void> sendCallNotification(
    String recipientToken,
    String callerName,
  ) async {
    // This would typically be called from your backend
    developer.log(
      'Sending call notification to $recipientToken from $callerName',
      name: 'NotificationService',
    );
  }
}
