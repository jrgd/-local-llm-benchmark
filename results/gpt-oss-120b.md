Thinking...
We need to output a markdown file containing conventions for a Bedrock + Sage + ACF + PHP 8.2 project. Should be dense, actionable, include sections for project structure, where to place custom code, ACF field registration (programmatic only), Sage theme details (Blade templates, bud.config.js, not using @wordpress/scripts), PHP 8.2 patterns (typed properties, readonly, enums), anti-patterns.

We'll produce headings and bullet lists with clear directives.

Make it concise but comprehensive. Use code fences for examples.

Let's craft.

...done thinking.

# 📚 Bedrock + Sage + ACF + PHP 8.2 – Conventions & Anti‑Patterns  

> **Scope** – WordPress **Bedrock** (Composer‑based), **Sage** theme (Blade + Bud), **ACF** fields **registered in code only**, **PHP 8.2** (typed, readonly, enums).  

---

## 1️⃣ Project Layout (Bedrock)

```
/
├─ .env                     # Environment vars – DB, WP_ENV, etc.
├─ composer.json
├─ composer.lock
├─ web/                     # Web‑root (served by server)
│  ├─ index.php
│  ├─ wp/                   # Core WordPress (vendor/wordpress/wordpress)
│  └─ app/                  # **All custom code** – never wp-content/
│     ├─ mu-plugins/        # Must‑Use plugins (auto‑loaded)
│     ├─ plugins/           # Regular plugins (activate via WP admin)
│     ├─ themes/            # Sage theme folder
│     │  └─ sage/           # “sage” is the theme slug
│     └─ config/            # Bedrock config (environments, cache, etc.)
└─ vendor/
```

### 1.1 Path shortcuts (use in code)

| Alias | Resolves to | Example |
|------|--------------|---------|
| `get_theme_file_path()` | `web/app/themes/sage` | `require get_theme_file_path('/resources/functions.php');` |
| `WP_CONTENT_DIR` | `web/app` | `WP_CONTENT_DIR . '/mu-plugins'` |
| `WP_PLUGIN_DIR` | `web/app/plugins` | `WP_PLUGIN_DIR . '/my-plugin'` |

---

## 2️⃣ Where Custom Code Lives

| Layer | Location | Load order | Typical contents |
|------|----------|------------|------------------|
| **Must‑Use plugins** | `web/app/mu-plugins/` | Auto‑loaded **before** normal plugins | Core bootstraps, early filters, ACF field registration, custom post‑type registration, custom REST routes. |
| **Standard plugins** | `web/app/plugins/` | Activated via WP admin | Feature‑complete modules that may be toggled on/off. |
| **Theme (Sage)** | `web/app/themes/sage/` | Loaded after plugins | Blade templates, asset pipeline (Bud), theme functions, shortcodes, Gutenberg blocks. |
| **Shared libraries** | `web/app/src/` (optional) | PSR‑4 autoload via Composer (`"App\\": "web/app/src/"`) | Service classes, DTOs, Enums, utility functions. |

**Rule:** *Never* place anything in `web/wp-content/` – it is a symlink to `web/app/` and will be overwritten on `composer update`.

---

## 3️⃣ ACF – **Programmatic Only**  

> UI is disabled (`define('ACF_LITE', true);`) in `mu-plugins/acf-boot.php`.

### 3.1 Bootstrap (mu‑plugin)

```php
<?php
// web/app/mu-plugins/acf-boot.php
declare(strict_types=1);

if (!defined('ABSPATH')) {
    exit;
}

// Prevent UI
define('ACF_LITE', true);

// Autoload fields
add_action('acf/init', fn() => require_once __DIR__ . '/acf-fields.php');
```

### 3.2 Field registration (single file, grouped)

```php
<?php
// web/app/mu-plugins/acf-fields.php
declare(strict_types=1);

use function App\register_acf_group;

register_acf_group([
    'key'      => 'group_page_hero',
    'title'    => 'Page Hero',
    'location' => [['param' => 'post_type', 'operator' => '==', 'value' => 'page']],
    'fields'   => [
        [
            'key'   => 'field_hero_title',
            'label' => 'Title',
            'name'  => 'hero_title',
            'type'  => 'text',
            'required' => true,
        ],
        [
            'key'   => 'field_hero_image',
            'label' => 'Background Image',
            'name'  => 'hero_image',
            'type'  => 'image',
            'return_format' => 'id',
        ],
    ],
]);
```

