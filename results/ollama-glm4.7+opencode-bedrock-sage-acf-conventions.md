# WordPress Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure

```
project/
├── web/
│   ├── app/
│   │   ├── mu-plugins/
│   │   │   └── {project-name}/
│   │   │       └── {project-name}.php
│   │   ├── plugins/
│   │   │   └── {optional-plugin-name}/
│   │   │       └── {plugin-name}.php
│   │   └── themes/
│   │       └── {theme-name}/
│   │           ├── config/
│   │           │   ├── acf/
│   │           │   │   └── fields.php
│   │           │   └── {project-name}.php
│   │           ├── resources/
│   │           │   ├── assets/
│   │           │   │   ├── scss/
│   │           │   │   ├── js/
│   │           │   │   └── php/
│   │           │   │       └── {helper-file}.php
│   │           │   └── views/
│   │           │       ├── resources/ (compiled)
│   │           │       ├── inc/
│   │           │       │   └── {class-name}.php
│   │           │       └── {template}.blade.php
│   │           └── templates/
├── config/
│   └── bedrock.autoload.php (auto-loads plugins, mu-plugins)
├── package.json (Sage build)
└── composer.json (Bedrock dependencies)
```

## Code Organization

### Core PHP
| Location | Purpose |
|----------|---------|
| `web/app/mu-plugins/{project-name}/{project-name}.php` | Core app functionality, hooks, must-use before plugins |

### Theme Logic
| Location | Purpose |
|----------|---------|
| `web/app/themes/{theme-name}/resources/views/inc/{class-name}.php` | Theme classes, theme setup |
| `web/app/themes/{theme-name}/resources/views/assets/php/helpers.php` | Utility functions |
| `web/app/themes/{theme-name}/templates/` | Legacy templates (if needed) |

### ACF Configuration
| Location | Purpose |
|----------|---------|
| `web/app/themes/{theme-name}/config/acf/fields.php` | Field group registrations (no UI) |

### Plugins
| Location | Purpose |
|----------|---------|
| `web/app/plugins/{plugin-name}/{plugin-name}.php` | Third-party plugins, optional dependencies |

## ACF Field Registration (Programmatic Only)

### File: `web/app/themes/{theme-name}/config/acf/fields.php`

```php
<?php
if (!\defined('ABSPATH')) {
    exit;
}

// Register field group
if (\function_exists('acf_add_local_field_group')) {
    acf_add_local_field_group([
        'key'   => 'group_' . $prefix . 'post_fields',
        'title' => 'Post Content',
        'fields' => [
            [
                'key'         => 'field_' . $prefix . 'hero_image',
                'label'       => 'Hero Image',
                'name'        => 'hero_image',
                'type'        => 'image',
                'required'    => false,
                'return_format' => 'array',
            ],
            [
                'key'         => 'field_' . $prefix . 'post_summary',
                'label'       => 'Summary',
                'name'        => 'post_summary',
                'type'        => 'textarea',
            ],
            [
                'key'         => 'field_' . $prefix . 'metadata',
                'label'       => 'Metadata',
                'name'        => 'metadata',
                'type'        => 'group',
                'sub_fields' => [
                    [
                        'key'         => 'field_' . $prefix . 'author',
                        'label'       => 'Author',
                        'name'        => 'author',
                        'type'        => 'text',
                    ],
                    [
                        'key'         => 'field_' . $prefix . 'date',
                        'label'       => 'Published Date',
                        'name'        => 'date',
                        'type'        => 'date_picker',
                    ],
                ],
            ],
        ],
        'location' => [
            [
                [
                    'param'    => 'post_type',
                    'operator' => '==',
                    'value'    => 'post',
                ],
            ],
        ],
    ]);
}

// Register options page
if (\function_exists('acf_add_options_page')) {
    acf_add_options_page([
        'page_title'    => 'General Settings',
        'menu_title'    => 'General',
        'menu_slug'     => 'general-settings',
        'capability'    => 'manage_options',
        'icon_url'      => 'dashicons-admin-generic',
        'redirect'      => false,
    ]);
}
```

## Sage Theme Structure (bud.config.js)

```javascript
"use strict"

const bud = require('@roots/bud')

export default async (app) => {
    // CSS entry
    app.entry({
        vendor: [
            '@roots/sage/bud.css',
            './resources/views/assets/scss/app.scss',
        ],
        main: './resources/views/assets/js/main.js',
    })

    // Additional sources
    app.watch([
        './resources/views/assets/scss',
        './resources/views/assets/js',
    ])

    return app
}
```

**NOT using:** `@roots/bud` CSS entry `./resources/views/assets/scss/app.scss` (Sage default)

**NOT using:** `@wordpress/scripts`, `babel`, `@roots/sage`

## PHP 8.2 Patterns

### Class Structure

