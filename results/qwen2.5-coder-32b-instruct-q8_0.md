# Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure

- **Root Directory (`/`)**:
  - `config/`: Bedrock configuration files.
  - `vendor/`: Composer dependencies.
  - `web/`: Public web directory.
    - `app/`: Application code.
      - `mu-plugins/`: Must-use plugins (core functionality).
      - `plugins/`: Optional plugins.
      - `themes/`: WordPress themes.
        - `sage/`: Sage theme directory.
          - `assets/`: Static assets.
          - `resources/`: Blade templates, views, and assets.
          - `app/`: PHP application code.
            - `Controllers/`: Blade controllers.
            - `Services/`: Business logic services.
          - `bud.config.js`: Configuration for asset build (not used).
          - `composer.json`: Sage dependencies.
          - `functions.php`: Sage functions.
          - `index.php`: Sage entry point.
    - `wp/`: WordPress core files (managed by Composer).

## Custom Code Placement

- **mu-plugins/**: Use for essential, non-removable code that should always be active. Example: configuration settings, essential hooks.
- **plugins/**: Use for optional plugins that can be enabled/disabled. Example: custom functionality, integrations.
- **themes/sage/**: Use for theme-specific code. Example: Blade templates, styles, scripts, controllers.

## ACF Field Registration

- **Programmatic Only**: Use `acf/` directory within `web/app/mu-plugins/` for ACF field registration.
- **Example**:
  ```php
  <?php
  // web/app/mu-plugins/acf/fields.php

  if (function_exists('acf_add_local_field_group')) {
      acf_add_local_field_group([
          'key' => 'group_1234567890',
          'title' => 'Example Field Group',
          'fields' => [
              [
                  'key' => 'field_1234567890',
                  'label' => 'Example Text Field',
                  'name' => 'example_text_field',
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
  }
  ```

## Sage Theme

- **Blade Templates**: Use Blade for templating.
- **bud.config.js**: Not used. Use `webpack.config.js` for custom asset builds if necessary.
- **@wordpress/scripts**: Not used. Use custom build tools or `bud.js` for asset management.
- **Example Blade Template**:
  ```blade
  <!-- resources/views/single.blade.php -->

  @extends('layouts.app')

  @section('content')
      <article>
          <h1>{{ $post->post_title }}</h1>
          <div class="content">{!! $post->post_content !!}</div>
      </article>
  @endsection
  ```

## PHP 8.2 Patterns

- **Typed Properties**:
  ```php
  class Example {
      public string $name;
      private int $age;

      public function __construct(string $name, int $age) {
          $this->name = $name;
          $this->age = $age;
      }
  }
  ```

- **Readonly Properties**:
  ```php
  class Example {
      public readonly string $name;

      public function __construct(string $name) {
          $this->name = $name;
      }
  }
  ```

- **Enums**:
  ```php
  enum Status: string {
      case Draft = 'draft';
      case Published = 'publish';
      case Pending = 'pending';
  }

  $status = Status::Published;
  ```

## Anti-Patterns

- **Mixing HTML and PHP**: Avoid directly outputting HTML in PHP files. Use Blade templates.
- **Global Variables**: Avoid using global variables. Use dependency injection or service containers.
- **Untyped Functions**: Always use type hints for function parameters and return types.
- **Direct Database Queries**: Use WordPress functions like `WP_Query` or the REST API for database interactions.
- **Hardcoded Strings**: Use translation functions (`__`, `_e`, etc.) for strings that may need to be translated.
- **Ignoring PHP 8.2 Features**: Take advantage of PHP 8.2 features like typed properties, readonly properties, and enums to write more robust code.
- **Monolithic Plugins**: Avoid creating monolithic plugins. Break down functionality into smaller, reusable components.
- **No Error Handling**: Implement proper error handling and logging.
- **Ignoring Composer**: Use Composer for dependency management and avoid manually downloading and placing libraries in the project.
- **No Caching**: Implement caching strategies to improve performance.
- **Ignoring Security Best Practices**: Follow security best practices, such as sanitizing user input and using nonces for form submissions.

