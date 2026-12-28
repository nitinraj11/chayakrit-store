-- CHAYAKRIT database setup. Run once in Supabase > SQL Editor.
-- Admin access is restricted to the email configured below.
create extension if not exists pgcrypto;

create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 price integer not null check(price > 0),
 category text not null,
 kind text not null check(kind in ('Handmade','Artificial')),
 stock integer not null default 0 check(stock >= 0),
 tag text,
 description text,
 image_url text not null,
 is_active boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.products enable row level security;
drop policy if exists "Public can view active products" on public.products;
create policy "Public can view active products" on public.products for select using (is_active = true or (auth.jwt()->>'email') = 'nihalupadhyay0004@gmail.com');
drop policy if exists "Admin can manage products" on public.products;
create policy "Admin can manage products" on public.products for all to authenticated using ((auth.jwt()->>'email') = 'nihalupadhyay0004@gmail.com') with check ((auth.jwt()->>'email') = 'nihalupadhyay0004@gmail.com');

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
create policy "Customers can view own orders" on public.orders for select to authenticated using (auth.uid() = user_id or (auth.jwt()->>'email') = 'nihalupadhyay0004@gmail.com');
drop policy if exists "Customers can create own orders" on public.orders;
create policy "Customers can create own orders" on public.orders for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Admin can update orders" on public.orders;
create policy "Admin can update orders" on public.orders for update to authenticated using ((auth.jwt()->>'email') = 'nihalupadhyay0004@gmail.com') with check ((auth.jwt()->>'email') = 'nihalupadhyay0004@gmail.com');
create index if not exists orders_user_created_idx on public.orders(user_id, created_at desc);

create table if not exists public.newsletter_subscribers (
 id uuid primary key default gen_random_uuid(),
 email text not null unique check (email = lower(trim(email))),
 created_at timestamptz not null default now()
);
alter table public.newsletter_subscribers enable row level security;
drop policy if exists "Anyone can subscribe to newsletter" on public.newsletter_subscribers;
create policy "Anyone can subscribe to newsletter" on public.newsletter_subscribers for insert to anon, authenticated with check (char_length(email) between 5 and 254 and email like '%@%.%');

-- Public product image bucket; uploads/deletes restricted to the admin email.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('product-images','product-images',true,6291456,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true,file_size_limit=6291456,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists "Public can view product images" on storage.objects;
create policy "Public can view product images" on storage.objects for select using (bucket_id='product-images');
drop policy if exists "Admin can upload product images" on storage.objects;
create policy "Admin can upload product images" on storage.objects for insert to authenticated with check (bucket_id='product-images' and (auth.jwt()->>'email')='nihalupadhyay0004@gmail.com');
drop policy if exists "Admin can update product images" on storage.objects;
create policy "Admin can update product images" on storage.objects for update to authenticated using (bucket_id='product-images' and (auth.jwt()->>'email')='nihalupadhyay0004@gmail.com') with check (bucket_id='product-images' and (auth.jwt()->>'email')='nihalupadhyay0004@gmail.com');
drop policy if exists "Admin can delete product images" on storage.objects;
create policy "Admin can delete product images" on storage.objects for delete to authenticated using (bucket_id='product-images' and (auth.jwt()->>'email')='nihalupadhyay0004@gmail.com');
