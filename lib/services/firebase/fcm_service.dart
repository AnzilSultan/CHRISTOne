import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:christone/services/firebase/firestore_service.dart';
import 'package:flutter/foundation.dart';

class FCMService {
  final FirebaseMessaging _messaging;
  final FirestoreService _firestoreService;

  FCMService({
    FirebaseMessaging? messaging,
    FirestoreService? firestoreService,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestoreService = firestoreService ?? FirestoreService();

  Future<void> initialize() async {
    // Request permission
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permission');
    } else {
      debugPrint('User declined or has not accepted permission');
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Received a foreground message: ${message.messageId}');
      if (message.notification != null) {
        debugPrint('Message also contained a notification: ${message.notification}');
      }
    });
  }

  Future<String?> getToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> saveTokenToUser(String userId) async {
    try {
      final token = await getToken();
      if (token != null) {
        // Assuming FirestorePaths.users(userId) is simply 'users/$userId'
        // Using string directly to avoid undefined constant error, 
        // normally you'd use FirestorePaths.users(userId)
        await _firestoreService.updateDocument('users/$userId', {
          'fcmToken': token,
          'fcmTokenUpdatedAt': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      debugPrint('Error saving FCM token to user: $e');
    }
  }
}
