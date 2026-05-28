```markdown
# WordPress Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure
```
web/
  app/
    mu-plugins/          # Must-use plugins (core functionality)
    plugins/             # Regular plugins (optional features)
    themes/
      sage/              # Sage theme (Blade templates)
    uploads/             # Media uploads
    cache/               # Object cache
    logs/                # Debug logs
app/
  Config/               # Environment configurations
  bootstrap.php         # Bootstrapping
  public/               # Public-facing routes
  admin/                # Admin-facing routes
  View/                 # Custom view components
  Acf/                  # ACF field definitions
  Models/               # Business logic
  Services/             # External integrations
  Helpers/              # Utility functions
  Providers/            # Service providers
```

## Code Placement
- **mu-plugins**: Core functionality (custom post types, taxonomies, ACF field groups)
- **plugins**: Optional features (third-party integrations, non-critical functionality)
- **theme**: Presentation layer (Blade templates, assets, minimal logic)

## ACF Field Registration
- **Programmatic only**: No UI registration
- **Location**: `app/Acf/`
- **Pattern**:
  ```php
  namespace App\Acf;

  enum PostTypeFields
  {
      case Hero;
      case ContentBlocks;
  }

  final readonly class PostTypeFieldsManager
  {
      public function __construct(private PostTypeFields $field)
      {}

      public function register(): void
      {
          acf_add_local_field_group([
              'key' => 'group_' . $this->field->value,
              'title' => ucfirst($this->field->value),
              'fields' => $this->getFields(),
              'location' => [['post_type' => 'post']],
          ]);
      }

      private function getFields(): array
      {
          return match ($this->field) {
              PostTypeFields::Hero => [/* fields */],
              PostTypeFields::ContentBlocks => [/* fields */],
          };
      }
  }
  ```

## Sage Theme
- **Blade templates**: `resources/views/`
- **Assets**: `resources/assets/`
- **bud.config.js**: Not used (Webpack 5 + Laravel Mix)
- **@wordpress/scripts**: Not used (Laravel Mix for asset compilation)

## PHP 8.2 Patterns
- **Typed properties**:
  ```php
  class UserModel
  {
      public function __construct(
          public readonly int $id,
          public string $name,
          public ?string $email = null
      ) {}
  }
  ```
- **Enums**:
  ```php
  enum PostStatus: string
  {
      case Draft = 'draft';
      case Published = 'publish';
      case Trash = 'trash';
  }
  ```
- **Readonly classes**:
  ```php
  final readonly class Config
  {
      public function __construct(
          public string $siteUrl,
          public string $apiKey
      ) {}
  }
  ```

## Anti-Patterns
- **Direct `wp-content` references**: Always use `app()` or `get_template_directory()`
- **ACF UI registration**: Must be programmatic
- **Global functions in theme**: Encapsulate in classes
- **Untyped properties**: Always use PHP 8.2 typed properties
- **Direct database queries**: Use `WP_Query` or custom models
- **Hardcoded paths**: Use `app()->path()` or `app()->themePath()`
- **Mixing logic in Blade**: Keep templates minimal, move logic to models
- **Ignoring PHP 8.2 features**: Always use `readonly`, `enums`, `match` where applicable
- **No service providers**: Use `app/Providers/` for dependency injection
- **Direct file includes**: Use Composer autoloading
```

```

