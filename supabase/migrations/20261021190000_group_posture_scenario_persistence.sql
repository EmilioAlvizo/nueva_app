-- Private scenario persistence; frozen group_economics_posture_scenario_persistence_test.sql444.
-- Author only. Parent installs ONLY in Sandbox, then compares ALL3 prosrc bodies byte-exactly.
-- Whole unit898: fixture444 + complete407 + canonical17/error8/actor22; ceiling950, producer reserve430.
-- Composer175/feed178/population+fold307/kernel141 are qualified APIs, not copied new helpers.
begin;
do $preflight$
declare d record;
begin
  if pg_catalog.to_regclass('economics_v2.group_posture_scenarios') is not null or exists (
    select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace
    where n.nspname='economics_v2' and p.proname in (
      'guard_group_posture_scenario','save_group_posture_scenario','read_latest_group_posture_scenario')
  ) then raise exception using errcode='55000',message='Posture scenario name already exists'; end if;
  for d in select * from (values
    ('economics_v2.project_group_posture_financial_period(uuid,uuid,numeric,numeric,numeric,numeric)','jsonb','s',
      array['p_granja_id','p_period_id','p_expected_unit_price','p_production_per_day','p_feed_rate_kg_per_bird_day','p_other_costs'],array['search_path=""','TimeZone=UTC']),
    ('economics_v2.assert_group_posture_population_actor(uuid)','uuid','v',array['p_granja_id'],array['search_path=""']),
    ('economics_v2.canonical_group_request(jsonb)','jsonb','i',array['p_value'],array['search_path=""']),
    ('economics_v2.raise_group_writer_error(text,text,text,uuid)','void','v',array['p_state','p_code','p_field','p_entity'],array['search_path=""'])
  ) x(signature,result_type,volatility,arg_names,settings) loop
    if not exists (select 1 from pg_catalog.pg_proc p where p.oid=pg_catalog.to_regprocedure(d.signature)
      and p.proowner='postgres'::pg_catalog.regrole and not p.prosecdef and p.provolatile::text=d.volatility
      and p.prokind='f' and p.prolang=(select oid from pg_catalog.pg_language where lanname='plpgsql')
      and p.prorettype=d.result_type::pg_catalog.regtype and not p.proretset and not p.proisstrict
      and p.pronargs=pg_catalog.cardinality(d.arg_names) and p.proargnames=d.arg_names and p.proargmodes is null
      and p.pronargdefaults=0 and p.provariadic=0 and p.proconfig=d.settings
      and (select count(*)=1 from pg_catalog.pg_proc q where q.pronamespace=p.pronamespace and q.proname=p.proname)
      and not exists(select 1 from pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a where a.grantee<>p.proowner)
      and not pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE')
      and not pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE')
      and not pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE')
      and pg_catalog.has_function_privilege('postgres',p.oid,'EXECUTE')) then
      raise exception using errcode='55000',message='Missing or incompatible posture scenario dependency: '||d.signature;
    end if;
  end loop;
  if not exists(select 1 from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('auth.uid()')
    and prorettype='uuid'::pg_catalog.regtype and prokind='f' and pronargs=0)
    or pg_catalog.to_regclass('economics_v2.group_posture_financial_periods') is null then
    raise exception using errcode='55000',message='Missing posture scenario identity dependency';
  end if;
end;
$preflight$;
create table economics_v2.group_posture_scenarios (
  id uuid primary key,
  granja_id uuid not null references public.granjas(id),
  period_id uuid not null references economics_v2.group_posture_financial_periods(id),
  calculation_version text not null,
  assumptions jsonb not null,
  saved_projection jsonb not null,
  note text,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null,
  check(calculation_version<>''),
  check(pg_catalog.jsonb_typeof(assumptions)='object' and pg_catalog.jsonb_typeof(saved_projection)='object'),
  check(pg_catalog.isfinite(created_at))
);
alter table economics_v2.group_posture_scenarios owner to postgres;
create index group_posture_scenarios_latest_idx on economics_v2.group_posture_scenarios
  (granja_id,period_id,calculation_version,created_at desc,id desc);
