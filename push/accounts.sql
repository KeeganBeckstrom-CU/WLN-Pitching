-- Accounts list for Coach's View (Dec 2026)
-- Lets a coach see every email that signed up on their own team, and fix a player's name.
-- Run once in Supabase > SQL Editor. Safe to run more than once.
-- Uses the helpers from one_database.sql (is_coach, team_ok, team_of).

-- 1) emails + names for the coach's own team (emails live in auth.users, which the app can't read directly)
create or replace function public.team_accounts()
returns table (id uuid, email text, full_name text, role text, team text, created_at timestamptz, last_sign_in_at timestamptz)
language sql stable security definer set search_path = public as $$
  select u.id, u.email::text, p.full_name, p.role, p.team, u.created_at, u.last_sign_in_at
  from auth.users u
  join public.profiles p on p.id = u.id
  where public.is_coach() and public.team_ok(p.team)
  order by u.created_at desc
$$;
revoke all on function public.team_accounts() from public, anon;
grant execute on function public.team_accounts() to authenticated;

-- 2) a coach renames a player on their own team (only the name changes, never role or team)
create or replace function public.coach_set_name(uid uuid, new_name text)
returns void
language plpgsql security definer set search_path = public as $$
declare n text := left(regexp_replace(trim(coalesce(new_name, '')), '\s+', ' ', 'g'), 80);
begin
  if not public.is_coach() or not public.team_ok(public.team_of(uid)) then
    raise exception 'Only a coach on this team can change this name';
  end if;
  if n = '' then raise exception 'Name can''t be blank'; end if;
  update public.profiles set full_name = n where id = uid;
end $$;
revoke all on function public.coach_set_name(uuid, text) from public, anon;
grant execute on function public.coach_set_name(uuid, text) to authenticated;
