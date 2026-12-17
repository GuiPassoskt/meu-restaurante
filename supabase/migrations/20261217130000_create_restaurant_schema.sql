create extension if not exists "pgcrypto";

create table if not exists public.restaurants (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  phone text,
  address text,
  delivery_min_minutes integer default 20,
  delivery_max_minutes integer default 60,
  is_open boolean default true,
  primary_color text default '#e64a19',
  created_at timestamptz not null default now()
);

create table if not exists public.restaurant_categories (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid references public.restaurants(id) on delete cascade,
  name text not null,
  sort_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid references public.restaurants(id) on delete cascade,
  category_id uuid references public.restaurant_categories(id) on delete set null,
  name text not null,
  description text,
  price numeric(10,2) not null check (price >= 0),
  image_url text,
  available boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.carts (
  id uuid primary key,
  restaurant_id uuid references public.restaurants(id),
  status text not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.carts drop constraint if exists carts_status_check;
alter table public.carts add constraint carts_status_check check (status in ('open', 'ordered', 'abandoned'));

create table if not exists public.cart_items (
  cart_id uuid not null references public.carts(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  quantity integer not null check (quantity > 0),
  unit_price numeric(10,2) not null check (unit_price >= 0),
  created_at timestamptz not null default now(),
  primary key (cart_id, product_id)
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid references public.restaurants(id),
  cart_id uuid references public.carts(id),
  customer_name text,
  customer_phone text,
  delivery_type text not null default 'delivery',
  delivery_address text,
  payment_method text,
  notes text,
  subtotal numeric(10,2) not null default 0,
  delivery_fee numeric(10,2) not null default 0,
  total numeric(10,2) not null default 0,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_name text not null,
  unit_price numeric(10,2) not null,
  quantity integer not null check (quantity > 0)
);

create index if not exists restaurant_categories_sort_idx
  on public.restaurant_categories(restaurant_id, sort_order);
create index if not exists products_category_idx
  on public.products(category_id, sort_order);
create index if not exists cart_items_cart_idx
  on public.cart_items(cart_id);
create index if not exists orders_cart_idx
  on public.orders(cart_id);

alter table public.restaurants enable row level security;
alter table public.restaurant_categories enable row level security;
alter table public.products enable row level security;
alter table public.carts enable row level security;
alter table public.cart_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

drop policy if exists "Public reads restaurants" on public.restaurants;
create policy "Public reads restaurants" on public.restaurants
  for select to anon, authenticated using (true);

drop policy if exists "Public reads categories" on public.restaurant_categories;
create policy "Public reads categories" on public.restaurant_categories
  for select to anon, authenticated using (active);

drop policy if exists "Public reads available products" on public.products;
create policy "Public reads available products" on public.products
  for select to anon, authenticated using (available);

drop policy if exists "Public manages carts by id" on public.carts;
create policy "Public manages carts by id" on public.carts
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "Public manages cart items" on public.cart_items;
create policy "Public manages cart items" on public.cart_items
  for all to anon, authenticated using (true) with check (true);

drop policy if exists "Public creates orders" on public.orders;
create policy "Public creates orders" on public.orders
  for insert to anon, authenticated with check (true);

drop policy if exists "Public reads own order by cart" on public.orders;
create policy "Public reads own order by cart" on public.orders
  for select to anon, authenticated using (true);

drop policy if exists "Public creates order items" on public.order_items;
create policy "Public creates order items" on public.order_items
  for insert to anon, authenticated with check (true);

grant usage on schema public to anon, authenticated;
grant select on public.restaurants, public.restaurant_categories, public.products to anon, authenticated;
grant all on public.carts, public.cart_items, public.orders, public.order_items to anon, authenticated;
