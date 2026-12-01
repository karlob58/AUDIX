-- AUDIX starter schema for Supabase (not connected yet)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now()
);
create table if not exists public.playlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.playlist_tracks (
  id uuid primary key default gen_random_uuid(),
  playlist_id uuid not null references public.playlists(id) on delete cascade,
  track_title text not null,
  artist_name text,
  position integer not null default 0
);
alter table public.profiles enable row level security;
alter table public.playlists enable row level security;
alter table public.playlist_tracks enable row level security;
create policy "Users manage own profile" on public.profiles for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "Users manage own playlists" on public.playlists for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users manage tracks in own playlists" on public.playlist_tracks for all using (
 exists(select 1 from public.playlists p where p.id = playlist_id and p.user_id = auth.uid())
) with check (
 exists(select 1 from public.playlists p where p.id = playlist_id and p.user_id = auth.uid())
);
