Thinking...
Okay, let's tackle this query. The user wants a dense, actionable conventions file for a WordPress Bedrock project using Sage, ACF, and PHP 8.2. They specified a markdown format without any prose preamble, so I need to make sure it's concise and ready for use as a reference.

First, I need to recall the Bedrock structure. Bedrock uses web/app/ instead of wp-content. So the main directories are web/app/themes for themes, web/app/plugins, and web/app/mu-plugins. That's important for the project structure section.

Next, where to place custom code. The user wants to distinguish between mu-plugins, plugins, and theme. Typically, mu-plugins are for must-use plugins that are always active. So custom libraries or utilities that don't need activation. Regular plugins are for reusable, deactivateable code. The theme (Sage) would handle theme-specific stuff. Need to clarify that.

ACF field registration must be programmatic. So no UI, meaning all fields are defined in PHP, probably in the theme's functions.php or a custom plugin. Maybe using ACF's register_field_group function. Also, using JSON for field groups, which is the standard for programmatic ACF setups.

Sage theme specifics: Blade templates, bud.config.js, but not using @wordpress/scripts. So the build process is handled via bud.config.js, which is part of Roots' Bud. Need to mention the structure of the theme, like resources/views for Blade, app/ for PHP classes, and how assets are handled with Bud.

PHP 8.2 features: typed properties, readonly, enums. So in code examples, show classes with property types, maybe a readonly example, and an enum example for ACF field types or something.

Anti-patterns: Common mistakes. For example, using the wrong directory for plugins, relying on ACF UI, not using typed properties, or incorrect use of Bud configuration. Also, maybe putting too much logic in the theme's functions.php instead of proper plugins or classes.

Now, structure the markdown. Start with Project Structure, then Code Placement, ACF, Sage specifics, PHP 8.2 examples, then Anti-patterns. Keep each section dense with bullet points or code blocks. Avoid explanations, just the facts.

Check if all requirements are met: Bedrock paths, code placement, ACF programmatic, Sage setup without @wordpress/scripts, PHP 8.2 features, anti-patterns. Make sure there's no prose, just the sections as specified. Use code blocks for examples where needed.

Also, make sure the paths are correct. For example, mu-plugins would be in web/app/mu-plugins, and each has its own composer.json. The Sage theme would be in web/app/themes/your-theme.

For ACF, maybe show an example of a field group registered with acf_add_local_field_group, using arrays and PHP 8.2 features.

In PHP examples, use typed properties, maybe a readonly property, and an enum. For example, an enum for field types.

Anti-patterns: using UI for ACF, incorrect paths, not using typed properties, mixing logic in theme functions, not using Bud for assets, etc.

Need to ensure that bud.config.js is mentioned as the asset builder, not @wordpress/scripts. So maybe in the Sage section, mention that webpack is replaced by Bud, and how to extend it.

Also, note that Blade templates are in resources/views, and how to extend layouts.

Alright, putting it all together in markdown, sections with headers, bullet points, code examples where necessary. Keep it dense, no explanations, just the actionable info.
...done thinking.

```markdown
# Bedrock + Sage + ACF + PHP 8.2 Conventions

## Project Structure
```
web/
├── app/
│   ├── mu-plugins/      # Must-use plugins (no activation)
│   ├── plugins/         # Regular plugins (activate via admin)
│   ├── themes/          # Sage themes (e.g., `web/app/themes/sage`)
│   └── wp/            # WordPress core
└── index.php
```

## Code Placement
- **Theme-specific logic**: `web/app/themes/your-theme/`
- **Reusable plugins**: `web/app/plugins/` (use `composer.json` for autoloading)
- **Global utilities**: `web/app/mu-plugins/` (e.g., ACF helpers, custom post types)
- **Sage theme code**: `web/app/themes/your-theme/resources/`

## ACF Field Registration (Programmatic Only)
- **Fields**: Define in `web/app/mu-plugins/acf-fields/acf-fields.php`
```php
acf_add_local_field_group([
  'key' => 'group_test',
  'title' => 'Test Group',
  'fields' => [
    [
      'key' => 'field_test',
      'label' => 'Test Field',
      'name' => 'test',
      'type' => 'text',
    ],
  ],
  'location' => [
    [
      'param' => 'post_type',
      'operator' => '==',
      'value' => 'post',
    ],
  ],
]);
```
- **Field JSON**: Disable UI by setting `acf_disable_json()` and use `acf_set_field_json()`.

## Sage Theme Structure
```
resources/
├── views/               # Blade templates (.blade.php)
├── sass/                # Stylesheets
├── scripts/             # JavaScript
└── functions.php        # Theme setup
```
- **Build config**: `bud.config.js` (no `@wordpress/scripts`)
```js
const { Bud } = require('@roots/bud');

module.exports = async (app) => {
  await app
    .setPath({
      '@styles': 'resources/sass',
      '@scripts': 'resources/scripts',
      '@images': 'resources/images',
    })
    .entry('app', ['./resources/scripts/app.js', './resources/sass/app.scss'])
    .when(process.env.NODE_ENV === 'development', (app) =>
      app.devtool('source-map')
    );
};
```

## PHP 8.2 Patterns
- **Typed properties**:
```php
class Example {
  private string $name;
  private readonly int $id;

  public function __construct(string $name, int $id) {
    $this->name = $name;
    $this->id = $id;
  }
}
```
- **Enums**:
```php
enum PostStatus: string {
  case Draft = 'draft';
  case Published = 'publish';
}
```

## Anti-Patterns
- ✘ Placing theme logic in `wp-content/` (use `web/app/themes/`)
- ✘ Using ACF UI for field groups (must be programmatic)
- ✘ Ignoring PHP 8.2 types (e.g., untyped properties)
- ✘ Mixing JS build tools (`@wordpress/scripts`) with Bud
- ✘ Registering ACF fields in theme `functions.php` (use `mu-plugins/`)
- ✘ Storing large logic blocks in Sage `functions.php` (extract to `app/` classes)
- ✘ Hardcoding template paths (use Blade `@include` with named partials)
- ✘ Forgetting `bud` CLI for asset builds (`npx bud build` instead of `npm run prod`)
```