```php
<?php

namespace App\Repositories;

use WP_Term;
use WP_Post;

class PostRepository
{
    protected string $post_type;
    protected int $per_page = 10;
    protected array $cached_posts = [];

    public function __construct(string $post_type)
    {
        $this->post_type = $post_type;
    }

    public function getFeatured(): ?WP_Post
    {
        return get_post(get_field('featured_post', 'options'));
    }

    public function getRecent(int $limit = 10): array
    {
        return get_posts([
            'post_type'      => $this->post_type,
            'posts_per_page' => $limit,
        ]);
    }

    public function search(string $query): array
    {
        $results = new \WP_Query([
            'post_type'      => $this->post_type,
            's'              => $query,
            'posts_per_page' => $this->per_page,
        ]);

        return $results->posts;
    }

    protected function clearCache(int $post_id): void
    {
        unset($this->cached_posts[$post_id]);
    }
}
```

### Typed Properties (PHP 8.2 compatibility)

```php
class Taxonomy
{
    public const string TAXONOMY = 'category';

    private int $max_depth = 1;
    public array $terms = [];

    public function __construct(
        private string $type,
    ) {}

    public function setMaxDepth(int $depth): void
    {
        $this->max_depth = max(1, $depth);
    }

    public function getTerms(): array
    {
        if (!empty($this->terms)) {
            return $this->terms;
        }

        $this->terms = get_terms($this->type);

        return $this->terms;
    }
}
```

### Enums (PHP 8.2)

```php
namespace App\Enums;

enum PostType: string
{
    case POST = 'post';
    case PAGE = 'page';
    case PRODUCT = 'product';

    public static function all(): array
    {
        return array_map(
            fn (self $type) => $type->value,
            self::cases()
        );
    }

    public function isSupported(): bool
    {
        return $this !== self::POST;
    }
}
```

### Readonly Properties (PHP 8.2)

```php
class ApiClient
{
    public function __construct(
        public readonly string $api_url,
        private string $version = 'v1',
    ) {}

    public function getHeaders(): array
    {
        return ['X-API-Version' => $this->version];
    }
}
```

### Mixed Type (PHP 8.2)

```php
class DataParser
{
    public function parse(mixed $data): mixed
    {
        return match(gettype($data)) {
            'array' => $this->parseArray($data),
            'string' => json_decode($data),
            'object' => json_encode($data),
            default => throw new \InvalidArgumentException(
                'Unsupported type: ' . gettype($data)
            ),
        };
    }
}
```

### Readonly Classes (PHP 8.2)

```php
readonly class EnvironmentConfig
{
    public function __construct(
        public bool $debug,
        public bool $maintenance,
    ) {}
}
```

## Antipatterns

### ACF
| Antipattern | Why | Fix |
|-----------|-----|-----|
| Using ACF Pro UI to define fields | Creates duplicate definitions, hard to version | Use programmatic registration only |
| Storing API keys/credentials in ACF options | Poor security practice | Store in environment or wp-config.php |
| Lazy loading fields with `get_field()` everywhere | Performance hits, lack of type safety | Fetch once, cache or use typed methods |
| Using `get_field('field_` with dynamic keys | Hard to maintain, non-type safe | Use named fields or typed wrappers |

### PHP 8.2
| Antipattern | Why | Fix |
|-----------|-----|-----|
| Type casting in return statements `return (string|null)` | Redundant, confusing | Use proper types `return ?string` |
| Array type declarations with mixed values | Violates type safety | Use `array` or `array{string, int}` |
| `static` methods that use `new self()` | Can't be polymorphic | Use `parent` or proper interface |
| `mixed` everywhere without narrowing | Loses type information | Use `match()` to narrow types |

### Bedrock/Sage
| Antipattern | Why | Fix |
|-----------|-----|-----|
| Placing PHP in `web/wp-content/themes/` | Ignorant of Bedrock convention | Use `web/app/themes/{theme}/` |
| Using `wp_enqueue_scripts` for all scripts | Performance impact | Use `wp_enqueue_footer` for non-critical |
| Loading CSS in `head` unconditionally | Causes FOUC | Load critical CSS in head, rest in footer |
| Manually defining autoload paths | Conflicts with composer.json | Use `config/bedrock.autoload.php` |
| Adding plugin paths to composer.json autoload | Wrong approach for MU plugins | Use `web/app/mu-plugins/` with `bedrock.autoload.php` |

### Theme Structure
| Antipattern | Why | Fix |
|-----------|-----|-----|
| Mixing logic in Blade templates | Template shouldn't know how data is fetched | Extract to `resources/views/inc/` |
| Duplicating classes across themes | Wasted code, hard to maintain | Create in mu-plugins or as library |
| Hardcoding paths in config | Hard to move projects | Use constants and env vars |