create index group_posture_scenarios_period_idx on economics_v2.group_posture_scenarios(period_id);
create index group_posture_scenarios_actor_idx on economics_v2.group_posture_scenarios(created_by);
alter table economics_v2.group_posture_scenarios enable row level security;
alter table economics_v2.group_posture_scenarios force row level security;
revoke all on table economics_v2.group_posture_scenarios from public,anon,authenticated,service_role;
comment on table economics_v2.group_posture_scenarios is
  'Private latest-compatible assumptions and SAVED provenance; READ recomputes current sources. No Cycle import.';

create function economics_v2.guard_group_posture_scenario()
returns trigger language plpgsql volatile security invoker called on null input
set search_path='' set timezone='UTC' as $$
declare
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_stored economics_v2.group_posture_scenarios%rowtype;
  v_actor uuid;
  v_projection jsonb;
  v_source jsonb;
  v_assumptions jsonb;
  v_values numeric[];
  v_keys text[]:=array['expected_unit_price','production_per_day','feed_rate_kg_per_bird_day','other_costs'];
  v_context jsonb;
  v_ok boolean;
begin
  if tg_op='TRUNCATE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',null);
  elsif tg_op='DELETE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',old.id);
  end if;
  if tg_when='AFTER' then
    -- VOLATILE sees the written row. Do not recompose or treat a caller hash as authority.
    select s.* into v_stored from economics_v2.group_posture_scenarios s where s.id=new.id;
    if not found or v_stored is distinct from new then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',new.id);
    end if;
    select p.* into v_period from economics_v2.group_posture_financial_periods p where p.id=new.period_id and p.granja_id=new.granja_id;
    if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',new.id); end if;
    begin
      v_projection:=new.saved_projection; v_source:=v_projection->'source_snapshot';
      v_assumptions:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
        'expected_unit_price',(new.assumptions->>'expected_unit_price')::numeric,
        'production_per_day',(new.assumptions->>'production_per_day')::numeric,
        'feed_rate_kg_per_bird_day',(new.assumptions->>'feed_rate_kg_per_bird_day')::numeric,
        'other_costs',(new.assumptions->>'other_costs')::numeric));
      v_ok:=new.calculation_version='group-posture-scenario.v1' and new.created_by=auth.uid()
        and new.created_at=pg_catalog.transaction_timestamp() and new.note is not distinct from nullif(pg_catalog.btrim(new.note),'')
        and new.assumptions ?& v_keys and new.assumptions-v_keys='{}'::jsonb
        and v_projection=pg_catalog.jsonb_build_object('context_version','group-posture-projection-context.v1',
          'actor_id',new.created_by,'granja_id',new.granja_id,'period_id',new.period_id,'group_id',v_period.group_id,
          'purpose_id',v_period.purpose_id,'mixture_id',v_period.mixture_id,'starts_on',v_period.starts_on,
          'as_of',v_source#>'{population_context,as_of}','assumptions',v_assumptions,'metrics',v_source->'metrics',
          'source_snapshot',v_source,'source_digest',pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_source::text,'UTF8')),'hex'))
        and v_source->>'source_version'='group-posture-projection-source.v1'
        and v_source->'assumptions'=v_assumptions and v_source->'metrics'=v_projection->'metrics'
        and (v_source::text)=(economics_v2.canonical_group_request(v_source)::text)
        and v_projection->>'source_digest'=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_source::text,'UTF8')),'hex');
      for v_context in select value from pg_catalog.jsonb_array_elements(pg_catalog.jsonb_build_array(v_source->'feed_context',v_source->'population_context')) loop
        v_ok:=v_ok and v_context @> pg_catalog.jsonb_build_object('actor_id',new.created_by,'granja_id',new.granja_id,'period_id',new.period_id,'mixture_id',v_period.mixture_id)
          and v_context->>'source_digest'=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to((v_context->'source_snapshot')::text,'UTF8')),'hex');
      end loop;
    exception when data_exception then v_ok:=false;
    end;
    if v_ok is distinct from true then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',new.id);
    end if;
    return new;
  end if;
  -- Entry checks precede derivation; no GUC, SQL-role or trigger-depth internal bypass.
  if tg_op='INSERT' then
    if new.id is not null or new.calculation_version is not null or new.saved_projection is not null
      or new.created_by is not null or new.created_at is not null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',null);
    end if;
  elsif row(new.id,new.granja_id,new.period_id,new.calculation_version,new.saved_projection,new.created_by,new.created_at)
    is distinct from row(old.id,old.granja_id,old.period_id,old.calculation_version,old.saved_projection,old.created_by,old.created_at)
    or old.calculation_version<>'group-posture-scenario.v1' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',old.id);
  end if;
  v_actor:=economics_v2.assert_group_posture_population_actor(new.granja_id);
  if new.period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  select p.* into v_period from economics_v2.group_posture_financial_periods p where p.id=new.period_id and p.granja_id=new.granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',new.period_id); end if;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',new.granja_id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||new.granja_id::text,0));
  perform m.id from public.mezcla m where m.id=v_period.mixture_id and m.granja_id=new.granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',new.period_id); end if;
  select p.* into v_period from economics_v2.group_posture_financial_periods p where p.id=new.period_id and p.granja_id=new.granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',new.period_id); end if;
  v_actor:=economics_v2.assert_group_posture_population_actor(new.granja_id);
  if new.assumptions is null or pg_catalog.jsonb_typeof(new.assumptions)<>'object' then
    raise exception using errcode='22023',message='Projection assumptions must be an object';
  end if;
  if not (new.assumptions ?& v_keys) or new.assumptions-v_keys<>'{}'::jsonb then
    raise exception using errcode='22023',message='Projection assumptions must be numeric';
  end if;
  begin
    v_values:=array[(new.assumptions->>'expected_unit_price')::numeric,(new.assumptions->>'production_per_day')::numeric,
      (new.assumptions->>'feed_rate_kg_per_bird_day')::numeric,(new.assumptions->>'other_costs')::numeric];
  exception when invalid_text_representation or numeric_value_out_of_range then
    raise exception using errcode='22023',message='Projection assumptions must be numeric';
  end;
  if pg_catalog.array_position(v_values,null::numeric) is not null then
    raise exception using errcode='22023',message='Projection assumptions must be numeric';
  end if;
  -- Exactly one actual composer call per row derivation, all source/native errors unchanged.
  new.saved_projection:=economics_v2.project_group_posture_financial_period(
    new.granja_id,new.period_id,v_values[1],v_values[2],v_values[3],v_values[4]);
  if tg_op='INSERT' then new.id:=pg_catalog.gen_random_uuid(); end if;
  new.calculation_version:='group-posture-scenario.v1';
  new.assumptions:=economics_v2.canonical_group_request(new.assumptions);
  new.note:=nullif(pg_catalog.btrim(new.note),'');
  -- Deliberate legacy reset, not original-creation preservation plus new updated fields.
  new.created_by:=v_actor; new.created_at:=pg_catalog.transaction_timestamp();
  return new;
