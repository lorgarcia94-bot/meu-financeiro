-- Backup automático diário do Meu Financeiro (V3.8).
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
