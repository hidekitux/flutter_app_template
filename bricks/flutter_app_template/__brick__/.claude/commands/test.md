# Test Generator

Create test files following project testing conventions.

## Usage
```
/test FilePath [type]
```

## Parameters
- `FilePath`: Path to the source file to test (relative to lib/)
- `type`: Test type (unit, widget, integration) - defaults to unit

## Examples
```
/test features/user/domain/repositories/user_repository.dart unit
/test shared/widgets/custom_button.dart widget
/test features/auth/presentation/screens/login_screen.dart integration
```

## Output
Generates test file with:
- Proper test structure and imports
- Mockito mocks for dependencies (if needed)
- Basic test cases following AAA pattern (Arrange, Act, Assert)
- Coverage for main functionality
- Integration with project's testing infrastructure