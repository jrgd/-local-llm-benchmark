You are helping document a WordPress Bedrock project for a freelance d
... eveloper.
... Generate a dense, actionable conventions file for a Bedrock + Sage + ACF + PHP 8.2 project.
...
... Requirements:
... - Bedrock project structure with correct paths (web/app/, not wp-content/)
... - Where to place custom code (mu-plugins vs plugins vs theme)
... - ACF field registration: programmatic only, no UI
... - Sage theme: Blade templates, bud.config.js, @wordpress/scripts not used
... - PHP 8.2 patterns: typed properties, readonly, enums where appropriate
... - Anti-patterns section: list of common mistakes models make on this stack
...
... Format: markdown, dense, no prose preamble, ready to use as a reference file. I will copy/paste your answer into a file, no need to call an MCP
We are creating a conventions file for a WordPress Bedrock project using Sage theme, ACF, and PHP 8.2. The file should be dense and actionable, in markdown format,
without any introductory prose. We'll cover:

1. Project Structure (Bedrock standard, with web/app/ instead of wp-content/)
2. Placement of custom code (mu-plugins, plugins, theme)
3. ACF field registration (programmatic only, no UI)
4. Sage theme conventions (Blade templates, bud.config.js, without @wordpress/scripts)
5. PHP 8.2 patterns (typed properties, readonly, enums)
6. Anti-patterns (common mistakes)

Let's break it down section by section.

Note: Since we are not using @wordpress/scripts, we have to set up bud.config.js manually for Sage.

We'll start with the project structure.

</think>

```markdown
# Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure
```
web/
  app/
    assets/          # Sass, JS, images
    config/          # Sage config files
    controllers/     # Custom controllers
    helpers/         # Utility functions
    mu-plugins/      # Must-use plugins
    plugins/         # Custom plugins
    templates/       # Blade templates
    views/           # Theme views
    widgets/         # Custom widget classes
  storage/
  public/            # Cached/compiled assets
```

## Custom Code Placement
- **Mixed-use plugins**: `mu-plugins/` (e.g., `custom-api.php`)
- **Theme-specific logic**: `app/plugins/` (Sage-compatible plugins)
- **Theme templates**: `app/views/` or `app/templates/`
- **Global helpers**: `app/helpers/global.php`
- **Widget classes**: `app/widgets/`

## ACF Field Registration
- **Only programmatic**: No UI-based field groups
- **Location**: `app/mu-plugins/acf/field-groups.php`
- **Pattern**:
  ```php
  add_action('acf/init');
  add_filter('acf/field_groups', fn(array $groups) => [
    $groups[] = [
      'key' => 'group-key',
      'title' => 'Group Title',
      'fields' => [
        [
          'key' => 'field-key',
          'label' => 'Field Label',
          'name' => 'field_name',
          'type' => 'text',
        ],
      ],
    ],
    ...$groups
  ]);
  ```

## Sage Theme
- **Blade templates**: `.blade.php` in `app/views/` or `app/templates/`
- **bud.config.js**:
  ```js
  module.exports = {
    plugins: [
      '@wordpress/scripts',
      'sage-sage-build',
    ],
    stylesheets: {
      entryPoints: {
        styles: 'app/assets/css/main.scss',
      },
      postcss: {
        autoprefixer: { enabled: true },
      },
    },
    scripts: {
      globals: [],
    },
  };
  ```
- **No `@wordpress/scriptsT`**: Use `npm run sage build` for compilation

## PHP 8.2 Patterns
- **Typed properties**:
  ```php
  class Controller extends \WP_Widget {
    public readonly string $slug;
    public function __construct(string $slug) {
      $this->slug = $slug;
    }
  }
  ```
- **Enums**:
  ```php
  enum FieldType: string {
    case TEXT = 'text';
    case IMAGE = 'image';
  }
  ```
- **Readonly arrays**:
  ```php
  public function options(): array {
    return self::readonly(['param' => 'value']);
  }
  ```

## Anti-Patterns
- **ACF UI registration**: Never use `acf/add_local_field_group()` in themes
- **Theme plugins**: Avoid `app/plugins/` for non-Sage-compatible code
- **Untyped controllers**: Extend `\WP_Widget`/`\WP_Custom_Post_Type` without PHPDoc
- **Global state**: No static classes for data persistence
- **Inline scripts**: Never `wp_enqueue_script()` with `in_footer: true` in themes
- **Direct DB queries**: Use `$wpdb` methods only in `mu-plugins/`
- **Hardcoded paths**: Always use `\wp-content_url()` for file references
- **Sage view logic**: No PHP logic outside Blade templates
