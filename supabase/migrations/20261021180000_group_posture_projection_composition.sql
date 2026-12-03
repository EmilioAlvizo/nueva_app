-- Private source composition; frozen group_economics_posture_projection_composition_test.sql364.
-- Author only: parent controls Sandbox installation and byte-exact body verification.
-- Complete-unit forecast: fixture364 + complete producer<=240 + reused canonical17 <=621, MAX800.
-- Existing APIs outside this new-code count: population+fold307, feed178, kernel141;
-- setup-only financial316/tracking396. No dependency body is copied, replaced or reinstalled.
begin;

-- Catalog-only preflight: never execute a dependency or infer qualification from a business call.
do $preflight$
declare d record;
begin
  if exists (
    select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace
    where n.nspname='economics_v2' and p.proname='project_group_posture_financial_period'
  ) then
    raise exception using errcode='55000',message='Posture projection composition name already exists';
  end if;
  for d in select * from (values
    ('economics_v2.read_group_posture_feed_source(uuid,uuid)','s',
      array['p_granja_id','p_period_id'],array['search_path=""','TimeZone=UTC']),
    ('economics_v2.read_group_posture_population_source(uuid,uuid)','s',
      array['p_granja_id','p_period_id'],array['search_path=""','TimeZone=UTC']),
    ('economics_v2.fold_group_posture_population_history(jsonb,jsonb,date,date)','i',
      array['p_origin','p_changes','p_starts_on','p_as_of'],array['search_path=""','TimeZone=UTC']),
    ('economics_v2.calculate_group_posture_projection(date,date,date,integer,numeric,numeric,numeric,integer,numeric,numeric,numeric,numeric)','i',
      array['p_as_of','p_starts_on','p_mixture_starts_on','p_mixture_count','p_available_feed_kg',
        'p_feed_cost','p_historical_bird_days','p_active_birds','p_expected_unit_price',
        'p_production_per_day','p_feed_rate_kg_per_bird_day','p_other_costs'],array['search_path=""']),
    ('economics_v2.canonical_group_request(jsonb)','i',array['p_value'],array['search_path=""'])
  ) x(signature,volatility,arg_names,settings) loop
    if not exists (
      select 1 from pg_catalog.pg_proc p
      where p.oid=pg_catalog.to_regprocedure(d.signature)
        and p.proowner='postgres'::pg_catalog.regrole and not p.prosecdef
        and p.provolatile::text=d.volatility and p.prokind='f'
        and p.prolang=(select oid from pg_catalog.pg_language where lanname='plpgsql')
        and p.prorettype='jsonb'::pg_catalog.regtype and not p.proretset and not p.proisstrict
        and p.pronargs=pg_catalog.cardinality(d.arg_names) and p.proargnames=d.arg_names
        and p.proargmodes is null and p.pronargdefaults=0 and p.provariadic=0
        and p.proconfig=d.settings
        and (select count(*)=1 from pg_catalog.pg_proc q
          where q.pronamespace=p.pronamespace and q.proname=p.proname)
        and not exists (
          select 1 from pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a
          where a.grantee<>p.proowner
        )
        and not pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE')
        and not pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE')
        and not pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE')
        and pg_catalog.has_function_privilege('postgres',p.oid,'EXECUTE')
    ) then
      raise exception using errcode='55000',
        message='Missing or incompatible posture composition dependency: '||d.signature;
    end if;
  end loop;
end;
$preflight$;

create function economics_v2.project_group_posture_financial_period(
  p_granja_id uuid,
  p_period_id uuid,
  p_expected_unit_price numeric,
  p_production_per_day numeric,
  p_feed_rate_kg_per_bird_day numeric,
  p_other_costs numeric
) returns jsonb
language plpgsql stable security invoker called on null input
set search_path='' set timezone='UTC' as $$
declare
  v_feed jsonb;
  v_population jsonb;
  v_feed_source jsonb;
  v_population_source jsonb;
  v_period jsonb;
  v_assumptions jsonb;
  v_metrics jsonb;
  v_snapshot jsonb;
  v_key text;
  v_coherent boolean;
