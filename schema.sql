-- Milk Distribution Pro: Supabase PostgreSQL schema
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text,
 role text not null default 'billing_staff' check (role in ('owner','manager','billing_staff','delivery_staff','accountant')),
 created_at timestamptz not null default now()
);
create table if not exists public.shops (
 id uuid primary key default gen_random_uuid(), shop_no text not null unique,
 name text not null, phone text, address text, balance numeric(12,2) not null default 0,
 active boolean not null default true, created_at timestamptz not null default now()
);
create table if not exists public.categories (
 id uuid primary key default gen_random_uuid(), name text not null unique, created_at timestamptz not null default now()
);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(), name text not null, category text not null,
 price numeric(12,2) not null default 0 check(price>=0), stock integer not null default 0 check(stock>=0),
 unit text not null default 'packet', active boolean not null default true, created_at timestamptz not null default now()
);
create table if not exists public.shop_product_prices (
 id uuid primary key default gen_random_uuid(), shop_id uuid not null references public.shops(id) on delete cascade,
 product_id uuid not null references public.products(id) on delete cascade, price numeric(12,2) not null check(price>=0),
 unique(shop_id,product_id)
);
create table if not exists public.bills (
 id uuid primary key default gen_random_uuid(), bill_no bigint generated always as identity,
 shop_id uuid not null references public.shops(id), total numeric(12,2) not null check(total>=0),
 paid numeric(12,2) not null default 0 check(paid>=0), payment_type text not null check(payment_type in ('cash','credit','partial')),
 status text not null default 'credit' check(status in ('paid','credit','cancelled')),
 created_by uuid references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.bill_items (
 id uuid primary key default gen_random_uuid(), bill_id uuid not null references public.bills(id) on delete cascade,
 product_id uuid references public.products(id), product_name text not null, quantity integer not null check(quantity>0),
 unit_price numeric(12,2) not null, line_total numeric(12,2) not null
);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(), shop_id uuid not null references public.shops(id),
 amount numeric(12,2) not null check(amount>0), method text not null default 'cash', note text,
 received_by uuid references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.stock_movements (
 id uuid primary key default gen_random_uuid(), product_id uuid not null references public.products(id),
 movement_type text not null check(movement_type in ('opening','purchase','sale','return','damage','adjustment')),
 quantity integer not null, reference_id uuid, note text, created_by uuid references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.expenses (
 id uuid primary key default gen_random_uuid(), title text not null, amount numeric(12,2) not null,
 category text, note text, created_by uuid references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.audit_logs (
 id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id), action text not null,
 table_name text, record_id text, details jsonb, created_at timestamptz not null default now()
);

-- Enable RLS. Policies below are an initial authenticated-team baseline.
do $$ declare t text; begin
 foreach t in array array['profiles','shops','categories','products','shop_product_prices','bills','bill_items','payments','stock_movements','expenses','audit_logs'] loop
  execute format('alter table public.%I enable row level security',t);
  execute format('drop policy if exists "authenticated team access" on public.%I',t);
  execute format('create policy "authenticated team access" on public.%I for all to authenticated using (true) with check (true)',t);
 end loop;
end $$;

-- Create a profile whenever an auth user is created. New users default to billing_staff.
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(id,full_name,role) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),'billing_staff'); return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

-- Starter data. Safe to run once; names are unique in categories.
insert into public.categories(name) values ('Milk'),('Curd'),('Dairy') on conflict(name) do nothing;
