-- Proposed contract; fixture only. Human RED first, then explicit producer/install consent.
-- Complete-unit forecast: fixture <=330 + producer <=200 (160 calculation,
-- 40 declaration/comments/owner/ACL; no helpers) =530; reserve 270 of hard 800.
-- Producer: economics_v2.calculate_group_posture_projection(
--   p_as_of date, p_starts_on date, p_mixture_starts_on date,
--   p_mixture_count integer, p_available_feed_kg numeric, p_feed_cost numeric,
--   p_historical_bird_days numeric, p_active_birds integer,
--   p_expected_unit_price numeric, p_production_per_day numeric,
--   p_feed_rate_kg_per_bird_day numeric, p_other_costs numeric) returns jsonb.
-- Primitive inputs only; dates explicit, no clock, IDs, Cycle queries, or state.
-- Source: 20260923160000_purpose_specific_cycle_slice.sql:100-281 (forecast),
-- 283-417 (latest compatible v3 persisted scenario, recomputed on read),
-- 454-480 (one mixture, shared start); 737-925 is ACTUAL, not forecast.
-- All inputs required: NULL =>22023; adapters supply aggregate zeroes, not NULL.
-- Exactly one mixture and positive available kg =>23514 otherwise; unequal
-- mixture/start dates =>22023. Assumptions retain lines 162-173: price,
-- production and other costs >=0; feed rate >0; violations =>22023.
-- No additional finite-only policy: legacy accepts NaN/+Infinity assumptions
-- where its comparisons allow them; native arithmetic/cast/date errors remain.
-- Aggregate primitives represent existing adapter results, not new product rules.
-- Historical bird-days are already half-open, active birds already counted.
-- Feed cost is summed ingredient purchase prices, NOT kg multiplied by price.
-- production_per_day is GROUP good eggs/day, NOT eggs/bird/day.
-- Output is precisely the 17 legacy keys below, excluding only cycle_id;
-- purpose_code/postura and production_basis/good_eggs remain constant.
-- NULL horizon/end with remaining feed and no active birds is legitimate:
-- units/revenue=0, balance=margin=negative total cost. Exhaustion takes priority
-- over no active birds. Elapsed/horizon clamp at zero; remaining days use CEIL.
-- No rounding, per-bird production multiplier, acquisition cost, or meat metrics.
-- Required metadata: postgres owner, plpgsql, IMMUTABLE, SECURITY INVOKER,
-- CALLED ON NULL INPUT, exact empty search_path, no defaults/overloads/helpers.
-- Only owner EXECUTE ACL; PUBLIC/anon/authenticated/service_role cannot execute.
-- This does not claim protection from superusers or malicious privileged code.
-- Adapters later derive inputs, authorize farms, attach identity, and persist.
-- Decision A: posture financial production may end with birds still present;
-- financial period and occupancy differ. This kernel implements neither closure.
begin;
set local search_path = '';
set local datestyle = 'ISO, YMD';

do $fixture$
declare
  actual jsonb;
  expected jsonb;
  baseline jsonb := '{
    "purpose_code":"postura", "production_basis":"good_eggs",
    "as_of":"2026-01-11", "available_feed_kg":12,
    "historical_bird_days":15, "consumed_kg":1.5, "remaining_kg":10.5,
    "current_active_birds":1, "remaining_days":105,
    "projected_horizon_days":115, "expected_end_exclusive":"2026-04-26",
    "weighted_average_birds":1.5, "expected_units":460,
    "projected_revenue":1380, "projected_total_cost":110,
    "projected_balance":1270, "projected_margin":1270
  }'::jsonb;
  inputs jsonb := '{
    "as_of":"2026-01-11", "starts_on":"2026-01-01",
    "mixture_starts_on":"2026-01-01", "mixture_count":1,
    "available_feed_kg":12, "feed_cost":100, "historical_bird_days":15,
    "active_birds":1, "expected_unit_price":3, "production_per_day":4,
    "feed_rate_kg_per_bird_day":0.1, "other_costs":10
  }'::jsonb;
  test_case jsonb;
  args jsonb;
  proc pg_catalog.pg_proc;
  source text;
  role_name text;
  state text;
