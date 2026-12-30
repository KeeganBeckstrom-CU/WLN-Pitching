-- Erase every birthday already saved for WLN players (Dec 2026). The app no longer asks for them.
-- Run in Supabase > SQL Editor > New query > paste > Run. Safe to run more than once.
-- Only touches team 'wln'. Cleary shares this database and is left alone.
-- This is permanent: the birthdays can't be brought back from the app afterward.

begin;

-- 1) each player's saved app data
update public.player_data d
set settings = d.settings - 'bday'
from public.profiles p
where p.id = d.user_id and p.team = 'wln' and d.settings ? 'bday';

-- 2) a birthday a coach typed in while editing a player's page
update public.player_data d
set coach_edits = d.coach_edits #- '{patch,set,bday}'
from public.profiles p
where p.id = d.user_id and p.team = 'wln' and d.coach_edits #> '{patch,set}' ? 'bday';

-- 3) the sign-up answers kept on each player's sign-in account
update auth.users u
set raw_user_meta_data = u.raw_user_meta_data - 'bday'
from public.profiles p
where p.id = u.id and p.team = 'wln' and u.raw_user_meta_data ? 'bday';

commit;

-- Check: all three numbers should be 0
select
  (select count(*) from public.player_data d join public.profiles p on p.id = d.user_id where p.team = 'wln' and d.settings ? 'bday') as birthdays_in_app_data,
  (select count(*) from public.player_data d join public.profiles p on p.id = d.user_id where p.team = 'wln' and d.coach_edits #> '{patch,set}' ? 'bday') as birthdays_in_coach_edits,
  (select count(*) from auth.users u join public.profiles p on p.id = u.id where p.team = 'wln' and u.raw_user_meta_data ? 'bday') as birthdays_in_accounts;
