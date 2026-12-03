-- Complete private unit: implementation307 + frozen fixture438 + reused canonical17 =762, MAX900.
-- Author only: parent controls Sandbox installation and byte-exact verification of BOTH bodies.
-- Exactly two new functions; no source writes, locks, sequences, public gateway or capture changes.
begin;
do $preflight$
declare n text;
begin
  if exists(select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace s on s.oid=p.pronamespace
    where s.nspname='economics_v2' and p.proname in ('read_group_posture_population_source','fold_group_posture_population_history')) then
    raise exception using errcode='55000',message='Population read/fold name already exists';
  end if;
  if not exists(select 1 from pg_catalog.pg_proc p where p.oid=pg_catalog.to_regprocedure('economics_v2.canonical_group_request(jsonb)')
    and p.proowner='postgres'::pg_catalog.regrole and p.provolatile='i' and not p.prosecdef and not p.proretset
    and p.prorettype='jsonb'::pg_catalog.regtype and p.pronargdefaults=0 and p.proconfig @> array['search_path=""']
    and not exists(select 1 from pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a where a.grantee=0)
    and not pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE')
    and not pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE')
    and not pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE'))
    or not exists(select 1 from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('auth.uid()')
      and prorettype='uuid'::pg_catalog.regtype and provolatile='s' and not proretset and not prosecdef) then
    raise exception using errcode='55000',message='Missing or incompatible population read dependency';
  end if;
  foreach n in array array['public.granjas','public.miembros_granja','public.grupos','public.tipo_animal',
    'public.cat_proposito_animal','public.mezcla','public.animales','auth.users','economics_v2.feature_flags',
    'economics_v2.group_posture_financial_periods','economics_v2.group_posture_population_tracking',
    'economics_v2.group_posture_population_sources','economics_v2.group_posture_population_changes'] loop
    if pg_catalog.to_regclass(n) is null then raise exception using errcode='55000',message='Missing population read relation: '||n; end if;
  end loop;
end;
$preflight$;
create function economics_v2.fold_group_posture_population_history(
  p_origin jsonb,p_changes jsonb,p_starts_on date,p_as_of date
) returns jsonb language plpgsql immutable security invoker set search_path='' set timezone='UTC' as $$
declare
  v_id uuid; v_uuid uuid; v_key text; v_snapshot jsonb; v_scope jsonb; v_members jsonb:='{}';
  v_row jsonb; v_event jsonb; v_old jsonb; v_new jsonb; v_animal text; v_seen uuid[]:='{}';
  v_count integer; v_initial integer; v_current integer; v_version bigint; v_position bigint:=0;
  v_origin_on date; v_day date; v_last_on date; v_previous timestamptz; v_saved timestamptz;
  v_old_member boolean; v_new_member boolean; v_delta integer; v_days numeric:=0; v_result jsonb;
  v_state text:='23514'; v_code text:='invariant_violation';
  v_utc text:='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]+)?[+]00:00$';
begin
  select k into v_key from (values('origin',p_origin is null),('changes',p_changes is null),
    ('starts_on',p_starts_on is null),('as_of',p_as_of is null)) x(k,missing) where missing limit 1;
  if found then raise exception using errcode='22023',message='Invalid Group economics read',
    detail=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
      'code','invalid_request','field',v_key,'entity_id',null)::text; end if;
  <<fold_history>>
  begin
    v_id:=(p_origin->>'id')::uuid;
    if pg_catalog.jsonb_typeof(p_origin) is distinct from 'object' or not p_origin ?& array[
      'id','operation_id','granja_id','group_id','purpose_id','actor_id','activated_on','activated_at',
      'bird_count','source_snapshot','source_digest','version','current_bird_count']
      or p_origin-array['id','operation_id','granja_id','group_id','purpose_id','actor_id','activated_on',
        'activated_at','bird_count','source_snapshot','source_digest','version','current_bird_count']<>'{}'::jsonb
      or pg_catalog.jsonb_typeof(p_changes) is distinct from 'array' then exit fold_history; end if;
    foreach v_key in array array['id','operation_id','granja_id','group_id','purpose_id','actor_id'] loop
      v_uuid:=(p_origin->>v_key)::uuid;
      if pg_catalog.jsonb_typeof(p_origin->v_key) is distinct from 'string'
        or pg_catalog.to_jsonb(v_uuid) is distinct from p_origin->v_key then exit fold_history; end if;
    end loop;
    foreach v_key in array array['bird_count','version','current_bird_count'] loop
      if pg_catalog.jsonb_typeof(p_origin->v_key) is distinct from 'number'
        or (p_origin->>v_key) !~ '^(0|[1-9][0-9]*)$' then exit fold_history; end if;
    end loop;
    v_initial:=(p_origin->>'bird_count')::integer; v_current:=(p_origin->>'current_bird_count')::integer;
    v_version:=(p_origin->>'version')::bigint; v_snapshot:=p_origin->'source_snapshot';
    if pg_catalog.jsonb_typeof(v_snapshot) is distinct from 'object'
      or not v_snapshot ?& array['source_version','group','purpose','animals']
      or v_snapshot-array['source_version','group','purpose','animals']<>'{}'::jsonb
      or not v_snapshot @> '{"source_version":"group-posture-population-tracking.v1"}'::jsonb
      or pg_catalog.jsonb_typeof(v_snapshot->'group') is distinct from 'object'
      or pg_catalog.jsonb_typeof(v_snapshot->'purpose') is distinct from 'object'
      or pg_catalog.jsonb_typeof(v_snapshot->'animals') is distinct from 'array' then exit fold_history; end if;
    if v_snapshot::text is distinct from economics_v2.canonical_group_request(v_snapshot)::text
      or pg_catalog.jsonb_typeof(p_origin->'source_digest') is distinct from 'string'
      or p_origin->>'source_digest' is distinct from pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_snapshot::text,'UTF8')),'hex')
      or v_initial<>pg_catalog.jsonb_array_length(v_snapshot->'animals')
      or v_version<>pg_catalog.jsonb_array_length(p_changes) then exit fold_history; end if;
    v_uuid:=(v_snapshot#>>'{group,tipo_animal_id}')::uuid;
    if v_uuid is null or pg_catalog.to_jsonb(v_uuid) is distinct from v_snapshot#>'{group,tipo_animal_id}'
      or not (v_snapshot->'group') @> pg_catalog.jsonb_build_object('id',p_origin->'group_id','granja_id',p_origin->'granja_id')
      or not (v_snapshot->'purpose') @> pg_catalog.jsonb_build_object('id',p_origin->'purpose_id',
        'granja_id',p_origin->'granja_id','codigo_calculo','postura') then exit fold_history; end if;
    v_scope:=pg_catalog.jsonb_build_object('grupo_id',p_origin->'group_id','proposito_id',p_origin->'purpose_id','activo',true);
    v_origin_on:=(p_origin->>'activated_on')::date; v_previous:=(p_origin->>'activated_at')::timestamptz;
    if not pg_catalog.isfinite(p_starts_on) or not pg_catalog.isfinite(p_as_of) or p_starts_on>p_as_of
      or not pg_catalog.isfinite(v_origin_on) or not pg_catalog.isfinite(v_previous)
      or coalesce((p_origin->>'activated_at') !~ v_utc,true)
      or pg_catalog.to_jsonb(v_origin_on) is distinct from p_origin->'activated_on'
      or v_origin_on is distinct from (v_previous at time zone 'UTC')::date or v_origin_on>p_as_of then exit fold_history; end if;
    for v_row in select value from pg_catalog.jsonb_path_query(v_snapshot,'$.**.created_at') x(value)
      union all select value from pg_catalog.jsonb_path_query(v_snapshot,'$.**.updated_at') x(value) loop
      if v_row='null'::jsonb then continue; end if;
      v_saved:=(v_row#>>'{}')::timestamptz;
      if pg_catalog.jsonb_typeof(v_row) is distinct from 'string' or not pg_catalog.isfinite(v_saved)
        or coalesce((v_row#>>'{}') !~ v_utc,true) or (v_saved at time zone 'UTC')::date>p_as_of then exit fold_history; end if;
    end loop;
    -- Opaque full rows are retained; only identity/domain/clock fields are interpreted.
    for v_row in select a.value from pg_catalog.jsonb_array_elements(v_snapshot->'animals') a
      union all select s.value from pg_catalog.jsonb_array_elements(p_changes) e
        cross join lateral pg_catalog.jsonb_array_elements(pg_catalog.jsonb_build_array(e.value->'old_source',e.value->'new_source')) s
        where s.value<>'null'::jsonb loop
      if pg_catalog.jsonb_typeof(v_row) is distinct from 'object'
        or not v_row ?& array['id','granja_id','tipo_animal_id','grupo_id','proposito_id','activo']
        or pg_catalog.jsonb_typeof(v_row->'activo') is distinct from 'boolean'
        or v_row::text is distinct from economics_v2.canonical_group_request(v_row)::text then exit fold_history; end if;
      foreach v_key in array array['id','granja_id','tipo_animal_id','grupo_id','proposito_id'] loop
        if v_key in ('grupo_id','proposito_id') and v_row->v_key='null'::jsonb then continue; end if;
        v_uuid:=(v_row->>v_key)::uuid;
        if pg_catalog.jsonb_typeof(v_row->v_key) is distinct from 'string'
          or pg_catalog.to_jsonb(v_uuid) is distinct from v_row->v_key then exit fold_history; end if;
      end loop;
      if v_row->'granja_id' is distinct from p_origin->'granja_id'
        or (v_row @> v_scope and v_row->'tipo_animal_id' is distinct from v_snapshot#>'{group,tipo_animal_id}') then exit fold_history; end if;
      foreach v_key in array array['created_at','updated_at'] loop
        if v_row ? v_key and v_row->v_key<>'null'::jsonb then
          v_saved:=(v_row->>v_key)::timestamptz;
          if coalesce((v_row->>v_key) !~ v_utc,true) or not pg_catalog.isfinite(v_saved)
            or (v_saved at time zone 'UTC')::date>p_as_of then exit fold_history; end if;
        end if;
      end loop;
    end loop;
    for v_row in select value from pg_catalog.jsonb_array_elements(v_snapshot->'animals') loop
      v_animal:=v_row->>'id';
      if not v_row @> v_scope or v_members ? v_animal then exit fold_history; end if;
      v_members:=v_members||pg_catalog.jsonb_build_object(v_animal,v_row);
    end loop;
    v_count:=v_initial; v_last_on:=v_origin_on;
    for v_event in select value from pg_catalog.jsonb_array_elements(p_changes) with ordinality e(value,n) order by n loop
      v_position:=v_position+1;
      if pg_catalog.jsonb_typeof(v_event) is distinct from 'object'
        or not v_event ?& array['id','tracking_id','position','animal_id','actor_id','saved_at','effective_on','old_source','new_source','delta','source_digest']
        or v_event-array['id','tracking_id','position','animal_id','actor_id','saved_at','effective_on','old_source','new_source','delta','source_digest']<>'{}'::jsonb
        then exit fold_history; end if;
      foreach v_key in array array['id','tracking_id','animal_id','actor_id'] loop
        v_uuid:=(v_event->>v_key)::uuid;
        if pg_catalog.jsonb_typeof(v_event->v_key) is distinct from 'string'
          or pg_catalog.to_jsonb(v_uuid) is distinct from v_event->v_key then exit fold_history; end if;
      end loop;
      v_uuid:=(v_event->>'id')::uuid;
      if v_uuid=any(v_seen) or v_event->'tracking_id' is distinct from p_origin->'id'
        or pg_catalog.jsonb_typeof(v_event->'position') is distinct from 'number'
        or (v_event->>'position') !~ '^[1-9][0-9]*$' or (v_event->>'position')::bigint<>v_position
        or pg_catalog.jsonb_typeof(v_event->'delta') is distinct from 'number'
        or (v_event->>'delta') !~ '^(-1|0|1)$' then exit fold_history; end if;
      v_seen:=pg_catalog.array_append(v_seen,v_uuid); v_animal:=v_event->>'animal_id';
      v_saved:=(v_event->>'saved_at')::timestamptz; v_day:=(v_event->>'effective_on')::date;
      if coalesce((v_event->>'saved_at') !~ v_utc,true) or not pg_catalog.isfinite(v_saved)
        or not pg_catalog.isfinite(v_day) or v_saved<v_previous or v_day>p_as_of
        or v_day is distinct from (v_saved at time zone 'UTC')::date
        or pg_catalog.to_jsonb(v_day) is distinct from v_event->'effective_on' then exit fold_history; end if;
      v_old:=v_event->'old_source'; v_new:=v_event->'new_source';
      if pg_catalog.jsonb_typeof(v_old) not in ('object','null') or pg_catalog.jsonb_typeof(v_new) not in ('object','null')
        or v_old is not distinct from v_new or (v_old<>'null'::jsonb and v_old->>'id' is distinct from v_animal)
        or (v_new<>'null'::jsonb and v_new->>'id' is distinct from v_animal)
        or (v_old<>'null'::jsonb and v_new<>'null'::jsonb
          and v_old->'tipo_animal_id' is distinct from v_new->'tipo_animal_id')
        or pg_catalog.jsonb_typeof(v_event->'source_digest') is distinct from 'string'
        or v_event->>'source_digest' is distinct from pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(
          pg_catalog.jsonb_build_object('source_version','group-posture-population-change.v1','old',v_old,'new',v_new)::text,'UTF8')),'hex') then exit fold_history; end if;
      v_old_member:=v_old @> v_scope; v_new_member:=v_new @> v_scope; v_delta:=(v_event->>'delta')::integer;
      if not (v_old_member or v_new_member) or v_delta<>v_new_member::integer-v_old_member::integer
        or (v_old_member and v_members->v_animal is distinct from v_old)
        or (not v_old_member and v_members ? v_animal) then exit fold_history; end if;
      -- Equality is required while member, not across a legitimate outsider gap.
      v_days:=v_days+v_count::numeric*greatest(0,v_day-greatest(v_last_on,p_starts_on));
      v_count:=v_count+v_delta; if v_count<0 then exit fold_history; end if;
      v_members:=v_members-v_animal;
      if v_new_member then v_members:=v_members||pg_catalog.jsonb_build_object(v_animal,v_new); end if;
      v_previous:=v_saved; v_last_on:=v_day;
    end loop;
    if v_count<>v_current then exit fold_history; end if;
    if v_origin_on>p_starts_on then v_state:='55000'; v_code:='population_coverage_unavailable'; exit fold_history; end if;
    v_days:=v_days+v_count::numeric*greatest(0,p_as_of-greatest(v_last_on,p_starts_on));
    select coalesce(pg_catalog.jsonb_agg(value order by key::uuid),'[]'::jsonb) into v_result from pg_catalog.jsonb_each(v_members);
    return pg_catalog.jsonb_build_object('historical_bird_days',v_days,'current_active_birds',v_count,'members',v_result);
  exception when data_exception then null;
  end fold_history;
  raise exception using errcode=v_state,message='Invalid Group economics read',
    detail=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
      'code',v_code,'field','tracking_id','entity_id',v_id)::text;
end;
$$;
create function economics_v2.read_group_posture_population_source(p_granja_id uuid,p_period_id uuid)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare
  v_now timestamptz:=pg_catalog.clock_timestamp(); v_as_of date:=(v_now at time zone 'UTC')::date;
  v_actor uuid:=auth.uid(); v_period economics_v2.group_posture_financial_periods%rowtype;
  v_group public.grupos%rowtype; v_type public.tipo_animal%rowtype; v_purpose public.cat_proposito_animal%rowtype;
  v_mixture public.mezcla%rowtype; v_tracking economics_v2.group_posture_population_tracking%rowtype;
  v_changes jsonb; v_fold jsonb; v_actual jsonb; v_snapshot jsonb; v_reconciliation jsonb:='[]';
  v_link record; v_clock jsonb; v_time timestamptz;
  v_state text:='42501'; v_code text:='forbidden'; v_field text:='granja_id'; v_entity uuid;
begin
  <<read_source>>
  begin
    if v_actor is not null and p_granja_id is null then
      v_state:='22023'; v_code:='invalid_request'; exit read_source;
    end if;
    if v_actor is null or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
      left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
      where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor','viewer'))) then exit read_source; end if;
    v_field:='period_id'; v_entity:=p_period_id;
    if p_period_id is null then v_state:='22023'; v_code:='invalid_request'; exit read_source; end if;
    select * into v_period from economics_v2.group_posture_financial_periods where id=p_period_id and granja_id=p_granja_id;
    if not found then exit read_source; end if;
    v_field:='group_id'; v_entity:=v_period.group_id;
    select * into v_group from public.grupos where id=v_period.group_id and granja_id=p_granja_id;
    if not found then exit read_source; end if;
    select * into v_type from public.tipo_animal where id=v_group.tipo_animal_id and granja_id=p_granja_id;
    if not found then exit read_source; end if;
    v_field:='purpose_id'; v_entity:=v_period.purpose_id;
    select * into v_purpose from public.cat_proposito_animal where id=v_period.purpose_id and granja_id=p_granja_id;
    if not found then exit read_source; end if;
    if v_purpose.codigo_calculo is distinct from 'postura' then v_state:='22023'; v_code:='invalid_request'; exit read_source; end if;
    v_field:='mixture_id'; v_entity:=v_period.mixture_id;
    select * into v_mixture from public.mezcla where id=v_period.mixture_id and granja_id=p_granja_id;
    if not found then exit read_source; end if;
    v_state:='22023'; v_code:='invalid_request'; v_field:='occurred_on';
    if v_mixture.fecha_inicio is null or not pg_catalog.isfinite(v_mixture.fecha_inicio) or v_mixture.fecha_inicio>v_as_of
      or (v_mixture.fecha_termino is not null and (not pg_catalog.isfinite(v_mixture.fecha_termino)
        or v_mixture.fecha_termino<v_mixture.fecha_inicio or v_mixture.fecha_termino>v_as_of)) then exit read_source; end if;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='period_id'; v_entity:=v_period.id;
    if v_period.starts_on is null or not pg_catalog.isfinite(v_period.starts_on) or v_period.starts_on>v_as_of
      or v_mixture.fecha_inicio is distinct from v_period.starts_on or v_mixture.grupo_id is distinct from v_period.group_id
      or v_period.created_at is null or v_period.updated_at is null or not pg_catalog.isfinite(v_period.created_at)
      or not pg_catalog.isfinite(v_period.updated_at) or v_period.updated_at<v_period.created_at or v_period.updated_at>v_now
      or v_mixture.created_at is null or v_mixture.updated_at is null or not pg_catalog.isfinite(v_mixture.created_at)
      or not pg_catalog.isfinite(v_mixture.updated_at) or v_mixture.updated_at<v_mixture.created_at or v_mixture.updated_at>v_now then exit read_source; end if;
    if v_period.status='open' then
      if v_period.ends_on is not null or v_period.production_closed_on is not null
        or v_mixture.fecha_termino>v_period.starts_on then exit read_source; end if;
    elsif v_period.status='production_closed' then
      if v_period.ends_on is null or v_period.production_closed_on is null or not pg_catalog.isfinite(v_period.ends_on)
        or not pg_catalog.isfinite(v_period.production_closed_on) or v_period.ends_on<=v_period.starts_on
        or v_period.ends_on>v_as_of or v_period.production_closed_on is distinct from v_period.ends_on-1 then exit read_source; end if;
    else exit read_source;
    end if;
    select * into v_tracking from economics_v2.group_posture_population_tracking
      where granja_id=p_granja_id and group_id=v_period.group_id and purpose_id=v_period.purpose_id;
    if not found then v_state:='55000'; v_code:='population_coverage_unavailable'; exit read_source; end if;
    v_field:='tracking_id'; v_entity:=v_tracking.id;
    select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(c) order by c.position),'[]'::jsonb) into v_changes
      from economics_v2.group_posture_population_changes c where c.tracking_id=v_tracking.id;
    begin
      v_fold:=economics_v2.fold_group_posture_population_history(pg_catalog.to_jsonb(v_tracking),v_changes,v_period.starts_on,v_as_of);
    exception when sqlstate '55000' then
      v_state:='55000'; v_code:='population_coverage_unavailable'; v_field:='period_id'; v_entity:=v_period.id; exit read_source;
    end;
    if v_tracking.source_snapshot#>>'{group,tipo_animal_id}' is distinct from v_group.tipo_animal_id::text
      or not exists(select 1 from auth.users where id=v_tracking.actor_id)
      or exists(select 1 from pg_catalog.jsonb_array_elements(v_changes) e
        where not exists(select 1 from auth.users u where u.id=(e.value->>'actor_id')::uuid)) then exit read_source; end if;
    select coalesce(pg_catalog.jsonb_agg(economics_v2.canonical_group_request(pg_catalog.to_jsonb(a)) order by a.id),'[]'::jsonb)
      into v_actual from public.animales a where a.grupo_id=v_period.group_id and a.proposito_id=v_period.purpose_id and a.activo;
    if v_actual is distinct from v_fold->'members' then exit read_source; end if;
    -- UUID joins before ownership checks expose foreign candidates, missing witnesses and tombstones.
    for v_link in select a.id live_id,a.granja_id live_farm,t.granja_id type_farm,
      w.animal_id,w.granja_id witness_farm,w.source_row,pg_catalog.to_jsonb(a) live_row
      from public.animales a full join economics_v2.group_posture_population_sources w on w.animal_id=a.id
      left join public.tipo_animal t on t.id=a.tipo_animal_id
      where a.granja_id=p_granja_id or w.granja_id=p_granja_id
        or (a.activo and a.grupo_id=v_period.group_id and a.proposito_id=v_period.purpose_id)
      order by coalesce(a.id,w.animal_id) loop
      if v_link.animal_id is null or v_link.witness_farm is distinct from p_granja_id
        or (v_link.live_id is not null and (v_link.live_farm is distinct from p_granja_id or v_link.type_farm is distinct from p_granja_id))
        or v_link.source_row is distinct from economics_v2.canonical_group_request(v_link.live_row) then exit read_source; end if;
      v_reconciliation:=v_reconciliation||pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
        'animal_id',coalesce(v_link.live_id,v_link.animal_id),'witness_farm_id',v_link.witness_farm,
        'witness_row',v_link.source_row,'live_row',v_link.live_row));
    end loop;
    v_snapshot:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
      'source_version','group-posture-population-source.v1','period',pg_catalog.to_jsonb(v_period),
      'group',pg_catalog.to_jsonb(v_group),'purpose',pg_catalog.to_jsonb(v_purpose),'type',pg_catalog.to_jsonb(v_type),
      'mixture',pg_catalog.to_jsonb(v_mixture),'tracking',pg_catalog.to_jsonb(v_tracking),'changes',v_changes,'reconciliation',v_reconciliation));
    -- All retained source clocks, not just the latest journal event, share the same sampled upper bound.
    for v_clock in select value from pg_catalog.jsonb_path_query(v_snapshot,'$.**.created_at') x(value)
      union all select value from pg_catalog.jsonb_path_query(v_snapshot,'$.**.updated_at') x(value)
      union all select value from pg_catalog.jsonb_path_query(v_snapshot,'$.**.activated_at') x(value)
      union all select value from pg_catalog.jsonb_path_query(v_snapshot,'$.**.saved_at') x(value) loop
      if v_clock='null'::jsonb then continue; end if;
      v_time:=(v_clock#>>'{}')::timestamptz;
      if pg_catalog.jsonb_typeof(v_clock) is distinct from 'string' or not pg_catalog.isfinite(v_time) or v_time>v_now
        or v_clock is distinct from pg_catalog.to_jsonb(v_time) then exit read_source; end if;
    end loop;
    return pg_catalog.jsonb_build_object('context_version','group-posture-population-source-context.v1','actor_id',v_actor,
      'granja_id',p_granja_id,'period_id',v_period.id,'group_id',v_period.group_id,'purpose_id',v_period.purpose_id,
      'mixture_id',v_period.mixture_id,'starts_on',v_period.starts_on,'as_of',v_as_of,
      'historical_bird_days',v_fold->'historical_bird_days','current_active_birds',v_fold->'current_active_birds',
      'tracking_id',v_tracking.id,'activated_on',v_tracking.activated_on,'activated_at',v_tracking.activated_at,
      'origin_digest',v_tracking.source_digest,'tracking_version',v_tracking.version,'source_snapshot',v_snapshot,
      'source_digest',pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_snapshot::text,'UTF8')),'hex'));
  exception when data_exception then null;
  end read_source;
  raise exception using errcode=v_state,message='Invalid Group economics read',
    detail=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
      'code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;
alter function economics_v2.fold_group_posture_population_history(jsonb,jsonb,date,date) owner to postgres;
alter function economics_v2.read_group_posture_population_source(uuid,uuid) owner to postgres;
revoke all on function economics_v2.fold_group_posture_population_history(jsonb,jsonb,date,date),
  economics_v2.read_group_posture_population_source(uuid,uuid) from public,anon,authenticated,service_role;
-- Current provenance is not a future fence; no persisted multiday, HTTP, projection or concurrency proof.
commit;
