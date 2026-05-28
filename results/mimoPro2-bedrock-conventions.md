# Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure

```
├── config/
│   ├── application.php      # WP salts, env config
│   ├── environments/         # staging.php, production.php overrides
│   └── app.php               # App-level config
├── web/
│   ├── app/
│   │   ├── mu-plugins/       # Custom plugins (auto-loaded, no activation)
│   │   ├── plugins/          # Composer-installed plugins (DO NOT edit)
│   │   ├── themes/
│   │   │   └── sage/         # Active theme (Sage)
│   │   ├── uploads/          # Media uploads
│   │   └── languages/
│   └── wp/                   # WordPress core (DO NOT edit)
├── vendor/                   # PHP dependencies
├── composer.json
└── .env                      # Environment variables (DB creds, keys)
```

**Never** use `wp-content/`. Always reference `web/app/` or use `WP_CONTENT_DIR`.

## Where to Place Code

| Location | Use For | Loaded When |
|---|---|---|
| `web/app/mu-plugins/` | Site-specific functionality: custom post types, taxonomies, field groups, REST endpoints, admin customizations | Always, no activation needed |
| `web/app/mu-plugins/my-site.php` | Main mu-plugin entry point; requires other mu-plugins via `require_once` | Always |
| `web/app/plugins/` | Third-party plugins only (Composer-managed) | Must activate in admin |
| `web/app/themes/sage/app/` | Theme-specific: Blade views, view composers, controllers, helpers | Theme active only |
| `web/app/themes/sage/routes/` | Sage route definitions (optional) | Theme active only |

**Rule of thumb:** If it's reusable across themes or belongs to the site itself (CPTs, taxonomies, ACF fields, API endpoints), it goes in `mu-plugins`. Presentation logic stays in the theme.

## mu-plugins Structure

```
web/app/mu-plugins/
├── my-site.php                 # Loader: requires everything below
├── my-site-cpts/               # Custom post types + taxonomies
│   └── register.php
├── my-site-fields/             # ACF field groups
│   ├── register.php
│   ├── groups/
│   │   └── page-hero.php
│   └── groups/
│       └── event-details.php
├── my-site-blocks/             # ACF Gutenberg blocks
│   ├── register.php
│   └── views/
├── my-site-api/                # Custom REST endpoints
│   └── register.php
└── my-site-admin/              # Admin UI tweaks
    └── register.php
```

`my-site.php` (mu-plugin loader):
```php
<?php

declare(strict_types=1);

/**
 * Plugin Name: My Site
 */

defined('ABSPATH') || exit;

require_once __DIR__ . '/my-site-cpts/register.php';
require_once __DIR__ . '/my-site-fields/register.php';
require_once __DIR__ . '/my-site-blocks/register.php';
require_once __DIR__ . '/my-site-api/register.php';
```

## ACF: Programmatic Only

**No UI-based field groups. Ever.**

### Field Registration Pattern

`web/app/mu-plugins/my-site-fields/groups/page-hero.php`:
```php
<?php

declare(strict_types=1);

use ACFComposer\ACFComposer;
use Extended\ACF\Fields\Text;
use Extended\ACF\Fields\Image;
use Extended\ACF\Fields\Wysiwyg;

add_action('acf/init', function (): void {
    ACFComposer::registerFieldGroup([
        'title'    => 'Page Hero',
        'location' => [
            [
                [
                    'param'    => 'page_template',
                    'operator' => '==',
                    'value'    => 'default',
                ],
            ],
        ],
        'fields'   => [
            Text::make('Hero Title', 'hero_title')
                ->required(),
            Wysiwyg::make('Hero Content', 'hero_content')
                ->mediaUpload(false),
            Image::make('Hero Background', 'hero_bg')
                ->returnFormat('array')
                ->previewSize('medium'),
        ],
    ]);
});
```

### Field Naming

- Snake_case: `event_start_date`, `hero_title`, `team_member_role`
- Group related fields: `hero_title`, `hero_content`, `hero_bg` (not `title`, `content`, `bg`)
- Repeaters: `team_members` → `team_member_name`, `team_member_photo`
- No prefixes on field names (field groups provide namespacing)
- No `field_` prefix on keys—use `field_` prefix only in internal ACF keys

