Thinking...
Thinking Process:

1.  **Analyze the Request:**
    *   **Topic:** Conventions file for a WordPress project stack.
    *   **Stack:** Bedrock (WordPress framework), Sage (Roots theme), Advanced Custom Fields (ACF), PHP 8.2.
    *   **Requirements:**
        *   Bedrock structure (web/app/, not wp-content/).
        *   Custom code placement (mu-plugins vs plugins vs theme).
        *   ACF field registration: Programmatic only (no UI).
        *   Sage theme specifics: Blade templates, `bud.config.js`, no `@wordpress/scripts`.
        *   PHP 8.2 patterns: Typed properties, readonly, enums.
        *   Anti-patterns section: Common mistakes.
        *   Format: Markdown, dense, no prose preamble, ready-to-use reference.

2.  **Determine Structure:**
    A good conventions file should be structured logically for developers to scan quickly.
    *   Directory Structure & Paths
    *   Code Placement Strategy (Separation of Concerns)
    *   PHP Standards & Patterns (8.2+)
    *   Sage Theme Conventions (Blade, Bud)
    *   ACF Configuration (Programmatic)
    *   Anti-Patterns (What to avoid)

3.  **Drafting Content - Section by Section:**

    *   **Directory Structure:** Need to map standard WP paths to Bedrock paths. `web/app/` is key. `vendor/` exists at root.
    *   **Code Placement:**
        *   Core logic/hooks: `app/mu-plugins/`.
        *   Reusable features/modules: `app/plugins/` (local).
        *   Presentation/UI: `app/themes/sage/`.
        *   Config: Root level (`config/`).
    *   **PHP 8.2:**
        *   Namespaces must match PSR-4 autoloaders.
        *   Use strict types (`declare(strict_types=1);`).
        *   Typed properties (public/private/protected).
        *   Readonly classes/properties.
        *   Enums for state/status.
        *   Constructor Property Promotion.
    *   **Sage/Bud:**
        *   Blade syntax (`{{ }}`, `{% %}`).
        *   `resources/css/js` in theme root (handled by Bud).
        *   `bud.config.js` for customization.
        *   No WP Scripts package; use native Webpack/Vite via Bud.
    *   **ACF:**
        *   JSON or PHP registration? Request says "programmatic only". Usually means PHP classes extending `acf_register_field_group`. Store in `app/mu-plugins` or a dedicated plugin. Let's suggest a dedicated namespace/class structure within mu-plugins for stability.
        *   `acf_add_local_field_group` vs class-based. Class-based is cleaner for OOP.
    *   **Anti-Patterns:**
        *   Editing core files.
        *   Using `$wp_filter` directly when possible.
        *   Mixing logic in views.
        *   Hardcoded paths (use `trailingslashit(get_template_directory_uri())` or constants).
        *   Using UI for ACF.

4.  **Refining for Density and Actionability:**
    *   Remove fluff words ("Please", "Ensure that").
    *   Use code blocks for examples.
    *   Use bullet points for lists.
    *   Keep it strictly technical.

5.  **Review against Constraints:**
    *   Bedrock paths? Yes (`web/app/`).
    *   PHP 8.2 features? Yes (enums, readonly, typed props).
    *   Sage/Bud specifics? Yes.
    *   ACF programmatic? Yes.
    *   No preamble? Start immediately with title/content.

6.  **Final Polish:** Check path accuracy for Bedrock v1/v2. Bedrock v2 uses `web/app/` generally, but sometimes `vendor/roots/bedrock-config`. I will stick to the standard modern Bedrock structure where `web/` is public root and `app/` contains wp-content equivalents.
    *   Wait, Bedrock v2 moved things around slightly compared to v1. Standard convention now:
        *   Public Root: `web/`
        *   WP Content Equivalent: `web/app/`
        *   Plugins: `web/app/plugins/` & `web/app/mu-plugins/`
        *   Themes: `web/app/themes/`
    *   Sage is usually in `web/app/themes/sage`.
    *   Bud config lives in theme root.

    *   PHP 8.2 specifics: Read-only classes, readonly properties, match expressions (optional but good), enums.

    *   ACF: Since it's programmatic, define field groups in a class within `app/mu-plugins/acf/`.

