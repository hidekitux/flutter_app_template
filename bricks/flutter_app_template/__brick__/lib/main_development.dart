import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{package_name}}/app.dart';
import 'package:{{package_name}}/core/config/environment.dart';
import 'package:{{package_name}}/core/di/app_providers.dart';
import 'package:{{package_name}}/core/firebase/firebase_config.dart';
import 'package:{{package_name}}/core/notifications/notification_service.dart';
import 'package:{{package_name}}/core/analytics/analytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize environment
  initializeAppConfig(Environment.development);
  
  // Initialize timezone for notifications
  tz.initializeTimeZones();
  
  // Initialize Firebase (if enabled for development)
  if (appConfig.enableCrashlytics || appConfig.enableAnalytics) {
    await FirebaseConfig.initialize();
  }
  
  // Initialize notification service
  await NotificationService.initialize();
  
  // Request notification permissions
  if (!kIsWeb) {
    await NotificationService.requestPermission();
  }
  
  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  
  // Log app open event (if analytics enabled)
  if (appConfig.enableAnalytics) {
    await AnalyticsService.logAppOpen();
  }
  
  // Enable debug tools in development
  if (kDebugMode) {
    // Enable layout debugging
    debugPaintSizeEnabled = false;
    
    // Enable performance overlay
    // debugPrintRebuildDirtyWidgets = true;
  }
  
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const App(),
    ),
  );
}