### ACF Blocks

Register via `acf/init` with `acf_register_block_type()`:

```php
add_action('acf/init', function (): void {
    register_block_type('my-site/hero', [
        'title'           => 'Hero',
        'render_callback' => [new \App\Block\Hero(), 'render'],
        'category'        => 'formatting',
        'icon'            => 'cover-image',
        'supports'        => [
            'align'  => ['wide', 'full'],
            'mode'   => false,
            'jsx'    => true,
        ],
    ]);
});
```

Block render template: `web/app/mu-plugins/my-site-blocks/views/hero.blade.php`

### Accessing ACF in Blade

```blade
{{-- In any Blade template --}}
@php
  $hero_title = get_field('hero_title');
@endphp

{{-- Or via controller --}}
{{ $heroTitle }}
```

### Accessing ACF in Controllers

`web/app/themes/sage/app/View/Composers/PageComposer.php`:
```php
<?php

declare(strict_types=1);

namespace App\View\Composers;

use Roots\Acorn\View\Composer;

class PageComposer extends Composer
{
    public static array $views = ['page'];

    public function heroTitle(): string
    {
        return (string) get_field('hero_title') ?: get_the_title();
    }

    public function heroImage(): ?array
    {
        $image = get_field('hero_bg');
        return is_array($image) ? $image : null;
    }
}
```

## Sage Theme: Blade & Build

### Directory Layout

```
web/app/themes/sage/
├── app/
│   ├── View/
│   │   ├── Composers/          # View composers (data injection)
│   │   ├── Components/         # Blade components
│   │   └── Directives/         # Custom Blade directives
│   ├── Providers/              # Service providers
│   ├── Block/                  # ACF block render classes
│   └── setup.php               # Theme setup (supports, menus, etc.)
├── resources/
│   ├── views/
│   │   ├── layouts/
│   │   │   └── app.blade.php   # Master layout
│   │   ├── components/         # Blade components
│   │   ├── partials/           # Reusable partials
│   │   ├── page.blade.php      # Default page template
│   │   ├── single.blade.php    # Single post template
│   │   ├── index.blade.php     # Blog index
│   │   ├── archive.blade.php   # Archives
│   │   ├── 404.blade.php
│   │   └── front-page.blade.php
│   ├── scripts/
│   │   └── app.js
│   ├── styles/
│   │   ├── app.css             # Tailwind entry
│   │   └── editor.css
│   └── functions.php           # Acorn bootstrap (rarely touched)
├── bud.config.js               # Bud.js build config
├── composer.json               # Theme dependencies
└── functions.php               # Entry point
```

### bud.config.js

