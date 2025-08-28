import 'package:flutter/foundation.dart';

/// Environment configuration
enum Environment {
  development,
  staging,
  production,
}

/// Application configuration based on environment
class AppConfig {
  final Environment environment;
  final String appName;
  final String apiBaseUrl;
  final String webSocketUrl;
  final bool enableLogging;
  final bool enableCrashlytics;
  final bool enableAnalytics;
  final bool enablePerformanceMonitoring;
  final Map<String, dynamic> featureFlags;

  const AppConfig({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
    required this.webSocketUrl,
    required this.enableLogging,
    required this.enableCrashlytics,
    required this.enableAnalytics,
    required this.enablePerformanceMonitoring,
    this.featureFlags = const {},
  });

  /// Development environment configuration
  factory AppConfig.development() {
    return const AppConfig(
      environment: Environment.development,
      appName: '{{app_name}} Dev',
      apiBaseUrl: 'https://dev-api.{{organization}}.com',
      webSocketUrl: 'wss://dev-ws.{{organization}}.com',
      enableLogging: true,
      enableCrashlytics: false,
      enableAnalytics: false,
      enablePerformanceMonitoring: false,
      featureFlags: {
        'new_feature': true,
        'experimental_feature': true,
        'debug_menu': true,
      },
    );
  }

  /// Staging environment configuration
  factory AppConfig.staging() {
    return const AppConfig(
      environment: Environment.staging,
      appName: '{{app_name}} Staging',
      apiBaseUrl: 'https://staging-api.{{organization}}.com',
      webSocketUrl: 'wss://staging-ws.{{organization}}.com',
      enableLogging: true,
      enableCrashlytics: true,
      enableAnalytics: true,
      enablePerformanceMonitoring: true,
      featureFlags: {
        'new_feature': true,
        'experimental_feature': false,
        'debug_menu': true,
      },
    );
  }

  /// Production environment configuration
  factory AppConfig.production() {
    return const AppConfig(
      environment: Environment.production,
      appName: '{{app_name}}',
      apiBaseUrl: 'https://api.{{organization}}.com',
      webSocketUrl: 'wss://ws.{{organization}}.com',
      enableLogging: false,
      enableCrashlytics: true,
      enableAnalytics: true,
      enablePerformanceMonitoring: true,
      featureFlags: {
        'new_feature': false,
        'experimental_feature': false,
        'debug_menu': false,
      },
    );
  }

  /// Get environment name
  String get environmentName {
    switch (environment) {
      case Environment.development:
        return 'Development';
      case Environment.staging:
        return 'Staging';
      case Environment.production:
        return 'Production';
    }
  }

  /// Check if debug mode
  bool get isDebug => environment == Environment.development;

  /// Check if production mode
  bool get isProduction => environment == Environment.production;

  /// Check if staging mode
  bool get isStaging => environment == Environment.staging;

  /// Get feature flag value
  bool getFeatureFlag(String key) {
    return featureFlags[key] ?? false;
  }

  /// Debug print configuration (development only)
  void printConfig() {
    if (kDebugMode) {
      debugPrint('=== App Configuration ===');
      debugPrint('Environment: $environmentName');
      debugPrint('App Name: $appName');
      debugPrint('API Base URL: $apiBaseUrl');
      debugPrint('WebSocket URL: $webSocketUrl');
      debugPrint('Logging: $enableLogging');
      debugPrint('Crashlytics: $enableCrashlytics');
      debugPrint('Analytics: $enableAnalytics');
      debugPrint('Performance: $enablePerformanceMonitoring');
      debugPrint('Feature Flags: $featureFlags');
      debugPrint('========================');
    }
  }
}

/// Global app configuration instance
late AppConfig appConfig;

/// Initialize app configuration
void initializeAppConfig(Environment environment) {
  switch (environment) {
    case Environment.development:
      appConfig = AppConfig.development();
      break;
    case Environment.staging:
      appConfig = AppConfig.staging();
      break;
    case Environment.production:
      appConfig = AppConfig.production();
      break;
  }
  
  appConfig.printConfig();
}