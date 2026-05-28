# CONVENTIONS.md — Bedrock + Sage + ACF + PHP 8.2

---

## Project Structure

```
project-root/
├── .env                        # Environment config (never committed)
├── composer.json               # Root dependencies (WP core, plugins, mu-plugins)
├── config/
│   ├── application.php         # WP config bootstrap (replaces wp-config.php)
│   └── environments/
│       ├── development.php
│       ├── staging.php
│       └── production.php
├── web/                        # Document root (point Nginx/Apache here)
│   ├── app/                    # Replaces wp-content/
│   │   ├── mu-plugins/         # Must-use plugins (auto-loaded, no activation)
│   │   ├── plugins/            # Regular plugins (managed via composer.json)
│   │   ├── themes/             # Sage theme lives here
│   │   └── uploads/            # Media (excluded from git)
│   ├── wp/                     # WordPress core (excluded from git)
│   └── index.php
└── vendor/                     # Composer dependencies (excluded from git)
```

**Never reference `wp-content/`** — all paths use `web/app/`.  
WP_CONTENT_DIR = `web/app`, WP_CONTENT_URL = `https://domain.com/app`.

---

## Where to Place Custom Code

### `web/app/mu-plugins/` — Site-wide, always-on logic
- ACF field group registration
- Custom post type / taxonomy registration
- Site-wide hooks that must always run
- Admin customizations (columns, dashboard widgets)
- Service container / dependency wiring

Use a loader pattern — MU-plugins in subdirectories are **not** auto-loaded:

```php
// web/app/mu-plugins/site-mu-loader.php
<?php
foreach (glob(__DIR__ . '/site-*/plugin.php') as $plugin) {
    require_once $plugin;
}
```

```
web/app/mu-plugins/
├── site-mu-loader.php          # Loader (auto-loaded by WP)
├── site-fields/
│   └── plugin.php              # ACF registration
├── site-cpt/
│   └── plugin.php              # CPTs & taxonomies
└── site-hooks/
    └── plugin.php              # Global hooks
```

### `web/app/plugins/` — Optional/activatable functionality
- Features that may be enabled per environment
- Third-party plugins installed via Composer (`wpackagist-plugin/`)
- Features that need activation/deactivation lifecycle

### `web/app/themes/your-theme/` (Sage) — Presentation layer only
- Blade templates and view composers
- Theme-specific JS/CSS (compiled via Bud)
- Theme options, customizer settings
- **No business logic**; no CPT registration; no ACF registration

---

## ACF Field Registration — Programmatic Only

**Never use the ACF UI to create fields in production.** No JSON sync. No PHP export from the UI without review. Register everything in MU-plugin code.

### Field Group Pattern

```php
<?php
// web/app/mu-plugins/site-fields/plugin.php

declare(strict_types=1);

namespace Site\Fields;

use function add_action;

add_action('acf/init', fn() => EventFields::register());

final class EventFields
{
    public static function register(): void
    {
        if (! function_exists('acf_add_local_field_group')) {
            return;
        }

        acf_add_local_field_group([
            'key'      => 'group_event_details',
            'title'    => 'Event Details',
            'fields'   => self::fields(),
            'location' => [
                [['param' => 'post_type', 'operator' => '==', 'value' => 'event']],
            ],
            'position' => 'normal',
            'style'    => 'default',
        ]);
    }

    /** @return array<int, array<string, mixed>> */
    private static function fields(): array
    {
        return [
            [
                'key'           => 'field_event_date',
                'label'         => 'Event Date',
                'name'          => 'event_date',
                'type'          => 'date_picker',
                'required'      => 1,
                'display_format'=> 'd/m/Y',
                'return_format' => 'Y-m-d',
            ],
            [
                'key'   => 'field_event_location',
                'label' => 'Location',
                'name'  => 'event_location',
                'type'  => 'text',
            ],
        ];
    }
}
```

### Key Naming Rules
- Field group keys: `group_{descriptor}` — e.g. `group_event_details`
- Field keys: `field_{group}_{name}` — e.g. `field_event_date`
- Keys must be **globally unique** across the entire project
- `name` (slug) is what `get_field()` uses; keep it stable across environments

### Retrieving Fields

```php
// Inside a template or view composer — always pass post ID explicitly
$date = get_field('event_date', $postId);

// For options pages
$value = get_field('site_phone', 'option');

// Repeater
$items = get_field('gallery_items', $postId) ?: [];
foreach ($items as $item) { /* ... */ }
```

---

## Sage Theme Conventions

### Directory Structure

```
web/app/themes/your-theme/
├── app/
│   ├── Providers/
│   │   ├── ThemeServiceProvider.php
│   │   └── ViewServiceProvider.php
│   ├── View/
│   │   └── Composers/
│   │       └── EventComposer.php
│   └── helpers.php
├── resources/
│   ├── views/                  # Blade templates
│   │   ├── layouts/
│   │   │   └── app.blade.php
│   │   ├── partials/
│   │   └── single-event.blade.php
│   ├── scripts/
│   │   └── app.js
│   └── styles/
│       └── app.css
├── bud.config.js
├── composer.json
└── package.json
```

