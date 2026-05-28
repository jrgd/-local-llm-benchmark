# Bedrock + Sage + ACF + PHP 8.2 Conventions

> Dense reference. No prose. Use as a checklist.

---

## Project Structure

```
project-root/
├── .env                          # NEVER commit
├── composer.json                 # WP core + plugins + mu-plugin autoload
├── config/
│   ├── application.php           # WP config (NOT wp-config.php)
│   └── environments/
│       ├── development.php
│       ├── staging.php
│       └── production.php
├── web/                         # Document root (Nginx/Apache points here)
│   ├── index.php
│   ├── wp/                      # WordPress core (Composer vendor, read-only)
│   └── app/                     # Replaces wp-content/
│       ├── mu-plugins/          # Must-use, always-on
│       ├── plugins/             # Optional, activation-dependent
│       ├── themes/             # Sage themes
│       └── uploads/            # Media (gitignored)
└── vendor/                      # Composer deps (gitignored)
```

**Constants:** `WP_CONTENT_DIR` → `web/app/`, `WP_CONTENT_URL` → `/app/`.  
**Never** use `wp-content/` in paths, deploy scripts, or documentation.

---

## Where to Place Custom Code

### `web/app/mu-plugins/` — Always-on, site-wide

- ACF field group registration
- CPT / taxonomy registration
- Security headers, auth tweaks
- REST API endpoints (site-wide)
- Admin customizations (columns, dashboard)
- Custom REST routes
- **MU-plugins in subdirectories are NOT auto-loaded** — use a loader:

```php
// web/app/mu-plugins/loader.php  (the only file WP auto-loads from this dir)
<?php
foreach (glob(__DIR__ . '/site-*/plugin.php') as $plugin) {
    require_once $plugin;
}
```

```
web/app/mu-plugins/
├── loader.php                   # Auto-loaded by WP (only this file)
├── site-fields/plugin.php       # ACF groups
├── site-cpt/plugin.php          # Post types + taxonomies
├── site-rest/plugin.php         # REST endpoints
└── site-security/plugin.php     # Security tweaks
```

### `web/app/plugins/` — Optional / activatable

- Features toggleable per environment
- Third-party packages from wpackagist
- Code needing activation/deactivation lifecycle

### `web/app/themes/{slug}/` (Sage) — Presentation only

- Blade templates
- View Composers
- Bud-compiled assets
- Theme-specific helpers (tied to this theme)
- **No CPTs, no ACF, no business logic**

**Rule:** If removing the theme shouldn't break content types or field availability, it's not in the theme.

---

## ACF — Programmatic Registration Only

No UI export, no JSON sync as source of truth. Everything in MU-plugin PHP.

### Field Group Registration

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
            [
                'key'        => 'field_event_status',
                'label'      => 'Status',
                'name'       => 'event_status',
                'type'       => 'select',
                'choices'    => EventStatusEnum::choices(),  // See Enums section
            ],
        ];
    }
}
```

### Key Naming Rules

| Element | Pattern | Example |
|---------|---------|---------|
| Group key | `group_{descriptor}` | `group_event_details` |
| Field key | `field_{group}_{name}` | `field_event_date` |
| Field name (slug) | `snake_case` | `event_date` |

- Keys are **globally unique** across the entire project — prefix by feature
- Keys never change once data exists — changing a key orphans existing meta
- `name` (slug) is what `get_field()` uses — keep stable
- **Never** use numeric suffixes on keys (`field_1`, `field_2`) — meaningless after deletion/reorder

### Options Pages

```php
add_action('acf/init', function () {
    acf_add_options_page([
        'page_title' => 'Site Settings',
        'menu_slug'  => 'site-settings',
    ]);

    acf_add_options_page([
        'page_title' => 'SEO',
        'menu_slug'  => 'seo-settings',
        'parent'     => 'site-settings',
    ]);
});
```

### Getting Fields

```php
// Always pass post ID explicitly — never rely on global $post
$date = get_field('event_date', $post_id);

// Options page
$value = get_field('site_phone', 'option');

// With fallback
$location = get_field('event_location', $post_id) ?? 'TBD';

// Repeater
$items = get_field('gallery_items', $post_id) ?: [];
```

### Enum-Driven ACF Choices

```php
enum EventStatus: string
{
    case Draft     = 'draft';
    case Published = 'published';
    case Cancelled = 'cancelled';

    public function label(): string
    {
        return match($this) {
            self::Draft     => __('Draft', 'textdomain'),
            self::Published => __('Published', 'textdomain'),
            self::Cancelled => __('Cancelled', 'textdomain'),
        };
    }

