-- GGHHOF CMS additions: training programmes, consent-based student stories and donation bank details.
-- Run once in Supabase SQL Editor after the existing admin-access setup.
create table if not exists public.training_programs (
 id uuid primary key default gen_random_uuid(), title text not null, location text,
 participants_count integer not null default 0 check(participants_count>=0),
 start_date date, end_date date, description text, image_url text,
 is_published boolean not null default false, created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.student_success_stories (
 id uuid primary key default gen_random_uuid(), student_name text not null, skill_acquired text,
 story text not null, image_url text, publication_consent boolean not null default false,
 is_published boolean not null default false, created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 constraint student_story_publication_requires_consent check(not is_published or publication_consent)
);
create table if not exists public.donation_bank_details (
 id integer primary key check(id=1), bank_name text not null, account_name text not null,
 account_number text not null, currency text not null default 'NGN', swift_code text,
 branch text, instructions text, is_published boolean not null default false,
 updated_at timestamptz not null default now()
);
alter table public.training_programs enable row level security;
alter table public.student_success_stories enable row level security;
alter table public.donation_bank_details enable row level security;
grant select on public.training_programs,public.student_success_stories,public.donation_bank_details to anon,authenticated;
grant insert,update,delete on public.training_programs,public.student_success_stories,public.donation_bank_details to authenticated;
drop policy if exists "Public can read published training programmes" on public.training_programs;
create policy "Public can read published training programmes" on public.training_programs for select to anon,authenticated using(is_published=true);
drop policy if exists "Content managers manage training programmes" on public.training_programs;
create policy "Content managers manage training programmes" on public.training_programs for all to authenticated using(public.is_site_content_manager()) with check(public.is_site_content_manager());
drop policy if exists "Public can read consented published student stories" on public.student_success_stories;
create policy "Public can read consented published student stories" on public.student_success_stories for select to anon,authenticated using(is_published=true and publication_consent=true);
drop policy if exists "Content managers manage student stories" on public.student_success_stories;
create policy "Content managers manage student stories" on public.student_success_stories for all to authenticated using(public.is_site_content_manager()) with check(public.is_site_content_manager());
drop policy if exists "Public can read published donation bank details" on public.donation_bank_details;
create policy "Public can read published donation bank details" on public.donation_bank_details for select to anon,authenticated using(is_published=true);
drop policy if exists "Content managers manage donation bank details" on public.donation_bank_details;
create policy "Content managers manage donation bank details" on public.donation_bank_details for all to authenticated using(public.is_site_content_manager()) with check(public.is_site_content_manager());
