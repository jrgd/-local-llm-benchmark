# Conventions for Bedrock + Sage + ACF + PHP 8.2 Project

## Project Structure

- **Root Directory (`/`)**
  - `app/`: Custom application code.
    - `mu-plugins/`: Must-use plugins.
    - `plugins/`: Standard plugins.
    - `themes/`: Themes.
      - `sage/`: Sage theme.
        - `assets/`: Static assets.
        - `resources/`: Theme resources.
          - `views/`: Blade templates.
        - `app/`: Theme application code.
          - `Controllers/`: Controller classes.
          - `Models/`: Model classes.
          - `config/`: Theme configuration.
        - `bud.config.js`: Bud configuration (not used, delete).
        - `composer.json`: Sage dependencies.
        - `functions.php`: Theme functions.
        - `style.css`: Theme styles.
  - `config/`: Bedrock configuration.
  - `vendor/`: Composer dependencies.
  - `web/`: Public web directory.
    - `app/`: Symbolic link to `app/`.
    - `index.php`: WordPress entry point.
  - `composer.json`: Project dependencies.
  - `composer.lock`: Dependency locks.
  - `wp-config.php`: WordPress configuration.

## Custom Code Placement

- **Must-Use Plugins (`app/mu-plugins/`)**: Critical functionality that must always be active.
- **Standard Plugins (`app/plugins/`)**: Optional functionality that can be activated/deactivated.
- **Sage Theme (`app/themes/sage/`)**: Frontend presentation layer.
  - **Blade Templates (`resources/views/`)**: Use Blade for template rendering.
  - **Controllers (`app/Controllers/`)**: Handle business logic.
  - **Models (`app/Models/`)**: Define application data structures.
  - **Configuration (`app/config/`)**: Store theme-specific settings.

## ACF Field Registration

- **Programmatic Only**: Register ACF fields programmatically.
  - **Location**: `app/fields.php`.
  - **Example**:
    ```php
    <?php

    useacf;

    acf_add_local_field_group([
        'key' => 'group_1234567890abcdef',
        'title' => 'Example Group',
        'fields' => [
            [
                'key' => 'field_1234567890abcdef',
                'label' => 'Example Field',
                'name' => 'example_field',
                'type' => 'text',
            ],
        ],
        'location' => [
            [
                [
                    'param' => 'post_type',
                    'operator' => '==',
                    'value' => 'post',
                ],
            ],
        ],
    ]);
    ```

## PHP 8.2 Patterns

- **Typed Properties**:
  ```php
  class Example {
      public int $id;
      private string $name;

      public function __construct(int $id, string $name) {
          $this->id = $id;
          $this->name = $name;
      }
  }
  ```

- **Readonly Properties**:
  ```php
  class Example {
      public readonly int $id;
      public readonly string $name;

      public function __construct(int $id, string $name) {
          $this->id = $id;
          $this->name = $name;
      }
  }
  ```

- **Enums**:
  ```php
  enum Status: string {
      case Draft = 'draft';
      case Published = 'published';
      case Archived = 'archived';
  }
  ```

## Anti-Patterns

- **Placing Theme Logic in `functions.php`**: Use controllers and models for logic.
- **Using `@wordpress/scripts` in Sage**: Stick to Bud or Webpack directly.
- **Mixing Must-Use and Standard Plugins**: Keep critical functionality in mu-plugins.
- **ACF Fields via UI**: Use programmatic registration for consistency.
- **Untyped Properties**: Always use type declarations for properties.
- **Global State**: Avoid using global variables; prefer dependency injection.
- **Magic Methods Overloading**: Use explicit methods instead of magic methods.
- **Mixing PHP Versions**: Ensure all dependencies are compatible with PHP 8.2.
- **Non-Blade Templates**: Use Blade for all frontend templates in Sage.
- **Inline CSS/JS**: Use separate files for CSS and JavaScript, enqueue via WordPress functions.

