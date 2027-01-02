-- Northern chat: keep every message, and let a player report one (January 2027).
-- Supabase > SQL Editor > New query > paste this whole file > Run. Safe to run more than once.
-- Run push/team_access.sql from the Cleary-PDP-s repo first. Cleary's chat is separate and is not touched.
-- It deletes nothing. It copies the Northern messages that are already saved, then every new one as it is sent.
begin;
create table if not exists public.chat_log (
  player uuid not null,          -- whose chat with the coaches
  coach boolean not null,        -- true: a coach wrote it
  name text not null default '',
  body text not null,
  at text not null,
  saved_at timestamptz not null default now(),
  primary key (player, coach, at, body)
);
create table if not exists public.chat_reports (
  id uuid primary key default gen_random_uuid(),
  player uuid not null references auth.users(id) on delete cascade,
  coach boolean not null, name text not null default '', body text not null, at text not null,
  why text not null default '', reported_at timestamptz not null default now(), done_at timestamptz,
  unique (player, coach, at, body)
);
-- nobody reads or writes these directly, only through the functions below
alter table public.chat_log enable row level security;
alter table public.chat_reports enable row level security;
revoke all on public.chat_log, public.chat_reports from anon, authenticated;

create or replace function public.chat_log_add(u uuid, list jsonb, co boolean) returns void language plpgsql security definer set search_path = public as $$
declare m jsonb; nm text;
begin
  if jsonb_typeof(list) is distinct from 'array' then return; end if;
  select coalesce(nullif(trim(full_name), ''), 'Player') into nm from profiles where id = u;
  for m in select * from jsonb_array_elements(list) loop
    continue when coalesce(m->>'t','') = '' or coalesce(m->>'at','') = '';
    insert into chat_log (player, coach, name, body, at) values (u, co, case when co then coalesce(nullif(m->>'by',''), 'Coach') else nm end, left(m->>'t', 2000), m->>'at') on conflict do nothing;
  end loop;
end $$;
create or replace function public.on_wln_chat() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if (select team from profiles where id = new.user_id) is distinct from 'wln' then return null; end if;
  if tg_op = 'INSERT' or new.settings->'msgs' is distinct from old.settings->'msgs' then perform chat_log_add(new.user_id, new.settings->'msgs', false); end if;
  if tg_op = 'INSERT' or new.coach_edits->'msgs' is distinct from old.coach_edits->'msgs' then perform chat_log_add(new.user_id, new.coach_edits->'msgs', true); end if;
  return null;
exception when others then raise warning 'chat log: %', sqlerrm; return null;    -- never blocks a save
end $$;
drop trigger if exists wln_chat_log on public.player_data;
create trigger wln_chat_log after insert or update on public.player_data for each row execute function public.on_wln_chat();
select public.chat_log_add(d.user_id, d.settings->'msgs', false), public.chat_log_add(d.user_id, d.coach_edits->'msgs', true)
  from public.player_data d join public.profiles p on p.id = d.user_id where p.team = 'wln';

-- a player reports a message in his own chat. The words come from the saved copy, so they can't be changed afterward.
create or replace function public.chat_report(msg_at text, by_coach boolean, reason text) returns void language plpgsql security definer set search_path = public as $$
begin
  insert into chat_reports (player, coach, name, body, at, why)
    select player, coach, name, body, at, left(trim(coalesce(reason, '')), 500) from chat_log where player = auth.uid() and coach = by_coach and at = msg_at
    on conflict (player, coach, at, body) do update set why = excluded.why, done_at = null;
  if not found then raise exception 'That message could not be found'; end if;
end $$;
-- Every message a player gets is from a coach, so a report goes to the main account only, not to the whole staff.
create or replace function public.chat_reports_open() returns table (id uuid, player text, who text, body text, at text, why text, reported_at timestamptz)
language sql stable security definer set search_path = public as $$
  select r.id, p.full_name, r.name, r.body, r.at, r.why, r.reported_at from chat_reports r left join profiles p on p.id = r.player
  where public.is_coach() and public.is_approved() and public.my_team() = 'all' and r.done_at is null order by r.reported_at $$;
create or replace function public.chat_report_done(rid uuid) returns void language plpgsql security definer set search_path = public as $$
begin
  if not (public.is_coach() and public.is_approved() and public.my_team() = 'all') then raise exception 'Only the main account can do that'; end if;
  update chat_reports set done_at = now() where id = rid;
end $$;
revoke all on function public.chat_log_add(uuid, jsonb, boolean), public.on_wln_chat(), public.chat_report(text, boolean, text), public.chat_reports_open(), public.chat_report_done(uuid) from public, anon, authenticated;
grant execute on function public.chat_report(text, boolean, text), public.chat_reports_open(), public.chat_report_done(uuid) to authenticated;
commit;
notify pgrst, 'reload schema';
select count(*) as messages_kept from public.chat_log;
