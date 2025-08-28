#!/bin/bash

# Script to run Flutter app with different flavors

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_color() {
    echo -e "${2}${1}${NC}"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [flavor] [mode]"
    echo ""
    echo "Flavors:"
    echo "  dev, development    - Development environment"
    echo "  stg, staging        - Staging environment"
    echo "  prod, production    - Production environment"
    echo ""
    echo "Modes:"
    echo "  debug              - Debug mode (default)"
    echo "  profile            - Profile mode"
    echo "  release            - Release mode"
    echo ""
    echo "Examples:"
    echo "  $0 dev              - Run development in debug mode"
    echo "  $0 staging profile  - Run staging in profile mode"
    echo "  $0 prod release     - Run production in release mode"
}

# Parse arguments
FLAVOR=${1:-dev}
MODE=${2:-debug}

# Map short names to full names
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

# Validate mode
case $MODE in
    debug|profile|release)
        ;;
    *)
        print_color "Error: Unknown mode '$MODE'" "$RED"
        echo ""
        show_usage
        exit 1
        ;;
esac

# Print configuration
print_color "Running Flutter App" "$GREEN"
print_color "Flavor: $FLAVOR" "$YELLOW"
print_color "Target: $TARGET" "$YELLOW"
print_color "Mode: $MODE" "$YELLOW"
echo ""

# Run Flutter
if [ "$MODE" == "debug" ]; then
    flutter run --flavor "$FLAVOR" --target "$TARGET"
else
    flutter run --flavor "$FLAVOR" --target "$TARGET" --$MODE
fi