Uses **Bud.js** (Sage's build tool). **Do NOT** use `@wordpress/scripts`.

```js
// bud.config.js
import { bud } from '@roots/bud';

export default async (bud) => {
  bud
    .entry('app', ['@scripts/app', '@styles/app'])
    .entry('editor', ['@styles/editor'])
    .assets('images')
    .watch('resources/views/**', 'app/**/*.php');

  bud.setPublicPath('/app/themes/sage/public/');
  bud.setUrl('http://localhost:3000');

  // Tailwind
  await bud.wpjson.useTailwindColors().useTailwindFonts().enable();
};
```

Build commands:
- `npm run dev` — dev server with HMR
- `npm run build` — production build

### Blade Conventions

```blade
{{-- layouts/app.blade.php --}}
<!DOCTYPE html>
<html {!! get_language_attributes() !!}>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  @php wp_head() @endphp
</head>
<body @php body_class() @php>
  @include('partials.header')
  <main>
    @yield('content')
  </main>
  @include('partials.footer')
  @php wp_footer() @endphp
</body>
</html>
```

```blade
{{-- page.blade.php --}}
@extends('layouts.app')

@section('content')
  @while(have_posts()) @php the_post() @endphp
    <article @php post_class() @endphp>
      <h1>{{ get_the_title() }}</h1>
      @include('partials.hero')
      {!! get_the_content() !!}
    </article>
  @endwhile
@endsection
```

### View Composers

Auto-resolve by file name. `App\View\Composers\PageComposer` + `$views = ['page']` applies to `page.blade.php`.

```php
// app/View/Composers/PageComposer.php
declare(strict_types=1);

namespace App\View\Composers;

use Roots\Acorn\View\Composer;

class PageComposer extends Composer
{
    /** @var array<string> */
    public static array $views = ['page'];

    /** @return array<string, mixed> */
    public function with(): array
    {
        return [
            'hero'     => $this->hero(),
            'sidebar'  => is_active_sidebar('page-sidebar'),
        ];
    }

    private function hero(): array
    {
        return [
            'title'   => get_field('hero_title') ?? get_the_title(),
            'content' => get_field('hero_content'),
            'image'   => get_field('hero_bg'),
        ];
    }
}
```

### Blade Components

```blade
{{-- resources/views/components/button.blade.php --}}
@props(['variant' => 'primary', 'size' => 'md'])

<a {{ $attributes->merge(['class' => "btn btn--{$variant} btn--{$size}"]) }}>
  {{ $slot }}
</a>
```

```blade
{{-- Usage --}}
<x-button variant="outline" href="/contact">Get in Touch</x-button>
```

## PHP 8.2 Patterns

### Typed Properties

Always declare types. No `@var` docblocks for properties.

```php
final class EventRepository
{
    public function __construct(
        private readonly string $postType = 'event',
    ) {}

    /** @return array<int, WP_Post> */
    public function upcoming(int $limit = 10): array
    {
        return get_posts([
            'post_type'      => $this->postType,
            'posts_per_page' => $limit,
            'meta_query'     => [
                [
                    'key'     => 'event_date',
                    'value'   => current_time('Y-m-d'),
                    'compare' => '>=',
                    'type'    => 'DATE',
                ],
            ],
            'orderby'  => 'meta_value',
            'meta_key' => 'event_date',
            'order'    => 'ASC',
        ]);
    }
}
```

### Enums

Use for fixed sets of values.

```php
enum PostStatus: string
{
    case Published = 'publish';
    case Draft     = 'draft';
    case Pending   = 'pending';
    case Private   = 'private';

    public function label(): string
    {
        return match ($this) {
            self::Published => 'Published',
            self::Draft     => 'Draft',
            self::Pending   => 'Pending Review',
            self::Private   => 'Private',
        };
    }
}

enum UserRole: string
{
    case Admin    = 'administrator';
    case Editor   = 'editor';
    case Author   = 'author';
    case Client   = 'client'; // Custom role
}
```

### Readonly Classes

For value objects and DTOs.

```php
readonly class EventData
{
    public function __construct(
        public string $title,
        public DateTimeImmutable $date,
        public string $venue,
        public ?string $description = null,
    ) {}

    public static function fromPost(int $postId): self
    {
        return new self(
            title: get_the_title($postId),
            date: new DateTimeImmutable((string) get_field('event_date', $postId)),
            venue: (string) get_field('event_venue', $postId),
            description: get_field('event_description', $postId) ?: null,
        );
    }
}
```

### Constructor Promotion

Use everywhere. Combine with `readonly` when immutable.

```php
final class FieldRegistrar
{
    public function __construct(
        private readonly Loader $loader,
        private readonly string $fieldPath = __DIR__ . '/groups',
    ) {}

    public function registerAll(): void
    {
        foreach (glob("{$this->fieldPath}/*.php") as $file) {
            $this->loader->add('acf/init', fn () => require $file);
        }
    }
}
```

### Match Expressions

Prefer over switch.

```php
function blockClasses(string $align): string
{
    return match ($align) {
        'wide'   => 'max-w-screen-xl mx-auto',
        'full'   => 'w-full',
        default  => 'max-w-3xl mx-auto',
    };
}
```

### First-Class Callable Syntax

```php
array_map(get_the_title(...), $postIds);
array_filter($posts, $this->isPublished(...));
```

### Union Types & Intersection Types

```php
function renderField(string $name, int|false $postId = false): ?string
{
    $value = get_field($name, $postId ?: get_the_ID());
    return is_string($value) ? $value : null;
}

function process(iterable&Countable $items): int
{
    return $items->count();
}
```

## Composer & Dependencies

`composer.json` root (key excerpts):
```json
{
  "require": {
    "php": ">=8.2",
    "roots/bedrock": "^1.24",
    "roots/acorn": "^4.0"
  },
  "require-dev": {
    "roots/acorn": "^4.0",
    "phpcompatibility/php-compatibility": "*",
    "squizlabs/php_codesniffer": "*"
  },
  "config": {
    "optimize-autoloader": true,
    "preferred-install": "dist",
    "allow-plugins": {
      "roots/wordpress-core-installer": true,
      "roots/bedrock-autoloader": true
    }
  },
  "extra": {
    "wordpress-install-dir": "web/wp"
  },
  "scripts": {
    "post-autoload-dump": [
      "Roots\\Acorn\\ComposerScripts::postAutoloadDump"
    ]
  }
}
```

## Naming Conventions

| Item | Convention | Example |
|---|---|---|
| PHP Classes | PascalCase, `final` by default | `EventRepository`, `HeroBlock` |
| Namespaces | PSR-4 matching directory | `App\View\Composers\` → `app/View/Composers/` |
| CPT slugs | Singular, snake_case | `event`, `team_member` |
| Taxonomy slugs | Plural, snake_case | `event_categories`, `team_roles` |
| ACF field keys | `field_<group>_<name>` | `field_page_hero_title` |
| ACF field names | snake_case | `hero_title`, `event_start_date` |
| Blade templates | kebab-case | `page-hero.blade.php`, `team-grid.blade.php` |
| Composer functions | camelCase | `heroTitle()`, `teamMembers()` |
| CSS classes | BEM or Tailwind utility | `hero__title`, `text-lg` |
| JS | camelCase, ES modules | `app.js`, `navigation.js` |

## WP-CLI & Deployment

### Local Setup
```bash
composer install
npm install
npm run dev
wp acorn view:cache    # Cache Blade views (production only)
```

### Environment (.env)
```env
WP_ENV=development
WP_HOME=https://mysite.test
WP_SITEURL="${WP_HOME}/wp"

DB_NAME=mysite
DB_USER=root
DB_PASSWORD=
DB_HOST=localhost
```

### Useful WP-CLI Commands
```bash
wp acorn config:cache         # Cache config
wp acorn view:cache           # Cache Blade views
wp acorn optimize              # Full optimization
wp acorn vendor:publish        # Publish package assets
wp acorn package:discover      # Discover packages
```

---

## Anti-Patterns

### ❌ Using `wp-content/` paths

```php
// WRONG
require_once WP_CONTENT_DIR . '/mu-plugins/my-site.php';

// CORRECT
require_once __DIR__ . '/my-site.php';
// or
$mu_plugins = WP_CONTENT_DIR; // resolves to web/app in Bedrock
```

### ❌ Editing core or third-party plugins

```php
// WRONG — any file in web/wp/ or web/app/plugins/ (composer-managed)
// Changes will be overwritten on update.
```

### ❌ ACF fields via the WordPress admin UI

```php
// WRONG — fields only exist in the DB, not version-controlled, not deployable.
// If the DB is lost, field definitions are gone.

// CORRECT — register fields in PHP, commit to git.
```

### ❌ Using `@wordpress/scripts` with Sage

```
Sage uses Bud.js. Do NOT install or configure @wordpress/scripts.
They conflict: different Webpack configs, different entry points, different output paths.
```

### ❌ No type declarations

```php
// WRONG
public function getEvents($limit) {
    return get_posts(['posts_per_page' => $limit]);
}

// CORRECT
public function getEvents(int $limit = 10): array
{
    return get_posts(['posts_per_page' => $limit]);
}
```

### ❌ Using `var`, untyped arrays, magic numbers

```php
// WRONG
$events = []; // what's in here?
if ($status == 1) { ... } // what is 1?

// CORRECT
/** @var WP_Post[] $events */
$events = [];

if ($status === PostStatus::Published) { ... }
```

### ❌ Inline styles and scripts in Blade

```blade
{{-- WRONG --}}
<style>.hero { background: red; }</style>
<script>alert('hi');</script>

{{-- CORRECT --}}
@push('styles')
  <link rel="stylesheet" href="@asset('styles/hero.css')">
@endpush
```

### ❌ `echo` instead of Blade syntax

```blade
{{-- WRONG --}}
<?php echo get_the_title(); ?>
<?php echo esc_html($title); ?>

{{-- CORRECT --}}
{{ get_the_title() }}
{!! $trustedHtml !!}
```

### ❌ Querying in Blade templates

```blade
{{-- WRONG --}}
@php
  $posts = get_posts(['post_type' => 'event', 'posts_per_page' => 5]);
@endphp
@foreach($posts as $post)

{{-- CORRECT — query in Composer, pass data to Blade --}}
class EventsComposer extends Composer {
    public function with(): array {
        return ['events' => $this->getEvents()];
    }
}
```

### ❌ Not escaping output

```php
// WRONG
echo $user_input;
{!! get_field('unsafe_wysiwyg') !!}

// CORRECT
echo esc_html($user_input);
{!! wp_kses_post(get_field('wysiwyg_content')) !!}
```

### ❌ `extract()` anywhere

```php
// WRONG — creates variables from arrays, unpredictable, unsearchable
extract(get_fields());

// CORRECT — explicit assignment
$hero_title = get_field('hero_title');
$hero_image = get_field('hero_image');
```

### ❌ Global `$post` manipulation

```php
// WRONG
global $post;
setup_postdata($post);
// ... forgets to wp_reset_postdata()

// CORRECT
$event = new EventData(postId: $post_id);
// or
@while(have_posts()) @php the_post() @endphp
```

### ❌ Using `get_template_part()` instead of `@include`

```blade
{{-- WRONG (Sage 9 style) --}}
{!! get_template_part('partials/hero') !!}

{{-- CORRECT (Sage 10+ with Blade) --}}
@include('partials.hero')
```

### ❌ Hardcoded URLs

```php
// WRONG
$home = 'https://mysite.com';
$ajax = '/wp-admin/admin-ajax.php';

// CORRECT
$home = home_url();
$ajax = admin_url('admin-ajax.php');
```

### ❌ Not using `final` on classes

```php
// WRONG — open for extension when it shouldn't be
class EventRepository { ... }

// CORRECT — close by default, open only when inheritance is designed
final class EventRepository { ... }
```

### ❌ Relying on `$_POST`/`$_GET` directly

```php
// WRONG
$id = $_GET['id'];

// CORRECT
$id = (int) filter_input(INPUT_GET, 'id', FILTER_SANITIZE_NUMBER_INT);
// or in REST callback, use $request->get_param('id')
```

### ❌ Plugin logic in the theme

```php
// WRONG — registering CPTs in functions.php or app/setup.php
// If the user switches themes, CPTs disappear.

// CORRECT — CPTs, taxonomies, fields in mu-plugins (always loaded)
```

### ❌ Composer autoload not dumped after install

```bash
# WRONG — just running composer install without dump-autoload
composer install

# CORRECT — Bedrock script handles this, but verify:
composer install && composer dump-autoload -o
```

### ❌ Debug constants left on in production

```php
// WRONG — .env
WP_DEBUG=true
WP_DEBUG_DISPLAY=true
SCRIPT_DEBUG=true

// CORRECT — production .env
WP_DEBUG=false
WP_DEBUG_DISPLAY=false
WP_DEBUG_LOG=false
SCRIPT_DEBUG=false
```

### ❌ Using `session_start()` directly

```php
// WRONG — conflicts with WP caching, breaks on some hosts
session_start();

// CORRECT — use transients or a proper session package
set_transient('form_data', $data, HOUR_IN_SECONDS);
```
