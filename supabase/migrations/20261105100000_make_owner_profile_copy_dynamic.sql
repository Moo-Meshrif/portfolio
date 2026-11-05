alter table public.portfolio_profile
  add column hero_accent_en text not null default '',
  add column hero_accent_ar text not null default '',
  add column hero_rest_en text not null default '',
  add column hero_rest_ar text not null default '',
  add column photo_alt_en text not null default '',
  add column photo_alt_ar text not null default '',
  add column footer_copyright_en text not null default '',
  add column footer_copyright_ar text not null default '';
