```markdown
# Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure
```
project-root/
├── web/                # Web root (Bedrock)
│   ├── app/            # WordPress core (Bedrock)
│   │   ├── mu-plugins/ # Must-use plugins (Bedrock)
│   │   ├── plugins/    # Plugins (Bedrock)
│   │   ├── themes/     # Themes (Bedrock)
│   │   │   └── sage/   # Sage theme
│   │   │       ├── app/ # Sage app
│   │   │       │   ├── Composers/ # View composers
│   │   │       │   ├── Filters/   # Filters
│   │   │       │   ├── Providers/ # Service providers
│   │   │       │   ├── View/      # Blade templates
│   │   │       │   └── config/    # Config files
│   │   │       ├── resources/ # Assets
│   │   │       │   ├── scripts/  # JS
│   │   │       │   ├── styles/   # CSS
│   │   │       │   └── views/    # Blade templates
│   │   │       ├── bud.config.js # Bud config
│   │   │       └── functions.php # Theme setup
│   │   └── wp/         # WordPress core (Bedrock)
├── config/             # Bedrock config
└── vendor/             # Composer dependencies
```

## Code Placement
- **mu-plugins/**: Core functionality, must-run code (e.g., ACF registration, custom post types).
- **plugins/**: Third-party plugins or large custom features (e.g., custom Gutenberg blocks).
- **theme/**: Presentation layer (Blade templates, assets, Sage-specific logic).

## ACF Field Registration
- **Programmatic only**: No UI. Use `acf_add_local_field_group()` in `mu-plugins/acf-fields.php`.
- **Location**: `web/app/mu-plugins/acf-fields.php`.
- **Example**:
  ```php
  add_action('acf/init', function () {
      acf_add_local_field_group([
          'key' => 'group_page_hero',
          'title' => 'Page Hero',
          'fields' => [
              [
                  'key' => 'field_page_hero_title',
                  'label' => 'Title',
                  'name' => 'hero_title',
                  'type' => 'text',
              ],
          ],
          'location' => [[['param' => 'post_type', 'operator' => '==', 'value' => 'page']]],
      ]);
  });
  ```

## Sage Theme
- **Blade templates**: Use `@extends`, `@section`, `@include` in `resources/views/`.
- **bud.config.js**: Configure assets (JS/CSS) in `bud.config.js`. Example:
  ```js
  export default async (bud) => {
      bud.entry('app', ['@scripts/app', '@styles/app']);
      bud.setPath('@src', 'resources');
      bud.setPath('@dist', 'public');
  };
  ```
- **No `@wordpress/scripts`**: Use Bud for asset pipeline.

## PHP 8.2 Patterns
- **Typed properties**:
  ```php
  class Post {
      public string $title;
      public readonly DateTime $published_at;
  }
  ```
- **Enums**:
  ```php
  enum PostStatus: string {
      case DRAFT = 'draft';
      case PUBLISHED = 'publish';
  }
  ```
- **Readonly classes**:
  ```php
  readonly class Config {
      public function __construct(public string $key) {}
  }
  ```

## Anti-Patterns
1. **ACF UI**: Avoid using ACF admin UI for field groups. Always register programmatically.
2. **Direct WP queries in Blade**: Use view composers or service providers to pass data to templates.
3. **Hardcoded paths**: Use `get_stylesheet_directory()` or Bedrock helpers (`App::path()`).
4. **Global functions in themes**: Prefer dependency injection or service containers.
5. **Mixing logic in templates**: Keep Blade templates dumb; move logic to composers/providers.
6. **Ignoring Bud**: Avoid manual asset management (e.g., `wp_enqueue_script` for JS/CSS).
7. **Untyped properties**: Always declare types for class properties/methods.
8. **Overusing mu-plugins**: Reserve for core functionality; use plugins/theme for features.
```

### Key Notes
- **Bedrock paths**: Always use `web/app/` (not `wp-content/`).
- **Sage**: Blade + Bud only; no `@wordpress/scripts`.
- **PHP 8.2**: Leverage typed properties, enums, readonly where possible.
- **ACF**: Programmatic registration in `mu-plugins/`.
- **Anti-patterns**: Avoid UI for ACF, global functions, and logic in templates.

