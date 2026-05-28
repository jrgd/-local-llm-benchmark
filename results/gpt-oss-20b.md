Thinking...
We need to produce a markdown reference file, dense, actionable conventions file for a Bedrock + Sage + ACF + PHP 8.2 project. The file should contain: Bedrock project structure paths, where to place custom code, ACF field registration, Sage theme setup, PHP 8.2 patterns, anti-patterns.

We should be dense, no prose preamble. Use bullet lists, code blocks, etc. Provide actionable conventions.

Let's craft sections:

- Directory layout (include key directories)
- Where to put custom code:
  - mu-plugins: site-wide bootstraps, core functionality, plugin auto-loads
  - plugins: third-party
  - theme: Sage blade
  - Custom PHP classes: in wp/app/ or wp/app/src? Typically, in web/app/... but with composer autoload. Use PSR-4 autoloading via composer. Eg. namespace App\Inc; classes under web/app/src.

- ACF field registration: programmatic only; use register_field_group in functions.php or a dedicated field registry class; use \ACF\Plugin\ACF or acf_add_local_field_group.

- Sage theme specifics: bud.config.js; using blade; no @wordpress/scripts; mention usage of @roots/sage config, composer.json etc. Provide typical bud config.

- PHP 8.2 patterns: typed properties, readonly, enums; use strict types; use nullsafe operator; use match expression; declare(strict_types=1). Provide example code for a plugin bootstrap.

- Anti-patterns: Common mistakes: putting logic in functions.php; using wp_enqueue_scripts improperly; using global variables; manual includes; using 'acf_add_local_field_group' in every plugin; using dynamic SQL; using outdated WordPress functions; using procedural code instead of OO; using plugin for everything; not using composer autoload; using unsanitized inputs; ignoring security; using too many mu-plugins.

- Provide quick commands for composer install, bud dev, bud build.

Let's produce markdown with code fences. Use headings like # Directory Layout, ## Custom Code Locations, etc.

Let's craft it.
...done thinking.

# Bedrock + Sage + ACF + PHP 8.2 Conventions

---

## Directory Layout

```text
root/
├─ composer.json
├─ bud.config.js
├─ wp/
│  ├─ app/          ← Bedrock app layer
│  │  ├─ src/       ← Autoloaded PHP classes (PSR‑4)
│  │  │  └─ App/
│  │  │     ├─ Inc/
│  │  │     │  ├─ PluginBootstrap.php
│  │  │     │  └─ ...
│  │  ├─ plugins/   ← Third‑party plugins (composer deps)
│  │  ├─ mu-plugins/← Site‑wide core functions, autoloader
│  │  └─ ...        ← Bedrock core
│  ├─ web/          ← Web root (public)
│  │  ├─ app/       ← Theme layer
│  │  │  ├─ theme/  ← Sage theme
│  │  │  │  ├─ resources/
│  │  │  │  │  ├─ views/        ← Blade templates
│  │  │  │  │  ├─ assets/       ← JS/CSS, compiled by Bud
│  │  │  │  │  └─ sass/         ← SCSS
│  │  │  │  └─ inc/            ← Theme‑specific PHP helpers
│  │  │  └─ functions.php      ← Bootstrap Sage
│  │  └─ wp-config.php          ← Bedrock bootstrap
└─ public/          ← Optional: static files (if separate)
```

> **Tip**: All PHP files under `wp/app/src` and `wp/web/app/theme/inc` must have a namespace matching their folder path. Composer autoloads them with `psr-4`.

---

## Custom Code Placement

| Layer | Purpose | Typical Files |
|-------|---------|---------------|
| **`wp/app/mu-plugins/`** | Site‑wide bootstraps, autoloaders, theme‑agnostic core | `bootstrap.php`, `autoload.php` |
| **`wp/app/plugins/`** | Third‑party plugins (composer packages or custom) | `my-plugin/my-plugin.php` |
| **`wp/app/src/`** | Custom classes, services, adapters | `App/Inc/PluginBootstrap.php`, `App/Utils/Cache.php` |
| **`wp/web/app/theme/`** | Sage theme files | `functions.php`, `style.css`, `blade.php` |
| **`wp/web/app/theme/inc/`** | Theme helpers, shortcodes, template tags | `template-tags.php`, `shortcodes.php` |

- **Never** put critical logic inside `wp/web/app/theme/functions.php`. Keep it thin – just bootstrap the theme.
- Use **Composer autoload** for all PHP classes. Add `src` to the autoload section:

```json
"autoload": {
  "psr-4": {
    "App\\": "wp/app/src/"
  }
}
```

Run `composer dump-autoload` after adding new classes.

---

## ACF Field Registration (Programmatic Only)

