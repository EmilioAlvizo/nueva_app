-- Private calculation only; install atomically as postgres after catalog preflight.
-- Frozen contract: group_economics_posture_projection_kernel_test.sql (278 lines).
-- Formula: 20260923160000_purpose_specific_cycle_slice.sql:224-278.
-- Dates and aggregates are explicit; no identity, persistence or authorization.
-- Financial production may end with birds remaining; neither closure is handled here.
create function economics_v2.calculate_group_posture_projection(
  p_as_of date,
  p_starts_on date,
  p_mixture_starts_on date,
  p_mixture_count integer,
  p_available_feed_kg numeric,
  p_feed_cost numeric,
  p_historical_bird_days numeric,
  p_active_birds integer,
  p_expected_unit_price numeric,
  p_production_per_day numeric,
  p_feed_rate_kg_per_bird_day numeric,
  p_other_costs numeric
) returns jsonb
language plpgsql
immutable
security invoker
called on null input
set search_path = '' as $$
declare
  v_elapsed_days integer;
  v_consumed_kg numeric;
  v_remaining_kg numeric;
  v_remaining_days integer;
  v_expected_end_exclusive date;
  v_projected_horizon_days integer;
  v_weighted_average_birds numeric;
begin
  if p_as_of is null
    or p_starts_on is null
    or p_mixture_starts_on is null
    or p_mixture_count is null
    or p_available_feed_kg is null
    or p_feed_cost is null
    or p_historical_bird_days is null
    or p_active_birds is null
    or p_expected_unit_price is null
    or p_production_per_day is null
    or p_feed_rate_kg_per_bird_day is null
    or p_other_costs is null then
    raise exception using
      errcode = '22023', message = 'Projection inputs must be present';
  end if;

  if p_expected_unit_price < 0
    or p_production_per_day < 0
    or p_feed_rate_kg_per_bird_day <= 0
    or p_other_costs < 0 then
    raise exception using
      errcode = '22023',
      message = 'Projection assumptions are outside the supported range';
  end if;

  if p_mixture_count <> 1 or p_available_feed_kg <= 0 then
    raise exception using
      errcode = '23514',
      message = 'A posture projection requires one feed mixture with ingredient kg';
  end if;
  if p_mixture_starts_on <> p_starts_on then
    raise exception using
      errcode = '22023',
      message = 'Posture production and its feed mixture must start together';
  end if;

  -- Preserve legacy comparisons and native nonfinite/cast/date behavior.
  v_elapsed_days := greatest(0, p_as_of - p_starts_on);
  v_consumed_kg := p_feed_rate_kg_per_bird_day * p_historical_bird_days;
  v_remaining_kg := greatest(0, p_available_feed_kg - v_consumed_kg);
  v_remaining_days := case
    when v_remaining_kg = 0 then 0
    when p_active_birds > 0 then
      pg_catalog.ceil(v_remaining_kg / (p_feed_rate_kg_per_bird_day * p_active_birds))::integer
    else null
  end;
  v_expected_end_exclusive := case
    when v_remaining_days is null then null
    else p_as_of + v_remaining_days
  end;
  v_projected_horizon_days := case
    when v_expected_end_exclusive is null then null
    else greatest(0, v_expected_end_exclusive - p_starts_on)
  end;
  v_weighted_average_birds := case
    when v_elapsed_days > 0 then p_historical_bird_days / v_elapsed_days
    else p_active_birds
  end;

  -- Production/day is group-level; feed cost is already the ingredient price sum.
  return pg_catalog.jsonb_build_object(
    'purpose_code', 'postura',
    'production_basis', 'good_eggs',
    'as_of', p_as_of,
    'available_feed_kg', p_available_feed_kg,
    'historical_bird_days', p_historical_bird_days,
    'consumed_kg', v_consumed_kg,
    'remaining_kg', v_remaining_kg,
    'current_active_birds', p_active_birds,
    'remaining_days', v_remaining_days,
    'projected_horizon_days', v_projected_horizon_days,
    'expected_end_exclusive', v_expected_end_exclusive,
    'weighted_average_birds', v_weighted_average_birds,
    'expected_units', case
      when v_projected_horizon_days is null then 0
      else p_production_per_day * v_projected_horizon_days
    end,
    'projected_revenue', case
      when v_projected_horizon_days is null then 0
      else p_expected_unit_price * p_production_per_day * v_projected_horizon_days
    end,
    'projected_total_cost', p_feed_cost + p_other_costs,
    'projected_balance', case
      when v_projected_horizon_days is null then -(p_feed_cost + p_other_costs)
      else (p_expected_unit_price * p_production_per_day * v_projected_horizon_days)
        - (p_feed_cost + p_other_costs)
    end,
    'projected_margin', case
      when v_projected_horizon_days is null then -(p_feed_cost + p_other_costs)
      else (p_expected_unit_price * p_production_per_day * v_projected_horizon_days)
        - (p_feed_cost + p_other_costs)
    end
  );
end;
$$;

alter function economics_v2.calculate_group_posture_projection(
  date, date, date, integer, numeric, numeric, numeric, integer,
  numeric, numeric, numeric, numeric
) owner to postgres;
revoke all on function economics_v2.calculate_group_posture_projection(
  date, date, date, integer, numeric, numeric, numeric, integer,
  numeric, numeric, numeric, numeric
) from public, anon, authenticated, service_role;
grant execute on function economics_v2.calculate_group_posture_projection(
  date, date, date, integer, numeric, numeric, numeric, integer,
  numeric, numeric, numeric, numeric
) to postgres;
