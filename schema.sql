-- Run this in Supabase Dashboard → SQL Editor.
create table if not exists public.messages (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  email text not null,
  body text not null check (char_length(body) between 1 and 4000),
  created_at timestamptz not null default now()
);
alter table public.messages enable row level security;
drop policy if exists "Signed-in users can read messages" on public.messages;
create policy "Signed-in users can read messages" on public.messages for select to authenticated using (true);
drop policy if exists "Users can send as themselves" on public.messages;
create policy "Users can send as themselves" on public.messages for insert to authenticated with check (auth.uid() = user_id);
grant select, insert on public.messages to authenticated;
grant usage, select on sequence public.messages_id_seq to authenticated;

-- Create a private bucket for shared files.
insert into storage.buckets (id, name, public, file_size_limit)
values ('chat-files', 'chat-files', false, 20971520)
on conflict (id) do update set public = false, file_size_limit = 20971520;

drop policy if exists "Members can view shared chat files" on storage.objects;
create policy "Members can view shared chat files" on storage.objects for select to authenticated using (bucket_id = 'chat-files');
drop policy if exists "Members can upload shared chat files" on storage.objects;
create policy "Members can upload shared chat files" on storage.objects for insert to authenticated with check (bucket_id = 'chat-files');