### Blade Templates

```blade
{{-- resources/views/single-event.blade.php --}}
@extends('layouts.app')

@section('content')
  @while(have_posts()) @php(the_post())
    <article @php(post_class())>
      <h1>{{ get_the_title() }}</h1>
      <time>{{ $eventDate }}</time>   {{-- from View Composer --}}
    </article>
  @endwhile
@endsection
```

- Use `{!! !!}` only for trusted HTML (e.g. `the_content()` output)
- Use `{{ }}` for all user-supplied or unknown strings (auto-escaped)
- Do **not** call `get_field()` directly in Blade — use View Composers

### View Composers

```php
<?php
// app/View/Composers/EventComposer.php

declare(strict_types=1);

namespace App\View\Composers;

use Roots\Acorn\View\Composer;

class EventComposer extends Composer
{
    protected static $views = ['single-event', 'partials.event-card'];

    public function with(): array
    {
        return [
            'eventDate'     => $this->eventDate(),
            'eventLocation' => get_field('event_location', get_the_ID()) ?? '',
        ];
    }

    private function eventDate(): string
    {
        $raw = get_field('event_date', get_the_ID());
        return $raw ? date_i18n(get_option('date_format'), strtotime($raw)) : '';
    }
}
```

Register in `ViewServiceProvider`:

```php
$this->app->make('view')->composer(
    ['single-event', 'partials.event-card'],
    \App\View\Composers\EventComposer::class
);
```

### Bud (not @wordpress/scripts)

```js
// bud.config.js
export default async (bud) => {
  bud
    .entry({
      app: ['@scripts/app', '@styles/app'],
      editor: ['@scripts/editor', '@styles/editor'],
    })
    .setPublicPath('/app/themes/your-theme/public/')
    .when(bud.isDevelopment, () => bud.proxy('https://yoursite.test'))
    .minimize(bud.isProduction);
};
```

- Run: `yarn bud build` (production) / `yarn bud dev` (watch + HMR)
- **Never** use `wp-scripts` — this project uses `@roots/bud`
- Asset manifest at `public/manifest.json` — Sage handles cache-busting automatically
- Import aliases: `@scripts/`, `@styles/`, `@images/`, `@fonts/` (configured by Bud defaults)

---

## PHP 8.2 Patterns

### Typed Properties & Readonly

```php
<?php

declare(strict_types=1);

namespace Site\Models;

final class EventData
{
    public function __construct(
        public readonly int    $postId,
        public readonly string $title,
        public readonly string $date,
        public readonly string $location = '',
    ) {}

    public static function fromPost(int $postId): self
    {
        return new self(
            postId:   $postId,
            title:    get_the_title($postId),
            date:     get_field('event_date', $postId) ?? '',
            location: get_field('event_location', $postId) ?? '',
        );
    }
}
```

### Enums for ACF Select/Radio Values

```php
<?php

declare(strict_types=1);

namespace Site\Enums;

enum EventStatus: string
{
    case Draft     = 'draft';
    case Published = 'published';
    case Cancelled = 'cancelled';

    public function label(): string
    {
        return match($this) {
            self::Draft     => __('Draft', 'your-theme'),
            self::Published => __('Published', 'your-theme'),
            self::Cancelled => __('Cancelled', 'your-theme'),
        };
    }

    /** @return array<string, string> for ACF 'choices' */
    public static function choices(): array
    {
        return array_column(
            array_map(fn($case) => [$case->value, $case->label()], self::cases()),
            1, 0
        );
    }
}
```

Use in field registration:

```php
'type'    => 'select',
'choices' => EventStatus::choices(),
```

### Nullsafe & Match

```php
// Prefer nullsafe over nested null checks
$city = get_field('event_location', $postId)?->city ?? 'Unknown';

// Prefer match over switch for exhaustive/typed dispatch
$cssClass = match($status) {
    EventStatus::Published => 'is-published',
    EventStatus::Cancelled => 'is-cancelled',
    EventStatus::Draft     => 'is-draft',
};
```

### Intersection & Union Types

```php
// PHP 8.2 — use where clarity demands it; don't over-engineer
function renderBlock(Block&Renderable $block): string { /* ... */ }
function maybeGetTitle(int|WP_Post $post): string { /* ... */ }
```

### Fibers / never return type

```php
// Use `never` for functions that always throw or exit
function throwNotFound(): never
{
    throw new \RuntimeException('Post not found');
}
```

---

## CPT & Taxonomy Registration

Register in MU-plugin, never in the theme. Use named arguments for clarity.

```php
<?php

declare(strict_types=1);

namespace Site\PostTypes;

use function add_action;
use function register_post_type;

add_action('init', fn() => EventPostType::register());

final class EventPostType
{
    public const SLUG = 'event';

    public static function register(): void
    {
        register_post_type(self::SLUG, [
            'label'               => __('Events', 'your-theme'),
            'public'              => true,
            'show_in_rest'        => true,
            'menu_icon'           => 'dashicons-calendar-alt',
            'supports'            => ['title', 'editor', 'thumbnail', 'excerpt'],
            'rewrite'             => ['slug' => 'events', 'with_front' => false],
            'has_archive'         => true,
            'taxonomies'          => ['event_category'],
        ]);
    }
}
```