7.  **Constructing the Output:** (Self-Correction during drafting)
    *   Make sure to mention Composer autoload paths.
    *   Clarify environment variables usage (`dotenv`).
    *   Ensure Blade directive safety (`{{ wp_kses_post(...) }}`).

8.  **Final Check:** Does it look like a dense reference file? Yes. Is there any introductory text? No.

Let's write it.cw
...done thinking.

# Project Conventions: Bedrock + Sage + ACF + PHP 8.2

## 1. Directory Structure & Paths

```text
/                       # Project Root
├── app/                # Application Logic (Custom Code)
│   ├── config/         # Local composer packages, env configs
│   ├── mu-plugins/     # Must-use plugins (Core logic, ACF reg, Helpers)
│   │   └── 01-core.php
│   ├── plugins/        # Local feature plugins (Optional modules)
│   │   └── my-feature-plugin/
│   └── themes/         # Sage Theme
│       └── sage/       # Sage v10+ Structure
│           ├── app/    # PHP Logic (Controllers, Components)
│           ├── resources/# Assets (JS, CSS, Images)
│           ├── views/  # Blade Templates
│           ├── config/ # Bud & Theme Config
│           └── bud.config.js
├── web/                # Public Root (Served by Server)
│   ├── app/            # Symlinked/Copied from /app (wp-content equiv)
│   │   ├── plugins/    # Symlink to ../app/plugins
│   │   ├── mu-plugins/# Symlink to ../app/mu-plugins
│   │   └── themes/     # Symlink to ../app/themes
│   ├── index.php       # Bedrock Entry Point
│   └── wp-config.php   # Generated by Bedrock
├── vendor/             # Composer Dependencies
└── wp-content/         # NEVER EDIT. Managed by Bedrock composer scripts.
```

**Path Constants:**
*   **Do not use:** `ABSPATH`, `WP_CONTENT_DIR`.
*   **Use:** `trailingslashit(get_stylesheet_directory())`, `trailingslashit(get_template_directory())`.
*   **Assets:** Use Sage filter `theme_uri()` in Blade: `{{ asset('css/style.css') }}`.

## 2. Code Placement Strategy

| Concern | Location | Reasoning |
| :--- | :--- | :--- |
| **Core Hooks/Setup** | `app/mu-plugins/01-core.php` | Always loads, order guaranteed. |
| **ACF Field Groups** | `app/mu-plugins/acf/` (Classes) | Programmatic registration, version controlled. |
| **Business Logic** | `app/themes/sage/app/Controllers/` | Keep logic out of templates. |
| **UI Components** | `app/themes/sage/views/components/` | Reusable Blade partials. |
| **Page Templates** | `app/themes/sage/views/templates/` | `page-home.blade.php`, etc. |
| **Helper Functions** | `app/mu-plugins/helpers/functions.php` | Global utility functions (namespaced). |

## 3. PHP 8.2 Standards

### Syntax & Strictness
```php
<?php
declare(strict_types=1);

namespace App\MuPlugins\Core;

use Roots\Acorn\Application;
```

### Class Structure (Typed Properties, Readonly, Constructor Promotion)
```php
final readonly class ConfigLoader
{
    public function __construct(
        private string $basePath,
        public array $config,
    ) {
        // Logic
    }

    public static function fromEnv(): self
    {
        return new self(__DIR__, getenv());
    }
}
```

### Enums (State Management)
```php
enum PostStatus: string
{
    case Publish = 'publish';
    case Draft = 'draft';
    case Pending = 'pending';

    public function label(): string
    {
        return match ($this) {
            self::Publish => 'Published',
            self::Draft => 'Draft',
            default => $this->value,
        };
    }
}
```

### Match Expressions
```php
$priority = match ($type) {
    'urgent' => 10,
    'normal' => 20,
    default => 30,
};
```

## 4. Sage Theme Conventions

### Blade Templating
*   **Echoing:** Use `{{ }}` for escaped output. Use `{!! !!}` ONLY for trusted HTML (rare).
*   **Filters:** Wrap dynamic content: `{{ wp_kses_post($content) }}`.
*   **Includes:**
    *   Components: `@include('components.header')`
    *   Layouts: Extend `layouts.app.blade.php`.
