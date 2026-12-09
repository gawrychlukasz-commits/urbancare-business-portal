-- URBANCARE BPL 014 — owner-only expense register
-- Run in the URBANCARE-BPL Supabase SQL Editor.
-- Records expenses as entered. GST and deductibility are not calculated.
begin;
create table if not exists public.expenses (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id),
 expense_date date not null,
 supplier text not null check (char_length(btrim(supplier)) between 1 and 180),
 category text not null check (category in ('Cleaning products','Equipment & tools','Consumables','Vehicle & fuel','Travel & parking','Insurance','Marketing','Software & subscriptions','Contractors','Office & administration','Other')),
 description text,
 amount_aud numeric(12,2) not null check (amount_aud >= 0),
 receipt_reference text,
 notes text,
 created_at timestamptz not null default now()
);
create index if not exists expenses_owner_date_idx on public.expenses (owner_id,expense_date desc);
alter table public.expenses enable row level security;
drop policy if exists "Owner can select expenses" on public.expenses;
drop policy if exists "Owner can insert expenses" on public.expenses;
drop policy if exists "Owner can update expenses" on public.expenses;
drop policy if exists "Owner can delete expenses" on public.expenses;
create policy "Owner can select expenses" on public.expenses for select to authenticated using (owner_id=(select auth.uid()));
create policy "Owner can insert expenses" on public.expenses for insert to authenticated with check (owner_id=(select auth.uid()));
create policy "Owner can update expenses" on public.expenses for update to authenticated using (owner_id=(select auth.uid())) with check (owner_id=(select auth.uid()));
create policy "Owner can delete expenses" on public.expenses for delete to authenticated using (owner_id=(select auth.uid()));
grant select,insert,update,delete on public.expenses to authenticated;
revoke all on public.expenses from anon;
commit;
