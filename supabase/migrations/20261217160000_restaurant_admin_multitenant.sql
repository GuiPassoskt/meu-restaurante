alter table public.restaurants
  add column if not exists owner_id uuid references auth.users(id) on delete cascade,
  add column if not exists slug text;

update public.restaurants
set slug = case
  when id = '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11' then 'sabores-da-li'
  else trim(both '-' from regexp_replace(lower(name), '[^a-z0-9]+', '-', 'g'))
    || '-' || left(replace(id::text, '-', ''), 6)
end
where slug is null or btrim(slug) = '';

alter table public.restaurants alter column slug set not null;
alter table public.restaurants drop constraint if exists restaurants_slug_format_check;
alter table public.restaurants
  add constraint restaurants_slug_format_check
  check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$');

create unique index if not exists restaurants_slug_uidx
  on public.restaurants(slug);
create unique index if not exists restaurants_owner_id_uidx
  on public.restaurants(owner_id)
  where owner_id is not null;

create or replace function public.create_restaurant_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_name text;
  v_slug text;
begin
  v_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'restaurant_name'), ''),
    nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
    'Meu restaurante'
  );
  v_slug := trim(
    both '-'
    from regexp_replace(
      lower(coalesce(new.raw_user_meta_data ->> 'restaurant_slug', v_name)),
      '[^a-z0-9]+',
      '-',
      'g'
    )
  );
  if v_slug = '' then
    v_slug := 'restaurante';
  end if;

  insert into public.restaurants (owner_id, name, slug, phone)
  values (
    new.id,
    v_name,
    left(v_slug, 48) || '-' || left(replace(new.id::text, '-', ''), 8),
    nullif(regexp_replace(coalesce(new.raw_user_meta_data ->> 'restaurant_phone', ''), '\D', '', 'g'), '')
  );

  return new;
end;
$$;

drop trigger if exists create_restaurant_after_signup on auth.users;
create trigger create_restaurant_after_signup
  after insert on auth.users
  for each row execute function public.create_restaurant_for_new_user();

create or replace function public.get_my_restaurant()
returns table (
  id uuid,
  name text,
  slug text,
  description text,
  phone text,
  address text,
  is_open boolean
)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select r.id, r.name, r.slug, r.description, r.phone, r.address, r.is_open
  from public.restaurants r
  where r.owner_id = auth.uid()
  limit 1;
$$;

revoke all on function public.get_my_restaurant() from public;
grant execute on function public.get_my_restaurant() to authenticated;

drop policy if exists "Restaurant owners read own restaurant" on public.restaurants;
create policy "Restaurant owners read own restaurant" on public.restaurants
  for select to authenticated using (owner_id = auth.uid());

drop policy if exists "Restaurant owners update own restaurant" on public.restaurants;
create policy "Restaurant owners update own restaurant" on public.restaurants
  for update to authenticated
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid());

revoke select on public.restaurants from anon, authenticated;
grant select (
  id,
  name,
  slug,
  description,
  phone,
  address,
  delivery_min_minutes,
  delivery_max_minutes,
  is_open,
  primary_color,
  created_at
) on public.restaurants to anon, authenticated;

drop policy if exists "Restaurant owners manage categories" on public.restaurant_categories;
create policy "Restaurant owners manage categories" on public.restaurant_categories
  for all to authenticated
  using (
    exists (
      select 1
      from public.restaurants r
      where r.id = public.restaurant_categories.restaurant_id
        and r.owner_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.restaurants r
      where r.id = public.restaurant_categories.restaurant_id
        and r.owner_id = auth.uid()
    )
  );

drop policy if exists "Restaurant owners manage products" on public.products;
create policy "Restaurant owners manage products" on public.products
  for all to authenticated
  using (
    exists (
      select 1
      from public.restaurants r
      where r.id = public.products.restaurant_id
        and r.owner_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.restaurants r
      where r.id = public.products.restaurant_id
        and r.owner_id = auth.uid()
    )
    and (
      public.products.category_id is null
      or exists (
        select 1
        from public.restaurant_categories c
        where c.id = public.products.category_id
          and c.restaurant_id = public.products.restaurant_id
      )
    )
  );

grant select on public.restaurant_categories, public.products to anon, authenticated;
drop policy if exists "Public reads available products" on public.products;
drop policy if exists "Public reads restaurant products" on public.products;
create policy "Public reads restaurant products" on public.products
  for select to anon, authenticated using (true);
grant insert, update, delete on public.restaurants,
  public.restaurant_categories, public.products to authenticated;

insert into storage.buckets (id, name, public)
values ('restaurant-products', 'restaurant-products', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "Public reads restaurant product images" on storage.objects;
create policy "Public reads restaurant product images" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'restaurant-products');

drop policy if exists "Restaurant owners upload product images" on storage.objects;
create policy "Restaurant owners upload product images" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'restaurant-products'
    and exists (
      select 1
      from public.restaurants r
      where r.id::text = (storage.foldername(name))[1]
        and r.owner_id = auth.uid()
    )
  );

drop policy if exists "Restaurant owners update product images" on storage.objects;
create policy "Restaurant owners update product images" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'restaurant-products'
    and exists (
      select 1
      from public.restaurants r
      where r.id::text = (storage.foldername(name))[1]
        and r.owner_id = auth.uid()
    )
  )
  with check (
    bucket_id = 'restaurant-products'
    and exists (
      select 1
      from public.restaurants r
      where r.id::text = (storage.foldername(name))[1]
        and r.owner_id = auth.uid()
    )
  );

drop policy if exists "Restaurant owners delete product images" on storage.objects;
create policy "Restaurant owners delete product images" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'restaurant-products'
    and exists (
      select 1
      from public.restaurants r
      where r.id::text = (storage.foldername(name))[1]
        and r.owner_id = auth.uid()
    )
  );