### 3.3 Helper (in `web/app/src/Acf.php`)

```php
<?php
// web/app/src/Acf.php
declare(strict_types=1);

namespace App;

use function acf_add_local_field_group;

/**
 * Register a single ACF field group.
 *
 * @param array<string,mixed> $group
 */
function register_acf_group(array $group): void
{
    acf_add_local_field_group($group);
}
```

**Guidelines**

* All groups live in **one** mu‑plugin file or a single folder (`acf-fields/`) that is required from the bootstrap.
* Use **snake_case** for field `name`s; keep `key` unique (`field_{$slug}`).
* No ACF UI – delete any `acf-json/` folders, disable `acf/settings/save_json`.
* Version control **only** the PHP registration – never the DB‑stored JSON.

---

## 4️⃣ Sage Theme (Blade + Bud)

### 4.1 Core files

```
web/app/themes/sage/
├─ resources/
│  ├─ views/               # Blade templates (*.blade.php)
│  ├─ assets/              # src (js, scss) – compiled by Bud
│  └─ functions.php        # Theme entry point (require other files)
├─ app/
│  ├─ Controllers/         # Sage Controllers (optional)
│  └─ Filters/             # Global filters/helpers
├─ composer.json           # Autoload "Theme\\": "app/"
├─ bud.config.js           # Asset pipeline (no @wordpress/scripts)
└─ style.css               # Theme header (WordPress required)
```

### 4.2 Blade naming conventions

| Type | Directory | Example |
|------|-----------|---------|
| Layout | `resources/views/layouts/` | `app.blade.php` |
| Partials | `resources/views/partials/` | `header.blade.php` |
| Templates | `resources/views/` | `single-post.blade.php`, `archive.blade.php` |
| Gutenberg blocks | `resources/views/blocks/` | `hero.blade.php` (registered via `register_block_type`) |

**Use** `@php` only for complex logic; keep presentation logic in **Controllers** or **Helpers**.

### 4.3 Bud (Webpack) – `bud.config.js`

```js
/** @type {import('@roots/bud').Bud} */
export default async (bud) => {
  bud
    .setPublicPath('dist')
    .entry({
      app: ['@scripts/app.js', '@styles/app.scss'],
    })
    .setUrl(process.env.APP_URL ?? 'http://localhost')
    .watch(['resources/views/**/*.blade.php'])
    .assets(['resources/images'])
    .hash()
    .minify()
    .manifest();

  // No @wordpress/scripts – rely on native ES modules + postcss
  bud.use('@roots/bud-preset-wordpress');
};
```

* Run: `npm run dev` → `bud build`  
* Production: `npm run build` → `bud production`

### 4.4 Theme Functions (`functions.php`)

```php
<?php
declare(strict_types=1);

use function App\setup_theme;

require_once __DIR__ . '/../vendor/autoload.php';

setup_theme();

/**
 * Theme bootstrap.
 */
function setup_theme(): void
{
    // Enable Sage features
    \Roots\register_theme_support([
        'soil-clean-up',
        'soil-disable-asset-versioning',
        'soil-jquery-cdn',
        'title-tag',
        'post-thumbnails',
        'html5' => ['search-form', 'comment-form', 'gallery', 'caption'],
        'custom-logo',
    ]);

    // Blade
    \add_filter('sage/template', fn($blade) => $blade->addPath(resource_path('views')));
}
```

---

## 5️⃣ PHP 8.2 – Modern Patterns

| Pattern | Syntax | When to use |
|---------|--------|--------------|
| **Typed properties** | `public string $title;` | All class properties – never fall back to docblocks. |
| **Readonly properties** | `public readonly int $id;` | Immutable identifiers (post ID, term ID, DTOs). |
| **Constructor property promotion** | `public function __construct(public string $slug, public ?int $limit = null) {}` | Simple value objects. |
| **Enums** | `enum PostStatus: string { case Draft = 'draft'; case Publish = 'publish'; }` | Fixed sets (post status, taxonomy terms, block names). |
| **Union Types** | `public int|string $value;` | When a value can be one of a few scalar types. |
| **Never return type** | `function redirect(string $url): never { wp_redirect($url); exit; }` | Functions that always exit or throw. |
| **Attributes for hooks** (optional library) | `#[Hook('init')] function init() {}` | Keep hook registration close to the method. |
| **Typed return values** | `function get_hero_image(): ?int` | Always declare return types, never rely on mixed. |
| **Strict types** | `declare(strict_types=1);` (top of every file) | Enforced globally via Composer autoload. |

