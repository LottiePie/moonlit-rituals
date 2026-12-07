-- Run in Supabase SQL Editor. Enable Email OTP in Authentication > Providers.
-- Each authenticated user can only read and update their own save.
create table if not exists public.moonlit_saves (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.moonlit_saves enable row level security;
create policy "select own save" on public.moonlit_saves for select to authenticated using ((select auth.uid())=user_id);
create policy "insert own save" on public.moonlit_saves for insert to authenticated with check ((select auth.uid())=user_id);
create policy "update own save" on public.moonlit_saves for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create or replace function public.moonlit_update_time() returns trigger language plpgsql as $$ begin new.updated_at=now();return new;end $$;
create trigger moonlit_save_timestamp before update on public.moonlit_saves for each row execute function public.moonlit_update_time();
