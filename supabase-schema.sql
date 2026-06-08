-- Run this in your Supabase project: SQL Editor -> New query -> paste -> Run

create table if not exists accounts (
  id uuid primary key default gen_random_uuid(),
  platform text not null,                 -- 'linkedin' | 'x' | 'facebook'
  display_name text,
  access_token text not null,
  refresh_token text,
  expires_at timestamptz,
  account_urn text,                       -- e.g. urn:li:person:xxxx  /  page id
  created_at timestamptz default now()
);

create table if not exists scheduled_posts (
  id uuid primary key default gen_random_uuid(),
  account_id uuid references accounts(id) on delete cascade,
  content text not null,
  media_urls text[],
  scheduled_at timestamptz not null,
  status text not null default 'scheduled', -- scheduled | published | failed | cancelled
  platform_post_id text,
  error text,
  created_at timestamptz default now()
);

create index if not exists idx_scheduled_due
  on scheduled_posts (status, scheduled_at);

-- ---- Storage bucket for auto-generated design cards ----
-- Run this too (Storage bucket must be PUBLIC so LinkedIn can fetch the image).
insert into storage.buckets (id, name, public)
values ('post-cards', 'post-cards', true)
on conflict (id) do nothing;

-- allow the service role to upload (service key bypasses RLS, but this is explicit)
-- Public read is enabled by the bucket being public.