```php
<?php
// wp/app/mu-plugins/acf-registrations.php
declare(strict_types=1);

if (!function_exists('acf_add_local_field_group')) {
    // ACF not active – bail silently
    return;
}

acf_add_local_field_group([
    'key'      => 'group_123456',
    'title'    => 'Global Settings',
    'fields'   => [
        [
            'key'   => 'field_123abc',
            'label' => 'Site Header',
            'name'  => 'site_header',
            'type'  => 'text',
        ],
    ],
    'location' => [['param' => 'options_page', 'operator' => '==', 'value' => 'theme-general-settings']],
]);

// Example: add Options Page
if (function_exists('acf_add_options_page')) {
    acf_add_options_page([
        'page_title' => 'Theme Settings',
        'menu_title' => 'Theme Settings',
        'menu_slug'  => 'theme-general-settings',
    ]);
}
```

- Store all field groups in `wp/app/mu-plugins/acf-registrations.php` (or split per module).
- Do **not** use ACF UI to create fields; rely on `acf_add_local_field_group()` only.

---

## Sage Theme Configuration

### `functions.php` (Bootstrap)

```php
<?php
declare(strict_types=1);

require_once __DIR__ . '/../../vendor/autoload.php';

$theme = new Roots\Acorn\Application(
    __DIR__,
    [
        'theme' => [
            'theme'   => 'sage',
            'name'    => 'My Sage Theme',
            'version' => '10.0.0',
        ],
    ]
);

$theme->run();
```

### `bud.config.js`

```js
/**
 * @type {import('@roots/bud-framework').Bud}
 */
module.exports = {
    source: 'web/app/theme',
    output: 'web/app/theme/dist',
    port: 8080,
    public: '/',
    entries: {
        app: 'resources/assets/js/app.js',
        style: 'resources/assets/sass/app.scss',
    },
    plugins: [
        // Sass
        require('@roots/bud-sass'),
        // Autoload Blade
        require('@roots/bud-sass'),
    ],
    // No @wordpress/scripts – use Bud only
    watchOptions: { ignored: ['**/node_modules/**'] },
};
```

- Run development server: `bud dev`
- Build for production: `bud build`

### Blade Templates

- All views in `resources/views/`
- Use `{!! $variable !!}` for unescaped output.
- Avoid PHP tags; use Blade syntax.

---

## PHP 8.2 Best‑Practice Patterns

| Feature | Usage Example | Notes |
|---------|---------------|-------|
| **Strict Types** | `declare(strict_types=1);` at file top | Prevent implicit type juggling. |
| **Typed Properties** | `public string $title;` | Enforce property types. |
| **Readonly Properties** | `public readonly int $id;` | Immutable once set. |
| **Enums** | `enum Color: string { case Red = 'red'; case Blue = 'blue'; }` | Use for discrete value sets. |
| **Match Expressions** | `return match ($status) { 'draft' => 0, 'publish' => 1, default => -1 };` | Safer than `switch`. |
| **Nullsafe Operator** | `$length = $obj?->property?->length;` | Avoid `isset` chain. |
| **Union Types** | `public function setId(int|string $id): void` | Flexible input. |
| **Attributes** | `#[\Attribute] class Route {}` | For metadata; use in custom routing. |

> **Always** use `declare(strict_types=1);` and `namespace` declarations in every file.

---

## Anti‑Patterns (Common Mistakes)

| Mistake | Why It’s Bad | Remedy |
|---------|--------------|--------|
| **Putting logic in `functions.php`** | Global namespace, hard to test, conflicts with plugins | Move to `wp/app/src/` or plugin files; keep `functions.php` thin. |
| **Using global variables** | Implicit dependencies, race conditions | Use dependency injection or singleton patterns via `App\Inc`. |
| **Manual `require_once` for plugins/themes** | Fragile, duplicates code | Rely on Composer autoload, or `require_once plugin_dir_path(__FILE__) . 'class-my-plugin.php';` only in plugin bootstrap. |
| **Enqueuing scripts in `wp_enqueue_scripts` but loading assets via CDN only** | No cache, missing fallback | Use `wp_enqueue_style`/`script` with `wp_get_theme()->get('Version')` for cache busting. |
| **Using `acf_add_local_field_group` in every plugin** | Duplicate keys, conflicts | Centralize field group registration in one mu‑plugin or theme file. |
| **Overusing `options.php` or `get_option` for dynamic data** | Slow, bloated options table | Cache with transients or custom tables if needed. |
| **Ignoring sanitization/validation** | XSS/SQL injection | Use WordPress API (`sanitize_text_field`, `esc_sql`) and prepared statements. |
| **Storing API keys in plain text in repo** | Security risk | Use environment variables via `.env` or Bedrock's `config.php`. |
| **Deploying unminified assets** | Slow load times | Use Bud `build` to minify. |
| **Using procedural code for every feature** | Hard to maintain, no OOP benefits | Encapsulate in classes; use services, handlers, or hooks. |
| **Not using Composer for autoloading** | Manual `require` statements, duplicate classes | Configure PSR‑4 autoload in `composer.json`. |
| **Leaving debug in production (`WP_DEBUG = true`)** | Leaks sensitive data | Set `WP_DEBUG` to `false` and use error logs. |

---

## Quick Commands

```bash
# Install Bedrock + dependencies
composer install

# Bootstrap theme and dev server
bud dev

# Build assets for production
bud build

# Dump autoload after adding classes
composer dump-autoload
```

---

