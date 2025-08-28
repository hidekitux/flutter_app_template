import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Firebase services configuration and initialization
class FirebaseConfig {
  FirebaseConfig._();

  static FirebaseAnalytics? analytics;
  static FirebaseAuth? auth;
  static FirebaseMessaging? messaging;
  static FirebaseCrashlytics? crashlytics;
  
  static bool _isInitialized = false;
  static bool get isInitialized => _isInitialized;

  /// Initialize Firebase services (optional)
  /// Firebase will only be initialized if firebase_options.dart exists
  static Future<void> initialize() async {
    try {
      // Try to check if Firebase options file exists
      // This is a workaround since we can't directly check file existence in Flutter
      // If the file doesn't exist, Firebase initialization will fail and we'll catch it
      await Firebase.initializeApp();
      
      _isInitialized = true;

      // Initialize Analytics
      analytics = FirebaseAnalytics.instance;
      await analytics!.setAnalyticsCollectionEnabled(!kDebugMode);

      // Initialize Auth
      auth = FirebaseAuth.instance;
      await auth!.setLanguageCode('en');

      // Initialize Crashlytics
      crashlytics = FirebaseCrashlytics.instance;
      
      // Configure Crashlytics
      await crashlytics!.setCrashlyticsCollectionEnabled(!kDebugMode);
      
      // Pass all uncaught errors to Crashlytics
      FlutterError.onError = crashlytics!.recordFlutterFatalError;
      
      // Pass all uncaught asynchronous errors to Crashlytics
      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics?.recordError(error, stack, fatal: true);
        return true;
      };

      // Initialize Cloud Messaging
      messaging = FirebaseMessaging.instance;
      await _setupMessaging();
      
      debugPrint('Firebase initialized successfully');
    } catch (e) {
      // Firebase is optional, so we don't throw an error
      debugPrint('Firebase initialization skipped: $e');
      debugPrint('To use Firebase features, please run: flutterfire configure');
      _isInitialized = false;
    }
  }

  /// Setup Firebase Cloud Messaging
  static Future<void> _setupMessaging() async {
    if (messaging == null) return;
    
    try {
      // Request permission for iOS
      final settings = await messaging!.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('User granted permission for notifications');
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        debugPrint('User granted provisional permission');
      } else {
        debugPrint('User declined or has not accepted permission');
      }

      // Get FCM token
      final token = await messaging!.getToken();
      debugPrint('FCM Token: $token');

      // Listen to token refresh
      messaging!.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token refreshed: $newToken');
        // TODO: Send token to your server
      });

      // Configure foreground message handling
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      
      // Configure background message handling
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
      
      // Handle notification taps
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
      
      // Check if app was opened from a notification
      final initialMessage = await messaging!.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpenedApp(initialMessage);
      }
    } catch (e) {
      debugPrint('Failed to setup messaging: $e');
    }
  }

  /// Handle foreground messages
  static void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message received: ${message.messageId}');
    
    if (message.notification != null) {
      debugPrint('Notification: ${message.notification!.title}');
      // TODO: Show local notification
    }
    
    if (message.data.isNotEmpty) {
      debugPrint('Data: ${message.data}');
      // TODO: Handle data message
    }
  }

  /// Handle when user taps on notification
  static void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Message opened app: ${message.messageId}');
    // TODO: Navigate to specific screen based on message data
  }

  /// Log custom event to Analytics
  static Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    if (analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    
    await analytics!.logEvent(
      name: name,
      parameters: parameters?.map((key, value) => MapEntry(key, value ?? '')),
    );
  }

  /// Set user property for Analytics
  static Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    if (analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    
    await analytics!.setUserProperty(
      name: name,
      value: value,
    );
  }

  /// Set user ID for Analytics and Crashlytics
  static Future<void> setUserId(String? userId) async {
    if (analytics != null) {
      await analytics!.setUserId(id: userId);
    }
    if (crashlytics != null) {
      await crashlytics!.setUserIdentifier(userId ?? '');
    }
  }

  /// Log custom error to Crashlytics
  static Future<void> logError({
    required dynamic error,
    StackTrace? stackTrace,
    dynamic reason,
    bool fatal = false,
  }) async {
    if (crashlytics == null) {
      debugPrint('Firebase Crashlytics not initialized');
      debugPrint('Error: $error');
      if (stackTrace != null) {
        debugPrint('StackTrace: $stackTrace');
      }
      return;
    }
    
    await crashlytics!.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }

  /// Log custom message to Crashlytics
  static void logMessage(String message) {
    if (crashlytics == null) {
      debugPrint('Firebase Crashlytics not initialized');
      debugPrint('Log: $message');
      return;
    }
    
    crashlytics!.log(message);
  }

  /// Set custom key-value pair for Crashlytics
  static Future<void> setCustomKey(String key, Object value) async {
    if (crashlytics == null) {
      debugPrint('Firebase Crashlytics not initialized');
      return;
    }
    
    await crashlytics!.setCustomKey(key, value);
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _handleBackgroundMessage(RemoteMessage message) async {
  debugPrint('Background message received: ${message.messageId}');
  // TODO: Handle background message
}