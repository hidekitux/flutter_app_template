import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:{{package_name}}/core/firebase/firebase_config.dart';

/// Service for tracking analytics events
class AnalyticsService {
  static FirebaseAnalytics? get _analytics => FirebaseConfig.analytics;
  static FirebaseAnalyticsObserver? get observer => 
      _analytics != null ? FirebaseAnalyticsObserver(analytics: _analytics!) : null;

  /// Log a custom event
  static Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    if (kDebugMode) {
      debugPrint('Analytics Event: $name');
      if (parameters != null) {
        debugPrint('Parameters: $parameters');
      }
    }
    
    await FirebaseConfig.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  /// Log screen view
  static Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    if (kDebugMode) {
      debugPrint('Screen View: $screenName');
    }
    
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    
    await _analytics!.logScreenView(
      screenName: screenName,
      screenClass: screenClass,
    );
  }

  /// Log app open event
  static Future<void> logAppOpen() async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logAppOpen();
  }

  /// Log login event
  static Future<void> logLogin({required String method}) async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logLogin(loginMethod: method);
  }

  /// Log sign up event
  static Future<void> logSignUp({required String method}) async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logSignUp(signUpMethod: method);
  }

  /// Log tutorial begin event
  static Future<void> logTutorialBegin() async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logTutorialBegin();
  }

  /// Log tutorial complete event
  static Future<void> logTutorialComplete() async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logTutorialComplete();
  }

  /// Log search event
  static Future<void> logSearch({
    required String searchTerm,
  }) async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logSearch(searchTerm: searchTerm);
  }

  /// Log share event
  static Future<void> logShare({
    required String contentType,
    required String itemId,
    required String method,
  }) async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logShare(
      contentType: contentType,
      itemId: itemId,
      method: method,
    );
  }

  /// Log select content event
  static Future<void> logSelectContent({
    required String contentType,
    required String itemId,
  }) async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.logSelectContent(
      contentType: contentType,
      itemId: itemId,
    );
  }

  /// Set user ID for tracking
  static Future<void> setUserId(String? userId) async {
    await FirebaseConfig.setUserId(userId);
  }

  /// Set user property
  static Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    if (kDebugMode) {
      debugPrint('Set User Property: $name = $value');
    }
    
    await FirebaseConfig.setUserProperty(
      name: name,
      value: value,
    );
  }

  /// Set default event parameters
  static Future<void> setDefaultEventParameters(
    Map<String, Object?>? parameters,
  ) async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.setDefaultEventParameters(parameters);
  }

  /// Set analytics collection enabled
  static Future<void> setAnalyticsCollectionEnabled(bool enabled) async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.setAnalyticsCollectionEnabled(enabled);
  }

  /// Reset analytics data
  static Future<void> resetAnalyticsData() async {
    if (_analytics == null) {
      debugPrint('Firebase Analytics not initialized');
      return;
    }
    await _analytics!.resetAnalyticsData();
  }

  // Common events for the app

  /// Log Todo created event
  static Future<void> logTodoCreated({
    required String todoId,
    required String priority,
    bool hasDueDate = false,
    int tagCount = 0,
  }) async {
    await logEvent(
      name: 'todo_created',
      parameters: {
        'todo_id': todoId,
        'priority': priority,
        'has_due_date': hasDueDate,
        'tag_count': tagCount,
      },
    );
  }

  /// Log Todo completed event
  static Future<void> logTodoCompleted({
    required String todoId,
    required int completionTimeSeconds,
  }) async {
    await logEvent(
      name: 'todo_completed',
      parameters: {
        'todo_id': todoId,
        'completion_time_seconds': completionTimeSeconds,
      },
    );
  }

  /// Log Todo deleted event
  static Future<void> logTodoDeleted({
    required String todoId,
    required bool wasCompleted,
  }) async {
    await logEvent(
      name: 'todo_deleted',
      parameters: {
        'todo_id': todoId,
        'was_completed': wasCompleted,
      },
    );
  }

  /// Log filter applied event
  static Future<void> logFilterApplied({
    required String filterType,
  }) async {
    await logEvent(
      name: 'filter_applied',
      parameters: {
        'filter_type': filterType,
      },
    );
  }

  /// Log theme changed event
  static Future<void> logThemeChanged({
    required String theme,
  }) async {
    await logEvent(
      name: 'theme_changed',
      parameters: {
        'theme': theme,
      },
    );
  }

  /// Log error event
  static Future<void> logError({
    required String errorType,
    required String errorMessage,
    String? screenName,
  }) async {
    await logEvent(
      name: 'app_error',
      parameters: {
        'error_type': errorType,
        'error_message': errorMessage,
        if (screenName != null) 'screen_name': screenName,
      },
    );
  }

  /// Log performance event
  static Future<void> logPerformance({
    required String operation,
    required int durationMs,
  }) async {
    await logEvent(
      name: 'performance',
      parameters: {
        'operation': operation,
        'duration_ms': durationMs,
      },
    );
  }
}