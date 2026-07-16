-- ============================================================
-- Recipe App Schema
-- Run this in the Supabase SQL Editor (Project > SQL Editor > New query)
-- ============================================================

-- Make sure the uuid generator is available
create extension if not exists "pgcrypto";

create table if not exists public.recipes (
    id uuid primary key default gen_random_uuid(),

    -- NULL user_id = an "official" seed recipe available to everyone
    -- non-null user_id = a personal recipe owned by that user
    user_id uuid references auth.users(id) on delete cascade,

    title text not null,
    description text,
    cuisine text,
    category text,               -- e.g. breakfast, lunch, dinner, dessert, snack
    prep_time_minutes int,
    cook_time_minutes int,
    servings int,
    ingredients jsonb not null default '[]'::jsonb,   -- list of strings
    instructions jsonb not null default '[]'::jsonb,  -- list of strings (ordered steps)
    tags text[] default '{}',
    image_url text,

    -- if true, ANY logged-in or anonymous visitor can see this recipe.
    -- if false, only the owner can see it (a private personal recipe).
    is_public boolean not null default false,

    created_at timestamptz not null default now()
);

create index if not exists recipes_user_id_idx on public.recipes (user_id);
create index if not exists recipes_category_idx on public.recipes (category);
create index if not exists recipes_cuisine_idx on public.recipes (cuisine);

-- ============================================================
-- Row Level Security — this is what makes the app "multi-user proof".
-- Even if the frontend has a bug, Postgres itself will refuse to let
-- user A read/edit/delete user B's private rows.
-- ============================================================

alter table public.recipes enable row level security;

-- 1) Everyone (including anonymous visitors) can read public recipes
--    and the official seed recipes (user_id is null).
drop policy if exists "public recipes are viewable by everyone" on public.recipes;
create policy "public recipes are viewable by everyone"
on public.recipes for select
using (is_public = true or user_id is null);

-- 2) A logged-in user can always see their OWN recipes, public or not.
drop policy if exists "users can view their own recipes" on public.recipes;
create policy "users can view their own recipes"
on public.recipes for select
using (auth.uid() = user_id);

-- 3) A logged-in user can only insert rows attributed to themselves.
drop policy if exists "users can insert their own recipes" on public.recipes;
create policy "users can insert their own recipes"
on public.recipes for insert
with check (auth.uid() = user_id);

-- 4) A logged-in user can only update their own rows.
drop policy if exists "users can update their own recipes" on public.recipes;
create policy "users can update their own recipes"
on public.recipes for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- 5) A logged-in user can only delete their own rows.
drop policy if exists "users can delete their own recipes" on public.recipes;
create policy "users can delete their own recipes"
on public.recipes for delete
using (auth.uid() = user_id);

-- ============================================================
-- Notes:
-- * In Supabase Auth settings, email/password sign-up is enabled by default.
--   For quick local testing you can turn OFF "Confirm email" under
--   Authentication > Providers > Email, otherwise users must click a
--   confirmation link before they can log in.
-- * Use the "anon" public API key in your Streamlit app, never the
--   service_role key — RLS is what keeps things safe with the anon key.
-- ============================================================
