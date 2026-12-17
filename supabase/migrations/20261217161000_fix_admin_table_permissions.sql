create or replace function public.is_restaurant_owner(p_restaurant_id uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, pg_temp
as $$
  select exists (
    select 1
    from public.restaurants r
    where r.id = p_restaurant_id
      and r.owner_id = auth.uid()
  );
$$;

revoke all on function public.is_restaurant_owner(uuid) from public;
revoke all on function public.is_restaurant_owner(uuid) from anon;
grant execute on function public.is_restaurant_owner(uuid) to authenticated;

drop policy if exists "Restaurant owners read own restaurant" on public.restaurants;
create policy "Restaurant owners read own restaurant" on public.restaurants
  for select to authenticated
  using (public.is_restaurant_owner(id));

drop policy if exists "Restaurant owners update own restaurant" on public.restaurants;
create policy "Restaurant owners update own restaurant" on public.restaurants
  for update to authenticated
  using (public.is_restaurant_owner(id))
  with check (public.is_restaurant_owner(id));

drop policy if exists "Restaurant owners manage categories" on public.restaurant_categories;
create policy "Restaurant owners manage categories" on public.restaurant_categories
  for all to authenticated
  using (public.is_restaurant_owner(restaurant_id))
  with check (public.is_restaurant_owner(restaurant_id));

drop policy if exists "Restaurant owners manage products" on public.products;
create policy "Restaurant owners manage products" on public.products
  for all to authenticated
  using (public.is_restaurant_owner(restaurant_id))
  with check (
    public.is_restaurant_owner(restaurant_id)
    and (
      category_id is null
      or exists (
        select 1
        from public.restaurant_categories c
        where c.id = products.category_id
          and c.restaurant_id = products.restaurant_id
      )
    )
  );
