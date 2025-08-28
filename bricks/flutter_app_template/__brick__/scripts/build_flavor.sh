#!/bin/bash

# Script to build Flutter app with different flavors

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_color() {
    echo -e "${2}${1}${NC}"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [platform] [flavor] [type]"
    echo ""
    echo "Platforms:"
    echo "  android, apk       - Build Android APK"
    echo "  appbundle, aab     - Build Android App Bundle"
    echo "  ios                - Build iOS"
    echo "  ipa                - Build iOS IPA"
    echo "  web                - Build Web"
    echo ""
    echo "Flavors:"
    echo "  dev, development   - Development environment"
    echo "  stg, staging       - Staging environment"
    echo "  prod, production   - Production environment"
    echo ""
    echo "Types (optional):"
    echo "  debug              - Debug build"
    echo "  profile            - Profile build"
    echo "  release            - Release build (default)"
    echo ""
    echo "Examples:"
    echo "  $0 android dev           - Build development APK in release mode"
    echo "  $0 ios staging debug     - Build staging iOS in debug mode"
    echo "  $0 web prod              - Build production web in release mode"
}

# Parse arguments
if [ $# -lt 2 ]; then
    print_color "Error: Not enough arguments" "$RED"
    echo ""
    show_usage
    exit 1
fi

PLATFORM=$1
FLAVOR=$2
BUILD_TYPE=${3:-release}

# Map platform aliases
case $PLATFORM in
    android|apk)
        PLATFORM="apk"
        ;;
    appbundle|aab)
        PLATFORM="appbundle"
        ;;
    ios)
        PLATFORM="ios"
        ;;
    ipa)
        PLATFORM="ipa"
        ;;
    web)
        PLATFORM="web"
        ;;
    *)
        print_color "Error: Unknown platform '$PLATFORM'" "$RED"
        echo ""
        show_usage
        exit 1
        ;;
esac

# Map flavor aliases
case $FLAVOR in
    dev|development)
        FLAVOR="development"
        TARGET="lib/main_development.dart"
        ;;
    stg|staging)
        FLAVOR="staging"
        TARGET="lib/main_staging.dart"
        ;;
    prod|production)
        FLAVOR="production"
        TARGET="lib/main_production.dart"
        ;;
    *)
        print_color "Error: Unknown flavor '$FLAVOR'" "$RED"
        echo ""
        show_usage
        exit 1
        ;;
esac

# Validate build type
case $BUILD_TYPE in
    debug|profile|release)
        ;;
    *)
        print_color "Error: Unknown build type '$BUILD_TYPE'" "$RED"
        echo ""
        show_usage
        exit 1
        ;;
esac

# Create output directory
OUTPUT_DIR="build/outputs/$FLAVOR"
mkdir -p "$OUTPUT_DIR"

# Print configuration
print_color "Building Flutter App" "$GREEN"
print_color "Platform: $PLATFORM" "$YELLOW"
print_color "Flavor: $FLAVOR" "$YELLOW"
print_color "Target: $TARGET" "$YELLOW"
print_color "Build Type: $BUILD_TYPE" "$YELLOW"
print_color "Output Dir: $OUTPUT_DIR" "$BLUE"
echo ""

# Build based on platform
case $PLATFORM in
    apk)
        print_color "Building Android APK..." "$GREEN"
        flutter build apk --flavor "$FLAVOR" --target "$TARGET" --$BUILD_TYPE
        
        # Copy to output directory
        APK_SOURCE="build/app/outputs/flutter-apk/app-$FLAVOR-$BUILD_TYPE.apk"
        APK_DEST="$OUTPUT_DIR/{{package_name}}-$FLAVOR-$BUILD_TYPE.apk"
        
        if [ -f "$APK_SOURCE" ]; then
            cp "$APK_SOURCE" "$APK_DEST"
            print_color "APK saved to: $APK_DEST" "$GREEN"
        else
            print_color "Warning: APK not found at expected location" "$YELLOW"
        fi
        ;;
        
    appbundle)
        print_color "Building Android App Bundle..." "$GREEN"
        flutter build appbundle --flavor "$FLAVOR" --target "$TARGET" --$BUILD_TYPE
        
        # Copy to output directory
        AAB_SOURCE="build/app/outputs/bundle/${FLAVOR}Release/app-$FLAVOR-release.aab"
        AAB_DEST="$OUTPUT_DIR/{{package_name}}-$FLAVOR-$BUILD_TYPE.aab"
        
        if [ -f "$AAB_SOURCE" ]; then
            cp "$AAB_SOURCE" "$AAB_DEST"
            print_color "AAB saved to: $AAB_DEST" "$GREEN"
        else
            print_color "Warning: AAB not found at expected location" "$YELLOW"
        fi
        ;;
        
    ios)
        print_color "Building iOS..." "$GREEN"
        flutter build ios --flavor "$FLAVOR" --target "$TARGET" --$BUILD_TYPE --no-codesign
        
        print_color "iOS build complete. Archive available in build/ios/iphoneos/" "$GREEN"
        ;;
        
    ipa)
        print_color "Building iOS IPA..." "$GREEN"
        flutter build ipa --flavor "$FLAVOR" --target "$TARGET" --$BUILD_TYPE
        
        # Copy to output directory
        IPA_SOURCE="build/ios/ipa/{{package_name}}.ipa"
        IPA_DEST="$OUTPUT_DIR/{{package_name}}-$FLAVOR-$BUILD_TYPE.ipa"
        
        if [ -f "$IPA_SOURCE" ]; then
            cp "$IPA_SOURCE" "$IPA_DEST"
            print_color "IPA saved to: $IPA_DEST" "$GREEN"
        else
            print_color "Warning: IPA not found at expected location" "$YELLOW"
        fi
        ;;
        
    web)
        print_color "Building Web..." "$GREEN"
        
        # Web doesn't support flavors directly, use dart-define
        flutter build web --target "$TARGET" --$BUILD_TYPE \
            --dart-define=FLAVOR=$FLAVOR \
            --web-renderer html
        
        # Copy to output directory
        WEB_SOURCE="build/web"
        WEB_DEST="$OUTPUT_DIR/web"
        
        if [ -d "$WEB_SOURCE" ]; then
            rm -rf "$WEB_DEST"
            cp -r "$WEB_SOURCE" "$WEB_DEST"
            print_color "Web build saved to: $WEB_DEST" "$GREEN"
            
            # Create a zip file for easy deployment
            cd "$OUTPUT_DIR"
            zip -r "{{package_name}}-$FLAVOR-web.zip" web/
            cd - > /dev/null
            print_color "Web build zipped: $OUTPUT_DIR/{{package_name}}-$FLAVOR-web.zip" "$GREEN"
        fi
        ;;
esac

print_color "" "$NC"
print_color "Build completed successfully!" "$GREEN"