```markdown
# Bedrock + Sage + ACF + PHP 8.2 Project Conventions

## Project Structure

- **Root Directory**
  - `web/app/` - WordPress core files
  - `web/wp-content/` - Empty directory (Bedrock convention)
  - `config/` - Environment configuration files
  - `mu-plugins/` - Must-use plugins
  - `plugins/` - Regular plugins
  - `themes/` - Theme files
  - `vendor/` - Composer dependencies
  - `composer.json` - Composer configuration
  - `wp-config.php` - WordPress configuration

## Custom Code Placement

- **Must-Use Plugins (`mu-plugins/`)**
  - Place critical, site-wide functionality that must always be active.
  - Example: Custom post types, taxonomies, and other core functionalities.

- **Plugins (`plugins/`)**
  - Place reusable, modular code that can be activated/deactivated.
  - Example: Custom functionality that can be reused across multiple sites.

- **Theme (`themes/`)**
  - Place theme-specific code.
  - Example: Custom templates, styles, and scripts.

## ACF Field Registration

- **Programmatic Registration Only**
  - No UI registration.
  - Use `acf/add_local_field_group` in `mu-plugins/acf-fields.php`.

```php
add_action('acf/init', function () {
    acf_add_local_field_group([
        'key' => 'group_123456',
        'title' => 'Example Group',
        'fields' => [
            [
                'key' => 'field_123456',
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
});
```

## Sage Theme

- **Blade Templates**
  - Use Blade templates for theme views.
  - Place Blade templates in `resources/views/`.

- **bud.config.js**
  - Not used. Use Webpack or another bundler as needed.

- **@wordpress/scripts**
  - Not used. Use custom JavaScript build process.

## PHP 8.2 Patterns

- **Typed Properties**
  - Use typed properties for better type safety.

```php
class Example {
    public string $name;
    public int $age;
}
```

- **Readonly Properties**
  - Use readonly properties for immutable data.

```php
class Example {
    public readonly string $name;
    public readonly int $age;
}
```

- **Enums**
  - Use enums for fixed sets of values.

```php
enum Status {
    case Active;
    case Inactive;
    case Pending;
}
```

## Anti-Patterns

- **Direct Database Queries**
  - Avoid direct database queries. Use WordPress functions like `get_posts()`, `WP_Query`, etc.

- **Hardcoded Strings**
  - Avoid hardcoded strings. Use translation functions like `__()`, `_e()`, etc.

- **Inline Styles and Scripts**
  - Avoid inline styles and scripts. Use enqueued styles and scripts.

- **Direct File Inclusion**
  - Avoid direct file inclusion. Use WordPress functions like `get_template_part()`, `locate_template()`, etc.

- **Ignoring Security Best Practices**
  - Always sanitize and validate user input.
  - Use nonces for form submissions.
  - Use prepared statements for database queries.

- **Ignoring Performance Best Practices**
  - Avoid heavy operations in loops.
  - Use caching mechanisms like Transients.
  - Optimize images and other media.

- **Ignoring Code Standards**
  - Follow WordPress coding standards.
  - Use PHPCS to enforce coding standards.
```

This conventions file should serve as a comprehensive guide for maintaining consistency and best practices in a Bedrock + Sage + ACF + PHP 8.2 project.