### 5.1 Example Service Class (src/Service/PostFetcher.php)

```php
<?php
declare(strict_types=1);

namespace App\Service;

use WP_Post;
use App\Enum\PostStatus;

final class PostFetcher
{
    public function __construct(
        private readonly int $perPage = 10,
    ) {}

    /** @return list<WP_Post> */
    public function recent(PostStatus $status = PostStatus::Publish): array
    {
        $query = new \WP_Query([
            'post_type'      => 'post',
            'posts_per_page' => $this->perPage,
            'post_status'    => $status->value,
        ]);

        /** @var list<WP_Post> $posts */
        $posts = $query->posts;
        return $posts;
    }
}
```

### 5.2 Enum Example (`src/Enum/PostStatus.php`)

```php
<?php
declare(strict_types=1);

namespace App\Enum;

enum PostStatus: string
{
    case Draft   = 'draft';
    case Pending = 'pending';
    case Publish = 'publish';
    case Private = 'private';
}
```

---

## 6️⃣ Anti‑Patterns (What **NOT** to do)

| # | Anti‑Pattern | Why it hurts | Fix |
|---|--------------|--------------|-----|
| 1 | **Storing ACF JSON in `wp-content/acf-json/`** | Breaks the “code‑only” rule; DB drift. | Register fields programmatically only; delete `acf-json` folder. |
| 2 | **Placing plugins/theme files in `web/wp-content/`** | Bedrock’s Composer autoload will ignore them; updates overwrite. | Use `web/app/plugins/`, `web/app/mu-plugins/`, `web/app/themes/`. |
| 3 | **Using `@wordpress/scripts` in Sage** | Adds a second build pipeline, conflicts with Bud. | Remove `@wordpress/scripts`; rely on Bud + native ES modules. |
| 4 | **Mixing presentation logic inside Blade (`@php` blocks with DB queries)** | Violates MVC, makes caching impossible. | Move DB calls to Controllers or Service classes, pass data to Blade. |
| 5 | **Untyped properties / mixed return types** | Lose static analysis, runtime errors. | Enable `declare(strict_types=1);` and type‑hint everywhere. |
| 6 | **Using `global $post` in functions** | Hard to test, side‑effects. | Pass `$post` (or `WP_Post`) as an argument or use a Service. |
| 7 | **Hard‑coding URLs or paths** | Breaks environments (dev/stage/prod). | Use `home_url()`, `get_theme_file_uri()`, `WP_ENV` constants. |
| 8 | **Registering the same hook twice (plugins + mu‑plugin)** | Duplicate callbacks, unpredictable order. | Centralise hook registration – either mu‑plugin or plugin, not both. |
| 9 | **Creating custom tables without proper DB versioning** | Migration headaches, no rollback. | Use `dbDelta` in a **single** activation hook, store version in `wp_options`. |
|10 | **Leaving `WP_DEBUG` true in production** | Leaks data, slows site. | Set `WP_DEBUG=false` in `.env` for `production`. |

---

## 7️⃣ Quick Reference Commands

| Task | Command |
|------|---------|
| Install Bedrock dependencies | `composer install` |
| Activate mu‑plugins (no WP admin) | `wp mu-plugin activate acf-boot.php` |
| Build assets (dev) | `npm run dev` |
| Build assets (production) | `npm run build` |
| Flush rewrite rules (after CPT change) | `wp rewrite flush` |
| Run static analysis (PHPStan) | `vendor/bin/phpstan analyse -c phpstan.neon` |
| Run code style check (PHP CS Fixer) | `vendor/bin/php-cs-fixer fix` |
| Deploy (example) | `composer install --no-dev && npm run build && wp db export` |

---

**End of conventions file – copy into your repo as `CONVENTIONS.md`.**

