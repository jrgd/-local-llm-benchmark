```markdown
# WordPress Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure

```
web/
  app/
    mu-plugins/          # Must-use plugins (core functionality)
    plugins/             # Regular plugins (optional features)
    themes/
      sage/              # Sage theme directory
        app/             # Theme assets
          css/           # Compiled CSS
          js/            # Compiled JS
          views/         # Blade templates
        resources/       # Source assets
          assets/        # Source CSS/JS
          views/         # Blade partials
        composer.json    # Theme dependencies
        functions.php    # Theme bootstrap
        sage-service-provider.php # Service provider
        config/          # Theme configuration
          acf.php        # ACF field registration
          assets.php     # Asset configuration
          views.php      # View configuration
        templates/       # Front-end templates
```

## Code Placement

### Must-Use Plugins (`mu-plugins/`)
- Core functionality (custom post types, taxonomies, REST API endpoints)
- Required for site operation
- Loaded before regular plugins

### Regular Plugins (`plugins/`)
- Optional features (e.g., custom widgets, shortcodes)
- Can be disabled without breaking site

### Theme (`themes/sage/`)
- Presentation layer (templates, assets, Blade components)
- Business logic should live in `mu-plugins/` or `plugins/`

## ACF Field Registration

- **Programmatic only**: No UI registration
- Location: `config/acf.php`
- Example:
  ```php
  <?php
  add_action('acf/init', function() {
      acf_register_field_group([
          'title' => 'Post Metadata',
          'fields' => [
              [
                  'name' => 'hero_image',
                  'label' => 'Hero Image',
                  'type' => 'image',
                  'required' => true,
              ],
          ],
          'location' => [
              [
                  'param' => 'post_type',
                  'operator' => '==',
                  'value' => 'post',
              ],
          ],
      ]);
  });
  ```

## Sage Theme

### Blade Templates
- All templates must use Blade syntax
- Extend `resources/views/app.blade.php`
- Use `@include`, `@extends`, `@section` directives
- No direct PHP in templates

### Asset Compilation
- `bud.config.js` for asset pipeline
- No `@wordpress/scripts`
- Example `bud.config.js`:
  ```javascript
  import { defineConfig } from '@roots/bud';
  import php from '@roots/bud-php';

  export default defineConfig({
      entry: ['app'],
      public: '/app/themes/sage/public',
      php: {
          manifest: 'public/mix-manifest.json',
      },
  });
  ```

## PHP 8.2 Patterns

### Typed Properties
```php
class PostRepository {
    private string $postType;
    private readonly int $limit;

    public function __construct(string $postType, int $limit = 10) {
        $this->postType = $postType;
        $this->limit = $limit;
    }
}
```

### Readonly Properties
```php
class Config {
    public readonly string $env;
    public readonly array $options;

    public function __construct() {
        $this->env = getenv('WP_ENV');
        $this->options = get_option('site_options');
    }
}
```

### Enums
```php
enum PostStatus: string {
    case Draft = 'draft';
    case Published = 'publish';
    case Trash = 'trash';

    public function label(): string {
        return match($this) {
            self::Draft => 'Draft',
            self::Published => 'Published',
            self::Trash => 'Trash',
        };
    }
}
```

## Anti-Patterns

### 1. Mixing Logic and Presentation
- ❌ Business logic in Blade templates
- ✅ Move logic to `mu-plugins/` or `plugins/`

### 2. Direct Database Queries
- ❌ `global $wpdb; $wpdb->get_results(...)`
- ✅ Use WP_Query or custom repository classes

### 3. ACF UI Registration
- ❌ Registering fields via ACF admin UI
- ✅ All fields must be registered programmatically

### 4. Hardcoded Paths
- ❌ `/wp-content/themes/sage/...`
- ✅ Use `get_template_directory()` or `get_stylesheet_directory()`

### 5. Global Variables
- ❌ `$global_var = 'value';`
- ✅ Dependency injection or service container

### 6. Direct File Includes
- ❌ `include 'path/to/file.php';`
- ✅ Use WordPress hooks and filters

### 7. Untyped Functions
- ❌ `function get_posts() { ... }`
- ✅ `function get_posts(array $args): array { ... }`

### 8. Ignoring PHP 8.2 Features
- ❌ Using `mixed` type when specific types exist
- ✅ Use `string`, `int`, etc., or `array{key: type}`

### 9. Direct Output in PHP
- ❌ `echo '<div>...</div>';`
- ✅ Use Blade templates for output

### 10. Inconsistent Naming
- ❌ `getPost()`, `get_post()`, `getPostData()`
- ✅ `get_post()` (WordPress) or `getPost()` (custom, camelCase)
```

This conventions file is designed to be dense and actionable, providing clear guidelines for a Bedrock + Sage + ACF + PHP 8.2 project.

