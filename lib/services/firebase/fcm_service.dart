import 'dart:async';
import 'dart:developer' as developer;

import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  developer.log('Background push received: ${message.messageId}', name: 'fcm');
}

final fcmServiceProvider = Provider<FcmService>((ref) {
  final service = FcmService();
  ref.onDispose(service.dispose);
  return service;
});

/// Firebase Cloud Messaging integration.
///
/// Responsibilities that live entirely on the client: ask for permission,
/// register the device token on users/{uid}, keep it fresh, remove it when the
/// student turns push off or signs out, and mirror foreground pushes into the
/// in-app notification list. Sending pushes requires a server (Firebase
/// Console campaigns or a backend using the stored tokens); nothing here
/// pretends to send a message.
class FcmService {
  final FirebaseFirestore _firestore;
  FirebaseMessaging? _messaging;

  String? _syncedUid;
  String? _syncedToken;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  bool _syncInProgress = false;

  FcmService({FirebaseFirestore? firestore, FirebaseMessaging? messaging})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _messaging = messaging;

  /// Push is wired for Android and iOS. Web needs a service worker and VAPID
  /// key and desktop has no FCM implementation, so those platforms are
  /// treated as unsupported and every method is a no-op there.
  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static void registerBackgroundHandler() {
    if (!isSupported) return;
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  FirebaseMessaging get _fm => _messaging ??= FirebaseMessaging.instance;

  /// Registers (or removes) the device token according to the user's push
  /// preference. Safe to call on every profile emission; it only touches
  /// Firestore when something changed.
  Future<void> syncForUser(AppUser user) async {
    if (!isSupported || _syncInProgress) return;
    if (!user.notificationPrefs.push) {
      if (user.fcmToken != null || _syncedUid == user.uid) {
        await clearToken(user.uid);
      }
      return;
    }
    if (_syncedUid == user.uid && _syncedToken != null && user.fcmToken == _syncedToken) {
      return;
    }

    _syncInProgress = true;
    try {
      final settings = await _fm.requestPermission(alert: true, badge: true, sound: true);
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        developer.log('Push permission denied', name: 'fcm');
        return;
      }
      final token = await _fm.getToken();
      if (token == null) return;
      if (token != user.fcmToken) {
        await _firestore.doc(FirestorePaths.userDoc(user.uid)).set(
          {'fcmToken': token, 'fcmTokenUpdatedAt': FieldValue.serverTimestamp()},
          SetOptions(merge: true),
        );
      }
      _syncedUid = user.uid;
      _syncedToken = token;

      _tokenRefreshSub ??= _fm.onTokenRefresh.listen((fresh) async {
        final uid = _syncedUid;
        if (uid == null) return;
        _syncedToken = fresh;
        await _firestore.doc(FirestorePaths.userDoc(uid)).set(
          {'fcmToken': fresh, 'fcmTokenUpdatedAt': FieldValue.serverTimestamp()},
          SetOptions(merge: true),
        );
      });

      _foregroundSub ??= FirebaseMessaging.onMessage.listen(_mirrorToInbox);
    } catch (e, st) {
      developer.log('FCM sync failed', error: e, stackTrace: st, name: 'fcm');
    } finally {
      _syncInProgress = false;
    }
  }

  /// Removes the stored token so this device stops receiving pushes for the
  /// account (used when push is disabled and before sign-out).
  Future<void> clearToken(String uid) async {
    if (!isSupported) return;
    try {
      await _firestore.doc(FirestorePaths.userDoc(uid)).set(
        {'fcmToken': FieldValue.delete(), 'fcmTokenUpdatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
      await _fm.deleteToken();
    } catch (e, st) {
      developer.log('FCM token removal failed', error: e, stackTrace: st, name: 'fcm');
    } finally {
      _syncedUid = null;
      _syncedToken = null;
    }
  }

  Future<void> _mirrorToInbox(RemoteMessage message) async {
    final uid = _syncedUid;
    final notification = message.notification;
    if (uid == null || notification == null) return;
    try {
      final id = message.messageId ?? 'push_${DateTime.now().millisecondsSinceEpoch}';
      await _firestore.doc(FirestorePaths.notificationDoc(uid, id)).set({
        'id': id,
        'title': notification.title ?? 'CHRISTOne',
        'body': notification.body ?? '',
        'type': message.data['type'] ?? 'general',
        'route': message.data['route'],
        'metadata': message.data,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, st) {
      developer.log('Failed to mirror push to inbox', error: e, stackTrace: st, name: 'fcm');
    }
  }

  void dispose() {
    _tokenRefreshSub?.cancel();
    _foregroundSub?.cancel();
  }
}
