# Riverpod Provider Generator

Create a new Riverpod provider with proper code generation setup.

## Usage
```
/provider ProviderName [type]
```

## Parameters
- `ProviderName`: The name of the provider (camelCase for functions, PascalCase for classes)
- `type`: Provider type (simple, notifier, async, stream) - defaults to simple

## Examples
```
/provider userProfile async
/provider TodoNotifier notifier
/provider authState simple
/provider messageStream stream
```

## Output
Generates a provider file with:
- Proper `@riverpod` annotations
- Code generation imports (`riverpod_annotation`)
- Type-safe provider structure
- Basic documentation
- Correct file placement in feature directories