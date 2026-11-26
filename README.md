# Dynamic Portfolio

A bilingual (English / Arabic) portfolio website built with [Jaspr](https://docs.jaspr.site), a Dart web framework. You edit all of its content in [Supabase](https://supabase.com), so you never need to touch the code or redeploy to change what visitors see.

- English is at `/`, Arabic at `/ar/` (right-to-left).
- Pages are plain static HTML that you can host anywhere, for example GitHub Pages.
- Content changes in Supabase appear on the next page load.

---

## Setup in 6 steps

### Step 1: Install the tools

Install the [Dart SDK](https://dart.dev/get-dart) (3.10 or newer), then run:

```sh
dart pub global activate jaspr_cli
dart pub get
```

### Step 2: Create a Supabase project

1. Create a free project at [supabase.com/dashboard](https://supabase.com/dashboard).
2. Open **SQL Editor** and run these files from `supabase/migrations/`, one by one, in this order:
   1. `20261105000000_create_portfolio_content.sql`
   2. `20261105100000_make_owner_profile_copy_dynamic.sql`
   3. `20261105110000_remove_storage_object_listing_policy.sql`

This creates the tables and a public Storage bucket named `portfolio`.

### Step 3: Add your content

1. Open `supabase/seed.sql` and replace the example details with your own.
2. Run it in **SQL Editor**.

You can edit any row later in **Table Editor**. See [Content tables](#content-tables).

### Step 4: Upload your files

Open **Storage → portfolio** and upload:

| File | Upload to |
| --- | --- |
| Your photo (square JPG) | `profile/me.jpg` |
| Your CV (PDF) | `documents/cv.pdf` |
| Project screenshots | `projects/<project-slug>/01.jpg`, `02.jpg`, `03.jpg` |
| Link-preview image (2400×1260 PNG) | `meta/og.png` (see [Step 6](#step-6-create-the-link-preview-image)) |

The paths must match the paths in your database rows (`profile_image_path`, `cv_path`, `storage_path`).

### Step 5: Run the site

1. In Supabase, open **Project Settings → API** and copy the **Project URL** and the **publishable (anon) key**.
2. Run:

```sh
jaspr serve \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-publishable-key
```

3. Open <http://localhost:8080> (English) and <http://localhost:8080/ar/> (Arabic).

> Never use the `service_role` key. The key ends up in the public site.

### Step 6: Create the link-preview image

This is the image shown when someone shares your link. It's a screenshot of your site's hero section.

1. Build the site and serve the static files:

   ```sh
   jaspr build --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_ANON_KEY=…
   cd build/jaspr && python3 -m http.server 8090
   ```

2. In a second terminal, take the screenshot. On macOS:

   ```sh
   "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new \
     --window-size=1200,630 --force-device-scale-factor=2 --hide-scrollbars \
     --virtual-time-budget=8000 --screenshot=og.png http://localhost:8090/
   ```

3. Upload `og.png` to `portfolio/meta/og.png`.

---

## Publish on GitHub Pages

1. Push the repository to GitHub.
2. Go to **Settings → Pages** and set **Source** to **GitHub Actions**.
3. Go to **Settings → Secrets and variables → Actions** and add:

   | Secret | Value |
   | --- | --- |
   | `SUPABASE_URL` | `https://your-project.supabase.co` |
   | `SUPABASE_ANON_KEY` | Your publishable key |
   | `SITE_URL` | `https://<user>.github.io/<repo>/` (keep the trailing `/`) |

4. Push to `main`. The site deploys automatically.

**Other hosts** (Netlify, Vercel, Cloudflare Pages, and so on): run `jaspr build` with the same three values passed as `--dart-define` flags, then publish the `build/jaspr/` folder. If the site lives under a sub-path, also pass `--dart-define=BASE_HREF=/sub-path/`.

---

## Content tables

Every text field has an English (`_en`) and an Arabic (`_ar`) column, and both must be filled in. Set `is_published` to `false` to hide a row. Lists are sorted by `display_order`.

| Table | What it holds |
| --- | --- |
| `portfolio_profile` | One row: name, monogram, hero headline (`hero_accent` + `hero_rest`), bio, photo, CV, email, phone, LinkedIn, footer text |
| `portfolio_stats` | Short figures under the hero, for example `10+` / `Live apps` (4 rows look best) |
| `portfolio_projects` | Projects: `slug`, name, tag, description, `stack` (JSON list), `stores` (`"google_play"`, `"app_store"`), store links |
| `portfolio_project_images` | Screenshots: `project_slug`, `display_order`, `storage_path` |
| `portfolio_packages` | pub.dev packages: package `name`, description, short tagline (`meta`) |
| `portfolio_career` | Jobs and education: `kind` (`job` or `education`), dates, title, organization, `highlights` (JSON list) |
| `portfolio_skill_groups` | Skill groups: `label` and `items` (JSON list) |

Tips:
- Keep the bio around 200 characters so the hero and the preview image look balanced.
- Upload a screenshot before you add its `portfolio_project_images` row.
- `github_url` is required, but the site doesn't display it yet.

---

## Customize the design

| What | File |
| --- | --- |
| Button labels, section titles, site title | `lib/l10n/strings.dart` |
| Colors and fonts | `lib/theme/tokens.dart` |
| Section order and layout | `lib/pages/home_page.dart` |
| Favicon | `web/favicon.ico` |

Run `dart analyze` after editing code.

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "SUPABASE_URL and SUPABASE_ANON_KEY must be provided" | Add both `--dart-define` values, or both GitHub secrets. |
| The page stays on "loading" or shows an error | Check the URL and key, make sure all migrations ran, and make sure `portfolio_profile` has a published row. |
| An item is missing | Its `is_published` is `false`, or its `_en` or `_ar` text is empty. |
| A broken image or CV link | The Storage path doesn't exactly match the database (paths are case-sensitive). |
| The shared link shows no image | Upload `meta/og.png`, then refresh the preview with the [Facebook Sharing Debugger](https://developers.facebook.com/tools/debug/). |
| Headless Chrome hangs during Step 6 | Use the static build (`build/jaspr` + `http.server`), not `jaspr serve`. |