end;
$$;

create function economics_v2.save_group_posture_scenario(
  p_granja_id uuid,p_period_id uuid,p_assumptions jsonb,p_note text
) returns jsonb language plpgsql volatile security invoker called on null input
set search_path='' set timezone='UTC' as $$
declare
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_previous economics_v2.group_posture_scenarios%rowtype;
  v_written economics_v2.group_posture_scenarios%rowtype;
  v_stored economics_v2.group_posture_scenarios%rowtype;
  v_actor uuid;
  v_projection jsonb; v_source jsonb; v_feed jsonb; v_population jsonb; v_assumptions jsonb;
  v_context jsonb; v_key text; v_check record; v_ok boolean;
begin
  v_actor:=economics_v2.assert_group_posture_population_actor(p_granja_id);
  if p_period_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null); end if;
  select p.* into v_period from economics_v2.group_posture_financial_periods p where p.id=p_period_id and p.granja_id=p_granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',p_granja_id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_granja_id::text,0));
  perform m.id from public.mezcla m where m.id=v_period.mixture_id and m.granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  select p.* into v_period from economics_v2.group_posture_financial_periods p where p.id=p_period_id and p.granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  select s.* into v_previous from economics_v2.group_posture_scenarios s where s.granja_id=p_granja_id and s.period_id=p_period_id
    and s.calculation_version='group-posture-scenario.v1' and s.assumptions ? 'feed_rate_kg_per_bird_day'
    order by s.created_at desc,s.id desc limit 1 for update;
  v_actor:=economics_v2.assert_group_posture_population_actor(p_granja_id);
  if v_previous.id is not null then
    -- Validate SELECTED saved provenance, not current sources; never silently overwrite corruption.
    begin
      v_projection:=v_previous.saved_projection; v_source:=v_projection->'source_snapshot';
      v_feed:=v_source->'feed_context'; v_population:=v_source->'population_context';
      v_assumptions:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
        'expected_unit_price',(v_previous.assumptions->>'expected_unit_price')::numeric,'production_per_day',(v_previous.assumptions->>'production_per_day')::numeric,
        'feed_rate_kg_per_bird_day',(v_previous.assumptions->>'feed_rate_kg_per_bird_day')::numeric,'other_costs',(v_previous.assumptions->>'other_costs')::numeric));
      v_ok:=v_previous.assumptions ?& array['expected_unit_price','production_per_day','feed_rate_kg_per_bird_day','other_costs']
        and v_previous.assumptions-array['expected_unit_price','production_per_day','feed_rate_kg_per_bird_day','other_costs']='{}'::jsonb
        and not exists(select 1 from pg_catalog.jsonb_each(v_assumptions) where value='null'::jsonb)
        and v_previous.note is not distinct from nullif(pg_catalog.btrim(v_previous.note),'')
        and pg_catalog.isfinite(v_previous.created_at) and v_previous.created_at<=pg_catalog.clock_timestamp()
        and v_projection=pg_catalog.jsonb_build_object('context_version','group-posture-projection-context.v1',
          'actor_id',v_previous.created_by,'granja_id',p_granja_id,'period_id',p_period_id,'group_id',v_period.group_id,
          'purpose_id',v_period.purpose_id,'mixture_id',v_period.mixture_id,'starts_on',v_period.starts_on,'as_of',v_population->'as_of',
          'assumptions',v_assumptions,'metrics',v_source->'metrics','source_snapshot',v_source,
          'source_digest',pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_source::text,'UTF8')),'hex'))
        and (v_source::text)=(economics_v2.canonical_group_request(v_source)::text)
        and v_source->>'source_version'='group-posture-projection-source.v1' and v_source->'assumptions'=v_assumptions
        and v_feed->>'context_version'='group-posture-feed-source-context.v1' and v_population->>'context_version'='group-posture-population-source-context.v1';
      for v_check in select * from (values
        (v_source,array['source_version','feed_context','population_context','assumptions','metrics']),
        (v_feed,array['context_version','actor_id','granja_id','period_id','mixture_id','mixture_count','component_count','quantity_kg','total_cost','source_snapshot','source_digest']),
        (v_population,array['context_version','actor_id','granja_id','period_id','group_id','purpose_id','mixture_id','starts_on','as_of','historical_bird_days','current_active_birds','tracking_id','activated_on','activated_at','origin_digest','tracking_version','source_snapshot','source_digest']),
        (v_feed->'source_snapshot',array['source_version','period','group','purpose','mixture','components']),
        (v_population->'source_snapshot',array['source_version','period','group','purpose','type','mixture','tracking','changes','reconciliation']),
        (v_source->'metrics',array['purpose_code','production_basis','as_of','available_feed_kg','historical_bird_days','consumed_kg','remaining_kg','current_active_birds','remaining_days','projected_horizon_days','expected_end_exclusive','weighted_average_birds','expected_units','projected_revenue','projected_total_cost','projected_balance','projected_margin'])) x(doc,keys) loop
        v_ok:=v_ok and pg_catalog.jsonb_typeof(v_check.doc)='object' and v_check.doc ?& v_check.keys and v_check.doc-v_check.keys='{}'::jsonb;
      end loop;
      for v_context in select value from pg_catalog.jsonb_array_elements(pg_catalog.jsonb_build_array(v_feed,v_population)) loop
        v_ok:=v_ok and v_context @> pg_catalog.jsonb_build_object('actor_id',v_previous.created_by,'granja_id',p_granja_id,'period_id',p_period_id,'mixture_id',v_period.mixture_id)
          and v_context->>'source_digest'=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to((v_context->'source_snapshot')::text,'UTF8')),'hex');
      end loop;
      foreach v_key in array array['period','group','purpose','mixture'] loop
        v_ok:=v_ok and pg_catalog.jsonb_typeof(v_feed#>array['source_snapshot',v_key])='object'
          and v_feed#>array['source_snapshot',v_key]=v_population#>array['source_snapshot',v_key];
      end loop;
      v_ok:=v_ok and v_population @> pg_catalog.jsonb_build_object('group_id',v_period.group_id,'purpose_id',v_period.purpose_id,'starts_on',v_period.starts_on)
        and v_feed#>>'{source_snapshot,source_version}'='group-posture-feed-source.v1'
        and v_population#>>'{source_snapshot,source_version}'='group-posture-population-source.v1'
        and v_source#>>'{metrics,purpose_code}'='postura' and v_source#>>'{metrics,production_basis}'='good_eggs'
        and v_source#>'{metrics,as_of}'=v_population->'as_of' and v_source#>'{metrics,available_feed_kg}'=v_feed->'quantity_kg'
        and v_source#>'{metrics,current_active_birds}'=v_population->'current_active_birds'
        and v_source#>'{metrics,historical_bird_days}'=v_population->'historical_bird_days'
        and pg_catalog.jsonb_typeof(v_feed#>'{source_snapshot,components}')='array'
        and pg_catalog.jsonb_typeof(v_population#>'{source_snapshot,changes}')='array'
        and pg_catalog.jsonb_typeof(v_population#>'{source_snapshot,reconciliation}')='array'
        and v_population->'tracking_id'=v_population#>'{source_snapshot,tracking,id}'
        and v_population->'activated_on'=v_population#>'{source_snapshot,tracking,activated_on}'
        and v_population->'activated_at'=v_population#>'{source_snapshot,tracking,activated_at}'
        and v_population->'origin_digest'=v_population#>'{source_snapshot,tracking,source_digest}'
        and v_population->'tracking_version'=v_population#>'{source_snapshot,tracking,version}'
        and v_population#>'{source_snapshot,period}' @> pg_catalog.jsonb_build_object('id',p_period_id,'granja_id',p_granja_id,'group_id',v_period.group_id,'purpose_id',v_period.purpose_id,'mixture_id',v_period.mixture_id,'starts_on',v_period.starts_on)
        and v_population#>'{source_snapshot,group}' @> pg_catalog.jsonb_build_object('id',v_period.group_id,'granja_id',p_granja_id)
        and v_population#>'{source_snapshot,purpose}' @> pg_catalog.jsonb_build_object('id',v_period.purpose_id,'granja_id',p_granja_id,'codigo_calculo','postura')
        and v_population#>'{source_snapshot,mixture}' @> pg_catalog.jsonb_build_object('id',v_period.mixture_id,'granja_id',p_granja_id,'grupo_id',v_period.group_id,'fecha_inicio',v_period.starts_on);
    exception when data_exception then v_ok:=false;
    end;
    if v_ok is distinct from true then perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',v_previous.id); end if;
  end if;
  -- Raw inputs only. The BEFORE guard owns the ONE composition and every derived/audit field.
  if v_previous.id is null then
    insert into economics_v2.group_posture_scenarios(granja_id,period_id,assumptions,note)
      values(p_granja_id,p_period_id,p_assumptions,p_note) returning * into v_written;
  else
    update economics_v2.group_posture_scenarios set assumptions=p_assumptions,note=p_note
      where id=v_previous.id returning * into v_written;
  end if;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',v_previous.id); end if;
  -- Fresh post-DML reread catches later AFTER mutation; RETURNING alone is insufficient.
  select s.* into v_stored from economics_v2.group_posture_scenarios s where s.id=v_written.id;
  if not found or v_stored is distinct from v_written or v_written.granja_id is distinct from p_granja_id
    or v_written.period_id is distinct from p_period_id or v_written.created_by is distinct from v_actor
    or v_written.assumptions is distinct from economics_v2.canonical_group_request(p_assumptions)
    or v_written.note is distinct from nullif(pg_catalog.btrim(p_note),'') then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','scenario_id',v_written.id);
  end if;
  return (pg_catalog.to_jsonb(v_stored)-'id')||pg_catalog.jsonb_build_object(
    'scenario_id',v_stored.id,'result_origin','saved_source','result',v_stored.saved_projection);
end;
$$;

create function economics_v2.read_latest_group_posture_scenario(p_granja_id uuid,p_period_id uuid)
returns jsonb language plpgsql stable security invoker called on null input
set search_path='' set timezone='UTC' as $$
declare
  v_actor uuid:=auth.uid();
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_saved economics_v2.group_posture_scenarios%rowtype;
  v_projection jsonb; v_source jsonb; v_feed jsonb; v_population jsonb; v_assumptions jsonb; v_result jsonb;
  v_context jsonb; v_key text; v_check record; v_ok boolean;
  v_state text:='42501'; v_code text:='forbidden'; v_field text:='granja_id'; v_entity uuid;
begin
  <<read_scenario>>
  begin
    if v_actor is not null and p_granja_id is null then v_state:='22023'; v_code:='invalid_request'; exit read_scenario; end if;
    if v_actor is null or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
      left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
      where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor','viewer'))) then exit read_scenario; end if;
    v_field:='period_id'; v_entity:=p_period_id;
    if p_period_id is null then v_state:='22023'; v_code:='invalid_request'; exit read_scenario; end if;
    select p.* into v_period from economics_v2.group_posture_financial_periods p where p.id=p_period_id and p.granja_id=p_granja_id;
    if not found then exit read_scenario; end if;
    select s.* into v_saved from economics_v2.group_posture_scenarios s where s.granja_id=p_granja_id and s.period_id=p_period_id
      and s.calculation_version='group-posture-scenario.v1' and s.assumptions ? 'feed_rate_kg_per_bird_day'
      order by s.created_at desc,s.id desc limit 1;
    if not found then return '[]'::jsonb; end if;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='scenario_id'; v_entity:=v_saved.id;
    -- Only stored-data validation is caught. Current source/kernel failures below propagate unchanged.
    begin
      v_projection:=v_saved.saved_projection; v_source:=v_projection->'source_snapshot';
      v_feed:=v_source->'feed_context'; v_population:=v_source->'population_context';
      v_assumptions:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
        'expected_unit_price',(v_saved.assumptions->>'expected_unit_price')::numeric,'production_per_day',(v_saved.assumptions->>'production_per_day')::numeric,
        'feed_rate_kg_per_bird_day',(v_saved.assumptions->>'feed_rate_kg_per_bird_day')::numeric,'other_costs',(v_saved.assumptions->>'other_costs')::numeric));
      v_ok:=v_saved.assumptions ?& array['expected_unit_price','production_per_day','feed_rate_kg_per_bird_day','other_costs']
        and v_saved.assumptions-array['expected_unit_price','production_per_day','feed_rate_kg_per_bird_day','other_costs']='{}'::jsonb
        and not exists(select 1 from pg_catalog.jsonb_each(v_assumptions) where value='null'::jsonb)
        and v_saved.note is not distinct from nullif(pg_catalog.btrim(v_saved.note),'')
        and pg_catalog.isfinite(v_saved.created_at) and v_saved.created_at<=pg_catalog.clock_timestamp()
        and v_projection=pg_catalog.jsonb_build_object('context_version','group-posture-projection-context.v1',
          'actor_id',v_saved.created_by,'granja_id',p_granja_id,'period_id',p_period_id,'group_id',v_period.group_id,
          'purpose_id',v_period.purpose_id,'mixture_id',v_period.mixture_id,'starts_on',v_period.starts_on,'as_of',v_population->'as_of',
          'assumptions',v_assumptions,'metrics',v_source->'metrics','source_snapshot',v_source,
          'source_digest',pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_source::text,'UTF8')),'hex'))
        and (v_source::text)=(economics_v2.canonical_group_request(v_source)::text)
        and v_source->>'source_version'='group-posture-projection-source.v1' and v_source->'assumptions'=v_assumptions
        and v_feed->>'context_version'='group-posture-feed-source-context.v1' and v_population->>'context_version'='group-posture-population-source-context.v1';
      for v_check in select * from (values
        (v_source,array['source_version','feed_context','population_context','assumptions','metrics']),
        (v_feed,array['context_version','actor_id','granja_id','period_id','mixture_id','mixture_count','component_count','quantity_kg','total_cost','source_snapshot','source_digest']),
        (v_population,array['context_version','actor_id','granja_id','period_id','group_id','purpose_id','mixture_id','starts_on','as_of','historical_bird_days','current_active_birds','tracking_id','activated_on','activated_at','origin_digest','tracking_version','source_snapshot','source_digest']),
        (v_feed->'source_snapshot',array['source_version','period','group','purpose','mixture','components']),
        (v_population->'source_snapshot',array['source_version','period','group','purpose','type','mixture','tracking','changes','reconciliation']),
        (v_source->'metrics',array['purpose_code','production_basis','as_of','available_feed_kg','historical_bird_days','consumed_kg','remaining_kg','current_active_birds','remaining_days','projected_horizon_days','expected_end_exclusive','weighted_average_birds','expected_units','projected_revenue','projected_total_cost','projected_balance','projected_margin'])) x(doc,keys) loop
        v_ok:=v_ok and pg_catalog.jsonb_typeof(v_check.doc)='object' and v_check.doc ?& v_check.keys and v_check.doc-v_check.keys='{}'::jsonb;
      end loop;
      for v_context in select value from pg_catalog.jsonb_array_elements(pg_catalog.jsonb_build_array(v_feed,v_population)) loop
        v_ok:=v_ok and v_context @> pg_catalog.jsonb_build_object('actor_id',v_saved.created_by,'granja_id',p_granja_id,'period_id',p_period_id,'mixture_id',v_period.mixture_id)
          and v_context->>'source_digest'=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to((v_context->'source_snapshot')::text,'UTF8')),'hex');
      end loop;
      foreach v_key in array array['period','group','purpose','mixture'] loop
        v_ok:=v_ok and pg_catalog.jsonb_typeof(v_feed#>array['source_snapshot',v_key])='object'
          and v_feed#>array['source_snapshot',v_key]=v_population#>array['source_snapshot',v_key];
      end loop;
      v_ok:=v_ok and v_population @> pg_catalog.jsonb_build_object('group_id',v_period.group_id,'purpose_id',v_period.purpose_id,'starts_on',v_period.starts_on)
        and v_feed#>>'{source_snapshot,source_version}'='group-posture-feed-source.v1'
        and v_population#>>'{source_snapshot,source_version}'='group-posture-population-source.v1'
        and v_source#>>'{metrics,purpose_code}'='postura' and v_source#>>'{metrics,production_basis}'='good_eggs'
        and v_source#>'{metrics,as_of}'=v_population->'as_of' and v_source#>'{metrics,available_feed_kg}'=v_feed->'quantity_kg'
        and v_source#>'{metrics,current_active_birds}'=v_population->'current_active_birds'
        and v_source#>'{metrics,historical_bird_days}'=v_population->'historical_bird_days'
        and pg_catalog.jsonb_typeof(v_feed#>'{source_snapshot,components}')='array'
        and pg_catalog.jsonb_typeof(v_population#>'{source_snapshot,changes}')='array'
        and pg_catalog.jsonb_typeof(v_population#>'{source_snapshot,reconciliation}')='array'
        and v_population->'tracking_id'=v_population#>'{source_snapshot,tracking,id}'
        and v_population->'activated_on'=v_population#>'{source_snapshot,tracking,activated_on}'
        and v_population->'activated_at'=v_population#>'{source_snapshot,tracking,activated_at}'
        and v_population->'origin_digest'=v_population#>'{source_snapshot,tracking,source_digest}'
        and v_population->'tracking_version'=v_population#>'{source_snapshot,tracking,version}'
        and v_population#>'{source_snapshot,period}' @> pg_catalog.jsonb_build_object('id',p_period_id,'granja_id',p_granja_id,'group_id',v_period.group_id,'purpose_id',v_period.purpose_id,'mixture_id',v_period.mixture_id,'starts_on',v_period.starts_on)
        and v_population#>'{source_snapshot,group}' @> pg_catalog.jsonb_build_object('id',v_period.group_id,'granja_id',p_granja_id)
        and v_population#>'{source_snapshot,purpose}' @> pg_catalog.jsonb_build_object('id',v_period.purpose_id,'granja_id',p_granja_id,'codigo_calculo','postura')
        and v_population#>'{source_snapshot,mixture}' @> pg_catalog.jsonb_build_object('id',v_period.mixture_id,'granja_id',p_granja_id,'grupo_id',v_period.group_id,'fecha_inicio',v_period.starts_on);
    exception when data_exception then v_ok:=false;
    end;
    if v_ok is distinct from true then exit read_scenario; end if;
    -- ONE STABLE composition in this calling-statement snapshot; saving actor need not equal reader.
    v_result:=economics_v2.project_group_posture_financial_period(p_granja_id,p_period_id,
      (v_saved.assumptions->>'expected_unit_price')::numeric,(v_saved.assumptions->>'production_per_day')::numeric,
      (v_saved.assumptions->>'feed_rate_kg_per_bird_day')::numeric,(v_saved.assumptions->>'other_costs')::numeric);
    return pg_catalog.jsonb_build_array((pg_catalog.to_jsonb(v_saved)-'id')||pg_catalog.jsonb_build_object(
      'scenario_id',v_saved.id,'result_origin','recomputed_source','result',v_result));
  end read_scenario;
  raise exception using errcode=v_state,message='Invalid Group economics read',
    detail=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;

alter function economics_v2.guard_group_posture_scenario() owner to postgres;
alter function economics_v2.save_group_posture_scenario(uuid,uuid,jsonb,text) owner to postgres;
alter function economics_v2.read_latest_group_posture_scenario(uuid,uuid) owner to postgres;
revoke all on function economics_v2.guard_group_posture_scenario(),
  economics_v2.save_group_posture_scenario(uuid,uuid,jsonb,text),
  economics_v2.read_latest_group_posture_scenario(uuid,uuid) from public,anon,authenticated,service_role;
create trigger group_posture_scenario_integrity before insert or update or delete
  on economics_v2.group_posture_scenarios for each row execute function economics_v2.guard_group_posture_scenario();
create trigger group_posture_scenario_truncate before truncate
  on economics_v2.group_posture_scenarios for each statement execute function economics_v2.guard_group_posture_scenario();
create trigger group_posture_scenario_verify after insert or update
  on economics_v2.group_posture_scenarios for each row execute function economics_v2.guard_group_posture_scenario();
-- Explicit lock prefix is not a universal feed fence or one snapshot across VOLATILE SAVE queries.
-- Direct UPDATE naturally locks its target before row-trigger SQL; contention can abort, no retry claim.
-- No source DML, sequences, operation ledger, public API, Cycle import or multiday/concurrency proof.
commit;
