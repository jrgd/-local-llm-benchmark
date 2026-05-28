# Bedrock + Sage Conventions (Project Guide)

This document defines practical conventions for modern WordPress development with **Bedrock + Sage**.

## 1) Architecture Boundaries

- Keep **business logic out of Blade templates**.
- Blade files in `theme/resources/views/` are presentation-only:
  - render variables
  - simple conditionals for display state
  - no query building
  - no data transformation pipelines
- Put data preparation in:
  - `theme/app/View/Composers/` (view-scoped data)
  - `theme/app/Controllers/` (endpoint/controller orchestration)
  - service/domain classes in `theme/app/Services/` for reusable logic
- If logic is reused by Composer + REST/Controller, centralize in service methods (avoid reflection-based access when possible).

## 2) Bedrock Standards

- Environment configuration belongs in `.env` and Bedrock config files, not hardcoded in theme logic.
- Never commit secrets.
- Keep plugin/theme dependencies managed via Composer where possible.
- Separate infra/config concerns from application logic.

## 3) Sage Standards

- Use Acorn container and dependency injection for classes that have collaborators.
- Keep side effects isolated (HTTP calls, file operations, expensive DB queries).
- Prefer typed, small methods with single responsibility.
- Reusable computations should live in dedicated methods/services and be unit-testable.

## 4) Poet-Driven Registrations (CPTs, Taxonomies, Blocks)

Use `theme/config/poet.php` as the source of truth for registrations:

- `post` for CPT definitions
- `taxonomy` for taxonomies and links
- `block` for Blade-rendered blocks
- `block_category`, `block_pattern`, `block_pattern_category`, `palette`

Current project note:
- Taxonomy `sujet` is already defined and linked to `event`.

Conventions:
- Prefer programmatic registration in Poet over scattered `functions.php` hooks.
- Keep labels, REST flags, and supports explicit.
- Ensure `show_in_rest` is enabled when data is used by Gutenberg/headless/AJAX flows.
- Name slugs in stable, lowercase format; avoid renaming slugs after production launch.

## 5) Template and Data Flow Rules

- Composers should return fully prepared view models.
- Blade should consume view model fields directly.
- Any "effective", "computed", or "fallback" values must be computed in PHP layer before rendering.
- For dynamic append flows (infinite scroll/AJAX), ensure inserted markup goes through the same state transitions as initial render (class swap, filters, layout calls).

## 6) AJAX, REST Calls, and Custom Routing

- Prefer REST endpoints under clear namespaces (e.g., `uqam/v1/...`).
- Validate and sanitize all request params:
  - type validation
  - format validation (dates, enums, IDs)
  - bounds for pagination (`limit`, `offset`)
- Always return consistent response shapes for success/error.
- Keep permission callbacks explicit (public vs authenticated endpoints).
- For custom routing:
  - keep route registration centralized
  - avoid duplicated query logic across routes and composers
  - move shared data assembly into service layer

Client-side conventions:
- Apply server-provided computed values on inserted markup before layout engine calls.
- Re-apply active filters after insertion without mutating URL/history unintentionally.
- Guard against race conditions with loading flags and idempotent insert logic.

## 7) Caching Strategy

Use layered caching for expensive operations:

- **Object cache/transients** for expensive computed datasets.
- Cache keys must include relevant dimensions:
  - language/site
  - date range
  - taxonomy filters
  - pagination chunk
- Define explicit TTLs and invalidation hooks (post save, term update, options update).
- Cache rendered fragments only when input dimensions are stable and finite.
- Avoid caching per-user data globally unless key-scoped per user/session.

## 8) Database and Query Efficiency

- Avoid N+1 query patterns.
- Batch fetch metadata/terms when possible.
- Select only fields needed for the view/endpoint.
- Paginate large datasets; never load unbounded records in front-end endpoints.
- Reuse already-loaded data structures instead of repeating query work in loops.
- Profile slow endpoints/pages with query monitors and log hotspots.

## 9) Data Safety / Fallback Rules

For computed scores/dates (example pattern used in pertinence logic):

- If required inputs are missing or invalid, fallback to safe default source value.
- Clamp numeric values to allowed ranges.
- Normalize date formats before calculation.
- Non-computable windows (e.g., end <= start) must return safe fallback, not partial/undefined result.
- Apply same fallback logic in initial render and AJAX-rendered batches.

## 10) Front-End Integration Rules (Masonry/Packery/Infinite Scroll)

- Initial page load and AJAX-inserted content must follow equivalent lifecycle:
  1. insert nodes
  2. apply computed classes/attributes
  3. append to layout engine
  4. trigger layout
  5. re-apply active filters/state
- Never assume initial setup hooks will run for appended content.
- Keep reusable helpers for class-state application to avoid duplicate logic and drift.

## 11) Code Quality and Operations

- Run linting/syntax checks on changed files before merge.
- Keep commits focused and small.
- Add short inline comments only where behavior is non-obvious.
- Favor deterministic behavior over "best effort" silent failures.
- Log actionable errors in dev; avoid noisy logs in production.

## 12) Suggested Folder Responsibilities

- `theme/app/Fields/` -> ACF/field definitions
- `theme/app/View/Composers/` -> view data assembly
- `theme/app/Controllers/` -> REST/controller handlers
- `theme/app/Services/` -> reusable domain/data services
- `theme/resources/views/` -> Blade presentation
- `theme/resources/scripts/` -> client-side behavior (layout/filter/infinite-scroll)
- `theme/config/poet.php` -> programmatic registration config

## 13) PR/Review Checklist (Quick)

- Logic in Composer/Controller/Service, not Blade
- REST params validated and sanitized
- Shared logic de-duplicated
- AJAX inserted content behavior matches initial render
- Caching/invalidation considered for expensive paths
- Query count reasonable; no N+1 hotspots
- Fallbacks for missing/invalid data verified
- Lint/syntax checks pass

