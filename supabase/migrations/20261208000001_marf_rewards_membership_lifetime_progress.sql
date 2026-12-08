-- Keep membership achievement progress based on points earned, not spendable balance.
-- Redeeming points does not erase progress toward Gold or Privé.
do $$
declare
  v_definition text;
  v_old text := 'from public.loyalty_ledger where customer_id = new.customer_id;';
  v_new text := 'from public.loyalty_ledger where customer_id = new.customer_id and entry_type <> ''redeemed'';';
begin
  select pg_get_functiondef('private.sync_membership_tier_from_points()'::regprocedure)
    into v_definition;
  if position(v_old in v_definition) = 0 then
    if position(v_new in v_definition) > 0 then return; end if;
    raise exception 'Expected membership progress query was not found';
  end if;
  v_definition := replace(v_definition, v_old, v_new);
  execute v_definition;
end;
$$;