begin
  -- FIRST actual named call: legitimate legacy example, no existence preflight.
  -- Missing producer must raise uncaught 42883 here, never a fabricated RED.
  actual := economics_v2.calculate_group_posture_projection(
    p_as_of => date '2026-01-11', p_starts_on => date '2026-01-01',
    p_mixture_starts_on => date '2026-01-01', p_mixture_count => 1,
    p_available_feed_kg => 12::numeric, p_feed_cost => 100::numeric,
    p_historical_bird_days => 15::numeric, p_active_birds => 1,
    p_expected_unit_price => 3::numeric, p_production_per_day => 4::numeric,
    p_feed_rate_kg_per_bird_day => 0.1::numeric, p_other_costs => 10::numeric);
  if actual is distinct from baseline then
    raise exception 'Full literal oracle mismatch: %', actual;
  end if;
  if (select count(*) from pg_catalog.jsonb_object_keys(actual)) <> 17 then
    raise exception 'Expected exactly 17 projection keys';
  end if;

  -- Metadata only AFTER the real call. One producer and no hidden helper budget.
  if (select count(*) from pg_catalog.pg_proc p
      join pg_catalog.pg_namespace n on n.oid=p.pronamespace
      where n.nspname='economics_v2'
        and p.proname='calculate_group_posture_projection') <> 1 then
    raise exception 'Exactly one producer signature is required';
  end if;
  select p.* into strict proc from pg_catalog.pg_proc p
  where p.oid = 'economics_v2.calculate_group_posture_projection(date,date,date,integer,numeric,numeric,numeric,integer,numeric,numeric,numeric,numeric)'::pg_catalog.regprocedure;
  if proc.proowner <> 'postgres'::pg_catalog.regrole
    or proc.prosecdef or proc.provolatile <> 'i' or proc.proisstrict
    or proc.proretset or proc.prorettype <> 'jsonb'::pg_catalog.regtype
    or proc.prokind <> 'f' or proc.pronargdefaults <> 0
    or proc.provariadic <> 0
    or proc.proconfig is distinct from array['search_path=""']::text[]
    or proc.prolang <> (select oid from pg_catalog.pg_language where lanname='plpgsql') then
    raise exception 'Kernel ownership, volatility, signature or execution metadata mismatch';
  end if;
  if exists (select 1 from pg_catalog.aclexplode(coalesce(
      proc.proacl, pg_catalog.acldefault('f',proc.proowner))) acl
      where acl.grantee <> proc.proowner) then
    raise exception 'Only the owner may have an explicit execution ACL';
  end if;
  foreach role_name in array array['anon','authenticated','service_role'] loop
    if pg_catalog.has_function_privilege(role_name,proc.oid,'EXECUTE') then
      raise exception 'Unexpected effective execution permission for %', role_name;
    end if;
  end loop;
  if not pg_catalog.has_function_privilege('postgres',proc.oid,'EXECUTE') then
    raise exception 'Owner must retain execution permission';
  end if;

  -- Bounded structural smoke guard, not a SQL parser or superuser sandbox.
  -- Reject direct DML, dynamic execution, tables, clocks and application helpers.
  -- A privileged owner could evade text checks: source review remains pending.
  source := pg_catalog.lower(proc.prosrc);
  if source ~ '\m(insert|update|delete|merge|truncate|execute|call|from|join|current_date|current_timestamp|localtimestamp|now|clock_timestamp|statement_timestamp|transaction_timestamp|set_config|nextval|setval|dblink)\M'
    or source ~ '\m(economics_v2|public|auth|group_feed_integrity)\s*\.' then
    raise exception 'Kernel must contain only primitive calculation, not state access';
  end if;

  -- Literal deltas against the full independent baseline, not copied formulas.
  for test_case in select value from pg_catalog.jsonb_array_elements('[
    {"name":"historical population differs from active population",
     "in":{"historical_bird_days":20,"active_birds":2},
     "out":{"historical_bird_days":20,"consumed_kg":2,"remaining_kg":10,
       "current_active_birds":2,"remaining_days":50,"projected_horizon_days":60,
       "expected_end_exclusive":"2026-03-02","weighted_average_birds":2,
       "expected_units":240,"projected_revenue":720,"projected_balance":610,"projected_margin":610}},
    {"name":"same-day start uses active population, group production and ceil",
     "in":{"starts_on":"2026-01-11","mixture_starts_on":"2026-01-11",
       "historical_bird_days":0,"active_birds":3,"available_feed_kg":1},
     "out":{"available_feed_kg":1,"historical_bird_days":0,"consumed_kg":0,"remaining_kg":1,
       "current_active_birds":3,"remaining_days":4,"projected_horizon_days":4,
       "expected_end_exclusive":"2026-01-15","weighted_average_birds":3,
       "expected_units":16,"projected_revenue":48,"projected_balance":-62,"projected_margin":-62}},
    {"name":"empty population leaves horizon unknown",
     "in":{"historical_bird_days":0,"active_birds":0},
     "out":{"historical_bird_days":0,"consumed_kg":0,"remaining_kg":12,
       "current_active_birds":0,"remaining_days":null,"projected_horizon_days":null,
       "expected_end_exclusive":null,"weighted_average_birds":0,
       "expected_units":0,"projected_revenue":0,"projected_balance":-110,"projected_margin":-110}},
    {"name":"departed birds preserve historical average but not horizon",
     "in":{"active_birds":0},
     "out":{"current_active_birds":0,"remaining_days":null,"projected_horizon_days":null,
       "expected_end_exclusive":null,"expected_units":0,"projected_revenue":0,
       "projected_balance":-110,"projected_margin":-110}},
    {"name":"exact exhaustion before no-active branch",
     "in":{"available_feed_kg":1.5,"active_birds":0},
     "out":{"available_feed_kg":1.5,"remaining_kg":0,"current_active_birds":0,
       "remaining_days":0,"projected_horizon_days":10,"expected_end_exclusive":"2026-01-11",
       "expected_units":40,"projected_revenue":120,"projected_balance":10,"projected_margin":10}},
    {"name":"overconsumption is not capped; remaining feed is clamped",
     "in":{"available_feed_kg":1},
     "out":{"available_feed_kg":1,"remaining_kg":0,"remaining_days":0,
       "projected_horizon_days":10,"expected_end_exclusive":"2026-01-11",
       "expected_units":40,"projected_revenue":120,"projected_balance":10,"projected_margin":10}},
    {"name":"legitimate zero price, production and costs",
     "in":{"expected_unit_price":0,"production_per_day":0,"feed_cost":0,"other_costs":0},
     "out":{"expected_units":0,"projected_revenue":0,"projected_total_cost":0,
       "projected_balance":0,"projected_margin":0}},
    {"name":"zero price does not erase units",
     "in":{"expected_unit_price":0},
     "out":{"projected_revenue":0,"projected_balance":-110,"projected_margin":-110}},
    {"name":"pre-start as-of preserves legacy zero clamp",
     "in":{"starts_on":"2026-01-20","mixture_starts_on":"2026-01-20",
       "historical_bird_days":0,"available_feed_kg":0.1},
     "out":{"available_feed_kg":0.1,"historical_bird_days":0,"consumed_kg":0,
       "remaining_kg":0.1,"remaining_days":1,"projected_horizon_days":0,
       "expected_end_exclusive":"2026-01-12","weighted_average_birds":1,
       "expected_units":0,"projected_revenue":0,"projected_balance":-110,"projected_margin":-110}},
    {"name":"legacy NaN price is not silently converted to a new rejection",
     "in":{"expected_unit_price":"NaN"},
     "out":{"projected_revenue":"NaN","projected_balance":"NaN","projected_margin":"NaN"}},
    {"name":"legacy positive infinite price propagates",
     "in":{"expected_unit_price":"Infinity"},
     "out":{"projected_revenue":"Infinity","projected_balance":"Infinity","projected_margin":"Infinity"}}
  ]'::jsonb) loop
    args := inputs || (test_case->'in');
    actual := economics_v2.calculate_group_posture_projection(
      (args->>'as_of')::date, (args->>'starts_on')::date,
      (args->>'mixture_starts_on')::date, (args->>'mixture_count')::integer,
      (args->>'available_feed_kg')::numeric, (args->>'feed_cost')::numeric,
      (args->>'historical_bird_days')::numeric, (args->>'active_birds')::integer,
      (args->>'expected_unit_price')::numeric, (args->>'production_per_day')::numeric,
      (args->>'feed_rate_kg_per_bird_day')::numeric, (args->>'other_costs')::numeric);
    expected := baseline || (test_case->'out');
    if actual is distinct from expected then
      raise exception 'Literal oracle mismatch (%): expected %, got %', test_case->>'name', expected, actual;
    end if;
    if actual is distinct from economics_v2.calculate_group_posture_projection(
      (args->>'as_of')::date, (args->>'starts_on')::date,
      (args->>'mixture_starts_on')::date, (args->>'mixture_count')::integer,
      (args->>'available_feed_kg')::numeric, (args->>'feed_cost')::numeric,
      (args->>'historical_bird_days')::numeric, (args->>'active_birds')::integer,
      (args->>'expected_unit_price')::numeric, (args->>'production_per_day')::numeric,
      (args->>'feed_rate_kg_per_bird_day')::numeric, (args->>'other_costs')::numeric) then
      raise exception 'Repeated explicit inputs changed result: %', test_case->>'name';
    end if;
  end loop;

  -- Invalid legacy assumptions/cardinality, structural NULLs and native errors.
  for test_case in select value from pg_catalog.jsonb_array_elements('[
    {"in":{"mixture_count":0},"state":"23514"},
    {"in":{"mixture_count":2},"state":"23514"},
    {"in":{"available_feed_kg":0},"state":"23514"},
    {"in":{"available_feed_kg":-1},"state":"23514"},
    {"in":{"mixture_starts_on":"2026-01-02"},"state":"22023"},
    {"in":{"expected_unit_price":-1},"state":"22023"},
    {"in":{"production_per_day":-1},"state":"22023"},
    {"in":{"feed_rate_kg_per_bird_day":0},"state":"22023"},
    {"in":{"feed_rate_kg_per_bird_day":-1},"state":"22023"},
    {"in":{"other_costs":-1},"state":"22023"},
    {"in":{"expected_unit_price":"-Infinity"},"state":"22023"},
    {"in":{"as_of":null},"state":"22023"},
    {"in":{"starts_on":null},"state":"22023"},
    {"in":{"mixture_starts_on":null},"state":"22023"},
    {"in":{"mixture_count":null},"state":"22023"},
    {"in":{"available_feed_kg":null},"state":"22023"},
    {"in":{"feed_cost":null},"state":"22023"},
    {"in":{"historical_bird_days":null},"state":"22023"},
    {"in":{"active_birds":null},"state":"22023"},
    {"in":{"expected_unit_price":null},"state":"22023"},
    {"in":{"production_per_day":null},"state":"22023"},
    {"in":{"feed_rate_kg_per_bird_day":null},"state":"22023"},
    {"in":{"other_costs":null},"state":"22023"},
    {"in":{"available_feed_kg":"NaN"},"state":"0A000"},
    {"in":{"available_feed_kg":"Infinity"},"state":"0A000"},
    {"in":{"feed_rate_kg_per_bird_day":"NaN"},"state":"0A000"},
    {"in":{"as_of":"infinity"},"state":"22008"},
    {"in":{"starts_on":"-infinity","mixture_starts_on":"-infinity"},"state":"22008"},
    {"in":{"available_feed_kg":214748367},"state":"22003"}
  ]'::jsonb) loop
    args := inputs || (test_case->'in');
    state := null;
    begin
      perform economics_v2.calculate_group_posture_projection(
        (args->>'as_of')::date, (args->>'starts_on')::date,
        (args->>'mixture_starts_on')::date, (args->>'mixture_count')::integer,
        (args->>'available_feed_kg')::numeric, (args->>'feed_cost')::numeric,
        (args->>'historical_bird_days')::numeric, (args->>'active_birds')::integer,
        (args->>'expected_unit_price')::numeric, (args->>'production_per_day')::numeric,
        (args->>'feed_rate_kg_per_bird_day')::numeric, (args->>'other_costs')::numeric);
    exception when others then
      get stacked diagnostics state = returned_sqlstate;
    end;
    if state is distinct from test_case->>'state' then
      raise exception 'Wrong SQLSTATE for %: expected %, got %', test_case->'in', test_case->>'state', state;
    end if;
  end loop;

  -- Supply today's date externally: the producer must not consult current_date.
  -- Same-day zero history, 1 bird, 1 kg, 1 kg/bird/day, 2 eggs/day at 3 =>6.
  actual := economics_v2.calculate_group_posture_projection(
    current_date, current_date, current_date, 1, 1, 7, 0, 1, 3, 2, 1, 0);
  expected := '{"purpose_code":"postura","production_basis":"good_eggs",
    "available_feed_kg":1,"historical_bird_days":0,"consumed_kg":0,
    "remaining_kg":1,"current_active_birds":1,"remaining_days":1,
    "projected_horizon_days":1,"weighted_average_birds":1,"expected_units":2,
    "projected_revenue":6,"projected_total_cost":7,"projected_balance":-1,
    "projected_margin":-1}'::jsonb || pg_catalog.jsonb_build_object(
      'as_of',current_date,'expected_end_exclusive',current_date+1);
  if actual is distinct from expected then
    raise exception 'Explicit current-date oracle mismatch: %', actual;
  end if;
end;
$fixture$;

-- proof_scope=private_projection_kernel_only
-- Authored, not executed: no PASS, observed RED or integration evidence claimed.
-- Human must capture missing-function 42883, then separately approve producer/install.
-- Persisted scenarios, adapters, HTTP, production, concurrency and review: pending/not proven.
-- Structural guards and IMMUTABLE metadata are bounded evidence, not a security proof.
rollback;
