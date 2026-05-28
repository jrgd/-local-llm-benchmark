# Bedrock + Sage + ACF + PHP 8.2 Project Conventions

## Project Structure

- **Root Directory**: Contains `composer.json`, `config/`, `vendor/`, and `web/`.
- **`web/` Directory**: Serves as the web root.
  - **`web/app/`**: Contains WordPress core files and the content directory.
    - **`web/app/mu-plugins/`**: Must-use plugins.
    - **`web/app/plugins/`**: Standard plugins.
    - **`web/app/themes/`**: Themes.
    - **`web/app/uploads/`**: Media uploads.
- **`config/` Directory**: Configuration files for Bedrock.
- **`vendor/` Directory**: Composer dependencies.

## Custom Code Placement

- **Must-Use Plugins (`mu-plugins`)**: For essential, site-specific functionality that must be loaded before any other plugins.
  - Example: Site-specific hooks, custom post types, and other global functionalities.
- **Plugins (`plugins`)**: For optional, reusable functionalities.
  - Example: Custom modules, third-party integrations.
- **Theme (`themes`)**: For presentation layer and theme-specific functionalities.
  - Example: Blade templates, custom styles, scripts.

## ACF Field Registration

- **Programmatic Only**: Use PHP to register fields.
- **Location**: Create a separate directory within `web/app/mu-plugins/` for ACF field groups.
  - Example: `web/app/mu-plugins/acf-fields/`.
- **Example Registration**:

  ```php
  <?php
  namespace App\ACF;

  if (file_exists($composer = __DIR__ . '/vendor/autoload.php')) {
      require_once $composer;
  }

  use StoutLogic\AcfBuilder\FieldsBuilder;

  $fields = new FieldsBuilder('example');

  $fields
      ->addText('example_text')
      ->addTextarea('example_textarea');

  add_action('acf/init', function() use ($fields) {
      $fields->build();
  });
  ```

## Sage Theme

- **Blade Templates**: Use Blade for templating.
  - Example: `resources/views/index.blade.php`.
- **Bud Configuration**: Use `bud.config.js` for build configuration.
  - Example:

    ```js
    export default {
      entry: ['app'],
      output: 'public',
      publicPath: '/app/themes/your-theme/public',
      paths: {
        source: 'resources',
        output: 'public',
      },
    };
    ```

- **No `@wordpress/scripts`**: Use custom build scripts.
  - Example: Custom Webpack configuration in `bud.config.js`.

## PHP 8.2 Patterns

- **Typed Properties**: Use type hints for properties.
  - Example:

    ```php
    class Example {
        public string $name;
        public int $age;
    }
    ```

- **Readonly Properties**: Use `readonly` for properties that should not be modified after initialization.
  - Example:

    ```php
    class Example {
        public readonly string $name;

        public function __construct(string $name) {
            $this->name = $name;
        }
    }
    ```

- **Enums**: Use enums for fixed sets of values.
  - Example:

    ```php
    enum Status: string {
        case Draft = 'draft';
        case Published = 'publish';
        case Pending = 'pending';
    }
    ```

## Anti-Patterns

- **Directly Modifying Core Files**: Avoid modifying files in `web/app/` directly.
- **Mixing Theme and Plugin Code**: Keep theme-specific code in the theme and plugin-specific code in plugins.
- **Using UI for ACF Fields**: Register ACF fields programmatically, not via the UI.
- **Ignoring Namespaces**: Use namespaces to avoid conflicts and improve code organization.
- **Unnecessary Must-Use Plugins**: Reserve `mu-plugins` for critical functionalities only.
- **Ignoring PHP 8.2 Features**: Leverage PHP 8.2 features like typed properties and enums to improve code quality.
- **Overusing Global Variables**: Minimize the use of global variables; use dependency injection or service containers instead.
- **Bundling Third-Party Libraries**: Use Composer to manage dependencies, not manual file inclusion.
- **Ignoring Security Best Practices**: Always sanitize and validate user inputs; use WordPress security functions.
- **Poor Code Organization**: Organize code into logical files and directories for maintainability.

