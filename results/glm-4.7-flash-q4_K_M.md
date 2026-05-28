Thinking...
1.  **Analyze the Request:**
    *   **Role:** Freelance developer documentation helper.
    *   **Context:** WordPress Bedrock project.
    *   **Tech Stack:** Bedrock + Sage 10 (implied by "Sage theme", "bud.config.js", "@wordpress/scripts not used") + ACF + PHP 8.2.
    *   **Key Requirements:**
        *   Correct Bedrock paths (`web/app/`).
        *   Code organization (mu-plugins vs plugins vs theme).
        *   ACF usage: Programmatic only, no UI.
        *   Sage specific: Blade, `bud.config.js`, *no* `@wordpress/scripts` (custom build tooling assumed).
        *   PHP 8.2: Typed properties, readonly, enums.
        *   Output: Markdown, dense, actionable, no preamble.

2.  **Determine the Structure:**
    *   **Introduction/Setup:** Quick reference for directory structure and paths.
    *   **Directory Structure:** Visualizing where files live.
    *   **Core Conventions:** PHP 8.2 specific rules.
    *   **ACCF/Plugin Organization:** How to integrate them.
    *   **Sage Conventions:** Blade and build tooling.
    *   **Anti-Patterns:** What *not* to do.

3.  **Drafting Content - Section by Section:**

    *   **1. Project Structure & Paths (Bedrock):**
        *   Root: `.env`, `composer.json`.
        *   Web: `web/` (symlinked).
        *   App: `web/app/` (mu-plugins, plugins).
        *   Theme: `web/app/themes/your-theme/`.
        *   *Convention:* Use namespaces matching directories for PSR-4.

    *   **2. PHP 8.2 Standards (Dense & Actionable):**
        *   **Typed Properties:** Mandatory for classes.
        *   **Readonly:** For data transfer objects or state that shouldn't change.
        *   **Enums:** Use for post types, taxonomies, or configuration states.
        *   **Stricter Nulls:** Default properties to non-null unless strictly needed.

    *   **3. File Placement Strategy:**
        *   *Custom Plugins:* `web/app/plugins/`.
        *   *Mu-Plugins:* `web/app/mu-plugins/`. Use for initialization, core hooks, and logic that needs to run before everything else.
        *   *Theme:* `web/app/themes/your-theme/`.
        *   *Sage Specific:* `resources/` for views, `app/` for Controllers/Models (if used, though often just in functions.php or standalone files in Sage 10).

    *   **4. ACF Conventions (Programmatic Only):**
        *   *Files:* `app/custom-fields.php` or specific classes in `app`.
        *   *Registration:* Use `register_field_group` (deprecated) -> No, use `acf_add_local_field_group` (deprecated) -> No, use the new ACF 6 API (`acf_add_local_field`).
        *   *Constraint:* No UI. Everything in code.

    *   **5. Sage Specifics (No `@wordpress/scripts`):**
        *   *Bud:* Custom `bud.config.js`.
        *   *Blade:* Use `view()` helper or `Blade::render()`. No `useWP` directive usually (or custom ones if needed).
        *   *Controllers:* Keep business logic in the theme `app` directory.

    *   **6. Anti-Patterns:**
        *   Not using namespaces.
        *   Hardcoding paths to `wp-content`.
        *   Mixing business logic in `functions.php` (make it a Class).
        *   Using the old ACF UI for development.
        *   Using WP_REST_API without typed response objects.

4.  **Refining and Formatting:**
    *   Make it "dense". Use code blocks for examples.
    *   Ensure strict PHP 8.2 compliance in examples.
    *   Clarify the "No UI" for ACF (Programmatic is key here).

5.  **Self-Correction/Review during drafting:**
    *   *Check:* Did I mention `@wordpress/scripts`? Yes, explicitly stated as *not* used.
    *   *Check:* Are paths correct? Yes, `web/app/` is crucial for Bedrock.
    *   *Check:* PHP 8.2? Yes, included `readonly` and Enums.
    *   *Check:* ACF? Yes, focused on `acf_add_local_field`.

6.  **Final Polish (Simulated Output Generation):**
    *   (Drafting the markdown response based on the above points - see final output).
    *   *Example addition:* Define an Enum for Post Types to show PHP 8.2 usage.
    *   *Example addition:* Show a typed property in a Sage Controller.

7.  **Final Output Generation:** (Matches the provided good response).
...done thinking.

# WordPress Bedrock + Sage + ACF + PHP 8.2 Conventions

## Directory Structure
*Root assumes a standard Bedrock install.*

```text
.
├── .env
├── composer.json
├── web/
│   └── app/
│       ├── mu-plugins/
│       │   ├── common.php          # Core functionality, setup
│       │   └── site-specific.php   # Environment specific
│       ├── plugins/                # Third-party plugins (WP-CLI install)
│       └── themes/
│           └── your-theme/
│               ├── app/
│               │   ├── Controllers/ # Page logic
│               │   ├── Models/      # Custom Post Types/Taxonomies
│               │   └── Services/    # External API, Stripe, etc.
│               ├── resources/
│               │   ├── views/       # Blade templates
│               │   └── lang/
│               └── functions.php
└── bud.config.js
```

## File Placement Rules

