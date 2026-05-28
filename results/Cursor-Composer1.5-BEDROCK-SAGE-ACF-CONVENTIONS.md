# Bedrock + Sage + ACF + PHP 8.2 — Conventions

## Bedrock layout (paths)

| Concept | Path |
|--------|------|
| Web root | `web/` |
| Former `wp-content` | **`web/app/`** — never `wp-content/` in repo |
| Plugins | `web/app/plugins/` |
| MU-plugins | `web/app/mu-plugins/` |
| Themes | `web/app/themes/` |
| Uploads | `web/app/uploads/` (often symlinked / env-specific) |
| WordPress core | `web/wp/` (vendor) |
| Composer | `composer.json` at project root |
| Env | `.env` at project root (not committed); `config/application.php`, `config/environments/` |

**Rule:** All paths in docs, CI, and mental model use `web/app/...`. `wp-content` exists only as the *configured* content directory name Bedrock maps to `app`.

---

## Where custom code lives

### `web/app/mu-plugins/` — use when

- Must load on every request (early bootstrap).
- Site-wide glue: ACF field registration, CPT/taxonomy registration shared across environments, custom REST, security tweaks.
- **Bedrock:** use the [mu-plugins autoloader pattern](https://roots.io/bedrock/docs/mu-plugins-autoloader/) so each MU-plugin can be a folder with `plugin-name.php` + PSR-4 or simple includes — avoid one giant `functions.php`-style file.

### `web/app/plugins/` — use when

- Optional / deploy-toggleable features.
- Code that might be reused across projects or disabled without breaking the site.
- Third-party Composer packages exposed as WP plugins.

### Sage theme (`web/app/themes/<slug>/`) — use when

- Presentation: Blade views, partials, Composers, `filters` on `the_content`, asset enqueue via Bud.
- Theme-specific helpers that belong next to templates.

**Heuristic:** *Data model & APIs* (fields, CPTs, blocks that define schema) → MU-plugin or namespaced plugin. *Rendering & front-end behavior tied to this theme* → Sage. If you might swap themes, keep schema out of the theme.

---

## ACF

- **Register fields in PHP only** — `acf_add_local_field_group()` (or `acf_add_local_fields` / field group arrays). **Do not** rely on ACF UI exports as the source of truth in production; UI can be used for exploration, then code is canonical.
- Typical location: dedicated class(es) under a MU-plugin, e.g. `web/app/mu-plugins/site-core/src/ACF/`, hooked on `acf/init`.
- Use **stable field keys** (`key` => `group_...`, `field_...`) and group keys; never change keys after data exists.
- **Naming:** group names and field names predictable: `prefix_component_field` to avoid collisions.
- **Location rules:** define in registration array; avoid “catch-all” location rules that bind the same group everywhere.
- **Options pages:** register with `acf_add_options_page()` in same bootstrap as field groups; fields reference those pages in location rules.

---

## Sage (Roots)

- **Templates:** Blade under `resources/views/` — `.blade.php`; use `@extends`, `@section`, `@include`, `<x-*>` components if your Sage version supports them.
- **Build:** `bud.config.js` (Bud) is the bundler; entry points and proxies live there.
- **Not used:** `@wordpress/scripts` — do not add it for Sage/Bud workflows; avoid duplicate tooling.
- **PHP:** Sage 10+ uses Acorn; follow theme’s `app/` structure (Composers, Providers, `filters.php`, `setup.php` per theme docs).
- **Assets:** Enqueue through Bud/build outputs; don’t manually pile unrelated webpack configs beside Bud without a reason.

---

## PHP 8.2 patterns (project-wide)

- **`declare(strict_types=1);`** at top of new PHP files in custom code.
- **Typed properties** on all DTOs, services, and ACF registration wrappers.
- **`readonly` classes** for immutable config/value objects (field group definitions built once, etc.).
- **`enum` (backed)** for finite sets: block names, layout slugs, option keys, non-dynamic statuses — not for arbitrary DB strings.
- **Constructor promotion** where it clarifies dependencies.
- **Union / intersection types** on return types and parameters; avoid untyped `array` without shape (use `array<string,mixed>` or dedicated types where practical).
- **`#[\Override]`** when overriding parent/interface methods — PHP 8.3+; adopt when the project minimum is bumped.
- **Avoid** dynamic properties on your own classes (deprecated behavior); use `readonly` or explicit properties.

---

## Anti-patterns (common mistakes)

| Mistake | Why it hurts |
|--------|----------------|
| Putting everything in `themes/.../functions.php` | Bedrock + Sage expect separation; untestable, hard to reuse, breaks on theme change. |
| Using `wp-content/` in paths or docs | Wrong for Bedrock; deploy scripts and teammates will misconfigure. |
| ACF field groups only in DB / UI | No reviewable code, env drift, no reliable CI; “works on my machine.” |
| Registering ACF fields on `init` with no priority discipline | Race with translations / other plugins; prefer documented hook (`acf/init`). |
| Duplicate field keys / renaming keys after launch | Corrupts or hides existing meta. |
| Mixing `@wordpress/scripts` with Bud | Two bundlers, conflicting outputs, confusing asset URLs. |
| Inline JS/CSS in Blade for non-trivial logic | Bypasses Bud cache-busting and dependency graph. |
| Untyped `get_field()` results assumed to be strings | Returns mixed shapes; document expected types per field and normalize at boundary. |
| `extract()` or variable vars from ACF arrays | Security and static-analysis blind spots. |
| Global state and singletons everywhere | Hard to test; prefer small services + DI where Acorn allows. |
| `error_reporting(0)` or `@` to hide issues | Hides PHP 8.2 deprecations; fix notices. |
| Putting CPTs only in theme | Theme switch = content type disappearance; register in MU-plugin/plugin. |
| **Composer in wrong place** | Custom packages: root `composer.json` for Bedrock; don’t fork `web/wp`. |
| Committing `.env` or secrets in Sage/Bud env files | Obvious but frequent. |
| Ignoring `composer.lock` in deploy | Non-reproducible PHP versions. |

---

## Quick checklist (PR / review)

- [ ] Paths use `web/app/` vocabulary.
- [ ] New ACF groups are PHP-registered with stable keys; no UI-only source of truth.
- [ ] Custom post types / taxonomies not theme-locked unless purely presentation-related.
- [ ] Sage changes use Blade + Bud; no stray Webpack/`@wordpress/scripts` unless project explicitly standardized otherwise.
- [ ] New PHP: `strict_types`, types on properties/params/returns, `readonly`/enums where they reduce bugs.
- [ ] No anti-patterns from table above without documented exception.
