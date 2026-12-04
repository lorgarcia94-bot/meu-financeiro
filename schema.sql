-- Execute no SQL Editor do Supabase, com RLS habilitado.
create table if not exists public.finance_data (
 user_id uuid primary key references auth.users(id) on delete cascade,
 payload jsonb not null default '{}'::jsonb,
 updated_at timestamptz not null default now()
);
alter table public.finance_data enable row level security;
revoke all on public.finance_data from anon;
grant select, insert, update on public.finance_data to authenticated;
drop policy if exists "owner read" on public.finance_data;
drop policy if exists "owner insert" on public.finance_data;
drop policy if exists "owner update" on public.finance_data;
create policy "owner read" on public.finance_data for select to authenticated using ((select auth.uid()) = user_id);
create policy "owner insert" on public.finance_data for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "owner update" on public.finance_data for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- V3.8: backup automático diário (mesmo conteúdo de backup.sql)
-- Execute uma única vez no SQL Editor do Supabase. Mantém a última cópia de cada dia, por 30 dias.
create table if not exists public.finance_backups (
 user_id uuid not null references auth.users(id) on delete cascade,
 backup_date date not null,
 payload jsonb not null,
 created_at timestamptz not null default now(),
 primary key (user_id, backup_date)
);
alter table public.finance_backups enable row level security;
revoke all on public.finance_backups from anon;
grant select, insert, update, delete on public.finance_backups to authenticated;
drop policy if exists "backup owner read" on public.finance_backups;
drop policy if exists "backup owner insert" on public.finance_backups;
drop policy if exists "backup owner update" on public.finance_backups;
drop policy if exists "backup owner delete" on public.finance_backups;
create policy "backup owner read" on public.finance_backups for select to authenticated using ((select auth.uid()) = user_id);
create policy "backup owner insert" on public.finance_backups for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "backup owner update" on public.finance_backups for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "backup owner delete" on public.finance_backups for delete to authenticated using ((select auth.uid()) = user_id);
