insert into public.restaurants (
  id,
  name,
  description,
  phone,
  address,
  delivery_min_minutes,
  delivery_max_minutes,
  is_open
)
values (
  '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11',
  'Sabores da LI',
  'Comida feita com carinho.',
  '5531992711146',
  'R. Maria Beatriz, 191 - Havaí, Belo Horizonte - MG, 30555-140, Brasil',
  20,
  60,
  true
)
on conflict (id) do nothing;

insert into public.restaurant_categories (id, restaurant_id, name, sort_order)
values
  ('7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a12', '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11', 'Prato do dia (Almoço)', 1),
  ('7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a13', '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11', 'Espaguete', 2),
  ('7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a14', '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11', 'Tropeiro', 3)
on conflict (id) do nothing;

insert into public.products (
  id,
  restaurant_id,
  category_id,
  name,
  description,
  price,
  available,
  sort_order
)
values
  (
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a15',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a12',
    'Frango c/ Quiabo (Sobrecoxa)',
    'Frango com quiabo, arroz, feijão, angu e salada.',
    21,
    true,
    1
  ),
  (
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a16',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a12',
    'Carne Moída',
    'Carne moída com arroz, feijão, angu, moranga e salada.',
    21,
    true,
    2
  ),
  (
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a17',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a12',
    'Lombo ao Molho de Maracujá',
    'Lombo com arroz, feijão, angu, moranga e salada.',
    21,
    true,
    3
  ),
  (
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a18',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a12',
    'Omelete',
    'Ovos, queijo, presunto, cebola e cebolinha com acompanhamentos.',
    23,
    true,
    4
  ),
  (
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a19',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a13',
    'Espaguete na chapa (sob encomenda)',
    'Espaguete com bacon e molho à escolha. Sob encomenda.',
    23,
    false,
    1
  ),
  (
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a20',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a11',
    '7d9d4a9e-c870-4ec1-9aa4-91d7ce2e7a14',
    'Tropeiro na chapa (sob encomenda)',
    'Feijão tropeiro com pernil, linguiça, ovo, couve e temperos.',
    24,
    false,
    1
  )
on conflict (id) do nothing;

drop policy if exists "Public reads available products" on public.products;
create policy "Public reads available products" on public.products
  for select to anon, authenticated using (true);

revoke all on public.carts, public.cart_items, public.orders, public.order_items
  from public, anon, authenticated;
grant select on public.restaurants, public.restaurant_categories, public.products
  to anon, authenticated;

create or replace function public.sync_cart_item(
  p_cart_id uuid,
  p_product_id uuid,
  p_quantity integer
)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_status text;
  v_price numeric(10,2);
  v_product_restaurant_id uuid;
  v_cart_restaurant_id uuid;
begin
  if p_cart_id is null or p_product_id is null or p_quantity is null then
    raise exception 'Dados do carrinho inválidos.';
  end if;
  if p_quantity < 0 then
    raise exception 'Quantidade inválida.';
  end if;

  if p_quantity > 0 then
    select price, restaurant_id
      into v_price, v_product_restaurant_id
      from public.products
      where id = p_product_id and available = true;

    if not found then
      raise exception 'Produto indisponível.';
    end if;
  end if;

  select status, restaurant_id
    into v_status, v_cart_restaurant_id
    from public.carts
    where id = p_cart_id
    for update;

  if not found then
    if p_quantity = 0 then
      return;
    end if;
    insert into public.carts (id, restaurant_id)
      values (p_cart_id, v_product_restaurant_id);
    v_status := 'open';
    v_cart_restaurant_id := v_product_restaurant_id;
  end if;

  if v_status = 'ordered' then
    raise exception 'Este carrinho já foi enviado como pedido.';
  end if;
  if p_quantity > 0 and v_cart_restaurant_id is distinct from v_product_restaurant_id then
    raise exception 'Não é possível misturar produtos de restaurantes diferentes.';
  end if;

  update public.carts
    set status = 'open',
        restaurant_id = coalesce(restaurant_id, v_product_restaurant_id),
        updated_at = now()
    where id = p_cart_id;

  if p_quantity = 0 then
    delete from public.cart_items
      where cart_id = p_cart_id and product_id = p_product_id;
    return;
  end if;

  insert into public.cart_items (cart_id, product_id, quantity, unit_price)
  values (p_cart_id, p_product_id, p_quantity, v_price)
  on conflict (cart_id, product_id)
  do update set quantity = excluded.quantity, unit_price = excluded.unit_price;