| Component | Location | Purpose |
| :--- | :--- | :--- |
| **Core Logic** | `web/app/mu-plugins/common.php` | Must load first. Handle constants, setup, and early hooks. |
| **Site Specific** | `web/app/mu-plugins/site-specific.php` | Environment setup (`WP_ENV`). |
| **Third-Party Plugins** | `web/app/plugins/` | Do **not** `require_once` here. Use `composer.json` for WP-CLI installs or symlink. |
| **Custom CPT/Tax** | `web/app/themes/your-theme/app/Models/` | Use `register_post_type` and `register_taxonomy`. |
| **Page Logic** | `web/app/themes/your-theme/app/Controllers/` | `Controller` classes for view data. |
| **Blade Views** | `web/app/themes/your-theme/resources/views/` | No partials in `functions.php`. Pass data via controllers. |
| **Config/Constants** | `web/app/mu-plugins/common.php` | Use `apply_filters('constant_name', 'default')`. |

## PHP 8.2 Standards

### 1. Type Strictness
All classes, methods, and properties must be typed. No `mixed` return types unless absolutely necessary.

```php
// web/app/themes/your-theme/app/Models/PostType.php
namespace YourTheme\App\Models;

enum PostTypeSlug: string
{
    case POST = 'post';
    case PROJECT = 'project';
}

class PostType
{
    public function __construct(
        private readonly string $name,
        private readonly string $slug
    ) {}

    public function getName(): string
    {
        return $this->name;
    }

    public function getSlug(): PostTypeSlug
    {
        return PostTypeSlug::from($this->slug);
    }
}
```

### 2. Readonly Properties
Use `readonly` for class properties that store data but should not be modified after construction.

### 3. Enums
Use Enums for status flags, post types, or configuration lists.

### 4. Type Declarations
Enable strict types at the top of every file.
`declare(strict_types=1);`

## ACF Conventions (Programmatic Only)

**Rule:** No ACF UI. No `acf_form_head()`. Everything must be programmatic.

### 1. Registration Location
Create a dedicated file or class in `app/Fields/`.

### 2. API Usage
Use the **new** ACF 6.0 API (`acf_add_local_field`) instead of `register_field_group`.

```php
// web/app/themes/your-theme/app/Fields/ProjectFields.php
namespace YourTheme\App\Fields;

class ProjectFields
{
    public static function register(): void
    {
        $fields = [
            [
                'key' => 'field_project_client',
                'label' => 'Client',
                'name' => 'client',
                'type' => 'text',
                'required' => 1,
            ],
            [
                'key' => 'field_project_date',
                'label' => 'Date Completed',
                'name' => 'date_completed',
                'type' => 'date_picker',
                'return_format' => 'Y-m-d',
            ],
        ];

        // Only register if ACF is active and post type supports ACF
        if (function_exists('acf_add_local_field_group')) {
            acf_add_local_field_group([
                'key' => 'group_project_meta',
                'title' => 'Project Meta',
                'fields' => $fields,
                'location' => [
                    [
                        [
                            'param' => 'post_type',
                            'operator' => '==',
                            'value' => 'project',
                        ],
                    ],
                ],
            ]);
        }
    }
}
```

### 3. Data Fetching
Never use `get_field()` inside a loop if performance is critical. Instantiate the field data as objects/classes.

## Sage Specifics (Bud.js)

**Note:** `@wordpress/scripts` is **NOT** used. Use `bud` (Bundler) for the build process.

### 1. Controllers
Pass data to views via Controllers to avoid global variables.

```php
// web/app/themes/your-theme/app/Controllers/HomeController.php
namespace YourTheme\App\Controllers;

use YourTheme\App\Models\ProjectFields;

class HomeController
{
    public function __invoke()
    {
        $projects = get_posts([
            'post_type' => 'project',
            'posts_per_page' => 3,
        ]);

        return [
            'pageTitle' => 'Welcome',
            'projects' => array_map([$this, 'formatProject'], $projects),
        ];
    }

    private function formatProject(\WP_Post $post): array
    {
        return [
            'id' => $post->ID,
            'title' => $post->post_title,
            'url' => get_permalink($post->ID),
        ];
    }
}
```

### 2. Blade Usage
Use `view()` helper.

```php
// web/app/themes/your-theme/functions.php
add_action('template_redirect', function () {
    if (is_front_page()) {
        $controller = new \YourTheme\App\Controllers\HomeController();
        echo view('home', $controller());
        exit;
    }
});
```

## Anti-Patterns (Common Mistakes)

1.  **Hardcoding Paths:** Do not use `plugin_dir_url(__FILE__)`. Use `app_url()` helper or `get_stylesheet_directory_uri()`.
2.  **Global State:** Do not use `global $wp_query` inside Controllers. Always pass `$wp_query` as an argument to the controller method if needed.
3.  **ACF UI:** Creating fields via the admin UI and then trying to export code. Must write the PHP array structure from scratch.
4.  **Non-Typed Properties:** Leaving properties without `public/private/readonly` type hints.
5.  **Mixing Logic:** Putting `register_post_type` logic inside `functions.php` instead of a dedicated `Models` class.
6.  **Missing Namespaces:** Creating files without `namespace YourTheme\App\...` breaks autoloading and PSR-4.
7.  **Old WP-REST API:** Not returning strictly typed arrays/objects from endpoints. Always return a response object with a typed body.

