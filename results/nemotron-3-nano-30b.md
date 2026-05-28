Thinking...
We need to produce a dense conventions file in markdown, no preamble, ready to use as reference. Include sections: project structure, placement of custom code, ACF field registration, Sage theme conventions, PHP 8.2 patterns, anti-patterns. Should be dense, actionable.

We must not add any preface or explanation. Just the content. Ensure markdown.

Let's craft.
...done thinking.

# WordPress Bedrock + Sage + ACF + PHP 8.2 Conventions

---  

## 1. Project Structure  

| Path | Purpose | Notes |
|------|---------|-------|
| `web/` | Document root (exposed via server) | Contains `index.php`, `build/`, and `sage/` |
| `web/app/` | Core app code (mu‑plugins, config, DB) | No `wp-content` fallback; treat as custom WP root |
| `web/app/mu-plugins/` | Must‑use plugins (autoloaded) | `.php` only, no folder nesting unless needed |
| `web/app/plugins/` | Optional development plugins | Loaded via `WP_PLUGIN_DIR`; not auto‑loaded |
| `web/app/themes/` | Custom themes (including Sage) | `sage/` is the default theme folder |
| `web/app/uploads/` | Media uploads | Same permissions as WP default |
| `web/.env` | Environment variables (local/production) | Use `dotenv` loader in `wp-config.php` |
| `web/composer.json` | Dependency management | Includes `roots/bedrock`, `roots/sage`, `advanced-custom-fields/acf-pro` (if licensed) |
| `web/package.json` | Front‑end tooling | Optional, for build assets |
| `web/sql/` | DB seed files (if any) | Keep migrations separate (e.g., `wp-cli`/`doctrine/ migrations`) |

> **Never** place code under `wp-content`. Use `web/app/` as the canonical source tree.  

---  

## 2. Where to Put Custom Code  

| Type | Recommended Location | Autoload | When to Use |
|------|----------------------|----------|-------------|
| Must‑use plugins | `web/app/mu-plugins/` | WP loads automatically on init | Small utilities, constant overrides, `WPGraphQL` init, etc. |
| Full plugins | `web/app/plugins/` | Register via `plugins_loaded` | Complex extensions, third‑party SDKs, integration layers |
| Custom theme code | `web/app/themes/sage/` | Enqueued via `functions.php` | All theme‑specific logic (widgets, customizers, WP‑API calls) |
| Shared libraries (e.g., helper classes) | `web/app/lib/` (or `app/`) | Include manually via `require_once` in mu‑plugin or plugin bootstrap | Avoid `require` scattering; keep a single entry point |

### Loading Order (recommended)  

1. `web/app/mu-plugins/*.php` (sorted alphabetically) – executed before plugins & theme.  
2. `functions.php` of Sage (runs after plugins).  
3. `web/app/plugins/*.php` (registered via `register_activation_hook` etc.).  

---  

## 3. ACF – Programmatic Field Registration  

| Rule | Detail |
|------|--------|
| **No UI** | Disable field group creation in admin; all fields defined in code. |
| **Central Registry** | Create `web/app/acf/fields.php` and include it from a mu‑plugin or `functions.php`. |
| **Syntax** | Use `acf_add_local_field_group([...])`. |
| **Environment Switching** | Wrap field groups in `if ( function_exists('acf_add_local_field_group') ) { … }` and optionally guard with `if ( defined('WP_ENVIRONMENT_TYPE') && WP_ENVIRONMENT_TYPE === 'production' ) { … }`. |
| **Return Types** | Always define `'returnFormat' => 'array'` for flexibility; cast to scalar in template via helper function. |
| **Nested Fields** | Use `'sub_fields' => [ … ]` structure; keep each block in its own file under `web/app/acf/fields/<type>/`. |
| **Version Control** | Commit generated JSON only for reference; never store generated JSON in repo – rely on code registration. |

**Example Skeleton (`web/app/acf/fields.php`)**