begin
  -- Authorization and all source reads inherit this STABLE caller-statement MVCC snapshot.
  -- Refusal order is frozen; no assumption check or exception handler precedes either reader.
  v_feed:=economics_v2.read_group_posture_feed_source(p_granja_id,p_period_id);
  v_population:=economics_v2.read_group_posture_population_source(p_granja_id,p_period_id);
  v_feed_source:=v_feed->'source_snapshot';
  v_population_source:=v_population->'source_snapshot';
  v_period:=v_population_source->'period';

  -- Compare COMPLETE common rows, then bind direct context identities to those actual rows.
  -- This is a coherence boundary, not a replacement for either qualified source validator.
  v_coherent:=v_feed->>'context_version'='group-posture-feed-source-context.v1'
    and v_population->>'context_version'='group-posture-population-source-context.v1'
    and pg_catalog.jsonb_typeof(v_feed->'actor_id')='string'
    and v_feed->'actor_id'=v_population->'actor_id'
    and v_feed->'granja_id'=pg_catalog.to_jsonb(p_granja_id)
    and v_population->'granja_id'=pg_catalog.to_jsonb(p_granja_id)
    and v_feed->'period_id'=pg_catalog.to_jsonb(p_period_id)
    and v_population->'period_id'=pg_catalog.to_jsonb(p_period_id)
    and v_feed->'mixture_id'=v_population->'mixture_id'
    and v_population->'period_id'=v_period->'id'
    and v_population->'granja_id'=v_period->'granja_id'
    and v_population->'group_id'=v_period->'group_id'
    and v_population->'purpose_id'=v_period->'purpose_id'
    and v_population->'mixture_id'=v_period->'mixture_id'
    and v_population->'starts_on'=v_period->'starts_on'
    and v_population->'group_id'=v_population_source#>'{group,id}'
    and v_population->'granja_id'=v_population_source#>'{group,granja_id}'
    and v_population->'purpose_id'=v_population_source#>'{purpose,id}'
    and v_population->'granja_id'=v_population_source#>'{purpose,granja_id}'
    and v_population_source#>>'{purpose,codigo_calculo}'='postura'
    and v_population->'mixture_id'=v_population_source#>'{mixture,id}'
    and v_population->'granja_id'=v_population_source#>'{mixture,granja_id}'
    and v_population->'group_id'=v_population_source#>'{mixture,grupo_id}'
    and v_population->'starts_on'=v_population_source#>'{mixture,fecha_inicio}';
  foreach v_key in array array['period','group','purpose','mixture'] loop
    v_coherent:=v_coherent
      and pg_catalog.jsonb_typeof(v_feed_source->v_key)='object'
      and (v_feed_source->v_key)=(v_population_source->v_key);
  end loop;
  if v_coherent is distinct from true then
    raise exception using errcode='23514',message='Invalid Group economics read',
      detail=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
        'code','invariant_violation','field','period_id','entity_id',p_period_id)::text;
  end if;

  -- Population.as_of is its existing single server-UTC clock sample; add no second clock.
  -- Feed internally uses transaction UTC current_date: no midnight-race immunity is claimed.
  -- Do not clamp history/as_of at a financial close or replace covered active birds with zero.
  -- The actual kernel owns assumption/null/native nonfinite validation; propagate every error.
  v_metrics:=economics_v2.calculate_group_posture_projection(
    p_as_of=>(v_population->>'as_of')::date,
    p_starts_on=>(v_population->>'starts_on')::date,
    p_mixture_starts_on=>(v_feed_source#>>'{mixture,fecha_inicio}')::date,
    p_mixture_count=>(v_feed->>'mixture_count')::integer,
    p_available_feed_kg=>(v_feed->>'quantity_kg')::numeric,
    p_feed_cost=>(v_feed->>'total_cost')::numeric,
    p_historical_bird_days=>(v_population->>'historical_bird_days')::numeric,
    p_active_birds=>(v_population->>'current_active_birds')::integer,
    p_expected_unit_price=>p_expected_unit_price,
    p_production_per_day=>p_production_per_day,
    p_feed_rate_kg_per_bird_day=>p_feed_rate_kg_per_bird_day,
    p_other_costs=>p_other_costs
  );
  v_assumptions:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
    'expected_unit_price',p_expected_unit_price,
    'production_per_day',p_production_per_day,
    'feed_rate_kg_per_bird_day',p_feed_rate_kg_per_bird_day,
    'other_costs',p_other_costs
  ));
  -- Retain both complete source contexts, including their full snapshots and digests.
  -- Numeric canonicalization is recursive; nested typed source clocks were serialized in UTC.
  v_snapshot:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
    'source_version','group-posture-projection-source.v1',
    'feed_context',v_feed,'population_context',v_population,
    'assumptions',v_assumptions,'metrics',v_metrics
  ));
  return pg_catalog.jsonb_build_object(
    'context_version','group-posture-projection-context.v1',
    'actor_id',v_population->'actor_id','granja_id',v_population->'granja_id',
    'period_id',v_population->'period_id','group_id',v_population->'group_id',
    'purpose_id',v_population->'purpose_id','mixture_id',v_population->'mixture_id',
    'starts_on',v_population->'starts_on','as_of',v_population->'as_of',
    'assumptions',v_assumptions,'metrics',v_metrics,'source_snapshot',v_snapshot,
    'source_digest',pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_snapshot::text,'UTF8')),'hex')
  );
end;
$$;

alter function economics_v2.project_group_posture_financial_period(uuid,uuid,numeric,numeric,numeric,numeric)
  owner to postgres;
revoke all on function economics_v2.project_group_posture_financial_period(uuid,uuid,numeric,numeric,numeric,numeric)
  from public,anon,authenticated,service_role;
-- Only this private function is added. No source/persistence/trigger/public API permissions change.
-- Current provenance is not a future fence; multiday, HTTP, production and concurrency proof pending.
commit;
