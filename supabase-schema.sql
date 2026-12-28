-- Run this entire file once in Supabase > SQL Editor > New query.
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  customer_name text not null,
  phone text not null,
  email text not null,
  address text not null,
  city text not null,
  pincode text not null,
  items jsonb not null,
  total integer not null check (total > 0),
  payment_method text not null check (payment_method in ('online','cod')),
  status text not null default 'Placed',
  razorpay_payment_id text,
  created_at timestamptz not null default now()
);
alter table public.orders enable row level security;
drop policy if exists "Customers can view own orders" on public.orders;
create policy "Customers can view own orders" on public.orders for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Customers can create own orders" on public.orders;
create policy "Customers can create own orders" on public.orders for insert to authenticated with check (auth.uid() = user_id);
create index if not exists orders_user_created_idx on public.orders(user_id, created_at desc);