```php
<?php
if ( ! function_exists('acf_add_local_field_group') ) {
    return;
}

acf_add_local_field_group([
    'key'      => 'group_page_builder',
    'title'    => 'Page Builder',
    'fields'   => require __DIR__ . '/page-builder/blocks.php',
    'location' => [
        ['post_type' => 'page'],
        ['menu_order' => '>0'],
    ],
]);

// Helper to get a block's sub fields
acf_add_local_field([
    'key'      => 'block_cta',
    'label'    => 'CTA Block',
    'name'     => 'cta',
    'blockName' => 'cta-block',
    'fields'   => [
        [
            'type'  => 'text',
            'label' => 'Button Text',
            'name'  => 'text',
            'return' => 'text',
        ],
        [
            'type'  => 'url',
            'label' => 'CTA URL',
            'name'  => 'url',
            'return' => 'url',
        ],
    ],
]);
```

---  

## 4. Sage Theme (v4+)

### File Conventions  

| Location | Typical Content |
|----------|-----------------|
| `web/app/themes/sage/resources/views/` | Blade templates (`.blade.php`). |
| `web/app/themes/sage/resources/views/partials/` | Reusable partials. |
| `web/app/themes/sage/resources/assets/css/` | SCSS source files. |
| `web/app/themes/sage/resources/assets/js/` | Vanilla JS (no bundler by default). |
| `web/app/themes/sage/resources/scss/` | Full SCSS with BEM naming convention. |
| `web/app/themes/sage/functions.php` | All PHP bootstrap logic. |
| `web/app/themes/sage/config/` | `bud.config.js`, `rules.js`, `webpack.config.js` (if used). |

### Blade Conventions  

* Prefix partials with an underscore: `partials/_header.blade.php`.  
* Use component‑style Blade includes: `@include('components.button')`.  
* Prefer **slot** syntax for reusable pieces: `@slot('header')`.  
* Keep templates skinny – delegate logic to component classes (PHP) or view objects.  

### Build System  

* **Do not** use `@wordpress/scripts`.  
* Use **Sage’s own Webpack** (`resources/assets/js/webpack.config.js`).  
* Keep `bud.config.js` minimal – only Browsersync proxy and asset paths.  
* Compile SCSS → CSS via `resources/scss/main.scss`.  
* CSS output path: `web/app/themes/sage/dist/css/main.css`.  

### PHP 8.2 Features  

| Feature | Usage Example |
|---------|----------------|
| **Typed Properties** | `private readonly string $slug;` |
| **Constructor Property Promotion** | `public function __construct(protected readonly $postType = 'page') {}` |
| **Readonly Properties** | `public readonly string $title;` |
| **Enums** (PHP 8.1, usable in 8.2) | `enum PostStatus: string { CASE PUBLISHED = 'publish'; }` – only when extending core or custom enums. |
| **Named Arguments** | `apply_filters('acf/save_post', $value, ['key' => 'my_key']);` |
| **JIT Functions** – avoid in core; keep in utility classes only. |
| **fn()** – use sparingly; prefer explicit functions for readability. |

### Boilerplate `functions.php` (excerpt)

```php
<?php
declare(strict_types=1);

namespace App\Providers;

use Roots\Sage\Config\Features;
use Roots\Sage\Config\Roles;
use Roots\Sage\Helpers\Banner;
use Roots\Sage\Config\GoogleFonts;
use Roots\Sage\Config\ImageSizes;
use Roots\Sage\Taxonomies\RegisterTaxonomy;

use function Roots\app\path() as pp;

// -------------------------------------------------------------------
// Autoloader (composer + PSR-4)
require_once pp('app') . '/autoload.php';

// -------------------------------------------------------------------
// Theme Support
Features::enable('custom-logo', 'alignwide', 'post-thumbnails');

// -------------------------------------------------------------------
// Register Custom Post Types & Taxonomies
RegisterTaxonomy::create('feature', 'page', [
    'label'      => 'Features',
    'public'     => true,
    'rewrite'    => ['slug' => 'features'],
    'supports'   => ['title', 'editor'],
]);

// -------------------------------------------------------------------
// Enqueue Styles & Scripts
add_action('wp_enqueue_scripts', static function () : void {
    wp_enqueue_style('sage-style', get_template_directory_uri() . '/dist/css/main.css', [], '1.0');
    wp_enqueue_script('sage-scripts', get_template_directory_uri() . '/dist/js/main.js', [], '1.0', true);
});

// -------------------------------------------------------------------
// ACF Helpers
if ( function_exists('acf_add_local_field_group') ) {
    // Load all field groups automatically
    $acf_path = pp('app') . '/acf/fields/*.php';
    foreach ( glob($acf_path) as $file ) {
        require_once $file;
    }
}

// -------------------------------------------------------------------
// Banner (optional)
if ( class_exists(Banner::class) ) {
    Banner::register([
        'name'        => __('Sage Theme', 'sage'),
        'description' => __('Best practices for ACF & Sage', 'sage'),
        'version'     => \Sage\VERSION,
    ]);
}
```