*   **Dynamic Tags:** Use Sage filters in PHP, not Blade.
    ```php
    // In Controller/Setup
    \CFSI::register_tag_function(); 
    ```

### Bud (Build System)
*   **Config:** `app/themes/sage/bud.config.js`.
*   **Scripts:** No `@wordpress/scripts`. Use standard Webpack/Vite config via Bud.
*   **Entry Points:** Defined in `bud.config.js` under `entry: { app: 'resources/js/app.js' }`.
*   **SCSS:** Import Sage framework: `@import 'framework';` in main SCSS file.

### Theme Functions (`functions.php`)
Keep minimal. Only enqueue assets and register namespaces if not using Autoloaders.
```php
<?php
// Minimal functions.php preferred. Logic goes in app/Controllers or mu-plugins.
require_once __DIR__ . '/vendor/autoload.php';
```

## 5. ACF Programmatic Registration

**Constraint:** No Admin UI. All fields defined in PHP.

### Structure
Create classes in `app/mu-plugins/acf/Groups/`. Hook into `acf/register_fields`.

```php
<?php
namespace App\MuPlugins\Acf\Groups;

use acf_register_field_group;

class Homepage extends \WP_Object {
    public static function register(): void
    {
        acf_register_field_group([
            'key' => 'group_homepage_settings',
            'title' => 'Homepage Settings',
            'fields' => [
                [
                    'key' => 'field_headline',
                    'label' => 'Headline',
                    'name' => 'headline',
                    'type' => 'text',
                    'required' => 1,
                ],
                // ... other fields
            ],
            'location' => [
                [
                    ['param' => 'options_page', 'operator' => '==', 'value' => 'options'],
                ],
            ],
        ]);
    }
}

// Hook in 01-core.php
add_action('acf/register_fields', [Homepage::class, 'register']);
```

### Retrieving Data
Use standard `get_field()` but wrap in helpers to prevent global namespace pollution.
```php
// Helper
function h(string $field, int|WP_Post $post_id = null): mixed 
{
    return get_field($field, $post_id ?: get_the_ID());
}

// Blade
<h1>{{ h('headline') }}</h1>
```

## 6. Anti-Patterns (Forbidden)

| Anti-Pattern | Correction |
| :--- | :--- |
| **Editing `wp-content`** | Bedrock symlinks `web/app` to `wp-content`. Edit `app/`. |
| **Using ACF UI** | Use PHP registration classes. UI changes are not version controlled. |
| **Logic in Blade** | Move loops, conditions, and data fetching to Controllers or Template Tags. |
| **Hardcoded Paths** | Use `get_stylesheet_directory_uri()` + `trailingslashit()`. |
| **`global $wp_query`** | Use Sage `have_posts()` / `the_post()` loop helpers or create custom queries. |
| **Mixing CSS/JS in PHP** | Enqueue via `wp_enqueue_style/script` or Bud `theme_uri`. No `<link>` tags in header. |
| **Suppressing Errors (`@`)** | Debug properly. Do not hide warnings in production code. |
| **Direct DB Calls** | Use WP functions (`get_posts`, `get_option`). Avoid `$wpdb->query()` unless necessary for performance. |
| **Shortcodes in Themes** | Prefer Blocks (Gutenberg) or Template Parts. Shortcodes scatter logic. |
| **Using `wp_filter` manually** | Use `add_filter` / `apply_filters`. |

## 7. Database & Options

*   **Site Settings:** Store in ACF Options Page or `get_option('site_settings')`.
*   **Transient Data:** Use `set_transient()` with expiration for cached API calls.
*   **Custom Tables:** Prefix with `_myplugin_` to avoid collisions. Register via `dbDelta` on plugin activation.

## 8. Security Checklist

1.  **Sanitization:** All inputs into DB: `sanitize_text_field`, `esc_attr`, `wp_kses_post`.
2.  **Escaping:** All outputs from DB/ACF: `esc_html()`, `esc_url()`, `wp_kses_post()`.
3.  **Nonces:** Use `wp_nonce_field()` on all forms (Contact, Search, Custom Forms).
4.  **Capabilities:** Check `current_user_can('edit_posts')` before admin-only logic runs.
5.  **Path Traversal:** Validate file uploads strictly against allowed MIME types.

