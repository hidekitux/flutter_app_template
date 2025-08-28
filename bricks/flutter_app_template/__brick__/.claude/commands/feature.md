# Feature Module Generator

Create a complete feature module with Clean Architecture structure.

## Usage
```
/feature FeatureName
```

## Parameters
- `FeatureName`: The name of the feature (snake_case)

## Example
```
/feature user_profile
/feature shopping_cart
/feature notification
```

## Output
Generates a complete feature module in `lib/features/[feature_name]/` with:
- `domain/` - Entities, repositories interfaces, use cases
- `data/` - Models, data sources, repository implementations  
- `presentation/` - Providers, screens, widgets
- Proper file structure following project conventions
- Basic boilerplate code with TODO comments
- Integration with existing DI container