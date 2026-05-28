# WordPress Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure
```
project/
├── config/                    # Bedrock config
│   └── application.php
├── web/app/                   # WP content directory
│   ├── mu-plugins/           # Must-use plugins
│   ├── plugins/              # Regular plugins
│   └── themes/               # Themes (Sage)
├── wp/                        # WP core (not in repo)
└── .env                       # Environment vars
```

## Custom Code Placement

### mu-plugins/
- **Purpose**: Critical functionality, no UI, loaded before regular plugins
- **Examples**: ACF field registration, custom post types, security fixes
- **File naming**: `my-plugin.php` (no prefix needed)
- **Namespace**: `App\` or `MyProject\`

### plugins/
- **Purpose**: Reusable components, third-party integrations
- **Examples**: Custom REST endpoints, external API clients
- **File naming**: `plugin-name/plugin-name.php`
- **Namespace**: `PluginName\`

### themes/
- **Purpose**: Theme-specific logic, templates, assets
- **File naming**: `sage/functions.php` (Sage's main file)
- **Namespace**: `App\Theme\`

## ACF Field Registration

### All fields must be programmatic only
```php
// mu-plugins/acf-fields.php
use function ACF\register_field_group;

register_field_group([
    'key' => 'group_1234567890',
    'title' => 'Custom Fields',
    'fields' => [
        [
            'key' => 'field_1234567890',
            'label' => 'Text Field',
            'name' => 'text_field',
            'type' => 'text',
        ],
    ],
    'location' => [
        [
            [
                'param' => 'post_type',
                'operator' => '==',
                'value' => 'page',
            ],
        ],
    ],
]);
```

### Field Group Structure
- **Key format**: `group_{timestamp}_{random}`
- **Field keys**: `field_{timestamp}_{random}`
- **No UI editing**: All fields defined in code only

## Sage Theme Configuration

### Blade Templates
- **File extensions**: `.blade.php`
- **Template hierarchy**: Follow WordPress template hierarchy
- **Data passing**: Use `$data` array, not global variables
- **Components**: Place in `views/components/`

### bud.config.js
```javascript
module.exports = {
  entry: {
    app: './assets/scripts/app.js',
    editor: './assets/scripts/editor.js',
  },
  output: {
    path: path.resolve(__dirname, 'web/app/themes/sage/dist'),
  },
  externals: {
    jquery: 'jQuery',
  },
};
```

### Asset Management
- **CSS**: `assets/styles/app.css`
- **JS**: `assets/scripts/app.js`
- **Images**: `assets/images/`
- **Fonts**: `assets/fonts/`

## PHP 8.2 Patterns

### Typed Properties
```php
class PostModel {
    public function __construct(
        public readonly int $id,
        public readonly string $title,
        public readonly ?string $content = null
    ) {}
}
```

### Readonly Properties
```php
readonly class ApiResponse {
    public readonly string $status;
    public readonly array $data;
    
    public function __construct(string $status, array $data) {
        $this->status = $status;
        $this->data = $data;
    }
}
```

### Enums for Constants
```php
enum PostStatus: string {
    case PUBLISHED = 'publish';
    case DRAFT = 'draft';
    case TRASHED = 'trash';
}

// Usage
PostStatus::PUBLISHED->value; // 'publish'
```

### Union Types
```php
function processValue(string|int|float $value): string {
    return (string) $value;
}
```

## Naming Conventions

### Class Names
- **Format**: `PascalCase`
- **Namespace**: `App\{Module}\ClassName`
- **Example**: `App\Models\Post`, `App\Controllers\AdminController`

### Functions
- **Format**: `camelCase`
- **Prefix**: Use `app_` for theme functions, `acf_` for ACF functions
- **Example**: `app_get_post_meta()`, `acf_register_custom_fields()`

### Variables
- **Format**: `snake_case`
- **Example**: `$post_id`, `$user_data`

## File Structure

### mu-plugins/
```
mu-plugins/
├── acf-fields.php
├── custom-post-types.php
├── security-fixes.php
└── utils.php
```

### plugins/
```
plugins/
├── my-plugin/
│   ├── my-plugin.php
│   ├── includes/
│   └── src/
└── another-plugin/
    ├── another-plugin.php
    └── src/
```

### themes/sage/
```
themes/sage/
├── functions.php
├── assets/
│   ├── scripts/
│   ├── styles/
│   └── images/
├── views/
│   ├── layouts/
│   ├── components/
│   └── pages/
└── src/
    ├── Controllers/
    ├── Models/
    └── Services/
```

## Database Schema

### Custom Tables
- **Prefix**: `wp_{project}_`
- **Example**: `wp_myproject_users`, `wp_myproject_orders`
- **Registration**: Use `register_activation_hook()`

### Meta Keys
- **Format**: `_project_prefix_field_name`
- **Example**: `_myproject_user_profile_complete`

## Security

### Input Validation
```php
function validate_user_input(string $input): string {
    return sanitize_text_field($input);
}
```

### Nonce Verification
```php
if (!wp_verify_nonce($_POST['nonce'], 'my_action')) {
    wp_die('Security check failed');
}
```

## Testing

### Unit Tests
- **Framework**: PHPUnit
- **Location**: `tests/`
- **Namespace**: `App\Tests\`

### Integration Tests
- **Framework**: WP Browser or Codeception
- **Location**: `tests/integration/`

## Anti-Patterns

### ❌ Don't use wp-content/
- Use `web/app/` instead of `wp-content/`
- All custom code in `mu-plugins/`, `plugins/`, or `themes/`

### ❌ Don't mix ACF UI with programmatic fields
- Remove all ACF field groups from UI
- Delete any field group with UI-created keys

### ❌ Don't use global variables in Blade templates
- Pass data explicitly through `$data` array
- Use `@php` directive sparingly

### ❌ Don't use WordPress core functions directly in mu-plugins
- Wrap core functions in custom utility classes
- Use dependency injection where possible

### ❌ Don't hardcode paths
- Use `ABSPATH`, `WP_CONTENT_DIR`, or `get_theme_file_path()`
- Avoid relative paths like `../assets/`

### ❌ Don't use deprecated PHP functions
- Replace `mysql_*` functions with `wpdb`
- Avoid `get_posts()` in favor of `WP_Query`

### ❌ Don't load assets in wrong hooks
- Use `wp_enqueue_scripts` for frontend
- Use `admin_enqueue_scripts` for admin

### ❌ Don't use inline styles/scripts
- All CSS/JS must be enqueued properly
- No `<style>` or `<script>` tags in templates

### ❌ Don't store secrets in codebase
- Use `.env` file for configuration
- Never commit API keys, passwords, tokens

### ❌ Don't ignore PHP 8.2 compatibility
- Avoid deprecated features
- Test all code with PHP 8.2

### ❌ Don't use `global $post` in controllers
- Pass post data explicitly as parameters
- Use proper dependency injection

### ❌ Don't create circular dependencies
- Avoid tight coupling between classes
- Use interfaces for loose coupling

### ❌ Don't bypass security checks
- Always verify nonce, capabilities, and permissions
- Never trust user input without validation