---  

## 5. PHP 8.2 Anti‑Pattern Catalog  

| Anti‑Pattern | Why It’s Wrong on This Stack | Fix / Safe Alternative |
|--------------|------------------------------|------------------------|
| **Direct `require`/`include` in templates** | Breaks autoloading; couples view to file system; harder to test. | Register helpers in a mu‑plugin and call via class methods or functions defined in the plugin’s bootstrap. |
| **Using `$_GET/$_POST` unsanitized in custom theme logic** | Vulnerable to injection; WordPress core expects sanitization hooks. | Use `sanitize_text_field()`, `absint()`, `wp_kses_post()`, and `current_user_can()` when appropriate. |
| **Returning raw HTML from a utility function** | Mixes presentation with logic; breaks component reusability. | Return data structures (array/map) and let the Blade component render the HTML. |
| **Dumping debug data via `var_dump()` or `print_r()` in production** | Emits notices, can expose secrets, and may break headers. | Use `error_log()` with proper level or a logging service; or rely on `WP_DEBUG` in dev only. |
| **Hardcoding theme asset URLs (`plugins_url`, `home_url`)** | Breaks when using Sage’s build output (hashed filenames). | Use `mix()` helper from Sage (`mix('path/to/file.css')`) or `asset_path()` function. |
| **Directly modifying global `$post` inside loops without restoring** | Can corrupt subsequent queries or break custom query loops. | Keep original `$post` in a temp variable, or use `wp_reset_postdata()` before exiting the loop. |
| **Assuming `function_exists('acf_add_local_field_group')` always true in mu‑plugins** | May run on installations without ACF Pro, causing fatal errors. | Guard with `if ( function_exists('acf_add_local_field_group') ) { … }`. |
| **Over‑using static methods for stateful objects** | Static state is recreated per request, making it brittle in multi‑site or containerized environments. | Prefer dependency injection via container (`Container::get('MyClass')`) or use singletons only when truly stateless. |
| **Manually registering scripts with `wp_register_script()` but not enqueuing** | Scripts load but are never executed; can cause “undefined function” errors. | Always `wp_enqueue_script()` after registration or chain in a single call. |
| **Using `@` error suppression operator** | Hides real errors; prevents proper debugging. | Remove `@` and fix the underlying issue or wrap in conditional checks. |
| **Nesting Blade includes without limits (`@include` recursion)** | Can exhaust PHP stack; leads to fatal errors. | Keep includes shallow (max 2‑3 levels) and use `@component` for repeatable blocks. |

---  

## 6. Quick Reference Cheatsheet  

```markdown
## Project Tree (web/app)
├─ mu-plugins/
│   └─ my-mu-plugin.php
├─ plugins/
│   └─ my-plugin.php
├─ themes/
│   └─ sage/
│       ├─ resources/
│       │   ├─ views/
│       │   └─ assets/
│       ├─ functions.php
│       └─ config/
│           └─ bud.config.js
├─ acf/
│   └─ fields.php
└─ lib/
    └─ helpers.php

## ACF Registration (programmatic)
- All fields in `acf/fields/*.php`
- Load via mu-plugin on `plugins_loaded`
- No UI – write field groups directly in PHP

## Sage Build
- `npm run build` → CSS in `dist/css`, JS in `dist/js`
- Use `mix()` for asset URLs
- No `@wordpress/scripts`

## PHP 8.2 Patterns
- Typed props, readonly, constructors promoted
- Enums only for custom constants
- Prefer dependency injection over static singletons
```

Feel free to copy this file into `web/app/mu-plugins/00-conventions.php` (or any location you prefer) and extend it as your project evolves.

