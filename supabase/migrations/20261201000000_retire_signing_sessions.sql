-- Owner-authorized retirement of the original pipsprojects signing board.
-- Current Unified uses a different project. Retain all original records.
begin;
do $$begin
  if not exists(select 1 from public.settings where key='site_url' and value like 'https://pipsprojects.com/signing-sessions%') then
    raise exception 'Unexpected retirement target';
  end if;
end$$;
select cron.alter_job(jobid,active:=false) from cron.job where jobname in ('signing-mail-worker','signing-reminders');
create or replace function public.call_mail_worker() returns void language plpgsql security definer set search_path=public as $$begin return; end$$;
create or replace function public.enqueue_reminders() returns integer language plpgsql security definer set search_path=public as $$begin return 0; end$$;
revoke all privileges on all tables in schema public from public,anon,authenticated;
revoke all privileges on all sequences in schema public from public,anon,authenticated;
revoke all privileges on all functions in schema public from public,anon,authenticated;
insert into public.settings(key,value) values('retired_at','2026-12-01') on conflict(key) do update set value=excluded.value,updated_at=now();
insert into public.audit_log(actor,action,detail) values(null,'system.retired','{"reason":"Owner requested retirement; source and encrypted records preserved; legacy email schedules and public API access stopped."}'::jsonb);
commit;
