-- URBANCARE BPL 013: owner-only payment status editor for existing invoices.
-- Run in URBANCARE-BPL Supabase SQL Editor after 002.
-- Does NOT edit invoices, amounts, dates, PDF attachments, or issue status.
begin;
alter table public.invoice_history enable row level security;
drop policy if exists "Owner changes invoice payment status" on public.invoice_history;
create policy "Owner changes invoice payment status" on public.invoice_history
 for update to authenticated
 using(owner_id=(select auth.uid()) and issue_status='sent')
 with check(owner_id=(select auth.uid()) and issue_status='sent');
-- Restrict the frontend to changing ONLY payment_status.
revoke update on public.invoice_history from anon, authenticated;
grant update(payment_status) on public.invoice_history to authenticated;
commit;