    /** @return array<string, string> */
    public static function choices(): array
    {
        return array_column(
            array_map(fn($case) => [$case->value, $case->label()], self::cases()),
            1, 0
        );
    }
}
```

Use in field registration: `'choices' => EventStatus::choices()`

---

## Sage Theme

### Directory Structure

```
web/app/themes/{slug}/
├── app/
│   ├── Providers/
│   │   ├── ThemeServiceProvider.php
│   │   └── ViewServiceProvider.php
│   ├── View/
│   │   └── Composers/
│   │       └── EventComposer.php
│   └── helpers.php
├── resources/
│   ├── views/
│   │   ├── layouts/
│   │   │   └── app.blade.php
│   │   ├── partials/
│   │   └── single-event.blade.php
│   ├── scripts/
│   │   └── app.js
│   └── styles/
│       └── app.scss
├── bud.config.js
├── composer.json
└── package.json
```

### Blade Templates

```blade
{{-- single-event.blade.php --}}
@extends('layouts.app')

@section('content')
  @while(have_posts()) @php(the_post())
    <article @php(post_class())>
      <h1>{{ get_the_title() }}</h1>
      <time datetime="{{ $eventDateRaw }}">{{ $eventDate }}</time>
      <span class="{{ $statusClass }}">{{ $statusLabel }}</span>
    </article>
  @endwhile
@endsection
```

- `{{ }}` — auto-escaped (user-supplied, unknown strings)
- `{!! !!}` — raw HTML only (`the_content()` output, trusted)
- No `get_field()` calls in Blade — pass data through View Composers
- No `@php echo` — use `{{ }}` or `{!! !!}`

### View Composers

```php
<?php
// app/View/Composers/EventComposer.php

declare(strict_types=1);

namespace App\View\Composers;

use Roots\Acorn\View\Composer;

class EventComposer extends Composer
{
    protected static array $views = ['single-event', 'partials.event-card'];

    public function with(): array
    {
        return [
            'eventDateRaw'  => get_field('event_date', $this->post->ID) ?? '',
            'eventDate'     => $this->formatDate(),
            'statusClass'   => $this->statusClass(),
            'statusLabel'   => $this->statusLabel(),
        ];
    }

    private function formatDate(): string
    {
        $raw = get_field('event_date', $this->post->ID);
        return $raw ? date_i18n(get_option('date_format'), strtotime($raw)) : '';
    }

    private function statusClass(): string
    {
        $status = get_field('event_status', $this->post->ID);
        return match($status) {
            'published' => 'badge--published',
            'cancelled' => 'badge--cancelled',
            default     => 'badge--draft',
        };
    }

