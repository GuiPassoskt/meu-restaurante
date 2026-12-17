create or replace function public.get_order_tracking(p_order_id uuid)
returns table (
  order_id uuid,
  status text,
  created_at timestamptz,
  delivery_type text,
  subtotal numeric,
  delivery_fee numeric,
  total numeric,
  items jsonb,
  restaurant_name text,
  restaurant_phone text,
  delivery_min_minutes integer,
  delivery_max_minutes integer
)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select
    o.id,
    o.status,
    o.created_at,
    o.delivery_type,
    o.subtotal,
    o.delivery_fee,
    o.total,
    coalesce(
      (
        select jsonb_agg(
          jsonb_build_object(
            'name', oi.product_name,
            'quantity', oi.quantity,
            'unit_price', oi.unit_price
          )
          order by oi.product_name
        )
        from public.order_items oi
        where oi.order_id = o.id
      ),
      '[]'::jsonb
    ),
    r.name,
    r.phone,
    r.delivery_min_minutes,
    r.delivery_max_minutes
  from public.orders o
  left join public.restaurants r on r.id = o.restaurant_id
  where o.id = p_order_id;
$$;

revoke all on function public.get_order_tracking(uuid) from public;
grant execute on function public.get_order_tracking(uuid) to anon, authenticated;
