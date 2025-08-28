# Flutter Flavor Setup Guide

This guide explains how to work with different environments (Development, Staging, Production) in this Flutter project.

## Overview

The project supports three environments:
- **Development** - For local development and testing
- **Staging** - For pre-production testing
- **Production** - For the live application

## Environment Configuration

Each environment has its own:
- App name and bundle ID
- API endpoints
- Firebase project
- Feature flags
- Analytics/Crashlytics settings

## Running the App

### Using VS Code

Select the desired configuration from the launch configurations:
- `Development` - Run dev environment in debug mode
- `Staging` - Run staging environment
- `Production` - Run production environment

### Using Command Line

```bash
# Development
flutter run --flavor development --target lib/main_development.dart

# Staging
flutter run --flavor staging --target lib/main_staging.dart

# Production
flutter run --flavor production --target lib/main_production.dart
```

### Using mise commands

```bash
# Development
mise run dev

# Staging
mise run dev-stg

# Production
mise run dev-prod
```

### Using Shell Scripts

```bash
# Run with flavor
./scripts/run_flavor.sh dev        # Development in debug mode
./scripts/run_flavor.sh staging    # Staging in debug mode
./scripts/run_flavor.sh prod release  # Production in release mode
```

## Building the App

### Using mise commands

```bash
# Android APK
mise run build-apk-dev    # Development APK
mise run build-apk-stg    # Staging APK
mise run build-apk-prod   # Production APK

# iOS
mise run build-ios-dev    # Development iOS
mise run build-ios-stg    # Staging iOS
mise run build-ios-prod   # Production iOS

# Web
mise run build-web-dev    # Development Web
mise run build-web-stg    # Staging Web
mise run build-web-prod   # Production Web
```

### Using Shell Script

```bash
# Build with flavor
./scripts/build_flavor.sh android dev      # Development APK
./scripts/build_flavor.sh ios staging      # Staging iOS
./scripts/build_flavor.sh web prod        # Production Web
```

### Using Flutter Commands

```bash
# Android APK
flutter build apk --flavor development --target lib/main_development.dart
flutter build apk --flavor staging --target lib/main_staging.dart --release
flutter build apk --flavor production --target lib/main_production.dart --release

# Android App Bundle
flutter build appbundle --flavor production --target lib/main_production.dart --release

# iOS
flutter build ios --flavor development --target lib/main_development.dart
flutter build ios --flavor staging --target lib/main_staging.dart --release
flutter build ios --flavor production --target lib/main_production.dart --release

# Web
flutter build web --target lib/main_development.dart
flutter build web --target lib/main_staging.dart --release
flutter build web --target lib/main_production.dart --release
```

## Firebase Configuration

Each environment uses a separate Firebase project:

### 1. Create Firebase Projects

Create three Firebase projects:
- `{{organization}}-dev` for Development
- `{{organization}}-staging` for Staging
- `{{organization}}-prod` for Production

### 2. Configure Each Environment

```bash
# Development
flutterfire configure --project={{organization}}-dev
# Rename generated file to lib/firebase_options_development.dart

# Staging
flutterfire configure --project={{organization}}-staging
# Rename generated file to lib/firebase_options_staging.dart

# Production
flutterfire configure --project={{organization}}-prod
# Rename generated file to lib/firebase_options_production.dart
```

### 3. Update Firebase Config

Edit `lib/core/firebase/firebase_config_by_flavor.dart`:
1. Uncomment the imports for each environment
2. Update the return statements to use the imported options

### 4. Platform-Specific Files

#### Android
Place the appropriate `google-services.json` in:
- `android/app/src/development/google-services.json`
- `android/app/src/staging/google-services.json`
- `android/app/src/production/google-services.json`

#### iOS
Add the appropriate `GoogleService-Info.plist` for each scheme in Xcode.

## Environment Variables

Environment-specific configuration is defined in `lib/core/config/environment.dart`:

```dart
// Access current environment configuration
final config = appConfig;

// Check environment
if (config.isProduction) {
  // Production-only code
}

// Get API base URL
final apiUrl = config.apiBaseUrl;

// Check feature flags
if (config.getFeatureFlag('new_feature')) {
  // Feature-specific code
}
```

## App Identifiers

### Android Bundle IDs
- Development: `{{organization}}.{{package_name}}.dev`
- Staging: `{{organization}}.{{package_name}}.stg`
- Production: `{{organization}}.{{package_name}}`

### iOS Bundle IDs
- Development: `{{organization}}.{{package_name}}.dev`
- Staging: `{{organization}}.{{package_name}}.stg`
- Production: `{{organization}}.{{package_name}}`

## App Names
- Development: `{{app_name}} Dev`
- Staging: `{{app_name}} Staging`
- Production: `{{app_name}}`

## CI/CD Integration

### GitHub Actions

Update workflows to build different flavors:

```yaml
- name: Build Development APK
  run: flutter build apk --flavor development --target lib/main_development.dart

- name: Build Staging APK
  run: flutter build apk --flavor staging --target lib/main_staging.dart --release

- name: Build Production APK
  run: flutter build apk --flavor production --target lib/main_production.dart --release
```

## Testing with Flavors

```bash
# Run tests for specific flavor
flutter test --dart-define=FLAVOR=development
flutter test --dart-define=FLAVOR=staging
flutter test --dart-define=FLAVOR=production
```

## Troubleshooting

### Android Build Issues

1. **Flavor not found**
   - Ensure `android/app/build.gradle.kts` has the flavor configurations
   - Clean and rebuild: `flutter clean && flutter pub get`

2. **Multiple google-services.json conflicts**
   - Place files in flavor-specific directories
   - Ensure each has the correct package name

### iOS Build Issues

1. **Scheme not found**
   - Open in Xcode and create schemes for each flavor
   - Ensure each scheme uses the correct configuration file

2. **Bundle ID mismatch**
   - Check Info.plist for correct bundle ID
   - Verify in Xcode project settings

### Web Build Issues

Web doesn't support flavors directly. Use dart-define:

```bash
flutter build web --dart-define=FLAVOR=production --target lib/main_production.dart
```

## Best Practices

1. **Never commit sensitive data**
   - API keys should be in environment-specific files
   - Use git-crypt or similar for sensitive configuration

2. **Test all flavors**
   - Ensure each flavor builds correctly
   - Test features specific to each environment

3. **Use feature flags**
   - Control feature availability per environment
   - Gradually roll out new features

4. **Monitor each environment**
   - Set up separate analytics dashboards
   - Monitor crashes per environment
   - Track performance metrics

## Environment Checklist

- [ ] Firebase projects created for each environment
- [ ] Firebase configuration files generated
- [ ] Android flavor configuration added
- [ ] iOS schemes and configurations created
- [ ] Environment-specific API endpoints configured
- [ ] App icons differentiated (optional)
- [ ] Analytics/Crashlytics configured per environment
- [ ] CI/CD updated for multi-flavor builds
- [ ] Documentation updated with environment details