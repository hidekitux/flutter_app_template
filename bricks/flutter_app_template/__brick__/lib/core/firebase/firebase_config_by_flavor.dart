import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:{{package_name}}/core/config/environment.dart';

// Import environment-specific Firebase options
// These files need to be generated using flutterfire configure for each environment
// import 'package:{{package_name}}/firebase_options_development.dart' as dev;
// import 'package:{{package_name}}/firebase_options_staging.dart' as stg;
// import 'package:{{package_name}}/firebase_options_production.dart' as prod;

/// Get Firebase options based on current environment
FirebaseOptions getFirebaseOptions() {
  switch (appConfig.environment) {
    case Environment.development:
      // return dev.DefaultFirebaseOptions.currentPlatform;
      return _getDevelopmentOptions();
    case Environment.staging:
      // return stg.DefaultFirebaseOptions.currentPlatform;
      return _getStagingOptions();
    case Environment.production:
      // return prod.DefaultFirebaseOptions.currentPlatform;
      return _getProductionOptions();
  }
}

// Temporary placeholder options until actual Firebase projects are configured
// Replace these with actual imports above once flutterfire configure is run for each environment

FirebaseOptions _getDevelopmentOptions() {
  if (kIsWeb) {
    return const FirebaseOptions(
      apiKey: 'DEV_WEB_API_KEY',
      appId: 'DEV_WEB_APP_ID',
      messagingSenderId: 'DEV_MESSAGING_SENDER_ID',
      projectId: 'dev-project-id',
      authDomain: 'dev-project-id.firebaseapp.com',
      storageBucket: 'dev-project-id.appspot.com',
      measurementId: 'DEV_MEASUREMENT_ID',
    );
  }
  
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return const FirebaseOptions(
        apiKey: 'DEV_ANDROID_API_KEY',
        appId: 'DEV_ANDROID_APP_ID',
        messagingSenderId: 'DEV_MESSAGING_SENDER_ID',
        projectId: 'dev-project-id',
        storageBucket: 'dev-project-id.appspot.com',
      );
    case TargetPlatform.iOS:
      return const FirebaseOptions(
        apiKey: 'DEV_IOS_API_KEY',
        appId: 'DEV_IOS_APP_ID',
        messagingSenderId: 'DEV_MESSAGING_SENDER_ID',
        projectId: 'dev-project-id',
        storageBucket: 'dev-project-id.appspot.com',
        iosBundleId: '{{organization}}.{{package_name}}.dev',
      );
    default:
      throw UnsupportedError('Platform not supported');
  }
}

FirebaseOptions _getStagingOptions() {
  if (kIsWeb) {
    return const FirebaseOptions(
      apiKey: 'STG_WEB_API_KEY',
      appId: 'STG_WEB_APP_ID',
      messagingSenderId: 'STG_MESSAGING_SENDER_ID',
      projectId: 'stg-project-id',
      authDomain: 'stg-project-id.firebaseapp.com',
      storageBucket: 'stg-project-id.appspot.com',
      measurementId: 'STG_MEASUREMENT_ID',
    );
  }
  
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return const FirebaseOptions(
        apiKey: 'STG_ANDROID_API_KEY',
        appId: 'STG_ANDROID_APP_ID',
        messagingSenderId: 'STG_MESSAGING_SENDER_ID',
        projectId: 'stg-project-id',
        storageBucket: 'stg-project-id.appspot.com',
      );
    case TargetPlatform.iOS:
      return const FirebaseOptions(
        apiKey: 'STG_IOS_API_KEY',
        appId: 'STG_IOS_APP_ID',
        messagingSenderId: 'STG_MESSAGING_SENDER_ID',
        projectId: 'stg-project-id',
        storageBucket: 'stg-project-id.appspot.com',
        iosBundleId: '{{organization}}.{{package_name}}.stg',
      );
    default:
      throw UnsupportedError('Platform not supported');
  }
}

FirebaseOptions _getProductionOptions() {
  if (kIsWeb) {
    return const FirebaseOptions(
      apiKey: 'PROD_WEB_API_KEY',
      appId: 'PROD_WEB_APP_ID',
      messagingSenderId: 'PROD_MESSAGING_SENDER_ID',
      projectId: 'prod-project-id',
      authDomain: 'prod-project-id.firebaseapp.com',
      storageBucket: 'prod-project-id.appspot.com',
      measurementId: 'PROD_MEASUREMENT_ID',
    );
  }
  
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return const FirebaseOptions(
        apiKey: 'PROD_ANDROID_API_KEY',
        appId: 'PROD_ANDROID_APP_ID',
        messagingSenderId: 'PROD_MESSAGING_SENDER_ID',
        projectId: 'prod-project-id',
        storageBucket: 'prod-project-id.appspot.com',
      );
    case TargetPlatform.iOS:
      return const FirebaseOptions(
        apiKey: 'PROD_IOS_API_KEY',
        appId: 'PROD_IOS_APP_ID',
        messagingSenderId: 'PROD_MESSAGING_SENDER_ID',
        projectId: 'prod-project-id',
        storageBucket: 'prod-project-id.appspot.com',
        iosBundleId: '{{organization}}.{{package_name}}',
      );
    default:
      throw UnsupportedError('Platform not supported');
  }
}