end;
$$;

create or replace function public.get_cart_items(p_cart_id uuid)
returns table (
  product_id uuid,
  category_id uuid,
  product_name text,
  description text,
  price numeric,
  image_url text,
  quantity integer
)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select p.id, p.category_id, p.name, p.description, p.price, p.image_url, ci.quantity
  from public.cart_items ci
  join public.products p on p.id = ci.product_id
  join public.carts c on c.id = ci.cart_id
  where ci.cart_id = p_cart_id
    and c.status = 'open';
$$;

create or replace function public.place_cart_order(
  p_cart_id uuid,
  p_customer_name text,
  p_customer_phone text,
  p_delivery_type text,
  p_delivery_address text default null,
  p_payment_method text default null,
  p_notes text default null
)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_order_id uuid;
  v_restaurant_id uuid;
  v_subtotal numeric(10,2);
  v_item_count integer;
  v_available_count integer;
  v_cart_status text;
begin
  if coalesce(trim(p_customer_name), '') = '' then
    raise exception 'Informe o nome do cliente.';
  end if;
  if length(regexp_replace(coalesce(p_customer_phone, ''), '\D', '', 'g')) < 10 then
    raise exception 'Informe um telefone válido.';
  end if;
  if p_delivery_type is null or p_delivery_type not in ('delivery', 'pickup') then
    raise exception 'Tipo de entrega inválido.';
  end if;
  if p_delivery_type = 'delivery' and coalesce(trim(p_delivery_address), '') = '' then
    raise exception 'Informe o endereço de entrega.';
  end if;
  if p_payment_method is null or p_payment_method not in ('pix', 'cash', 'card') then
    raise exception 'Forma de pagamento inválida.';
  end if;

  select status, restaurant_id
    into v_cart_status, v_restaurant_id
    from public.carts
    where id = p_cart_id
    for update;

  if not found or v_cart_status <> 'open' then
    raise exception 'Carrinho não encontrado ou já finalizado.';
  end if;

  select count(*), count(*) filter (where p.available), coalesce(sum(p.price * ci.quantity), 0)
    into v_item_count, v_available_count, v_subtotal
    from public.cart_items ci
    join public.products p on p.id = ci.product_id
    where ci.cart_id = p_cart_id;

  if v_item_count = 0 then
    raise exception 'Adicione ao menos um produto ao carrinho.';
  end if;
  if v_item_count <> v_available_count then
    raise exception 'Um ou mais produtos não estão mais disponíveis.';
  end if;

  insert into public.orders (
    restaurant_id,
    cart_id,
    customer_name,
    customer_phone,
    delivery_type,
    delivery_address,
    payment_method,
    notes,
    subtotal,
    delivery_fee,
    total
  )
  values (
    v_restaurant_id,
    p_cart_id,
    trim(p_customer_name),
    trim(p_customer_phone),
    p_delivery_type,
    nullif(trim(p_delivery_address), ''),
    p_payment_method,
    nullif(trim(p_notes), ''),
    v_subtotal,
    0,
    v_subtotal
  )
  returning id into v_order_id;

  insert into public.order_items (order_id, product_name, unit_price, quantity)
  select v_order_id, p.name, p.price, ci.quantity
  from public.cart_items ci
  join public.products p on p.id = ci.product_id
  where ci.cart_id = p_cart_id;

  update public.carts
    set status = 'ordered', updated_at = now()
    where id = p_cart_id;

  return v_order_id;
end;
$$;

revoke all on function public.sync_cart_item(uuid, uuid, integer) from public;
revoke all on function public.get_cart_items(uuid) from public;
revoke all on function public.place_cart_order(uuid, text, text, text, text, text, text) from public;
grant execute on function public.sync_cart_item(uuid, uuid, integer) to anon, authenticated;
grant execute on function public.get_cart_items(uuid) to anon, authenticated;
grant execute on function public.place_cart_order(uuid, text, text, text, text, text, text) to anon, authenticated;
