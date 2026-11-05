# Dynamic portfolio

Static portfolio built with [Jaspr](https://docs.jaspr.site) (Dart). Static HTML/CSS output in English and Arabic (RTL), with a tiny inline script for locale redirect.

Requires Dart ≥ 3.10 and `jaspr_cli` (`dart pub global activate jaspr_cli`).

## Run & build

```sh
dart pub get
```

Use the Supabase-aware commands in [Configure local development](#configure-local-development) to serve or build the site.

Deploying under a sub-path (project GitHub Pages site):
`jaspr build --dart-define=BASE_HREF=/repo-name/`. The workflow in `.github/workflows/deploy.yml` does this automatically on push to `main`
(enable Settings → Pages → Source: GitHub Actions).

## Localization

- English lives at `/`, Arabic at `/ar/`. Locales are defined in `lib/l10n/app_locale.dart`; UI copy in `lib/l10n/strings.dart`.
- First-time visitors with an Arabic device are redirected to `/ar/`; afterwards the saved choice from the header switcher is used.
- Pages emit `hreflang` alternates, a canonical URL and locale-specific Open Graph tags.
- To add a string, add it to `Strings` and provide both the `en` and `ar` values.

## Dynamic content with Supabase

The live portfolio reads all portfolio content and portfolio assets from Supabase when a visitor opens the site. The site does not contain a static data fallback.

The migration in `supabase/migrations/` defines a public `portfolio` Storage bucket and the required data tables. `supabase/seed.sql` initializes an empty project with the current portfolio data.

### Configure local development

1. In the Supabase dashboard, open **Settings → API** and copy the project's publishable key. Do not use a service-role key.
2. Run the site with the URL and publishable key:

```sh
dart pub get
dart pub global activate jaspr_cli
jaspr serve \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-publishable-key
```

Open `/` and `/ar/`; both pages should load the same records with their respective translations.

### Configure GitHub Pages

1. Open the repository’s **Settings → Secrets and variables → Actions**.
2. Add `SUPABASE_URL` with your Supabase project URL.
3. Add `SUPABASE_ANON_KEY` with the Supabase publishable key.
4. Add `SITE_URL` with the public site URL, including its trailing slash.
5. Push to `main` or run the **Deploy to GitHub Pages** workflow manually.

The key is intentionally public and is embedded in the browser build. Never set `SUPABASE_ANON_KEY` to a service-role key.

### Manage content

Use the Supabase dashboard’s **Table Editor** to edit these tables:

- `portfolio_profile` — one published owner profile, hero copy, footer copyright, contact record, CV, and profile image.
- `portfolio_stats` — summary figures, ordered by `display_order`.
- `portfolio_projects` and `portfolio_project_images` — project details, store links, and screenshot paths.
- `portfolio_packages`, `portfolio_career`, and `portfolio_skill_groups` — the remaining sections.

Keep `is_published` enabled for rows that should appear publicly. Every edited record needs both `_en` and `_ar` values. Changes become visible on the next page load; no repository change or redeploy is needed.

### Upload or replace assets

Use **Storage → portfolio** in the Supabase dashboard. Keep these paths aligned with the database rows:

- `profile/me.jpg`
- `documents/cv.pdf` (or any filename referenced by `portfolio_profile.cv_path`)
- `projects/<slug>/01.jpg` through `03.jpg`

To add a screenshot, upload it first, then add or update its matching `portfolio_project_images` row with the same `storage_path` and a unique `display_order` for that project. Removing an image row shows the card placeholder; deleting an object without updating its row produces a broken image.

### Initialize another Supabase project

1. Apply every SQL file in `supabase/migrations/` in filename order.
2. Run `supabase/seed.sql` after all migrations finish.
3. Upload the assets using the paths above.
4. Add the new project URL and publishable key to the local command or GitHub Actions secrets.

Build manually with:

```sh
jaspr build \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-anon-key \
  --dart-define=SITE_URL=https://your-site.example/
```

`web/images/og.png` and `web/favicon.ico` are still static site metadata assets; replace them in the repository when needed.
