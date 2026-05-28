```markdown
# Bedrock + Sage + ACF Conventions

## Project Structure

*   **`web/`**: Public web root.
    *   **`app/`**: Core Bedrock application code.
        *   **`mu-plugins/`**: Site-specific plugins, loaded automatically. Prioritized over standard plugins.
        *   **`plugins/`**: Standard WordPress plugins.
        *   **`themes/`**: WordPress themes.
            *   **`sage/`**:  Our Sage theme.
                *   **`app/`**: Sage application logic.
                    *   **`controllers/`**: View Controllers.
                    *   **`decorators/`**: Decorator classes for filtering/modifying data.
                    *   **`filters/`**:  Bedrock filters.
                    *   **`helpers/`**:  PHP helper functions.
                    *   **`models/`**: Data models (see below).
                    *   **`providers/`**: Service providers.
                    *   **`services/`**:  Reusable services.
                    *   **`views/`**: Sage Blade templates. (Partials in `views/partials/`)
                *   **`resources/`**:  Front-end assets.
                    *   **`assets/`**:  Source files (SCSS, JS).
                    *   **`build/`**: Compiled assets.
                    *   **`images/`**: Images.
                    *   **`styles/`**: Compiled CSS.
                    *   **`scripts/`**: Compiled JS.
                *   **`inc/`**: Theme initialization and setup.
                *   **`template-parts/`**:  Reusable template snippets. (Not strictly Sage, but common.)
    *   **`config/`**: Bedrock configuration files.

## Code Placement

*   **Mu-plugins**:
    *   **Site-Specific Functionality**:  Code crucial to site operation, overriding core functionality.  Examples: custom post type registration, custom database tables, advanced Bedrock configuration.
    *   **Avoid**:  General functionality that might be reused on other sites.
*   **Plugins**:
    *   **Third-Party Packages**: Use for plugins sourced from external developers.
    *   **Reusable Components**:  Modules intended for portability across projects.
*   **Theme (Sage)**:
    *   **Front-End Logic**:  View Controllers, template rendering, asset compilation.
    *   **Custom Post Type Display**: Logic for specific post types.
    *   **Theme Specific Features**:  Features tightly coupled to the theme’s design and functionality.
    *   **Avoid**: Core WordPress functionality (use mu-plugins).

## ACF Conventions

*   **Programmatic Field Registration Only**: **No ACF UI.**
*   **Location**: `app/mu-plugins/acf/` (create this directory).  Each field group should be in its own PHP file.
*   **File Naming**: `acf-field-group-{field-group-name}.php`.
*   **Structure**:
    ```php
    <?php
    add_filter('acf/register_field_group', function( $field_groups ) {
        $field_groups[] = require __DIR__ . '/acf-field-group-your-field-group.php';
        return $field_groups;
    });
    ```
*   **Field Group File Contents**:
    ```php
    <?php
    return [
        'key' => 'group_your_field_group',
        'title' => 'Your Field Group',
        'description' => 'Description of your field group.',
        'fields' => [
            // Field definitions here
            array(
                'key' => 'field_your_field',
                'label' => 'Your Field',
                'name' => 'your_field',
                'type' => 'text',
            ),
        ],
        'location' => [
            ['param' => 'post_type', 'operator' => '==', 'value' => 'post'],
        ],
    ];
    ```
*   **Field Retrieval**: Use `get_field()` within your Sage templates or models.

## Sage Theme Conventions

*   **Blade Templates**:  `.blade.php` files in `sage/app/views/`.
*   **`bud.config.js`**:  Configure asset compilation (Webpack).  Focus on entry points for JS and SCSS.
*   **JavaScript**:  ES Modules. No `@wordpress/scripts`. Use a modern build process.
*   **Asset Paths**:  Use relative paths within `sage/resources/assets/`. Compiled assets go to `sage/resources/build/`.
*   **Controllers**:  Handle route logic, data preparation, and template selection.  Keep them lean.

## PHP 8.2 Conventions

*   **Typed Properties**:  Declare property types.
    ```php
    class MyClass {
        private string $name;
        private int $age = 0;
    }
    ```
*   **Return Types**:  Specify function return types.
    ```php
    public function getName(): string {
        return $this->name;
    }
    ```
*   **Readonly Properties**:  Use `readonly` for immutable properties.
    ```php
    class MyClass {
        private readonly string $createdAt;

        public function __construct() {
            $this->createdAt = date('Y-m-d H:i:s');
        }
    }
    ```
*   **Enums**: Use enums for fixed sets of values.
    ```php
    enum PostStatus: string {
        case DRAFT = 'draft';
        case PUBLISHED = 'publish';
        case TRASH = 'trash';
    }
    ```
*   **Nullsafe Operator**: Use `?->` for safe property access.
    ```php
    $user?->get_name();
    ```

## Data Models

*   **Location**: `sage/app/models/`.
*   **Naming**:  `{PostType}Model.php` (e.g., `PostModel.php`, `ProductModel.php`).
*   **Purpose**: Encapsulate data access and logic for a specific post type.
*   **Structure**:
    ```php
    <?php

    namespace Sage\Models;

    use WP_Post;

    class PostModel {
        private WP_Post $post;

        public function __construct(WP_Post $post) {
            $this->post = $post;
        }

        public function getTitle(): string {
            return get_the_title($this->post->ID);
        }

        // Other methods for retrieving data...
    }
    ```
*   **Instantiate**: Inject `WP_Post` object into the constructor.  Avoid direct database queries within models (use `get_field()` and built-in WP functions).

## Anti-Patterns

*   **Direct Database Queries in Templates**:  Use models or helper functions.
*   **Hardcoding Values**:  Use ACF fields or configuration files.
*   **Logic in Templates**:  Move complex logic to Controllers or Services.
*   **ACF UI Usage**: Strictly programmatic ACF only.
*   **Overly Large Controllers**:  Break down functionality into smaller, focused classes.
*   **Using `@wordpress/scripts`**: Avoid, use modern JS build process
*   **Ignoring PHP 8.2 Features**: Leverage typed properties, return types, readonly properties, and enums for code clarity and maintainability.
*   **Duplicating Logic**:  Create reusable helper functions or services.
*   **Tight Coupling**:  Avoid dependencies between unrelated components.
*   **Unused Code**: Regularly remove unused files and functions.
*   **Ignoring Error Handling**: Implement proper error handling and logging.
*   **Large Field Groups**: Keep field groups focused on a single purpose.
```

