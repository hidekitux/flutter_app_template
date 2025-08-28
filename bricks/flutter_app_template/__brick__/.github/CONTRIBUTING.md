# Contributing to {{app_name}}

First off, thank you for considering contributing to {{app_name}}! 🎉

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Process](#development-process)
- [Pull Request Process](#pull-request-process)
- [Style Guidelines](#style-guidelines)
- [Commit Messages](#commit-messages)
- [Testing](#testing)
- [Documentation](#documentation)

## 📜 Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code.

## 🚀 Getting Started

1. **Fork the repository** and clone your fork
2. **Create a branch** for your feature or fix
3. **Make your changes** following our guidelines
4. **Test your changes** thoroughly
5. **Submit a pull request**

## 💻 Development Process

### Setting Up Your Development Environment

```bash
# Clone your fork
git clone https://github.com/your-username/{{package_name}}.git
cd {{package_name}}

# Add upstream remote
git remote add upstream https://github.com/{{organization}}/{{package_name}}.git

# Install dependencies
flutter pub get

# Generate code
dart run build_runner build --delete-conflicting-outputs

# Run tests
flutter test
```

### Creating a Feature Branch

```bash
# Update your local main branch
git checkout main
git pull upstream main

# Create a feature branch
git checkout -b feature/your-feature-name
```

## 🔄 Pull Request Process

1. **Update Documentation**: Update the README.md with details of changes if needed
2. **Add Tests**: Add tests for any new functionality
3. **Pass All Tests**: Ensure all tests pass locally
4. **Code Quality**: Run `flutter analyze` and `dart format .`
5. **Commit Message**: Follow our commit message conventions
6. **PR Description**: Fill out the PR template completely
7. **Review**: Address any feedback from reviewers

### PR Checklist

- [ ] Code follows the project's style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex code
- [ ] Documentation updated
- [ ] No new warnings generated
- [ ] Tests added and passing
- [ ] Dependent changes merged

## 🎨 Style Guidelines

### Dart/Flutter Style

We use `very_good_analysis` for linting. Key points:

- **File naming**: snake_case (e.g., `user_service.dart`)
- **Class naming**: PascalCase (e.g., `UserService`)
- **Variable/function naming**: camelCase (e.g., `getUserData`)
- **Constants**: SCREAMING_SNAKE_CASE (e.g., `API_BASE_URL`)
- **Private members**: Leading underscore (e.g., `_privateMethod`)

### Code Organization

```dart
// 1. Imports (sorted alphabetically within groups)
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:{{package_name}}/core/error/failures.dart';

// 2. Part files
part 'user.g.dart';

// 3. Classes/Functions
class UserService {
  // Public members first
  final UserRepository repository;
  
  // Constructor
  UserService(this.repository);
  
  // Public methods
  Future<User> getUser() {...}
  
  // Private members
  final _controller = StreamController<User>();
  
  // Private methods
  void _processUser() {...}
}
```

## 📝 Commit Messages

We follow [Conventional Commits](https://www.conventionalcommits.org/):

### Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- **feat**: New feature
- **fix**: Bug fix
- **docs**: Documentation only
- **style**: Code style (formatting, missing semicolons, etc)
- **refactor**: Code change that neither fixes a bug nor adds a feature
- **perf**: Performance improvement
- **test**: Adding or updating tests
- **build**: Changes to build system or dependencies
- **ci**: CI/CD configuration changes
- **chore**: Other changes that don't modify src or test files

### Examples
```bash
feat(todo): add priority filtering
fix(auth): resolve token refresh issue
docs(readme): update installation instructions
test(todo): add unit tests for TodoRepository
```

## 🧪 Testing

### Running Tests

```bash
# All tests
flutter test

# Specific test file
flutter test test/features/todo/domain/entities/todo_test.dart

# With coverage
flutter test --coverage

# Integration tests
flutter test integration_test
```

### Writing Tests

- Place tests in `test/` mirroring the `lib/` structure
- Name test files with `_test.dart` suffix
- Use descriptive test names
- Follow AAA pattern (Arrange, Act, Assert)

Example:
```dart
group('TodoEntity', () {
  test('should mark todo as overdue when due date is in the past', () {
    // Arrange
    final todo = Todo(
      id: '1',
      title: 'Test',
      dueDate: DateTime.now().subtract(Duration(days: 1)),
    );
    
    // Act
    final isOverdue = todo.isOverdue;
    
    // Assert
    expect(isOverdue, true);
  });
});
```

## 📚 Documentation

### Code Documentation

```dart
/// Fetches user data from the repository.
/// 
/// Returns a [User] object if successful.
/// Throws [NetworkException] if there's a connection issue.
/// 
/// Example:
/// ```dart
/// final user = await userService.getUser();
/// print(user.name);
/// ```
Future<User> getUser() async {
  // Implementation
}
```

### README Updates

Update the README when:
- Adding new features
- Changing setup instructions
- Modifying architecture
- Adding dependencies

## 🏗️ Architecture Guidelines

Follow Clean Architecture principles:

1. **Domain Layer**: Pure Dart, no Flutter dependencies
2. **Data Layer**: Repository implementations, data sources
3. **Presentation Layer**: UI components, state management

## 🔍 Code Review Guidelines

### For Reviewers

- Be constructive and respectful
- Explain the "why" behind suggestions
- Approve PRs promptly when ready
- Use GitHub's suggestion feature for simple fixes

### For Contributors

- Respond to all comments
- Ask for clarification if needed
- Be open to feedback
- Update your PR based on reviews

## 🎯 Areas for Contribution

- 🐛 Bug fixes
- ✨ New features
- 📚 Documentation improvements
- 🧪 Test coverage increases
- ⚡ Performance optimizations
- 🌐 Internationalization
- ♿ Accessibility improvements

## 💬 Getting Help

- Create an issue for bugs or features
- Join our discussions for questions
- Tag maintainers for urgent issues

## 🙏 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Project documentation

Thank you for contributing! 🚀