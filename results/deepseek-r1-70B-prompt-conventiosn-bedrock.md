➜  ~ ollama run deepseek-r1:70b
>>> You are helping document a WordPress Bedrock project for a freelance developer.
... Generate a dense, actionable conventions file for a Bedrock + Sage + ACF + PHP 8.2 project.
...
... Requirements:
... - Bedrock project structure with correct paths (web/app/, not wp-content/)
... - Where to place custom code (mu-plugins vs plugins vs theme)
... - ACF field registration: programmatic only, no UI
... - Sage theme: Blade templates, bud.config.js, @wordpress/scripts not used
... - PHP 8.2 patterns: typed properties, readonly, enums where appropriate
... - Anti-patterns section: list of common mistakes models make on this stack
...
... Format: markdown, dense, no prose preamble, ready to use as a reference file. i will copy paste your answer into a md file manually.
Thinking...
Okay, so I need to help document a WordPress Bedrock project for a freelance developer. The project uses Bedrock, Sage, ACF, and PHP 8.2. The user wants a dense, actionable conventions file in markdown format. Let me break this down.

First, I should start by understanding what Bedrock is. Bedrock is a WordPress boilerplate that provides a structured way to set up WordPress installations. It uses Composer for dependency management and has a specific directory structure. The web directory is where the public files are, and the app directory holds the WordPress core, plugins, and
themes. So the structure is important here.

Next, Sage is a WordPress starter theme that uses Blade templating. It also comes with Bud, which is a build tool. The user mentioned not using @wordpress/scripts, so I need to ensure that the configuration for Bud is set up correctly without relying on those scripts.

ACF is Advanced Custom Fields, and the user specified that all field registrations must be done programmatically, not through the UI. That means using PHP code in the theme or plugins to register ACF fields.

Now, considering PHP 8.2 features, I should include typed properties, readonly properties, and enums where appropriate. This will make the code more robust and type-safe.

The user also wants sections on where to place custom code. In Bedrock, custom code can go into mu-plugins, plugins, or the theme. I should outline the best practices for each location. For example, mu-plugins are good for site-wide customizations, while themes should handle presentation logic.

I need to structure the markdown file with clear sections: Project Structure, Custom Code Placement, ACF Field Registration, Sage Theme Configuration, PHP 8.2 Patterns, and Anti-patterns. Each section should be concise but informative.

For the anti-patterns, I should list common mistakes developers make on this stack. Things like not using Composer for plugins, placing code in the wrong directory, or not leveraging PHP 8.2 features.

I should ensure that the paths are correct. Bedrock uses web/app/, not wp-content/, so I need to reflect that in the structure. The WordPress core is in web/app/wordpress, and the themes are in web/app/themes.

In the Sage theme section, I'll mention using Blade templates and how to configure bud.config.js. Since @wordpress/scripts aren't used, I should note that any necessary WordPress packages need to be included manually.

For ACF, I'll provide a code example showing how to register fields programmatically, placing it in the theme or a custom plugin. This emphasizes that the UI isn't used for registrations.

In the PHP 8.2 section, I'll include examples of typed properties, readonly properties, and enums. This helps developers understand how to implement these features in their code.

Finally, the anti-patterns section will help developers avoid common pitfalls. I'll list issues like not using Composer, incorrect code placement, ignoring security best practices, and not using modern PHP features.

I should make sure the markdown is clean, using headers and bullet points for readability. Each section should be brief but cover all necessary points without unnecessary fluff.

Putting it all together, I'll start with the project structure, move to code placement, then ACF, Sage, PHP features, and wrap up with anti-patterns. This logical flow should make the document easy to follow as a reference.

I think I've covered all the user's requirements. Now, I'll format it into a markdown file as specified, ensuring it's ready for the user to copy-paste into their project documentation.
...done thinking.

```markdown
# WordPress Bedrock + Sage + ACF + PHP 8.2 Project Conventions

## Project Structure (Bedrock)

```
.
├── web/
│   ├── app/
│   │   ├── wordpress/          # WordPress core
│   │   ├── themes/             # Themes directory
│   │   │   └── your-theme/    # Sage theme
│   │   ├── plugins/            # Must-use plugins
│   │   └── mu-plugins/        # Custom mu-plugins
├── composer.json               # Project dependencies
└── config/                     # Bedrock configuration
```

## Custom Code Placement

### 1. Must-Use Plugins (`web/app/mu-plugins/`)
- Site-wide functionality
- Custom post types
- Taxonomies
- Action/filters that affect entire application

### 2. Plugins (`web/app/plugins/`)
- Third-party plugins
- Custom plugins that should be activated/deactivated
- Functionality that needs to be optional

### 3. Theme (`web/app/themes/your-theme/`)
- Presentation logic
- Template files
- Asset compilation
- Theme-specific functionality
- ACF field definitions

## ACF Field Registration

### Location
- Register fields in `your-theme/resources/acf.php`
- Use programmatic registration only - no UI

### Example
```php
<?php
// your-theme/resources/acf.php
use ACF;

acf_add_local_field_group([
    'key' => 'group_1',
    'title' => 'Example Fields',
    'fields' => [
        [
            'key' => 'field_1',
            'label' => 'Text Field',
            'name' => 'text_field',
            'type' => 'text'
        ]
    ],
    'location' => [
        [
            [
                'param' => 'post_type',
                'operator' => '==',
                'value' => 'post'
            ]
        ]
    ]
]);
```

## Sage Theme Configuration

### 1. Blade Templates
- Use Blade syntax for template files
- Place templates in `your-theme/resources/views/`
- Use `@extends` and `@section` directives

### 2. Bud Configuration (`bud.config.js`)
```javascript
// your-theme/bud.config.js
export default async (bud) => {
  bud
    .entry({
      main: ['./resources/styles/main.css', './resources/scripts/main.js'],
    })
    // Add any additional configurations
};
```

### 3. Asset Compilation
- Use Bud for asset processing
- No WordPress scripts package (@wordpress/scripts) usage

## PHP 8.2 Patterns

### 1. Typed Properties
```php
// Example class property with type
class Example {
    public array $items = [];
}
```

### 2. Readonly Properties
```php
// Readonly property example
class Example {
    public readonly string $name;

    public function __construct(string $name) {
        $this->name = $name;
    }
}
```

### 3. Enums
```php
// Enum example
enum Status {
    case DRAFT;
    case PUBLISHED;
    case PRIVATE;
}
```

## Anti-patterns

1. **Not using Composer**
   - Avoid direct plugin uploads
   - Use Composer for all dependencies

2. **Overloading mu-plugins**
   - Keep mu-plugins focused on global functionality
   - Heavy logic belongs in plugins or theme

3. **Mixing concerns in theme**
   - Keep theme focused on presentation
   - Business logic belongs in plugins

4. **Using ACF UI for field registration**
   - All fields must be registered programmatically

5. **Ignoring PHP 8.2 features**
   - Use typed properties, readonly, and enums where appropriate

6. **Not namespacing code**
   - Namespace all custom classes
   - Use autoload for class loading

7. **Hardcoding values**
   - Use WordPress constants or environment variables

8. **Not using proper security practices**
   - Always sanitize/escape outputs
   - Validate user inputs

9. **Overloading functions.php**
   - Keep functions.php clean
   - Move logic to appropriate files

10. **Not using Bedrock's configuration**
    - Use `config/application.php` for environment settings
    - Avoid direct wp-config modifications
```
