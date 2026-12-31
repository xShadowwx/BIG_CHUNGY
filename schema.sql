-- BIG_CHUNGY username-only setup
-- Run this in Supabase SQL Editor AFTER the website files are updated.
-- Replace the two example usernames below with the usernames you and your friend want.

create table if not exists public.allowed_usernames (
  username text primary key check (username = lower(username) and username ~ '^[a-z0-9_]{3,20}$')
);
alter table public.allowed_usernames enable row level security;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique check (username = lower(username) and username ~ '^[a-z0-9_]{3,20}$'),
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;

create or replace function public.create_chat_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare chosen_username text;
begin
  chosen_username := lower(coalesce(new.raw_user_meta_data->>'username', ''));
  if not exists (select 1 from public.allowed_usernames a where a.username = chosen_username) then
    raise exception 'That username has not been approved for BIG_CHUNGY.';
  end if;
  insert into public.profiles (id, username) values (new.id, chosen_username);
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_big_chungy on auth.users;
create trigger on_auth_user_created_big_chungy
after insert on auth.users
for each row execute function public.create_chat_profile();

drop policy if exists "Users can read their own profile" on public.profiles;
drop policy if exists "Chat members can read profiles" on public.profiles;
create policy "Chat members can read profiles" on public.profiles
for select to authenticated
using (true);
grant select on public.profiles to authenticated;

create table if not exists public.messages (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 4000),
  created_at timestamptz not null default now()
);
-- The earlier email-based version had a required email column.
-- Usernames are now shown in the app, so email is no longer required on messages.
alter table public.messages alter column email drop not null;
alter table public.messages enable row level security;
drop policy if exists "Signed-in users can read messages" on public.messages;
drop policy if exists "Allowed members can read messages" on public.messages;
drop policy if exists "Username members can read messages" on public.messages;
create policy "Username members can read messages" on public.messages
for select to authenticated
using (exists (select 1 from public.profiles p where p.id = (select auth.uid())));
drop policy if exists "Users can send as themselves" on public.messages;
drop policy if exists "Allowed members can send messages" on public.messages;
drop policy if exists "Username members can send messages" on public.messages;
create policy "Username members can send messages" on public.messages
for insert to authenticated
with check (user_id = (select auth.uid()) and exists (select 1 from public.profiles p where p.id = (select auth.uid())));
grant select, insert on public.messages to authenticated;
grant usage, select on sequence public.messages_id_seq to authenticated;

insert into storage.buckets (id, name, public, file_size_limit)
values ('chat-files', 'chat-files', false, 20971520)
on conflict (id) do update set public = false, file_size_limit = 20971520;
drop policy if exists "Members can view shared chat files" on storage.objects;
drop policy if exists "Members can upload shared chat files" on storage.objects;
drop policy if exists "Username members can view shared chat files" on storage.objects;
drop policy if exists "Username members can upload shared chat files" on storage.objects;
create policy "Username members can view shared chat files" on storage.objects
for select to authenticated
using (bucket_id = 'chat-files' and exists (select 1 from public.profiles p where p.id = (select auth.uid())));
create policy "Username members can upload shared chat files" on storage.objects
for insert to authenticated
with check (bucket_id = 'chat-files' and exists (select 1 from public.profiles p where p.id = (select auth.uid())));

-- Add your two approved usernames here, in lowercase:
insert into public.allowed_usernames (username)
values ('xerzn'), ('big_chungy')
on conflict (username) do nothing;
