-- URBANCARE Bills: private receipt attachments
-- Run AFTER database/014_expenses_register.sql in URBANCARE-BPL Supabase SQL Editor.
-- Receipts are stored privately in Supabase Storage. Owner-only access applies.
begin;
alter table public.expenses add column if not exists receipt_path text;
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('expense-receipts','expense-receipts',false,10485760,
 array['image/jpeg','image/png','image/webp','image/heic','image/heif','application/pdf'])
on conflict (id) do update set public=false,file_size_limit=10485760,
 allowed_mime_types=excluded.allowed_mime_types;
drop policy if exists "Expense receipts owner read" on storage.objects;
drop policy if exists "Expense receipts owner upload" on storage.objects;
drop policy if exists "Expense receipts owner update" on storage.objects;
drop policy if exists "Expense receipts owner delete" on storage.objects;
create policy "Expense receipts owner read" on storage.objects for select to authenticated
using (bucket_id='expense-receipts' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy "Expense receipts owner upload" on storage.objects for insert to authenticated
with check (bucket_id='expense-receipts' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy "Expense receipts owner update" on storage.objects for update to authenticated
using (bucket_id='expense-receipts' and (storage.foldername(name))[1]=(select auth.uid())::text)
with check (bucket_id='expense-receipts' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy "Expense receipts owner delete" on storage.objects for delete to authenticated
using (bucket_id='expense-receipts' and (storage.foldername(name))[1]=(select auth.uid())::text);
commit;
