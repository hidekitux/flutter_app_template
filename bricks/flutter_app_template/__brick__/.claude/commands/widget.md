# Flutter Widget Generator

Create a new Flutter widget following project conventions.

## Usage
```
/widget WidgetName [type]
```

## Parameters
- `WidgetName`: The name of the widget (PascalCase)
- `type`: Optional widget type (stateless, stateful, consumer, hook) - defaults to stateless

## Examples
```
/widget UserProfileCard
/widget LoginForm stateful
/widget UserListTile consumer
```

## Output
Generates a properly structured widget file with:
- Correct imports for the project
- Following naming conventions
- Appropriate widget type
- Basic documentation
- Proper file location in `lib/shared/widgets/` or feature-specific location