-- Re-apply points when an order that used rewards is reopened after cancellation.
-- This keeps the customer's spendable balance correct across repeated cancel/reopen cycles.
create or replace function private.restore_redeemed_points_on_cancel()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_last_type text;
  v_last_note text;
begin
  if coalesce(new.points_redeemed, 0) <= 0 or new.customer_id is null then
    return new;
  end if;

  select l.entry_type, l.note into v_last_type, v_last_note
  from public.loyalty_ledger l
  where l.order_id = new.id
  order by l.created_at desc, l.id desc
  limit 1;

  if new.status = 'cancelled' and old.status is distinct from 'cancelled' then
    if v_last_type is distinct from 'adjustment'
       or coalesce(v_last_note, '') not like 'Restored redeemed points for cancelled order%' then
      insert into public.loyalty_ledger(customer_id, order_id, entry_type, points_change, note)
      values (new.customer_id, new.id, 'adjustment', new.points_redeemed,
        'Restored redeemed points for cancelled order #' || new.order_number::text);
    end if;
  elsif old.status = 'cancelled' and new.status is distinct from 'cancelled' then
    if v_last_type = 'adjustment'
       and coalesce(v_last_note, '') like 'Restored redeemed points for cancelled order%' then
      insert into public.loyalty_ledger(customer_id, order_id, entry_type, points_change, note)
      values (new.customer_id, new.id, 'redeemed', -new.points_redeemed,
        'Re-applied redeemed points because cancelled order #' || new.order_number::text || ' was reopened');
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.restore_redeemed_points_on_cancel() from public, anon, authenticated;
