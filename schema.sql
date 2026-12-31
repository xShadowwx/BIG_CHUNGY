-- Run this in Supabase Dashboard → SQL Editor.
-- Add only the two email addresses that should be allowed to use this chat.
create table if not exists public.chat_members (
  email text primary key
);
alter table public.chat_members enable row level security;
drop policy if exists "Members can read member list" on public.chat_members;
create policy "Members can read member list" on public.chat_members for select to authenticated
using (lower(email) = lower((select auth.jwt()->>'email')));
grant select on public.chat_members to authenticated;

create table if not exists public.messages (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  email text not null,
  body text not null check (char_length(body) between 1 and 4000),
  created_at timestamptz not null default now()
);
alter table public.messages enable row level security;
drop policy if exists "Signed-in users can read messages" on public.messages;
drop policy if exists "Allowed members can read messages" on public.messages;
create policy "Allowed members can read messages" on public.messages for select to authenticated
using (exists (select 1 from public.chat_members m where lower(m.email) = lower((select auth.jwt()->>'email'))));
drop policy if exists "Users can send as themselves" on public.messages;
drop policy if exists "Allowed members can send messages" on public.messages;
create policy "Allowed members can send messages" on public.messages for insert to authenticated
with check (auth.uid() = user_id and exists (select 1 from public.chat_members m where lower(m.email) = lower((select auth.jwt()->>'email'))));
grant select, insert on public.messages to authenticated;
grant usage, select on sequence public.messages_id_seq to authenticated;

insert into storage.buckets (id, name, public, file_size_limit)
values ('chat-files', 'chat-files', false, 20971520)
on conflict (id) do update set public = false, file_size_limit = 20971520;
drop policy if exists "Members can view shared chat files" on storage.objects;
create policy "Members can view shared chat files" on storage.objects for select to authenticated
using (bucket_id = 'chat-files' and exists (select 1 from public.chat_members m where lower(m.email) = lower((select auth.jwt()->>'email'))));
drop policy if exists "Members can upload shared chat files" on storage.objects;
create policy "Members can upload shared chat files" on storage.objects for insert to authenticated
with check (bucket_id = 'chat-files' and exists (select 1 from public.chat_members m where lower(m.email) = lower((select auth.jwt()->>'email'))));

-- After running the SQL, add the two approved email addresses:
-- insert into public.chat_members (email) values ('your-email@example.com'), ('friend@example.com');
