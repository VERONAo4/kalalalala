-- LUXIE initial PostgreSQL schema. Apply in a Supabase project after reviewing policies.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text, phone text, created_at timestamptz not null default now()
);
create table if not exists public.categories (
 id uuid primary key default gen_random_uuid(), name text not null unique, slug text not null unique
);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(), sku text not null unique,
 name text not null, slug text not null unique, description text, fabric text,
 category_id uuid references public.categories(id), price_paise integer not null check(price_paise>=0),
 active boolean not null default false, created_at timestamptz not null default now()
);
create table if not exists public.product_images (
 id uuid primary key default gen_random_uuid(), product_id uuid not null references public.products(id) on delete cascade,
 image_url text not null, alt_text text, sort_order integer not null default 0
);
create table if not exists public.product_variants (
 id uuid primary key default gen_random_uuid(), product_id uuid not null references public.products(id) on delete cascade,
 size text not null, colour text not null, stock integer not null default 0 check(stock>=0),
 unique(product_id,size,colour)
);
create table if not exists public.addresses (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 recipient text not null, phone text not null, line1 text not null, line2 text, city text not null,
 state text not null, pincode text not null, created_at timestamptz not null default now()
);
create table if not exists public.orders (
 id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id),
 order_number text not null unique, status text not null default 'placed',
 payment_status text not null default 'pending', subtotal_paise integer not null,
 shipping_paise integer not null default 0, discount_paise integer not null default 0,
 total_paise integer not null, address_snapshot jsonb not null,
 created_at timestamptz not null default now()
);
create table if not exists public.order_items (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.orders(id) on delete cascade,
 product_id uuid references public.products(id), sku_snapshot text not null, name_snapshot text not null,
 size text not null, colour text not null, unit_price_paise integer not null, quantity integer not null check(quantity>0)
);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.orders(id),
 provider text not null, provider_order_id text unique, provider_payment_id text unique,
 status text not null default 'created', amount_paise integer not null, verified_at timestamptz
);
create table if not exists public.coupons (
 id uuid primary key default gen_random_uuid(), code text not null unique, kind text not null check(kind in ('percent','fixed')),
 value integer not null check(value>0), min_order_paise integer not null default 0,
 max_discount_paise integer, starts_at timestamptz, expires_at timestamptz, usage_limit integer, active boolean not null default false
);
create table if not exists public.wishlist_items (
 user_id uuid not null references auth.users(id) on delete cascade, product_id uuid not null references public.products(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(user_id,product_id)
);
create table if not exists public.reviews (
 id uuid primary key default gen_random_uuid(), product_id uuid not null references public.products(id),
 user_id uuid not null references auth.users(id), order_item_id uuid references public.order_items(id),
 rating integer not null check(rating between 1 and 5), body text, approved boolean not null default false,
 created_at timestamptz not null default now()
);
create table if not exists public.shipments (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.orders(id),
 provider text, tracking_number text, status text, tracking_url text, shipped_at timestamptz, delivered_at timestamptz
);
create table if not exists public.return_requests (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.orders(id),
 user_id uuid not null references auth.users(id), reason text not null, status text not null default 'requested',
 created_at timestamptz not null default now()
);
create table if not exists public.newsletter_subscribers (
 id uuid primary key default gen_random_uuid(), email text not null unique, consent_at timestamptz not null default now(),
 unsubscribed_at timestamptz
);
create table if not exists public.support_tickets (
 id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id),
 email text not null, subject text not null, message text not null, status text not null default 'open',
 created_at timestamptz not null default now()
);
create table if not exists public.admin_audit_logs (
 id uuid primary key default gen_random_uuid(), actor_id uuid references auth.users(id),
 action text not null, entity_type text not null, entity_id text, details jsonb,
 created_at timestamptz not null default now()
);
-- Enable RLS now; add explicit policies only after defining trusted admin role assignment.
alter table public.profiles enable row level security;
alter table public.addresses enable row level security;
alter table public.wishlist_items enable row level security;
alter table public.reviews enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
-- IMPORTANT: no public write policies are created here. Configure least-privilege policies
-- and keep service-role credentials server-side. Do not make admin decisions from client metadata.
