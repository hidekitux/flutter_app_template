# Flutter App Template - Development Guidelines

## Project Overview

A battery-included Flutter template project for indie developers.

## Architecture Patterns

- **Clean Architecture + MVVM**: Separation of domain, data, and presentation layers
- **Feature-based Structure**: Feature-specific modules under `lib/features/`
- **Riverpod State Management**: Type-safe state management with riverpod_generator

## Coding Standards

- **Lint**: Strict code quality standards based on very_good_analysis
- **Code Generation**: Actively utilize automatic code generation with build_runner
- **Immutable Data**: Immutable data classes using freezed
- **Type Safety**: Maximize Dart's type system

## Naming Conventions

- **File Names**: snake_case (e.g., `user_profile_card.dart`)
- **Class Names**: PascalCase (e.g., `UserProfileCard`)
- **Variable/Function Names**: camelCase (e.g., `getUserData`)
- **Constants**: SCREAMING_SNAKE_CASE (e.g., `API_BASE_URL`)
- **Private Members**: Underscore prefix (e.g., `_privateMethod`)

## Common Commands

### Basic Development Flow
- `mise run dev`: Start development server
- `mise run gen`: Execute code generation
- `mise run test`: Run tests with coverage
- `mise run fix`: Execute code analysis and formatting
- `mise run clean`: Clean up project

### Build & Deploy
- `mise run build-android`: Build Android APK/AAB
- `mise run build-ios`: Build iOS IPA
- `mise run build-web`: Build for web

### Maintenance
- `mise run upgrade`: Update dependencies
- `mise run firebase`: Configure Firebase

## Development Workflow

1. **Feature Development**: Implement in order: Domain → Data → Presentation
2. **Testing**: Always create tests for each layer
3. **Code Generation**: Run `mise run gen` after changes
4. **Quality Check**: Verify quality with `mise run fix` before committing

## Directory Structure

```
lib/
├── core/           # Common functionality (DI, errors, network, etc.)
├── features/       # Feature-specific modules
│   ├── auth/       # Authentication
│   ├── user/       # User management
│   └── settings/   # Settings
├── shared/         # Shared components
│   ├── widgets/    # Common widgets
│   ├── themes/     # Theme definitions
│   └── extensions/ # Extensions
└── app.dart        # Application entry point
```

## Technology Stack

- **State Management**: Riverpod (riverpod_generator)
- **Routing**: go_router
- **API Client**: Dio + Retrofit
- **Local DB**: Hive + Drift
- **Code Generation**: freezed, json_serializable, build_runner
- **Testing**: mockito, flutter_test

## Design Principles

- **For Indie Developers**: Start small and scale gradually
- **AI-first Development**: Structure easily understood by AI tools like Claude Code
- **Battery-included**: Pre-integrated essential features like auth, billing, and analytics
- **Type Safety**: Maximize compile-time errors to minimize runtime errors

## Running Tests

```bash
# Run all tests
mise run test

# Run specific test
flutter test test/unit/user_service_test.dart

# Generate coverage report
mise run coverage
```

## Project-specific Features

- **MCP Integration**: Pre-configured dart, git, gemini-cli, sqlite, openapi servers
- **mise Management**: Centralized management of dev environment, tools, and commands via mise.toml
- **AI Optimized**: Structure optimized for efficient development assistance by AI like Claude Code

## Recommended Development Approach

1. **Explore**: Understand existing codebase and architecture
2. **Plan**: Clarify feature requirements and decide implementation approach
3. **Implement**: Develop incrementally in order: Domain → Data → Presentation
4. **Test**: Create tests for each layer and verify coverage
5. **Commit**: Make meaningful commits after quality checks

## Tools to Utilize

- dart
- sequentialthinking
- gemini-cli