---

## Environment Configuration

```php
// config/environments/development.php
Config::define('WP_DEBUG', true);
Config::define('WP_DEBUG_LOG', true);
Config::define('WP_DEBUG_DISPLAY', false);
Config::define('SAVEQUERIES', true);
Config::define('DISALLOW_FILE_MODS', false);

// config/environments/production.php
Config::define('WP_DEBUG', false);
Config::define('DISALLOW_FILE_MODS', true);
```

`.env` required keys:

```dotenv
DB_NAME=
DB_USER=
DB_PASSWORD=
DB_HOST=127.0.0.1
DB_PREFIX=wp_

WP_ENV=development        # development | staging | production
WP_HOME=https://site.test
WP_SITEURL=${WP_HOME}/wp

AUTH_KEY=
SECURE_AUTH_KEY=
LOGGED_IN_KEY=
NONCE_KEY=
AUTH_SALT=
SECURE_AUTH_SALT=
LOGGED_IN_SALT=
NONCE_SALT=
```

---

## Autoloading

```json
// composer.json (theme — app/ namespace)
{
  "autoload": {
    "psr-4": {
      "App\\": "app/"
    }
  }
}

// Root composer.json (mu-plugin namespaces)
{
  "autoload": {
    "psr-4": {
      "Site\\": "web/app/mu-plugins/site-core/src/"
    }
  }
}
```

Run `composer dump-autoload` after adding new namespaces.

---

## Anti-Patterns — Common Model Mistakes on This Stack

### Paths & Structure
- ❌ `wp-content/plugins/` — correct path is `web/app/plugins/`
- ❌ `wp-content/themes/` — correct path is `web/app/themes/`
- ❌ `wp-config.php` at root — Bedrock uses `config/application.php`
- ❌ Putting `define()` calls in `config/application.php` directly — use `Config::define()`
- ❌ Editing files in `web/wp/` — WP core is a Composer dependency, read-only

### ACF
- ❌ Using `acf_add_local_field_group()` in the theme's `functions.php` — use MU-plugin
- ❌ Relying on ACF JSON sync files as the source of truth — programmatic registration is the only source of truth
- ❌ Duplicating field keys across groups — keys must be globally unique
- ❌ Calling `get_field()` without a `$post_id` argument inside loops — always pass explicitly
- ❌ Using `the_field()` in Blade — use `get_field()` and output through `{{ }}`
- ❌ Registering fields on `after_setup_theme` — use `acf/init`

### Sage / Blade
- ❌ Using `@php echo` inside Blade — use `{{ }}` or `{!! !!}` directives
- ❌ Business logic in Blade templates — all data prep belongs in View Composers
- ❌ Calling WordPress template tags (`the_title()`, `the_content()`) without `the_post()` loop context
- ❌ Enqueuing assets manually in `functions.php` — Bud + Sage handle this via manifest
- ❌ Running `npx wp-scripts` — this project uses `yarn bud`
- ❌ Editing compiled files in `public/` — always edit source in `resources/`

### PHP 8.2
- ❌ Dynamic properties without `#[AllowDynamicProperties]` — deprecated in 8.2, errors in 9.0
- ❌ Using `string|null` without explicit `= null` default in constructor — causes TypeError
- ❌ `${var}` string interpolation syntax — removed in 8.2, use `{$var}`
- ❌ Calling `utf8_encode()` / `utf8_decode()` — deprecated in 8.2; use `mb_convert_encoding()`
- ❌ Class constants without type declarations where types add clarity
- ❌ Skipping `declare(strict_types=1)` — always include in every file

### WordPress / Bedrock General
- ❌ Using `require_once` for plugin files in subdirectories of `mu-plugins/` — WP only auto-loads top-level files; use a loader
- ❌ Committing `vendor/`, `web/wp/`, `.env` to git
- ❌ Installing plugins by downloading ZIPs — use `composer require wpackagist-plugin/plugin-slug`
- ❌ Using `add_theme_support()` for CPTs — CPTs belong in MU-plugins, not the theme
- ❌ Using `update_option()` / `add_option()` for site config that belongs in `.env`
- ❌ `WP_SITEURL` and `WP_HOME` hardcoded in PHP config — always derive from `.env`
- ❌ Prefixing everything with a generic `my_` or `theme_` — use namespaces; prefix only procedural hook callbacks if not using closures

---

## Quick Reference — Useful Paths

| Purpose | Path |
|---|---|
| WP core | `web/wp/` |
| Plugins (Composer) | `web/app/plugins/` |
| MU-plugins | `web/app/mu-plugins/` |
| Sage theme | `web/app/themes/your-theme/` |
| Blade views | `web/app/themes/your-theme/resources/views/` |
| Compiled assets | `web/app/themes/your-theme/public/` |
| Uploads | `web/app/uploads/` |
| WP config bootstrap | `config/application.php` |
| Environment config | `config/environments/{env}.php` |
| Env vars | `.env` (root) |
