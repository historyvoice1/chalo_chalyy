import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FCMService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // Initialize FCM configuration
  Future<void> initialize(String? userId) async {
    try {
      // Request permission (iOS/Android 13+)
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        if (kDebugMode) {
          print('User granted notification permissions');
        }
        
        // Get device token
        String? token = await _fcm.getToken();
        if (token != null && userId != null) {
          await saveTokenToFirestore(userId, token);
        }

        // Listen for token updates
        _fcm.onTokenRefresh.listen((newToken) async {
          if (userId != null) {
            await saveTokenToFirestore(userId, newToken);
          }
        });
      }

      // Handle foreground notifications
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (kDebugMode) {
          print('Received foreground notification: ${message.notification?.title}');
        }
        // Handle showing in-app notification UI if desired
      });

      // Handle notification clicks (app in background/terminated)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (kDebugMode) {
          print('Notification clicked, app opened: ${message.data}');
        }
        // Handle navigation to specific screens based on message.data
      });
      
    } catch (e) {
      if (kDebugMode) {
        print('FCM initialization error: $e');
      }
    }
  }

  // Save device token to Firestore
  Future<void> saveTokenToFirestore(String userId, String token) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'fcm_tokens': FieldValue.arrayUnion([token]),
        'last_device_token': token,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error saving FCM token to Firestore: $e');
      }
    }
  }

  // Remove device token from Firestore on logout
  Future<void> removeTokenFromFirestore(String userId) async {
    try {
      String? token = await _fcm.getToken();
      if (token != null) {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'fcm_tokens': FieldValue.arrayRemove([token]),
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error removing FCM token from Firestore: $e');
      }
    }
  }
}
