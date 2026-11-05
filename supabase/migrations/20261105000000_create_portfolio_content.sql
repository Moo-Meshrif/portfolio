create table public.portfolio_profile (
  id boolean primary key default true check (id),
  is_published boolean not null default true,
  monogram text not null,
  name_en text not null,
  name_ar text not null,
  bio_en text not null,
  bio_ar text not null,
  profile_image_path text not null,
  cv_path text not null,
  email text not null,
  phone_display text not null,
  phone_url text not null,
  linkedin_url text not null,
  linkedin_handle text not null,
  github_url text not null
);

create table public.portfolio_stats (
  id bigint generated always as identity primary key,
  is_published boolean not null default true,
  display_order integer not null unique check (display_order >= 0),
  value_en text not null,
  value_ar text not null,
  label_en text not null,
  label_ar text not null
);

create table public.portfolio_projects (
  slug text primary key,
  is_published boolean not null default true,
  display_order integer not null unique check (display_order >= 0),
  name text not null,
  tag_en text not null,
  tag_ar text not null,
  description_en text not null,
  description_ar text not null,
  stack jsonb not null default '[]'::jsonb,
  stores jsonb not null default '[]'::jsonb,
  play_store_url text,
  app_store_url text,
  check (jsonb_typeof(stack) = 'array'),
  check (jsonb_typeof(stores) = 'array')
);

create table public.portfolio_project_images (
  id bigint generated always as identity primary key,
  project_slug text not null references public.portfolio_projects(slug) on delete cascade,
  is_published boolean not null default true,
  display_order integer not null check (display_order >= 0),
  storage_path text not null,
  unique (project_slug, display_order)
);

create table public.portfolio_packages (
  name text primary key,
  is_published boolean not null default true,
  display_order integer not null unique check (display_order >= 0),
  description_en text not null,
  description_ar text not null,
  meta_en text not null,
  meta_ar text not null
);

create table public.portfolio_career (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('job', 'education')),
  is_published boolean not null default true,
  display_order integer not null unique check (display_order >= 0),
  dates_en text not null,
  dates_ar text not null,
  title_en text not null,
  title_ar text not null,
  organization_en text not null,
  organization_ar text not null,
  location_en text,
  location_ar text,
  highlights_en jsonb not null default '[]'::jsonb,
  highlights_ar jsonb not null default '[]'::jsonb,
  languages_en text,
  languages_ar text,
  check (jsonb_typeof(highlights_en) = 'array'),
  check (jsonb_typeof(highlights_ar) = 'array'),
  check ((kind = 'job' and location_en is not null and location_ar is not null) or kind = 'education'),
  check ((kind = 'education' and languages_en is not null and languages_ar is not null) or kind = 'job')
);

create table public.portfolio_skill_groups (
  id bigint generated always as identity primary key,
  is_published boolean not null default true,
  display_order integer not null unique check (display_order >= 0),
  label_en text not null,
  label_ar text not null,
  items_en jsonb not null,
  items_ar jsonb not null,
  check (jsonb_typeof(items_en) = 'array'),
  check (jsonb_typeof(items_ar) = 'array')
);

alter table public.portfolio_profile enable row level security;
alter table public.portfolio_stats enable row level security;
alter table public.portfolio_projects enable row level security;
alter table public.portfolio_project_images enable row level security;
alter table public.portfolio_packages enable row level security;
alter table public.portfolio_career enable row level security;
alter table public.portfolio_skill_groups enable row level security;

create policy "Published portfolio profile is readable" on public.portfolio_profile for select using (is_published);
create policy "Published portfolio stats are readable" on public.portfolio_stats for select using (is_published);
create policy "Published portfolio projects are readable" on public.portfolio_projects for select using (is_published);
create policy "Published portfolio images are readable" on public.portfolio_project_images for select using (is_published);
create policy "Published portfolio packages are readable" on public.portfolio_packages for select using (is_published);
create policy "Published portfolio career is readable" on public.portfolio_career for select using (is_published);
create policy "Published portfolio skills are readable" on public.portfolio_skill_groups for select using (is_published);

insert into storage.buckets (id, name, public) values ('portfolio', 'portfolio', true)
on conflict (id) do update set public = excluded.public;

create policy "Portfolio assets are publicly readable" on storage.objects for select using (bucket_id = 'portfolio');