    private function statusLabel(): string
    {
        $status = get_field('event_status', $this->post->ID);
        return EventStatus::tryFrom($status)?->label() ?? '';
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

### bud.config.js

```js
// bud.config.js
export default async (bud) => {
  bud
    .entry({
      app:   ['@scripts/app', '@styles/app'],
      editor: ['@scripts/editor', '@styles/editor'],
    })
    .setPublicPath('/app/themes/your-theme/public/')
    .when(bud.isDevelopment, () => bud.proxy('https://yoursite.test'))
    .minimize(bud.isProduction);
};
```

Commands: `yarn bud dev` (watch + HMR), `yarn bud build` (production).  
**Never** add `@wordpress/scripts`, `webpack`, or duplicate bundlers alongside Bud.  
Asset manifest at `public/manifest.json` — Sage handles cache-busting via `@asset` directive.

---

## PHP 8.2 Patterns

### Strict Types + File Header

```php
<?php

declare(strict_types=1);

namespace Site\Fields;
```

### Typed Readonly DTOs for ACF Data

```php
readonly class EventData
{
    public function __construct(
        public int    $postId,
        public string $title,
        public string $date,
        public string $location = '',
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

    public function isUpcoming(): bool
    {
        return $this->date !== '' && strtotime($this->date) > time();
    }
}
```

### Constructor Property Promotion

```php
final class TaxonomyRegistry
{
    public function __construct(
        private readonly string $taxonomy,
        private readonly string $postType,
        private int $maxDepth = 1,
    ) {}

    public function register(): void
    {
        register_taxonomy($this->taxonomy, $this->postType, [
            'hierarchical' => $this->maxDepth > 0,
        ]);
    }
}
```

### Backed Enums

```php
enum EventStatus: string
{
    case Draft     = 'draft';
    case Published = 'published';
    case Cancelled = 'cancelled';

    public function label(): string { /* ... */ }
    public static function choices(): array { /* ... */ }
}

enum LayoutSlug: string
{
    case Hero       = 'hero';
    case Features   = 'features';
    case Testimonial = 'testimonial';
    case Cta        = 'cta';

    public function viewPath(): string
    {
        return match($this) {
            self::Hero        => 'partials.blocks.hero',
            self::Features    => 'partials.blocks.features',
            self::Testimonial => 'partials.blocks.testimonial',
            self::Cta         => 'partials.blocks.cta',
        };
    }
}
```

### Union and Intersection Types

```php
function renderBlock(Block&Renderable $block): string { /* ... */ }

function getPostTitle(int|WP_Post $post): string
{
    $id = $post instanceof WP_Post ? $post->ID : (int) $post;
    return get_the_title($id);
}

function maybeGetMeta(int|null $postId): ?string
{
    if ($postId === null) {
        return null;
    }
    return get_post_meta($postId, 'key', true);
}
```

### `never` Return Type for Terminating Functions

```php
function abortNotFound(): never
{
    status_header(404);
    nocache_headers();
    include get_query_template('404');
    exit;
}
```

### `match` for Exhaustive Dispatch

```php
$badgeClass = match($status) {
    EventStatus::Published => 'badge--published',
    EventStatus::Cancelled => 'badge--cancelled',
    EventStatus::Draft      => 'badge--draft',
};

$viewPath = match($layout) {
    LayoutSlug::Hero        => 'partials.blocks.hero',
    LayoutSlug::Features    => 'partials.blocks.features',
    LayoutSlug::Testimonial => 'partials.blocks.testimonial',
    LayoutSlug::Cta         => 'partials.blocks.cta',
};
```

### Class Constants with Types (PHP 8.3+)

```php
// Adopt when project min-PHP is bumped to 8.3
public const string TAXONOMY = 'event_category';
public const int DEFAULT_PER_PAGE = 10;
```

### Property Types (always)

```php
final class PostRepository
{
    protected string $postType;
    protected int $perPage = 10;
    /** @var array<int, WP_Post> */
    protected array $cache = [];

    public function __construct(string $postType)
    {
        $this->postType = $postType;
    }

    /** @return array<int, WP_Post> */
    public function getRecent(int $limit = 10): array
    {
        return get_posts([
            'post_type'      => $this->postType,
            'posts_per_page' => $limit,
        ]);
    }
}
```

---

## CPT & Taxonomy Registration

Register in MU-plugin. Never theme-bound.

```php
<?php
// web/app/mu-plugins/site-cpt/plugin.php

declare(strict_types=1);

namespace Site\CPT;

use function add_action;
use function register_post_type;
use function register_taxonomy;

add_action('init', fn() => EventPostType::register());

final class EventPostType
{
    public const string SLUG = 'event';

    public static function register(): void
    {
        register_post_type(self::SLUG, [
            'label'        => __('Events', 'textdomain'),
            'public'       => true,
            'show_in_rest' => true,
            'menu_icon'    => 'dashicons-calendar-alt',
            'supports'     => ['title', 'editor', 'thumbnail', 'excerpt'],
            'rewrite'      => ['slug' => 'events', 'with_front' => false],
            'has_archive'  => true,
        ]);

        register_taxonomy('event_category', self::SLUG, [
            'label'        => __('Event Categories', 'textdomain'),
            'show_in_rest' => true,
            'hierarchical' => true,
            'rewrite'      => ['slug' => 'event-category'],
        ]);
    }
}
```

---

## Autoloading

```json
// Root composer.json — MU-plugin namespaces
{
  "autoload": {
    "psr-4": {
      "Site\\": "web/app/mu-plugins/site-core/src/",
      "Site\\Fields\\": "web/app/mu-plugins/site-fields/src/",
      "Site\\CPT\\": "web/app/mu-plugins/site-cpt/src/"
    }
  }
}
```

```json
// Theme composer.json — App namespace
{
  "autoload": {
    "psr-4": {
      "App\\": "app/"
    }
  }
}
```

Run `composer dump-autoload` after adding or changing namespaces.

---

## Composer / Dependencies

```bash
# WordPress core + Bedrock plugins
composer require roots/wordpress:^6.4 roots-bedrock-installer:^1.0 wpackagist-plugin/plugin-slug

# Sage theme dev deps
composer require roots/sage:^10.0

# DO NOT put custom code packages in web/wp/ or web/app/plugins/
# Custom shared libraries: add to root composer.json, autoload into mu-plugins
```

---

## `.env` Keys

```dotenv
DB_NAME=
DB_USER=
DB_PASSWORD=
DB_HOST=127.0.0.1
DB_PREFIX=wp_

WP_ENV=development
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

## Anti-Patterns

### Paths & Bedrock
| Mistake | Fix |
|---------|-----|
| `wp-content/plugins/` | `web/app/plugins/` |
| `wp-content/themes/` | `web/app/themes/` |
| `wp-config.php` at project root | Bedrock uses `config/application.php` |
| `define()` calls in `application.php` | Use `Config::define()` |
| Editing `web/wp/` | WP core is a Composer vendor, read-only |
| Committing `.env` | Never. Use `composer dotenv:generate` |
| Ignoring `composer.lock` in deploy | Lock PHP version for reproducibility |

### ACF
| Mistake | Fix |
|---------|-----|
| UI-only field groups in production | Programmatic registration in MU-plugin |
| JSON sync as source of truth | Programmatic is the only source; JSON is a one-time export |
| Changing a field key after data exists | Key change orphans all existing meta |
| Duplicate field keys across groups | Keys must be globally unique; prefix by feature |
| `get_field()` without `$post_id` in a loop | Always pass explicitly: `get_field('key', $post_id)` |
| Using `the_field()` in Blade | Use `get_field()` and output via `{{ }}` |
| Registering fields on `after_setup_theme` | Use `acf/init` hook |
| Storing API keys in ACF options | Use `.env` variables |
| Calling `get_field()` in the view composer loop | Get once per composer, not in `with()` repeatedly |

### Sage / Blade
| Mistake | Fix |
|---------|-----|
| Business logic in Blade templates | All data prep in View Composers or PHP classes |
| `@php echo $var` in Blade | Use `{{ $var }}` or `{!! $var !!}` |
| Calling `the_title()`, `the_content()` without `the_post()` | Ensure loop context is set |
| Manually enqueuing assets in `functions.php` | Bud + Sage manifest handles this |
| Editing compiled `public/` files | Always edit source in `resources/` |
| `npx wp-scripts` alongside Bud | Two bundlers = conflicting outputs |
| Using `@wordpress/scripts` | This stack uses `@roots/bud` exclusively |
| `public/` in git | `web/app/themes/{slug}/public/` is generated, gitignored |

### PHP 8.2
| Mistake | Fix |
|---------|-----|
| No `declare(strict_types=1)` | Every file |
| Dynamic properties without `#[\AllowDynamicProperties]` | Deprecated in 8.2, errors in 9.0; use typed properties |
| `string\|null` param without `= null` default | Causes `TypeError`; add default |
| `${var}` string interpolation | Removed in 8.2; use `{$var}` |
| `utf8_encode()` / `utf8_decode()` | Deprecated; use `mb_convert_encoding()` |
| `extract()` on ACF arrays | Security and static-analysis blind spot |
| Global singletons everywhere | Use constructor DI + service container where possible |
| `@` or `error_reporting(0)` to suppress notices | Fix the underlying issue; PHP 8.2 deprecations matter |
| `mixed` return without narrowing | Use `match()` or explicit type guards |

### WordPress General
| Mistake | Fix |
|---------|-----|
| `require_once` for MU-plugin subdirectory files | WP only auto-loads top-level; use the loader pattern |
| CPTs registered in theme | Register in MU-plugin so theme removal doesn't break |
| `add_theme_support()` for CPTs | CPTs belong in MU-plugin, not the theme |
| `update_option()` for config that belongs in `.env` | Config belongs in env vars |
| `WP_SITEURL` hardcoded in PHP | Derive from `.env` via `Config::define()` |
| Installing plugins via ZIP download | Use `composer require wpackagist-plugin/plugin-slug` |
| Generic `my_` / `theme_` prefix on everything | Use namespaces; prefix only procedural hooks if not using closures |
| Committing `vendor/`, `web/wp/`, `.env` | All gitignored |

---

## PR Checklist

```
[ ] Paths: web/app/ vocabulary only; no wp-content/ references
[ ] ACF: all field groups PHP-registered in MU-plugin; stable keys; no UI source of truth
[ ] CPTs/Taxonomies: in MU-plugin, not theme
[ ] Sage: Blade templates use View Composers; no get_field() in templates
[ ] Assets: Bud only; no @wordpress/scripts, no stray webpack configs
[ ] PHP: strict_types in all files; typed properties; readonly/enums where appropriate
[ ] Autoload: namespaces registered; composer dump-autoload run after changes
[ ] Env: no secrets committed; .env gitignored
[ ] No anti-patterns present without documented exception
```
