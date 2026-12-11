-- Operational MEAT card: R4-SALE-IDENTIFIER-FIX; NOT installation or business proof.
-- Parent must read the entire local file before separately authorizing installation.
-- Only catalog observations and transactional DDL run during installation; human R3
-- remains the business verification gate. No production/HTTP/concurrency claim.
begin isolation level read committed;
set local lock_timeout='5s';
set local search_path='';
set local timezone='UTC';
-- Capture complete existing function bodies/metadata and trigger definitions before DDL.
-- These temporary install observations are never runtime authority or business state.
create temporary table group_meat_install_functions on commit drop as
select p.oid,pg_catalog.to_jsonb(p) as metadata,
  pg_catalog.convert_to(p.prosrc,'UTF8') as source_bytes,
  pg_catalog.pg_get_functiondef(p.oid) as definition
from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace
where p.prokind='f' and n.nspname in('public','economics_v2','group_feed_integrity');
create temporary table group_meat_install_triggers on commit drop as
select t.oid,pg_catalog.to_jsonb(t) as metadata,pg_catalog.pg_get_triggerdef(t.oid) as definition
from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid=t.tgrelid
join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname in('public','economics_v2','group_feed_integrity','auth');
create temporary table group_meat_install_relations on commit drop as
select c.oid,c.relname,c.relnamespace,c.relnatts,c.relowner,c.relacl,c.relrowsecurity,c.relforcerowsecurity
from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname in('public','economics_v2','group_feed_integrity','auth') and c.relkind in('r','p','v','m','S');
create temporary table group_meat_install_attributes on commit drop as
select a.attrelid,a.attnum,pg_catalog.to_jsonb(a) as metadata,pg_catalog.pg_get_expr(d.adbin,d.adrelid) as default_expression
from pg_catalog.pg_attribute a join pg_temp.group_meat_install_relations r on r.oid=a.attrelid
left join pg_catalog.pg_attrdef d on d.adrelid=a.attrelid and d.adnum=a.attnum
where a.attnum>0 and not a.attisdropped;
create temporary table group_meat_install_constraints on commit drop as
select c.oid,pg_catalog.to_jsonb(c) as metadata,pg_catalog.pg_get_constraintdef(c.oid) as definition
from pg_catalog.pg_constraint c join pg_catalog.pg_namespace n on n.oid=c.connamespace
where n.nspname in('public','economics_v2','group_feed_integrity','auth');
create temporary table group_meat_install_indexes on commit drop as
select i.indexrelid,pg_catalog.to_jsonb(i) as metadata,pg_catalog.pg_get_indexdef(i.indexrelid) as definition
from pg_catalog.pg_index i join pg_catalog.pg_class c on c.oid=i.indrelid
join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname in('public','economics_v2','group_feed_integrity','auth');
create temporary table group_meat_install_policies on commit drop as
select p.oid,pg_catalog.to_jsonb(p) as metadata from pg_catalog.pg_policy p
join pg_catalog.pg_class c on c.oid=p.polrelid join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname in('public','economics_v2','group_feed_integrity','auth');
revoke all on table pg_temp.group_meat_install_functions,pg_temp.group_meat_install_triggers,pg_temp.group_meat_install_relations,
  pg_temp.group_meat_install_attributes,pg_temp.group_meat_install_constraints,pg_temp.group_meat_install_indexes,pg_temp.group_meat_install_policies
  from public,anon,authenticated,service_role;

-- Local reviewed DDL is the independent source of expected bytes, captured BEFORE
-- execution. Never learn an expected body by reading back an installed function.
-- The complete literal bodies below are also the post-install catalog-comparison
-- payload: retain signature/source_bytes (not merely hashes) from installation.
create temporary table group_meat_expected_functions(
  signature text primary key,
  function_oid oid unique,
  ddl text not null,
  source_bytes bytea not null
) on commit drop;
revoke all on table pg_temp.group_meat_expected_functions from public,anon,authenticated,service_role;
create function pg_temp.install_group_meat_function(p_signature text,p_ddl text)
returns void language plpgsql security invoker set search_path='' as $install$
declare v_source bytea; v_oid oid; v_actual bytea;
begin
  if pg_catalog.cardinality(pg_catalog.string_to_array(p_ddl,'$$'))<>3 then
    raise exception 'Expected one fully visible dollar-quoted function body: %',p_signature;
  end if;
  v_source:=pg_catalog.convert_to(pg_catalog.split_part(p_ddl,'$$',2),'UTF8');
  insert into pg_temp.group_meat_expected_functions(signature,ddl,source_bytes)
    values(p_signature,p_ddl,v_source);
  execute p_ddl;
  v_oid:=pg_catalog.to_regprocedure(p_signature);
  select pg_catalog.convert_to(p.prosrc,'UTF8') into v_actual from pg_catalog.pg_proc p where p.oid=v_oid;
  if v_oid is null or v_actual is distinct from v_source then
    raise exception 'Installed function differs from reviewed literal: %',p_signature;
  end if;
  update pg_temp.group_meat_expected_functions set function_oid=v_oid where signature=p_signature;
end;
$install$;
revoke all on function pg_temp.install_group_meat_function(text,text) from public,anon,authenticated,service_role;

do $preflight$
declare signature text; q record;
begin
  if current_user<>'postgres' or not exists(select 1 from pg_catalog.pg_roles
    where rolname=current_user and (rolsuper or rolbypassrls))
    or pg_catalog.current_setting('server_version_num')::integer<150000
    or pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    raise exception 'Requires postgres with RLS bypass, PostgreSQL15+, READ COMMITTED';
  end if;
  foreach signature in array array[
    'economics_v2.assert_group_writer_actor(uuid)',
    'economics_v2.raise_group_writer_error(text,text,text,uuid)',
    'economics_v2.canonical_group_request(jsonb)',
    'economics_v2.enter_group_meat_initial(uuid,uuid,uuid,date,uuid,uuid,jsonb)',
    'economics_v2.record_group_meat_sale_nonclosing(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',
    'economics_v2.record_group_meat_sale_individual_closing(uuid,uuid,uuid,uuid,date,numeric,numeric,uuid,text)',
    'economics_v2.validate_group_feed_allocation_for_close(uuid,uuid,uuid)',
    'economics_v2.calculate_group_period_live_metrics(uuid,uuid)',
    'economics_v2.validate_group_feed_source(uuid,uuid,uuid,timestamp with time zone)'] loop
    select p.* into q from pg_catalog.pg_proc p where p.oid=pg_catalog.to_regprocedure(signature);
    if not found or q.prosecdef or q.proowner<>'postgres'::pg_catalog.regrole
      or not q.proconfig @> array['search_path=""']
      or pg_catalog.has_function_privilege('authenticated',q.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('anon',q.oid,'EXECUTE') then
      raise exception 'Unqualified retained core: %',signature;
    end if;
  end loop;
  if not exists(select 1 from pg_catalog.pg_trigger where tgrelid='auth.users'::pg_catalog.regclass
    and tgname='on_auth_user_created_create_profile' and tgenabled='O')
    or not exists(select 1 from pg_catalog.pg_trigger where tgrelid='public.granjas'::pg_catalog.regclass
      and tgname='trg_nueva_granja' and tgenabled='O') then
    raise exception 'Required real profile/owner provisioning hooks are unavailable';
  end if;
  for q in select n.nspname,p.proname from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid=p.pronamespace
    where n.nspname in('public','economics_v2') and p.proname in(
      'registrar_alta_grupo_carne_v1','activar_base_grupo_carne_v1',
      'registrar_venta_grupo_carne_v1','obtener_contexto_mezcla_grupo_v1',
      'record_group_meat_admission_impl','activate_group_meat_baseline_impl',
      'record_group_meat_sale_impl','get_group_feed_context_impl',
      'guard_group_meat_operational_consistency','group_meat_request_hash','group_meat_result_hash',
      'assert_group_meat_same_actor','lock_group_meat_gateway','set_group_meat_source_constraints',
      'read_group_meat_gateway_receipt','complete_group_meat_gateway','inspect_group_meat_source_pins',
      'capture_group_meat_legacy_exclusions','inspect_operational_group_meat_sale','retain_group_meat_sale_scope') loop
    raise exception 'New capability name occupied: %.%',q.nspname,q.proname;
  end loop;
  foreach signature in array array['group_meat_gateway_operations','group_meat_source_pins','group_meat_baselines'] loop
    if pg_catalog.to_regclass('economics_v2.'||signature) is not null then
      raise exception 'New private relation name occupied: %',signature;
    end if;
  end loop;
end;
$preflight$;

-- These hashes identify the already-qualified retained source version, NOT the
-- preservation evidence. Full original bytes/metadata above remain authoritative
-- for before/after comparisons. This pins the canonical grammar and old APIs.
create temporary table group_meat_retained_versions(signature text primary key,source_hash text not null) on commit drop;
insert into group_meat_retained_versions values
 ('economics_v2.assert_group_writer_actor(uuid)','857265e31d94b826d1d61f964406bd66aeeb4769c1a0624037b28f9b3cd0cc00'),
 ('economics_v2.canonical_group_request(jsonb)','59d999c5688cbff968486297de395217537800ed5d4b43238ea079734fcd257c'),
 ('economics_v2.enter_group_meat_initial(uuid,uuid,uuid,date,uuid,uuid,jsonb)','309f915060f38f7006f40e4cb412311eb0f8fc23cbb4b505e329742a0c35512f'),
 ('economics_v2.record_group_meat_sale_nonclosing(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)','c696b4a4960e0bc841b19d406556ad7fe82d506e349db83afbf54d901b3e3c73'),
 ('economics_v2.calculate_group_period_live_metrics(uuid,uuid)','0d4c6de0b8f2b001a81c59b124f6ee20bdadfcbf4431fa0449a10cf741c7b8f2'),
 ('economics_v2.validate_group_feed_allocation_for_close(uuid,uuid,uuid)','f288ead19f455489315f5a892a73242525c5cbdaacd47b6d5c05117db88d5d7a'),
 ('economics_v2.create_group_feed_allocation(uuid,uuid,uuid,uuid,date,uuid,jsonb)','4fb79480b133df7873230da011fba66f8167d6eb0d0196744c5cce569ce657f5'),
 ('economics_v2.update_group_feed_allocation(uuid,uuid,uuid,uuid,timestamptz,timestamptz,text,date,date,jsonb)','9a9eec82f7e098b31dde561e137f520cd121eb8091590c6a611258a1cb8efcc3'),
 ('economics_v2.update_group_feed_impl(uuid,uuid,uuid,uuid,timestamptz,date,date,uuid,jsonb)','0f4948215d819b5d2e2d3f1deb4476f49b890fd0f94f3e45c1a1277ca3b7ab52'),
 ('group_feed_integrity.check_group(uuid)','f6692e0c3fddbe032f940150248eaa1c6b6fef475691d41fb7af328a1a8da0e8'),
 ('public.enforce_group_active_mixture()','c0c2499998d39fe93bdc701004094ba41c339eeab8f1e0952b2db6497d686e56'),
 ('group_feed_integrity.check_feed_closure()','2829eb058e7a4fd4ce32276a6b2a2e12c61d1de39e4507b29e234dcdf533d443'),
 ('economics_v2.record_animal_sale_impl(uuid,uuid[],date,numeric,numeric,text)','219b7e9f90f3fd2ecd62a2ab6dac8cdc29b307974e8cf5bb7a428aa26a522c93');
do $schema_preflight$
declare q record; v_attribute record; keys smallint[]; table_oid oid; name text;
begin
  for q in select * from pg_temp.group_meat_retained_versions loop
    if not exists(select 1 from pg_catalog.pg_proc p where p.oid=pg_catalog.to_regprocedure(q.signature)
      and pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p.prosrc,'UTF8')),'hex')=q.source_hash) then
      raise exception 'Retained source version changed: %',q.signature;
    end if;
  end loop;
  for q in select * from (values
    ('public.animales','id','uuid'),('public.animales','granja_id','uuid'),
    ('public.animales','grupo_id','uuid'),('public.animales','proposito_id','uuid'),
    ('public.animales','tipo_animal_id','uuid'),('public.animales','alta_id','uuid'),
    ('public.animales','baja_id','uuid'),('public.animales','tipo_adquisicion_id','uuid'),
    ('public.animales','costo_adquisicion','numeric'),('public.animales','fecha_adquisicion','date'),
    ('public.animales','activo','boolean'),('public.animales','brazalete','smallint'),
    ('public.animales','notas','text'),('public.animales','created_by','uuid'),
    ('public.altas_animales','id','uuid'),('public.altas_animales','granja_id','uuid'),
    ('public.altas_animales','costo_total','numeric'),('public.altas_animales','cantidad_animales','integer'),
    ('public.altas_animales','fecha_alta','date'),('public.altas_animales','proveedor','text'),
    ('public.altas_animales','notas','text'),('public.altas_animales','created_by','uuid'),
    ('public.bajas_animales','importe_total','numeric'),('public.bajas_animales','cantidad_animales','integer'),
    ('public.bajas_animales','razon_baja_id','uuid'),('public.bajas_animales','fecha_baja','date'),
    ('public.venta_animal','total_amount','numeric'),('public.venta_animal','peso','numeric'),
    ('public.venta_animal','precio','numeric'),('public.venta_animal','record_kind','text'),
    ('public.venta_animal','quantity','integer'),('public.venta_animal','grupo_id','uuid'),
    ('public.venta_animal','animal_id','uuid'),('public.venta_animal','baja_id','uuid'),
    ('public.grupos','tipo_animal_id','uuid'),('public.grupos','granja_id','uuid'),
    ('public.cat_proposito_animal','codigo_calculo','text'),('public.cat_proposito_animal','activo','boolean'),
    ('public.cat_tipo_adquisicion','activo','boolean'),('public.cat_razon_baja','genera_ingreso','boolean'),
    ('public.mezcla','granja_id','uuid'),('public.mezcla','grupo_id','uuid'),
    ('public.mezcla','updated_at','timestamp with time zone'),('public.mezcla','fecha_inicio','date'),
    ('public.mezcla','fecha_termino','date'),('public.mezcla','group_feed_meat_exempt','boolean'),
    ('public.mezcla_comida','granja_id','uuid'),('public.mezcla_comida','mezcla_id','uuid'),
    ('public.mezcla_comida','comida_id','uuid'),('public.mezcla_comida','cantidad','numeric'),
    ('public.comida','granja_id','uuid'),('public.comida','cat_comida_id','uuid'),
    ('public.comida','precio','numeric'),('public.comida','cantidad','numeric'),
    ('economics_v2.group_occupancy_periods','position_span','int8range'),
    ('economics_v2.group_occupancy_memberships','position_span','int8range'),
    ('economics_v2.group_animal_acquisition_basis','source_cost','numeric'),
    ('economics_v2.group_animal_acquisition_basis','initial_basis','numeric'),
    ('economics_v2.group_animal_acquisition_basis','remaining_basis','numeric'),
    ('economics_v2.group_period_feed_allocations','total_cost','numeric'),
    ('economics_v2.group_period_expenses','amount','numeric'),
    ('economics_v2.group_period_sale_bindings','total_amount','numeric')
  ) required(relation_name,column_name,type_name) loop
    select * into v_attribute from pg_catalog.pg_attribute where attrelid=pg_catalog.to_regclass(q.relation_name)
      and attname=q.column_name and attnum>0 and not attisdropped;
    if not found or v_attribute.atttypid is distinct from pg_catalog.to_regtype(q.type_name)
      or (q.type_name='numeric' and v_attribute.atttypmod<>-1) then
      raise exception 'Qualified source column changed: %.% expected %',q.relation_name,q.column_name,q.type_name;
    end if;
  end loop;
  foreach name in array array['public.grupos','public.animales','public.cat_proposito_animal',
    'public.mezcla','public.venta_animal','economics_v2.group_occupancy_periods',
    'economics_v2.group_occupancy_operations'] loop
    table_oid:=pg_catalog.to_regclass(name);
    select pg_catalog.array_agg(a.attnum order by k.ordinal) into keys
    from pg_catalog.unnest(array['granja_id',case when name='economics_v2.group_occupancy_operations' then 'operation_id' else 'id' end])
      with ordinality k(column_name,ordinal)
    join pg_catalog.pg_attribute a on a.attrelid=table_oid and a.attname=k.column_name and not a.attisdropped;
    if pg_catalog.cardinality(keys)<>2 or not exists(select 1 from pg_catalog.pg_index i
      where i.indrelid=table_oid and i.indisunique and i.indisvalid and i.indisready and i.indpred is null
        and i.indnkeyatts=2 and i.indnatts=2 and i.indkey::text=pg_catalog.array_to_string(keys,' ')) then
      raise exception 'Missing qualified composite farm key/index: %',name;
    end if;
  end loop;
  if exists(select 1 from pg_catalog.pg_attribute where attrelid='public.mezcla'::pg_catalog.regclass
    and attname='group_meat_period_id' and not attisdropped) then
    raise exception 'New MEAT source association column already exists';
  end if;
  foreach name in array array['economics_v2.group_occupancy_periods','economics_v2.group_occupancy_memberships',
    'economics_v2.group_occupancy_events','economics_v2.group_occupancy_operations','economics_v2.group_animal_acquisition_basis',
    'economics_v2.group_acquisition_basis_entries','economics_v2.group_period_feed_allocations',
    'economics_v2.group_period_expenses','economics_v2.group_period_sale_bindings','economics_v2.group_meat_snapshots'] loop
    if not exists(select 1 from pg_catalog.pg_class c where c.oid=pg_catalog.to_regclass(name)
      and c.relrowsecurity and c.relforcerowsecurity
      and not pg_catalog.has_table_privilege('authenticated',c.oid,'SELECT,INSERT,UPDATE,DELETE')) then
      raise exception 'Private fact RLS/ACL changed: %',name;
    end if;
  end loop;
  for q in select * from (values
    ('public.animales','aa_gppt_animal_barrier'),
    ('public.animales','aa_gppt_animal_identity'),
    ('public.animales','zz_gppt_animal_capture'),
    ('public.animales','animales_validar_consistencia_baja'),
    ('public.mezcla','mezcla_forward_header_guard'),
    ('public.mezcla','mezcla_one_active_per_group'),
    ('public.mezcla','mezcla_financial_posture_guard'),
    ('public.mezcla','mezcla_posture_financial_sync'),
    ('public.mezcla','mezcla_sync_posture_cycle_end'),
    ('economics_v2.group_occupancy_periods','group_feed_cardinality_period_before'),
    ('economics_v2.group_occupancy_periods','group_feed_cardinality_period_after'),
    ('economics_v2.group_occupancy_periods','group_feed_cardinality_closed_history'),
    ('economics_v2.group_occupancy_periods','group_occupancy_periods_membership_containment'),
    ('economics_v2.group_occupancy_memberships','group_occupancy_memberships_integrity'),
    ('economics_v2.group_occupancy_events','group_occupancy_events_immutable'),
    ('economics_v2.group_meat_snapshots','group_meat_snapshots_immutable'),
    ('public.venta_animal','venta_animal_group_writer_guard')
  ) hooks(relation_name,trigger_name) loop
    if not exists(select 1 from pg_catalog.pg_trigger t where t.tgrelid=pg_catalog.to_regclass(q.relation_name)
      and t.tgname=q.trigger_name and t.tgenabled='O') then
      raise exception 'Qualified dependency trigger missing/disabled: %.%',q.relation_name,q.trigger_name;
    end if;
  end loop;
end;
$schema_preflight$;

-- Existing occupancy operations remain the sole receipt namespace. The companion
-- contains authorization/request binding and immutable receipt verification, not
-- a second independently writable business result or an authorization capability.
-- Coupled support only: no source-row backfill or old uniqueness is removed.
create unique index altas_animales_group_meat_farm_id_key on public.altas_animales(granja_id,id);
create index group_meat_basis_animal_lookup_idx on economics_v2.group_animal_acquisition_basis(animal_id);
create table economics_v2.group_meat_gateway_operations (
  granja_id uuid not null,
  operation_id uuid not null,
  actor_id uuid not null references public.perfiles(id),
  operation_kind text not null check(operation_kind in('admission','baseline','sale')),
  request jsonb not null check(pg_catalog.jsonb_typeof(request)='object'),
  request_hash text not null check(request_hash ~ '^[0-9a-f]{64}$'),
  result_hash text not null check(result_hash ~ '^[0-9a-f]{64}$'),
  period_id uuid not null,
  primary key(granja_id,operation_id),
  foreign key(granja_id,operation_id)
    references economics_v2.group_occupancy_operations(granja_id,operation_id),
  foreign key(granja_id,period_id)
    references economics_v2.group_occupancy_periods(granja_id,id)
);
create index group_meat_gateway_operations_period_idx
  on economics_v2.group_meat_gateway_operations(granja_id,period_id);
create index group_meat_gateway_operations_actor_idx
  on economics_v2.group_meat_gateway_operations(actor_id);

-- Full original source rows are pinned before trusting callbacks. Only active,
-- baja and updated_at may change, and only in agreement with completed facts.
create table economics_v2.group_meat_source_pins (
  granja_id uuid not null,
  animal_id uuid not null,
  period_id uuid not null,
  admission_operation_id uuid not null,
  entry_operation_id uuid not null,
  entry_receipt jsonb not null,
  alta_id uuid,
  animal_source jsonb not null check(pg_catalog.jsonb_typeof(animal_source)='object'),
  alta_source jsonb,
  primary key(granja_id,animal_id),
  foreign key(granja_id,animal_id) references public.animales(granja_id,id),
  foreign key(granja_id,alta_id) references public.altas_animales(granja_id,id),
  foreign key(granja_id,period_id) references economics_v2.group_occupancy_periods(granja_id,id),
  foreign key(granja_id,admission_operation_id)
    references economics_v2.group_occupancy_operations(granja_id,operation_id),
  foreign key(granja_id,entry_operation_id)
    references economics_v2.group_occupancy_operations(granja_id,operation_id)
);
create index group_meat_source_pins_period_idx
  on economics_v2.group_meat_source_pins(granja_id,period_id);
create index group_meat_source_pins_alta_idx on economics_v2.group_meat_source_pins(alta_id);
create index group_meat_source_pins_admission_idx
  on economics_v2.group_meat_source_pins(granja_id,admission_operation_id);
create index group_meat_source_pins_entry_idx
  on economics_v2.group_meat_source_pins(granja_id,entry_operation_id);
create index group_meat_source_pins_type_idx
  on economics_v2.group_meat_source_pins(((animal_source->>'tipo_animal_id')::uuid));

-- Prospective boundary and explicit actual legacy-source exclusions. These are
-- captured once at activation, not inferred later from a mutable Group label or
-- current animal location. Nothing from a Cycle is allocated into the new period.
create table economics_v2.group_meat_baselines (
  granja_id uuid not null,
  period_id uuid not null,
  operation_id uuid not null,
  group_id uuid not null,
  purpose_id uuid not null,
  effective_at timestamptz not null check(pg_catalog.isfinite(effective_at)),
  animal_ids uuid[] not null,
  excluded_sources jsonb not null check(pg_catalog.jsonb_typeof(excluded_sources)='object'),
  primary key(granja_id,period_id),
  unique(granja_id,operation_id),
  foreign key(granja_id,period_id) references economics_v2.group_occupancy_periods(granja_id,id),
  foreign key(granja_id,operation_id) references economics_v2.group_occupancy_operations(granja_id,operation_id),
  foreign key(granja_id,group_id) references public.grupos(granja_id,id),
  foreign key(granja_id,purpose_id) references public.cat_proposito_animal(granja_id,id)
);
create index group_meat_baselines_group_idx on economics_v2.group_meat_baselines(granja_id,group_id,purpose_id);
create index group_meat_baselines_purpose_idx on economics_v2.group_meat_baselines(granja_id,purpose_id);

do $private_storage$
declare name text;
begin
  foreach name in array array['group_meat_gateway_operations','group_meat_source_pins','group_meat_baselines'] loop
    execute pg_catalog.format('alter table economics_v2.%I owner to postgres',name);
    execute pg_catalog.format('alter table economics_v2.%I enable row level security',name);
    execute pg_catalog.format('alter table economics_v2.%I force row level security',name);
    execute pg_catalog.format('revoke all on table economics_v2.%I from public,anon,authenticated,service_role',name);
    execute pg_catalog.format('create trigger %I before update or delete on economics_v2.%I
      for each row execute function economics_v2.reject_group_economics_history_mutation()',name||'_immutable',name);
  end loop;
end;
$private_storage$;

select pg_temp.install_group_meat_function('economics_v2.group_meat_request_hash(uuid,uuid,uuid,text,jsonb)',$group_meat_ddl$
create function economics_v2.group_meat_request_hash(
  p_farm uuid,p_operation uuid,p_actor uuid,p_domain text,p_request jsonb
) returns text language sql immutable security invoker set search_path='' as $$
  select pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(
    economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
      'contract_version','group-economics.forward.v3','operation_domain',p_domain,
      'granja_id',p_farm,'actor_id',p_actor,'operation_id',p_operation,'request',p_request))::text,'UTF8')),'hex');
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.group_meat_result_hash(jsonb)',$group_meat_ddl$
create function economics_v2.group_meat_result_hash(p_result jsonb)
returns text language sql immutable security invoker set search_path='' as $$
  select pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(
    economics_v2.canonical_group_request(p_result)::text,'UTF8')),'hex');
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.assert_group_meat_same_actor(uuid,uuid)',$group_meat_ddl$
create function economics_v2.assert_group_meat_same_actor(p_farm uuid,p_actor uuid)
returns void language plpgsql volatile security invoker set search_path='' as $$
begin
  if economics_v2.assert_group_writer_actor(p_farm) is distinct from p_actor then
    perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_farm);
  end if;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.lock_group_meat_gateway(uuid,uuid)',$group_meat_ddl$
create function economics_v2.lock_group_meat_gateway(p_farm uuid,p_actor uuid)
returns void language plpgsql volatile security invoker set search_path='' as $$
begin
  -- Same outer barrier as physical population/metadata triggers, before farm locks.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_farm::text,0));
  perform 1 from public.miembros_granja where granja_id=p_farm and user_id=p_actor for share;
  perform 1 from economics_v2.feature_flags where granja_id=p_farm for share;
  perform economics_v2.assert_group_meat_same_actor(p_farm,p_actor);
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',p_farm);
  end if;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.set_group_meat_source_constraints(boolean)',$group_meat_ddl$
create function economics_v2.set_group_meat_source_constraints(p_deferred boolean)
returns void language plpgsql volatile security invoker set search_path='' as $$
begin
  if p_deferred then
    set constraints public.group_meat_operational_animals_consistency,
      public.group_meat_operational_altas_consistency,public.group_meat_operational_sales_consistency,
      public.group_meat_operational_bajas_consistency,public.group_meat_operational_groups_consistency,
      public.group_meat_operational_purposes_consistency,public.group_meat_operational_types_consistency deferred;
  else
    set constraints public.group_meat_operational_animals_consistency,
      public.group_meat_operational_altas_consistency,public.group_meat_operational_sales_consistency,
      public.group_meat_operational_bajas_consistency,public.group_meat_operational_groups_consistency,
      public.group_meat_operational_purposes_consistency,public.group_meat_operational_types_consistency immediate;
  end if;
end;
$$;

-- A matching retry verifies the companion and receipt before mutable admission.
-- It never completes/backfills a missing companion, reserves a row, or issues DML.
$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.read_group_meat_gateway_receipt(uuid,uuid,uuid,text,jsonb)',$group_meat_ddl$
create function economics_v2.read_group_meat_gateway_receipt(
  p_farm uuid,p_operation uuid,p_actor uuid,p_kind text,p_request jsonb
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare meta economics_v2.group_meat_gateway_operations%rowtype;
  op economics_v2.group_occupancy_operations%rowtype; has_meta boolean; has_op boolean;
  expected_hash text;
begin
  if p_operation is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  select * into meta from economics_v2.group_meat_gateway_operations
    where granja_id=p_farm and operation_id=p_operation;
  has_meta:=found;
  select * into op from economics_v2.group_occupancy_operations
    where granja_id=p_farm and operation_id=p_operation;
  has_op:=found;
  if not has_op and not has_meta then return null; end if;
  if has_op and not has_meta then
    perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation);
  end if;
  expected_hash:=economics_v2.group_meat_request_hash(p_farm,p_operation,p_actor,
    'group-meat-'||p_kind||'-api.v1',p_request);
  if meta.actor_id is distinct from p_actor or meta.operation_kind is distinct from p_kind
    or meta.request_hash is distinct from expected_hash
    or economics_v2.canonical_group_request(meta.request) is distinct from economics_v2.canonical_group_request(p_request) then
    perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation);
  end if;
  if not has_op or meta.result_hash is distinct from economics_v2.group_meat_result_hash(op.result)
    or op.result->'replayed' is distinct from 'false'::jsonb
    or op.result->>'operation_id' is distinct from p_operation::text
    or op.result->>'period_id' is distinct from meta.period_id::text then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  perform economics_v2.assert_group_meat_same_actor(p_farm,p_actor);
  return op.result;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.complete_group_meat_gateway(uuid,uuid,uuid,text,jsonb,jsonb)',$group_meat_ddl$
create function economics_v2.complete_group_meat_gateway(
  p_farm uuid,p_operation uuid,p_actor uuid,p_kind text,p_request jsonb,p_result jsonb
) returns void language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare actual jsonb;
begin
  perform economics_v2.assert_group_meat_same_actor(p_farm,p_actor);
  select result into actual from economics_v2.group_occupancy_operations
    where granja_id=p_farm and operation_id=p_operation;
  if not found or actual is distinct from p_result then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  insert into economics_v2.group_meat_gateway_operations(
    granja_id,operation_id,actor_id,operation_kind,request,request_hash,result_hash,period_id)
  values(p_farm,p_operation,p_actor,p_kind,p_request,
    economics_v2.group_meat_request_hash(p_farm,p_operation,p_actor,'group-meat-'||p_kind||'-api.v1',p_request),
    economics_v2.group_meat_result_hash(p_result),(p_result->>'period_id')::uuid);
  if economics_v2.read_group_meat_gateway_receipt(p_farm,p_operation,p_actor,p_kind,p_request)
    is distinct from p_result then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.inspect_group_meat_source_pins(uuid,uuid[])',$group_meat_ddl$
create function economics_v2.inspect_group_meat_source_pins(p_farm uuid,p_animals uuid[])
returns void language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare pin economics_v2.group_meat_source_pins%rowtype;
  animal public.animales%rowtype; basis economics_v2.group_animal_acquisition_basis%rowtype;
  member economics_v2.group_occupancy_memberships%rowtype;
  event economics_v2.group_occupancy_events%rowtype; op economics_v2.group_occupancy_operations%rowtype;
  period economics_v2.group_occupancy_periods%rowtype; v_id uuid;
begin
  foreach v_id in array p_animals loop
    select * into basis from economics_v2.group_animal_acquisition_basis where granja_id=p_farm and animal_id=v_id;
    if not found then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    select * into animal from public.animales where id=basis.animal_id and granja_id=p_farm;
    if not found or animal.costo_adquisicion is distinct from basis.source_cost
      or basis.initial_basis is distinct from basis.source_cost
      or basis.version is distinct from (select count(distinct e.operation_id)
        from economics_v2.group_occupancy_events e where e.granja_id=p_farm and e.animal_id=v_id
          and e.action in('transfer','purpose_change','exit','delete','reactivate')) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    select * into pin from economics_v2.group_meat_source_pins where granja_id=p_farm and animal_id=v_id;
    if found then
      if (pg_catalog.to_jsonb(animal)-array['activo','baja_id','updated_at'])
        is distinct from (pin.animal_source-array['activo','baja_id','updated_at'])
        or (pin.alta_id is not null and not exists(select 1 from public.altas_animales a
          where a.id=pin.alta_id and a.granja_id=p_farm and pg_catalog.to_jsonb(a)=pin.alta_source)) then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      select * into period from economics_v2.group_occupancy_periods where id=pin.period_id and granja_id=p_farm;
      select * into op from economics_v2.group_occupancy_operations
        where granja_id=p_farm and operation_id=pin.entry_operation_id;
      if not found or op.result is distinct from pin.entry_receipt
        or op.payload_hash is distinct from economics_v2.group_meat_result_hash(pg_catalog.jsonb_build_object(
          'contract_version','group-economics.forward.v3','granja_id',p_farm,
          'actor_id',(select g.actor_id from economics_v2.group_meat_gateway_operations g
            where g.granja_id=p_farm and g.operation_id=pin.admission_operation_id),
          'operation_id',pin.entry_operation_id,'request',pg_catalog.jsonb_build_object(
            'action','enter','animal_id',v_id,'source_period_id',null,
            'destination_group_id',period.group_id,'destination_purpose_id',period.purpose_id,
            'sale_id',null,'effective_on',pin.entry_receipt->'effective_on','payload','{}'::jsonb)))
        or pin.entry_receipt->>'animal_id' is distinct from v_id::text
        or pin.entry_receipt->>'destination_period_id' is distinct from pin.period_id::text
        or pin.entry_receipt->>'action' is distinct from 'enter'
        or pin.entry_receipt->'replayed' is distinct from 'false'::jsonb
        or pin.entry_receipt->'basis_after' is distinct from pg_catalog.to_jsonb(basis.source_cost)
        or pin.entry_receipt->'basis_before' is distinct from '0'::jsonb then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      select * into event from economics_v2.group_occupancy_events where granja_id=p_farm
        and operation_id=pin.entry_operation_id and animal_id=v_id and action='enter';
      if not found or event.period_id is distinct from pin.period_id
        or event.event_position is distinct from op.event_position
        or pin.entry_receipt->'effective_on' is distinct from pg_catalog.to_jsonb(event.effective_on)
        or pin.entry_receipt->'membership_event_ids' is distinct from pg_catalog.jsonb_build_array(event.id)
        or event.sale_id is not null or event.reason is not null then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      select * into member from economics_v2.group_occupancy_memberships where id=event.membership_id;
      if not found or member.animal_id is distinct from v_id or member.period_id is distinct from pin.period_id
        or member.granja_id is distinct from p_farm or member.start_position is distinct from event.event_position
        or not(member.position_span<@period.position_span)
        or (select count(*) from economics_v2.group_acquisition_basis_entries e
          where e.animal_id=v_id and e.granja_id=p_farm)<>1
        or not exists(select 1 from economics_v2.group_acquisition_basis_entries e
          where e.animal_id=v_id and e.granja_id=p_farm and e.period_id=pin.period_id
            and e.entry_kind='initial' and e.account_kind='period' and e.operation_id=pin.entry_operation_id
            and e.event_id=event.id and e.signed_amount=basis.source_cost
            and pin.entry_receipt->'basis_entry_ids'=pg_catalog.jsonb_build_array(e.id)) then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
    else
      select p.* into period from economics_v2.group_occupancy_periods p
        join economics_v2.group_occupancy_memberships m on m.period_id=p.id
        where m.animal_id=v_id order by m.start_position desc limit 1;
      select * into member from economics_v2.group_occupancy_memberships
        where animal_id=v_id order by start_position desc limit 1;
    end if;
    if period.id is null or animal.grupo_id is distinct from period.group_id
      or animal.proposito_id is distinct from period.purpose_id
      or not exists(select 1 from public.grupos g join public.tipo_animal t
        on t.id=g.tipo_animal_id and t.granja_id=g.granja_id
        where g.id=period.group_id and g.granja_id=p_farm and t.id=animal.tipo_animal_id)
      or not exists(select 1 from public.cat_proposito_animal p where p.id=period.purpose_id
        and p.granja_id=p_farm and p.codigo_calculo='carne' and p.activo) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    if basis.status='active' then
      if not animal.activo or animal.baja_id is not null or member.end_position is not null
        or basis.current_period_id is distinct from period.id or basis.remaining_basis is distinct from basis.initial_basis
        or basis.current_account_kind<>'period' or basis.disposed_event_id is not null then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
    else
      select * into event from economics_v2.group_occupancy_events where id=basis.disposed_event_id;
      if animal.activo or animal.baja_id is null or member.end_position is distinct from event.event_position
        or event.animal_id is distinct from v_id or event.period_id is distinct from period.id
        or event.sale_id is null or basis.remaining_basis<>0 or basis.current_account_kind<>'disposed'
        or basis.current_period_id is not null
        or not exists(select 1 from public.venta_animal s where s.id=event.sale_id and s.baja_id=animal.baja_id)
        or not exists(select 1 from economics_v2.group_occupancy_operations o where o.granja_id=p_farm
          and o.operation_id=event.operation_id and o.result->>'sale_id'=event.sale_id::text
          and o.result->'replayed'='false'::jsonb) then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
    end if;
  end loop;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.guard_group_meat_operational_consistency()',$group_meat_ddl$
create function economics_v2.guard_group_meat_operational_consistency()
returns trigger language plpgsql volatile security definer set search_path='' set timezone='UTC' as $$
declare old_row jsonb:=pg_catalog.to_jsonb(old); new_row jsonb:=pg_catalog.to_jsonb(new);
  ids uuid[]; farm_ids uuid[]; farm uuid; sale record; binding record; sale_operation uuid;
begin
  -- Indexable affected-row scope only. Neither current SQL role nor a caller GUC
  -- authorizes a source change; completed facts and immutable source pins do.
  if tg_table_name='animales' then
    ids:=array[(old_row->>'id')::uuid,(new_row->>'id')::uuid];
    if tg_op<>'DELETE' and (new_row->>'activo')::boolean and exists(
      select 1 from economics_v2.group_occupancy_periods p
      where p.group_id=(new_row->>'grupo_id')::uuid and p.purpose_id=(new_row->>'proposito_id')::uuid
        ) and not exists(select 1 from economics_v2.group_animal_acquisition_basis b
          where b.animal_id=(new_row->>'id')::uuid) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',(new_row->>'id')::uuid);
    end if;
  elsif tg_table_name='altas_animales' then
    select pg_catalog.array_agg(p.animal_id) into ids from economics_v2.group_meat_source_pins p
      where p.alta_id=any(array[(old_row->>'id')::uuid,(new_row->>'id')::uuid]);
  elsif tg_table_name in('venta_animal','bajas_animales') then
    for sale in select s.* from public.venta_animal s where
      (tg_table_name='venta_animal' and s.id=any(array[(old_row->>'id')::uuid,(new_row->>'id')::uuid]))
      or (tg_table_name='bajas_animales' and s.baja_id=any(array[(old_row->>'id')::uuid,(new_row->>'id')::uuid])) loop
      if exists(select 1 from economics_v2.group_period_sale_bindings b where b.sale_id=sale.id) then
        select b.* into binding from economics_v2.group_period_sale_bindings b where b.sale_id=sale.id;
        select e.operation_id into sale_operation from economics_v2.group_occupancy_events e
          where e.sale_id=sale.id order by e.id limit 1;
        perform economics_v2.inspect_operational_group_meat_sale(
          binding.granja_id,binding.period_id,sale_operation,sale.id,true);
        select pg_catalog.array_agg(e.animal_id) into ids from economics_v2.group_occupancy_events e where e.sale_id=sale.id;
        if ids is null then perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',sale.id); end if;
      elsif exists(select 1 from economics_v2.group_animal_acquisition_basis b where b.animal_id=sale.animal_id)
        or exists(select 1 from economics_v2.group_occupancy_periods p where p.group_id=sale.grupo_id and p.end_position is null) then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',sale.id);
      end if;
    end loop;
    if tg_table_name='bajas_animales' then
      select pg_catalog.array_agg(a.id) into ids from public.animales a
      where a.baja_id=any(array[(old_row->>'id')::uuid,(new_row->>'id')::uuid]);
    end if;
  elsif tg_table_name='grupos' then
    select pg_catalog.array_agg(p.animal_id) into ids from economics_v2.group_meat_source_pins p
      join economics_v2.group_occupancy_periods o on o.id=p.period_id
      where o.group_id=any(array[(old_row->>'id')::uuid,(new_row->>'id')::uuid]);
  elsif tg_table_name='cat_proposito_animal' then
    select pg_catalog.array_agg(p.animal_id) into ids from economics_v2.group_meat_source_pins p
      join economics_v2.group_occupancy_periods o on o.id=p.period_id
      where o.purpose_id=any(array[(old_row->>'id')::uuid,(new_row->>'id')::uuid]);
  elsif tg_table_name='tipo_animal' then
    select pg_catalog.array_agg(p.animal_id) into ids from economics_v2.group_meat_source_pins p
      where (p.animal_source->>'tipo_animal_id')::uuid=any(array[(old_row->>'id')::uuid,(new_row->>'id')::uuid]);
  else
    raise exception 'Unexpected operational source constraint target';
  end if;
  for farm in select distinct b.granja_id from economics_v2.group_animal_acquisition_basis b
    where b.animal_id=any(ids) loop
    select pg_catalog.array_agg(b.animal_id order by b.animal_id) into farm_ids
      from economics_v2.group_animal_acquisition_basis b where b.granja_id=farm and b.animal_id=any(ids);
    perform economics_v2.inspect_group_meat_source_pins(farm,farm_ids);
  end loop;
  return null;
end;
$$;

$group_meat_ddl$);
create constraint trigger group_meat_operational_animals_consistency
after insert or update or delete on public.animales deferrable initially immediate
for each row execute function economics_v2.guard_group_meat_operational_consistency();
create constraint trigger group_meat_operational_altas_consistency
after insert or update or delete on public.altas_animales deferrable initially immediate
for each row execute function economics_v2.guard_group_meat_operational_consistency();
create constraint trigger group_meat_operational_sales_consistency
after insert or update or delete on public.venta_animal deferrable initially immediate
for each row execute function economics_v2.guard_group_meat_operational_consistency();
create constraint trigger group_meat_operational_bajas_consistency
after insert or update or delete on public.bajas_animales deferrable initially immediate
for each row execute function economics_v2.guard_group_meat_operational_consistency();
create constraint trigger group_meat_operational_groups_consistency
after update or delete on public.grupos deferrable initially immediate
for each row execute function economics_v2.guard_group_meat_operational_consistency();
create constraint trigger group_meat_operational_purposes_consistency
after update or delete on public.cat_proposito_animal deferrable initially immediate
for each row execute function economics_v2.guard_group_meat_operational_consistency();
create constraint trigger group_meat_operational_types_consistency
after update or delete on public.tipo_animal deferrable initially immediate
for each row execute function economics_v2.guard_group_meat_operational_consistency();

select pg_temp.install_group_meat_function('economics_v2.record_group_meat_admission_impl(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',$group_meat_ddl$
create function economics_v2.record_group_meat_admission_impl(
  p_granja_id uuid,p_operation_id uuid,p_grupo_id uuid,p_tipo_animal_id uuid,
  p_tipo_adquisicion_id uuid,p_fecha_adquisicion date,p_animales jsonb,
  p_costo_total numeric,p_proveedor text,p_notas text
) returns jsonb language plpgsql volatile security definer set search_path='' set timezone='UTC' as $$
<<admission_write>>
declare actor uuid; purpose uuid; ids uuid[]:='{}'; costs numeric[]:='{}'; bracelets smallint[]:='{}';
  item jsonb; v_id uuid; cost numeric; ordinal integer:=0; quantity integer; known integer:=0;
  total numeric:=0; cents numeric; base_cents numeric; remainder_cents numeric;
  request jsonb; result jsonb; child jsonb; period uuid; alta public.altas_animales%rowtype;
  animal public.animales%rowtype; group_row public.grupos%rowtype; child_id uuid;
  effective_on date; hash text; original jsonb;
begin
  actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  request:=pg_catalog.jsonb_build_object('group_id',p_grupo_id,'type_id',p_tipo_animal_id,
    'acquisition_type_id',p_tipo_adquisicion_id,'acquired_on',p_fecha_adquisicion,
    'animals',p_animales,'lot_total',p_costo_total,'supplier',p_proveedor,'notes',p_notas);
  perform economics_v2.lock_group_meat_gateway(p_granja_id,actor);
  result:=economics_v2.read_group_meat_gateway_receipt(p_granja_id,p_operation_id,actor,'admission',request);
  if result is not null then
    select pg_catalog.array_agg(value::uuid) into ids from pg_catalog.jsonb_array_elements_text(result->'animal_ids');
    perform economics_v2.inspect_group_meat_source_pins(p_granja_id,ids);
    return result||pg_catalog.jsonb_build_object('replayed',true);
  end if;
  if p_grupo_id is null or p_tipo_animal_id is null or p_tipo_adquisicion_id is null
    or p_fecha_adquisicion is null or not pg_catalog.isfinite(p_fecha_adquisicion)
    or p_fecha_adquisicion>current_date or pg_catalog.jsonb_typeof(p_animales) is distinct from 'array' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','admission',p_grupo_id);
  end if;
  quantity:=pg_catalog.jsonb_array_length(p_animales);
  if quantity=0 then perform economics_v2.raise_group_writer_error('22023','invalid_request','animals',p_grupo_id); end if;
  select * into group_row from public.grupos where id=p_grupo_id and granja_id=p_granja_id for update;
  if not found or group_row.tipo_animal_id is distinct from p_tipo_animal_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',p_grupo_id);
  end if;
  perform 1 from public.tipo_animal where id=p_tipo_animal_id and granja_id=p_granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','type_id',p_tipo_animal_id); end if;
  perform 1 from public.cat_tipo_adquisicion where id=p_tipo_adquisicion_id and granja_id=p_granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','acquisition_type_id',p_tipo_adquisicion_id); end if;
  if not exists(select 1 from public.cat_tipo_adquisicion where id=p_tipo_adquisicion_id and activo) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','acquisition_type_id',p_tipo_adquisicion_id);
  end if;
  for item in select value from pg_catalog.jsonb_array_elements(p_animales) loop
    if pg_catalog.jsonb_typeof(item) is distinct from 'object' or not item ?& array['animal_id','proposito_id']
      or exists(select 1 from pg_catalog.jsonb_object_keys(item) k
        where k not in('animal_id','proposito_id','costo_adquisicion','brazalete','notas')) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','animals',p_grupo_id);
    end if;
    begin
      v_id:=(item->>'animal_id')::uuid;
      if purpose is null then purpose:=(item->>'proposito_id')::uuid; end if;
      if purpose is distinct from (item->>'proposito_id')::uuid then
        perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',purpose);
      end if;
      bracelets:=pg_catalog.array_append(bracelets,(item->>'brazalete')::smallint);
      cost:=(item->>'costo_adquisicion')::numeric;
    exception when invalid_text_representation or numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','animals',p_grupo_id);
    end;
    if v_id is null or v_id=any(ids) or purpose is null or (bracelets[pg_catalog.cardinality(bracelets)] is not null
      and bracelets[pg_catalog.cardinality(bracelets)]<=0) or (item ? 'notas' and pg_catalog.jsonb_typeof(item->'notas') not in('string','null')) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','animals',p_grupo_id);
    end if;
    if cost is not null then
      if cost<0 or cost in('NaN','Infinity','-Infinity') then
        perform economics_v2.raise_group_writer_error('22023','invalid_request','costo_adquisicion',v_id);
      end if;
      known:=known+1; total:=total+cost;
    end if;
    ids:=pg_catalog.array_append(ids,v_id); costs:=pg_catalog.array_append(costs,cost);
  end loop;
  perform 1 from public.cat_proposito_animal where id=purpose and granja_id=p_granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',purpose); end if;
  if not exists(select 1 from public.cat_proposito_animal where id=purpose and activo and codigo_calculo='carne') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',purpose);
  end if;
  if p_costo_total is not null and (p_costo_total<0 or p_costo_total in('NaN','Infinity','-Infinity')) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','lot_total',p_grupo_id);
  end if;
  if known>0 and known<quantity then
    perform economics_v2.raise_group_writer_error('22023','ambiguous_acquisition_basis','animals',p_grupo_id);
  elsif known=0 then
    if p_costo_total is null then
      perform economics_v2.raise_group_writer_error('23514','incomplete_acquisition_basis','costo_adquisicion',ids[1]);
    end if;
    -- The confirmed total-only input domain is integer cents. Do not round an
    -- incoming fractional-cent total: reject invalid cent-domain input explicitly.
    cents:=p_costo_total*100;
    if cents<>pg_catalog.trunc(cents) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','lot_total',p_grupo_id);
    end if;
    base_cents:=pg_catalog.floor(cents/quantity); remainder_cents:=cents-base_cents*quantity;
    for ordinal in 1..quantity loop
      costs[ordinal]:=(base_cents+case when ordinal>quantity-remainder_cents then 1 else 0 end)/100;
    end loop;
    total:=p_costo_total;
  elsif p_costo_total is not null and p_costo_total<>total then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','lot_total',p_grupo_id);
  end if;
  -- A real inhabited unbound scope cannot be converted by admitting one new animal.
  if exists(select 1 from public.animales a where a.grupo_id=p_grupo_id and a.proposito_id=purpose
    and a.activo and not exists(select 1 from economics_v2.group_occupancy_memberships m
      where m.animal_id=a.id and m.end_position is null)) then
    perform economics_v2.raise_group_writer_error('23514','baseline_required','group_id',p_grupo_id);
  end if;
  if exists(select 1 from public.animales where id=any(ids))
    or (select count(distinct b) from pg_catalog.unnest(bracelets) b where b is not null)
      <>(select count(*) from pg_catalog.unnest(bracelets) b where b is not null) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','animals',p_grupo_id);
  end if;
  perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
  perform economics_v2.set_group_meat_source_constraints(true);
  effective_on:=(pg_catalog.clock_timestamp() at time zone 'UTC')::date;
  hash:=economics_v2.group_meat_request_hash(p_granja_id,p_operation_id,actor,'group-meat-admission-api.v1',request);
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result)
    values(p_granja_id,p_operation_id,hash,'{}');
  insert into public.altas_animales(granja_id,tipo_animal_id,grupo_id,proposito_id,tipo_adquisicion_id,
    fecha_alta,cantidad_animales,proveedor,costo_total,notas,created_by)
  values(p_granja_id,p_tipo_animal_id,p_grupo_id,purpose,p_tipo_adquisicion_id,p_fecha_adquisicion,
    quantity,p_proveedor,total,p_notas,actor) returning * into alta;
  if row(alta.granja_id,alta.tipo_animal_id,alta.grupo_id,alta.proposito_id,alta.tipo_adquisicion_id,
      alta.fecha_alta,alta.cantidad_animales,alta.proveedor,alta.costo_total,alta.notas,alta.created_by)
    is distinct from row(p_granja_id,p_tipo_animal_id,p_grupo_id,purpose,p_tipo_adquisicion_id,
      p_fecha_adquisicion,quantity,p_proveedor,total,p_notas,actor) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  ordinal:=0;
  for item in select value from pg_catalog.jsonb_array_elements(p_animales) loop
    ordinal:=ordinal+1; v_id:=ids[ordinal];
    insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,alta_id,proposito_id,tipo_adquisicion_id,
      fecha_adquisicion,costo_adquisicion,brazalete,notas,created_by)
    values(v_id,p_granja_id,p_tipo_animal_id,p_grupo_id,alta.id,purpose,p_tipo_adquisicion_id,
      p_fecha_adquisicion,costs[ordinal],bracelets[ordinal],item->>'notas',actor) returning * into animal;
    if row(animal.id,animal.granja_id,animal.tipo_animal_id,animal.grupo_id,animal.alta_id,animal.proposito_id,
        animal.tipo_adquisicion_id,animal.fecha_adquisicion,animal.costo_adquisicion,animal.brazalete,animal.notas,animal.created_by,animal.activo,animal.baja_id)
      is distinct from row(v_id,p_granja_id,p_tipo_animal_id,p_grupo_id,alta.id,purpose,p_tipo_adquisicion_id,
        p_fecha_adquisicion,costs[ordinal],bracelets[ordinal],item->>'notas',actor,true,null::uuid) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    original:=pg_catalog.to_jsonb(animal);
    perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
    if not exists(select 1 from public.animales a where a.id=v_id and pg_catalog.to_jsonb(a)=original)
      or not exists(select 1 from public.altas_animales a where a.id=alta.id and pg_catalog.to_jsonb(a)=pg_catalog.to_jsonb(alta)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    child_id:=pg_catalog.gen_random_uuid();
    child:=economics_v2.enter_group_meat_initial(p_granja_id,child_id,v_id,effective_on,p_grupo_id,purpose,'{}');
    if period is not null and period is distinct from (child->>'destination_period_id')::uuid then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','group_id',p_grupo_id);
    end if;
    period:=(child->>'destination_period_id')::uuid;
    insert into economics_v2.group_meat_source_pins(granja_id,animal_id,period_id,admission_operation_id,
      entry_operation_id,entry_receipt,alta_id,animal_source,alta_source)
    values(p_granja_id,v_id,period,p_operation_id,child_id,child,alta.id,original,pg_catalog.to_jsonb(alta));
  end loop;
  result:=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
    'receipt_version','group-meat-admission.v1','operation_id',p_operation_id,'alta_id',alta.id,
    'period_id',period,'animal_ids',ids,'effective_on',effective_on,'acquisition_cost',total,'replayed',false);
  update economics_v2.group_occupancy_operations set result=admission_write.result
    where granja_id=p_granja_id and operation_id=p_operation_id;
  perform economics_v2.complete_group_meat_gateway(p_granja_id,p_operation_id,actor,'admission',request,result);
  perform economics_v2.inspect_group_meat_source_pins(p_granja_id,ids);
  perform economics_v2.set_group_meat_source_constraints(false);
  perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
  return result;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.capture_group_meat_legacy_exclusions(uuid,uuid)',$group_meat_ddl$
create function economics_v2.capture_group_meat_legacy_exclusions(p_farm uuid,p_group uuid)
returns jsonb language sql stable security invoker set search_path='' set timezone='UTC' as $$
  with animals as (select id from public.animales where granja_id=p_farm and grupo_id=p_group),
  cycles as (select distinct c.id from economics_v2.cycles c join economics_v2.cycle_animals a on a.cycle_id=c.id
    where c.granja_id=p_farm and a.animal_id in(select id from animals))
  select pg_catalog.jsonb_build_object(
    'sales',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(s) order by s.id),'[]')
      from public.venta_animal s where s.granja_id=p_farm and (s.grupo_id=p_group or s.animal_id in(select id from animals))),
    'mixtures',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(m) order by m.id),'[]')
      from public.mezcla m where m.granja_id=p_farm and m.grupo_id=p_group),
    'historical_animals',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(a) order by a.id),'[]')
      from public.animales a where a.granja_id=p_farm and a.grupo_id=p_group and not a.activo),
    'cycles',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(c) order by c.id),'[]')
      from economics_v2.cycles c where c.id in(select id from cycles)),
    'cycle_animals',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(a) order by a.cycle_id,a.animal_id),'[]')
      from economics_v2.cycle_animals a where a.cycle_id in(select id from cycles)),
    'cycle_feeds',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(f) order by f.id),'[]')
      from economics_v2.cycle_feeds f where f.cycle_id in(select id from cycles)),
    'cycle_expenses',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(e) order by e.id),'[]')
      from economics_v2.cycle_expenses e where e.cycle_id in(select id from cycles)));
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.activate_group_meat_baseline_impl(uuid,uuid,uuid,jsonb)',$group_meat_ddl$
create function economics_v2.activate_group_meat_baseline_impl(
  p_granja_id uuid,p_operation_id uuid,p_grupo_id uuid,p_costos jsonb
) returns jsonb language plpgsql volatile security definer set search_path='' set timezone='UTC' as $$
<<baseline_write>>
declare actor uuid; request jsonb; result jsonb; ids uuid[]:='{}'; costs numeric[]:='{}';
  item jsonb; v_id uuid; purpose uuid; v_cost numeric; total numeric:=0; quantity integer;
  animal public.animales%rowtype; group_row public.grupos%rowtype; original jsonb;
  originals jsonb:='{}'; exclusions jsonb; clock timestamptz; period uuid; child_id uuid; child jsonb;
  ordered_ids uuid[]; expected_ids uuid[]; ordinal integer;
begin
  actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  request:=pg_catalog.jsonb_build_object('group_id',p_grupo_id,'costs',p_costos);
  perform economics_v2.lock_group_meat_gateway(p_granja_id,actor);
  result:=economics_v2.read_group_meat_gateway_receipt(p_granja_id,p_operation_id,actor,'baseline',request);
  if result is not null then
    select pg_catalog.array_agg(value::uuid) into ids from pg_catalog.jsonb_array_elements_text(result->'animal_ids');
    if not exists(select 1 from economics_v2.group_meat_baselines b where b.granja_id=p_granja_id
      and b.operation_id=p_operation_id and b.period_id=(result->>'period_id')::uuid
      and b.effective_at=(result->>'effective_at')::timestamptz and b.animal_ids=ids) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    perform economics_v2.inspect_group_meat_source_pins(p_granja_id,ids);
    return result||pg_catalog.jsonb_build_object('replayed',true);
  end if;
  if p_grupo_id is null or pg_catalog.jsonb_typeof(p_costos) is distinct from 'array' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','costs',p_grupo_id);
  end if;
  quantity:=pg_catalog.jsonb_array_length(p_costos);
  if quantity=0 then perform economics_v2.raise_group_writer_error('22023','invalid_request','costs',p_grupo_id); end if;
  select * into group_row from public.grupos where id=p_grupo_id and granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',p_grupo_id); end if;
  for item in select value from pg_catalog.jsonb_array_elements(p_costos) loop
    if pg_catalog.jsonb_typeof(item) is distinct from 'object' or not item ?& array['animal_id','costo_adquisicion']
      or (select count(*) from pg_catalog.jsonb_object_keys(item))<>2 then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','costs',p_grupo_id);
    end if;
    begin v_id:=(item->>'animal_id')::uuid; v_cost:=(item->>'costo_adquisicion')::numeric;
    exception when invalid_text_representation or numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','costs',p_grupo_id);
    end;
    if v_id is null or v_id=any(ids) or v_cost is null or v_cost<0 or v_cost in('NaN','Infinity','-Infinity') then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','costs',p_grupo_id);
    end if;
    ids:=pg_catalog.array_append(ids,v_id); costs:=pg_catalog.array_append(costs,v_cost); total:=total+v_cost;
  end loop;
  select pg_catalog.array_agg(u order by u) into ordered_ids from pg_catalog.unnest(ids) u;
  perform 1 from public.animales where id=any(ordered_ids) order by id for update;
  for ordinal in 1..quantity loop
    select * into animal from public.animales where id=ids[ordinal] and granja_id=p_granja_id;
    if not found or animal.grupo_id is distinct from p_grupo_id or animal.tipo_animal_id is distinct from group_row.tipo_animal_id
      or not animal.activo or animal.baja_id is not null then
      perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',ids[ordinal]);
    end if;
    if purpose is null then purpose:=animal.proposito_id; end if;
    if purpose is null or animal.proposito_id is distinct from purpose
      or (animal.costo_adquisicion is not null and animal.costo_adquisicion is distinct from costs[ordinal]) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','costs',p_grupo_id);
    end if;
    originals:=originals||pg_catalog.jsonb_build_object(animal.id::text,pg_catalog.to_jsonb(animal));
  end loop;
  perform 1 from public.cat_proposito_animal where id=purpose and granja_id=p_granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',purpose); end if;
  if not exists(select 1 from public.cat_proposito_animal where id=purpose and codigo_calculo='carne' and activo) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',purpose);
  end if;
  perform 1 from public.tipo_animal where id=group_row.tipo_animal_id and granja_id=p_granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','type_id',group_row.tipo_animal_id); end if;
  if exists(select 1 from economics_v2.group_occupancy_periods where group_id=p_grupo_id and purpose_id=purpose)
    or exists(select 1 from economics_v2.group_animal_acquisition_basis where animal_id=any(ids)) then
    perform economics_v2.raise_group_writer_error('23514','baseline_already_active','group_id',p_grupo_id);
  end if;
  select pg_catalog.array_agg(id order by id) into expected_ids from public.animales
    where granja_id=p_granja_id and grupo_id=p_grupo_id and proposito_id=purpose and activo;
  if expected_ids is distinct from ordered_ids then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','costs',p_grupo_id);
  end if;
  exclusions:=economics_v2.capture_group_meat_legacy_exclusions(p_granja_id,p_grupo_id);
  perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
  perform economics_v2.set_group_meat_source_constraints(true);
  clock:=pg_catalog.clock_timestamp();
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result)
  values(p_granja_id,p_operation_id,economics_v2.group_meat_request_hash(p_granja_id,p_operation_id,
    actor,'group-meat-baseline-api.v1',request),'{}');
  for ordinal in 1..quantity loop
    v_id:=ids[ordinal]; original:=originals->v_id::text;
    if original->'costo_adquisicion'='null'::jsonb then
      update public.animales set costo_adquisicion=costs[ordinal] where id=v_id returning * into animal;
      original:=original||pg_catalog.jsonb_build_object('costo_adquisicion',costs[ordinal]);
    end if;
    perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
    if not exists(select 1 from public.animales a where a.id=v_id
      and (pg_catalog.to_jsonb(a)-'updated_at')=(original-'updated_at')) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    child_id:=pg_catalog.gen_random_uuid();
    child:=economics_v2.enter_group_meat_initial(p_granja_id,child_id,v_id,(clock at time zone 'UTC')::date,p_grupo_id,purpose,'{}');
    period:=(child->>'destination_period_id')::uuid;
    insert into economics_v2.group_meat_source_pins(granja_id,animal_id,period_id,admission_operation_id,
      entry_operation_id,entry_receipt,alta_id,animal_source,alta_source)
    select p_granja_id,v_id,period,p_operation_id,child_id,child,(original->>'alta_id')::uuid,original,
      (select pg_catalog.to_jsonb(a) from public.altas_animales a where a.id=(original->>'alta_id')::uuid);
  end loop;
  insert into economics_v2.group_meat_baselines(granja_id,period_id,operation_id,group_id,purpose_id,
    effective_at,animal_ids,excluded_sources)
  values(p_granja_id,period,p_operation_id,p_grupo_id,purpose,clock,ids,exclusions);
  result:=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
    'receipt_version','group-meat-baseline.v1','operation_id',p_operation_id,'period_id',period,
    'animal_ids',ids,'acquisition_cost',total,'effective_on',(clock at time zone 'UTC')::date,
    'effective_at',clock,'replayed',false);
  update economics_v2.group_occupancy_operations set result=baseline_write.result
    where granja_id=p_granja_id and operation_id=p_operation_id;
  perform economics_v2.complete_group_meat_gateway(p_granja_id,p_operation_id,actor,'baseline',request,result);
  perform economics_v2.inspect_group_meat_source_pins(p_granja_id,ids);
  perform economics_v2.set_group_meat_source_constraints(false);
  perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
  return result;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.get_group_feed_context_impl(uuid,uuid)',$group_meat_ddl$
create function economics_v2.get_group_feed_context_impl(p_granja_id uuid,p_mezcla_id uuid)
returns jsonb language plpgsql stable security definer set search_path='' set timezone='UTC' as $$
declare actor uuid:=auth.uid(); role_name text; result jsonb;
  source public.mezcla%rowtype; allocation economics_v2.group_period_feed_allocations%rowtype;
  components jsonb; component_count integer; category_count integer; quantity numeric; cost numeric;
  digest text;
begin
  -- STABLE: all subqueries share the caller statement snapshot. No writer helper,
  -- locks, advisory calls, sequences or source/ledger mutation is used by this read.
  select m.rol::text into role_name from public.miembros_granja m
    join economics_v2.feature_flags f on f.granja_id=m.granja_id and f.economics_v2_enabled
    where m.granja_id=p_granja_id and m.user_id=actor and m.rol::text in('owner','editor','viewer');
  if actor is null or role_name is null then
    raise exception using errcode='42501',message='Group food context access denied';
  end if;
  select pg_catalog.jsonb_build_object('contract_version','group-feed-edit-context.v1',
    'granja_id',p_granja_id,'source_kind','farmGroup','group_id',m.grupo_id,
    'can_edit',role_name in('owner','editor'),'mixture',pg_catalog.to_jsonb(m),
    'assignment',pg_catalog.jsonb_build_object('period_id',a.period_id,
      'status',case when p.end_position is null then 'open' else 'closed' end,'updated_at',a.updated_at),
    'components',(select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
      'component',pg_catalog.to_jsonb(mc),'food',pg_catalog.to_jsonb(c)) order by mc.id)
      from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id
      where mc.mezcla_id=m.id and mc.granja_id=p_granja_id and c.granja_id=p_granja_id))
  into result from public.mezcla m
    join economics_v2.group_period_feed_allocations a on a.mixture_id=m.id and a.granja_id=m.granja_id
    join economics_v2.group_occupancy_periods p on p.id=a.period_id and p.granja_id=a.granja_id and p.group_id=m.grupo_id
    join public.grupos g on g.id=m.grupo_id and g.granja_id=m.granja_id
    join public.cat_proposito_animal purpose on purpose.id=p.purpose_id and purpose.granja_id=p.granja_id and purpose.codigo_calculo='carne'
  where m.id=p_mezcla_id and m.granja_id=p_granja_id;
  if not found then raise exception using errcode='42501',message='Group food context is unavailable'; end if;
  if result->'components' is null or result->'components'='null'::jsonb
    or exists(select 1 from public.mezcla_comida mc left join public.comida c on c.id=mc.comida_id
      where mc.mezcla_id=p_mezcla_id and (mc.granja_id is distinct from p_granja_id
        or c.id is null or c.granja_id is distinct from p_granja_id)) then
    raise exception using errcode='23514',message='Group food source is inconsistent';
  end if;
  select * into source from public.mezcla m where m.id=p_mezcla_id and m.granja_id=p_granja_id;
  select * into allocation from economics_v2.group_period_feed_allocations a where a.mixture_id=p_mezcla_id and a.granja_id=p_granja_id;
  if (pg_catalog.to_jsonb(source)->>'group_meat_period_id')::uuid is not null
    and (pg_catalog.to_jsonb(source)->>'group_meat_period_id')::uuid is distinct from allocation.period_id then
    raise exception using errcode='23514',message='Group food source period differs from assignment';
  end if;
  if exists(select 1 from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id
    left join public.cat_comida cc on cc.id=c.cat_comida_id
    where mc.mezcla_id=p_mezcla_id and (cc.id is null or cc.granja_id is distinct from p_granja_id
      or mc.cantidad is null or mc.cantidad<=0 or mc.cantidad in('NaN','Infinity','-Infinity')
      or c.precio is null or c.precio<0 or c.precio in('NaN','Infinity','-Infinity')
      or exists(select 1 from public.mezcla_comida other where other.comida_id=mc.comida_id and other.id<>mc.id))) then
    raise exception using errcode='23514',message='Group food component values or ownership are inconsistent';
  end if;
  select count(*),count(distinct c.cat_comida_id),sum(mc.cantidad),sum(c.precio),
    pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('component_id',mc.id,'food_id',c.id,
      'category_id',c.cat_comida_id,'quantity_kg',mc.cantidad,'total_cost',c.precio) order by mc.id)
  into component_count,category_count,quantity,cost,components
  from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id where mc.mezcla_id=p_mezcla_id;
  digest:=economics_v2.group_meat_result_hash(pg_catalog.jsonb_build_object(
    'source_version','group-feed-source.v1','granja_id',source.granja_id,'mixture_id',source.id,
    'group_id',source.grupo_id,'fecha_inicio',source.fecha_inicio,'fecha_termino',source.fecha_termino,
    'updated_at_utc',pg_catalog.to_char(source.updated_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
    'components',components));
  if component_count=0 or category_count<>component_count
    or allocation.component_count is distinct from component_count
    or allocation.quantity_kg is distinct from quantity or allocation.total_cost is distinct from cost
    or allocation.source_updated_at is distinct from source.updated_at
    or allocation.occurred_on is distinct from source.fecha_inicio or allocation.source_digest is distinct from digest then
    raise exception using errcode='23514',message='Group food assignment disagrees with actual captured source';
  end if;
  return result;
end;
$$;

-- Branch-aware inspector. Historical partial batches keep their exact old domain,
-- manifest, source digest and receipt; p_batch in the RETAINED inspector is never
-- repurposed. This closed invoker also understands new nonfinal singles/final batches.
$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.inspect_operational_group_meat_sale(uuid,uuid,uuid,uuid,boolean)',$group_meat_ddl$
create function economics_v2.inspect_operational_group_meat_sale(
  p_farm uuid,p_period uuid,p_operation uuid,p_sale uuid,p_completed boolean
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare sale public.venta_animal%rowtype; baja public.bajas_animales%rowtype;
  binding economics_v2.group_period_sale_bindings%rowtype; period economics_v2.group_occupancy_periods%rowtype;
  op economics_v2.group_occupancy_operations%rowtype; snapshot economics_v2.group_meat_snapshots%rowtype;
  event economics_v2.group_occupancy_events%rowtype; member economics_v2.group_occupancy_memberships%rowtype;
  ids uuid[]; batch boolean; final_sale boolean; dispositions jsonb:='[]'; lineage jsonb:='[]';
  basis_before numeric; version bigint; manifest text; request jsonb; digest text; result jsonb; domain text;
begin
  select * into op from economics_v2.group_occupancy_operations where granja_id=p_farm and operation_id=p_operation;
  if not found or op.event_position is null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  select * into period from economics_v2.group_occupancy_periods where granja_id=p_farm and id=p_period;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation); end if;
  select * into sale from public.venta_animal where id=p_sale;
  if not found or sale.granja_id is distinct from p_farm or sale.grupo_id is distinct from period.group_id
    or sale.record_kind not in('individual','group') or sale.precio is not null
    or sale.peso is null or sale.peso<=0 or sale.peso in('NaN','Infinity','-Infinity')
    or sale.total_amount is null or sale.total_amount<0 or sale.total_amount in('NaN','Infinity','-Infinity')
    or not pg_catalog.isfinite(sale.created_at) or not pg_catalog.isfinite(sale.fecha_venta)
    or sale.fecha_venta<period.starts_on or not exists(select 1 from public.tipo_animal t
      where t.id=sale.tipo_animal_id and t.granja_id=p_farm) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  batch:=sale.record_kind='group'; final_sale:=period.end_position=op.event_position;
  final_sale:=coalesce(final_sale,false);
  select * into baja from public.bajas_animales where id=sale.baja_id;
  if not found or row(baja.granja_id,baja.tipo_animal_id,baja.cantidad_animales,baja.importe_total,baja.fecha_baja,baja.created_by)
    is distinct from row(p_farm,sale.tipo_animal_id,sale.quantity,sale.total_amount,sale.fecha_venta,sale.created_by)
    or not pg_catalog.isfinite(baja.created_at) or not exists(select 1 from public.cat_razon_baja r
      where r.id=baja.razon_baja_id and (r.granja_id=p_farm or r.granja_id is null)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  select * into binding from economics_v2.group_period_sale_bindings where sale_id=p_sale;
  if not found or row(binding.granja_id,binding.period_id,binding.record_kind,binding.quantity,binding.saleable_kg,binding.total_amount)
    is distinct from row(p_farm,p_period,sale.record_kind,sale.quantity,sale.peso,sale.total_amount)
    or not pg_catalog.isfinite(binding.created_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  select pg_catalog.array_agg(animal_id order by animal_id) into ids
    from economics_v2.group_occupancy_events where sale_id=p_sale;
  if pg_catalog.cardinality(ids) is distinct from sale.quantity
    or (batch and (sale.quantity<2 or sale.animal_id is not null))
    or (not batch and (sale.quantity<>1 or sale.animal_id is distinct from ids[1]))
    or (select count(*) from economics_v2.group_occupancy_events
      where granja_id=p_farm and operation_id=p_operation)<>sale.quantity then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  manifest:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object('provenance_version',
    case when batch then 'group-sale-disposition.v1' else 'group-individual-sale-disposition.v1' end,
    'sale_id',p_sale,'baja_id',baja.id,'period_id',p_period)||pg_catalog.jsonb_build_object(
    case when batch then 'animal_ids' else 'animal_id' end,case when batch then pg_catalog.to_jsonb(ids) else pg_catalog.to_jsonb(ids[1]) end))::text;
  for event in select * from economics_v2.group_occupancy_events where sale_id=p_sale order by animal_id loop
    select * into member from economics_v2.group_occupancy_memberships where id=event.membership_id;
    if not found or row(member.granja_id,member.period_id,member.animal_id,member.end_position)
      is distinct from row(p_farm,p_period,event.animal_id,op.event_position)
      or not(member.position_span<@period.position_span)
      or row(event.granja_id,event.period_id,event.operation_id,event.event_position,event.effective_on,event.action,event.reason)
      is distinct from row(p_farm,p_period,p_operation,op.event_position,sale.fecha_venta,'exit',manifest)
      or event.basis_transfer_id is not null or not pg_catalog.isfinite(event.created_at)
      or (select count(*) from economics_v2.group_occupancy_events e where e.membership_id=member.id
        and e.event_position=member.start_position and e.action in('enter','transfer','purpose_change'))<>1 then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
    end if;
    select sum(signed_amount) into basis_before from economics_v2.group_acquisition_basis_entries
      where granja_id=p_farm and animal_id=event.animal_id and period_id=p_period and account_kind='period';
    select count(distinct operation_id) into version from economics_v2.group_occupancy_events
      where granja_id=p_farm and animal_id=event.animal_id and event_position<=op.event_position
        and action in('transfer','purpose_change','exit','delete','reactivate');
    if basis_before is null or version<=0 then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
    end if;
    dispositions:=dispositions||pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object('animal_id',event.animal_id,
      'membership_id',member.id,'exit_event_id',event.id,'basis_before',basis_before,'basis_after',0,'state_version',version));
    lineage:=lineage||pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object('animal_id',event.animal_id,
      'membership',pg_catalog.to_jsonb(member),'event',pg_catalog.to_jsonb(event)||pg_catalog.jsonb_build_object('created_at',
        pg_catalog.to_char(event.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'))));
  end loop;
  digest:=economics_v2.group_meat_result_hash(pg_catalog.jsonb_build_object('digest_version',
    case when batch then 'group-meat-sale-source.v1' else 'group-meat-sale-individual-source.v1' end,
    'sale',pg_catalog.to_jsonb(sale)||pg_catalog.jsonb_build_object('created_at',pg_catalog.to_char(sale.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'baja',pg_catalog.to_jsonb(baja)||pg_catalog.jsonb_build_object('created_at',pg_catalog.to_char(baja.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'binding',(pg_catalog.to_jsonb(binding)-'source_digest')||pg_catalog.jsonb_build_object('created_at',pg_catalog.to_char(binding.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')))
    ||pg_catalog.jsonb_build_object(case when batch then 'dispositions' else 'disposition' end,
      case when batch then lineage else lineage->0 end));
  domain:=case when batch then case when final_sale then 'group-meat-sale-batch-closing.v1' else 'group-meat-sale-nonclosing.v1' end
    else case when final_sale then 'group-meat-sale-individual-closing.v1' else 'group-meat-sale-individual.v1' end end;
  request:=pg_catalog.jsonb_build_object('period_id',p_period,'sold_on',sale.fecha_venta,'saleable_kg',sale.peso,
    'total_amount',sale.total_amount,'razon_baja_id',baja.razon_baja_id,'notes',baja.notas)
    ||pg_catalog.jsonb_build_object(case when batch then 'animal_ids' else 'animal_id' end,
      case when batch then pg_catalog.to_jsonb(ids) else pg_catalog.to_jsonb(ids[1]) end);
  if op.payload_hash is distinct from economics_v2.group_meat_request_hash(p_farm,p_operation,sale.created_by,domain,request) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  if final_sale then
    select * into snapshot from economics_v2.group_meat_snapshots where granja_id=p_farm and period_id=p_period;
    if not found or snapshot.snapshot_version<>'group-meat-snapshot.forward.v3'
      or not pg_catalog.isfinite(snapshot.created_at)
      or pg_catalog.jsonb_typeof(snapshot.payload) is distinct from 'object'
      or snapshot.payload->>'purpose_code' is distinct from 'carne'
      or snapshot.payload->'metrics' is distinct from economics_v2.calculate_group_period_live_metrics(p_farm,p_period)
      or period.closed_on is distinct from sale.fecha_venta
      or exists(select 1 from economics_v2.group_occupancy_memberships where period_id=p_period and end_position is null)
      or exists(select 1 from economics_v2.group_period_feed_allocations where period_id=p_period and finalized_at is null) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
    end if;
    if (select count(*) from pg_catalog.jsonb_object_keys(snapshot.payload))<>3
      or pg_catalog.jsonb_typeof(snapshot.payload->'group_name') is distinct from 'string' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
    end if;
  end if;
  result:=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3','receipt_version',
    case when batch and not final_sale then 'group-meat-sale-batch.v1' else domain end,
    'operation_id',p_operation,'sale_id',p_sale,'baja_id',baja.id,'period_id',p_period,'group_id',period.group_id,
    'sold_on',sale.fecha_venta,'event_position',op.event_position,'record_kind',sale.record_kind,'quantity',sale.quantity,
    'saleable_kg',sale.peso,'total_amount',sale.total_amount,'source_digest',digest,
    'source_status',case when final_sale then 'closed' else 'open' end,'snapshot_id',snapshot.id,'replayed',false)
    ||case when batch then pg_catalog.jsonb_build_object('animal_ids',ids,'dispositions',dispositions)
      else pg_catalog.jsonb_build_object('animal_id',ids[1],'disposition',dispositions->0) end;
  if (p_completed and (op.result is distinct from result or binding.source_digest is distinct from digest))
    or (not p_completed and (op.result is distinct from '{}'::jsonb or binding.source_digest is distinct from 'pending')) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation);
  end if;
  return result;
end;
$$;

-- Bounded before/after observation of the physical Group's retained sources.
-- Selected animal dispositions and this sale's own new rows are checked separately.
-- Only finalization clocks/current-period closing bounds are normalized on a
-- final call. Header/component/food, old fiscal and Cycle rows remain row-exact.
$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.retain_group_meat_sale_scope(uuid,uuid,uuid,uuid[],uuid,uuid,uuid,boolean)',$group_meat_ddl$
create function economics_v2.retain_group_meat_sale_scope(
  p_farm uuid,p_group uuid,p_period uuid,p_selected uuid[],p_operation uuid,
  p_sale uuid,p_baja uuid,p_final boolean
) returns jsonb language sql stable security invoker set search_path='' set timezone='UTC' as $$
  with animals as(select a.id from public.animales a where a.granja_id=p_farm and a.grupo_id=p_group),
  periods as(select p.id from economics_v2.group_occupancy_periods p where p.granja_id=p_farm and p.group_id=p_group),
  headers as(select m.id from public.mezcla m where m.granja_id=p_farm and m.grupo_id=p_group),
  cycles as(select distinct c.id from economics_v2.cycles c join economics_v2.cycle_animals a on a.cycle_id=c.id
    where c.granja_id=p_farm and a.animal_id in(select id from animals)),
  sales as(select s.id,s.baja_id from public.venta_animal s where s.granja_id=p_farm
    and (s.grupo_id=p_group or s.animal_id in(select id from animals)) and s.id is distinct from p_sale)
  select pg_catalog.jsonb_build_object(
    'group',(select pg_catalog.to_jsonb(g) from public.grupos g where g.id=p_group),
    'type',(select pg_catalog.to_jsonb(t) from public.tipo_animal t join public.grupos g on g.tipo_animal_id=t.id where g.id=p_group),
    'purposes',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(c) order by c.id),'[]')
      from public.cat_proposito_animal c where c.id in(select p.purpose_id from economics_v2.group_occupancy_periods p where p.id in(select id from periods))),
    'periods',(select coalesce(pg_catalog.jsonb_agg(case when p.id=p_period and p_final
      then pg_catalog.to_jsonb(p)-array['closed_on','end_position','position_span'] else pg_catalog.to_jsonb(p) end order by p.id),'[]')
      from economics_v2.group_occupancy_periods p where p.id in(select id from periods)),
    'animals',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(a) order by a.id),'[]')
      from public.animales a where a.id in(select id from animals) and not a.id=any(p_selected)),
    'basis',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(b) order by b.animal_id),'[]')
      from economics_v2.group_animal_acquisition_basis b where b.animal_id in(select id from animals) and not b.animal_id=any(p_selected)),
    'entries',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(e) order by e.id),'[]')
      from economics_v2.group_acquisition_basis_entries e where e.period_id in(select id from periods)),
    'operations',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(o) order by o.operation_id),'[]')
      from economics_v2.group_occupancy_operations o where o.granja_id=p_farm and o.operation_id<>p_operation
        and exists(select 1 from economics_v2.group_occupancy_events e where e.granja_id=o.granja_id
          and e.operation_id=o.operation_id and e.period_id in(select id from periods))),
    'headers',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(m) order by m.id),'[]') from public.mezcla m where m.id in(select id from headers)),
    'components',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(mc) order by mc.id),'[]') from public.mezcla_comida mc where mc.mezcla_id in(select id from headers)),
    'foods',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(c) order by c.id),'[]') from public.comida c
      where c.id in(select mc.comida_id from public.mezcla_comida mc where mc.mezcla_id in(select id from headers))),
    'allocations',(select coalesce(pg_catalog.jsonb_agg(case when a.period_id=p_period and p_final
      then pg_catalog.to_jsonb(a)-array['finalized_at','updated_at'] else pg_catalog.to_jsonb(a) end order by a.id),'[]')
      from economics_v2.group_period_feed_allocations a where a.period_id in(select id from periods)),
    'expenses',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(e) order by e.id),'[]') from economics_v2.group_period_expenses e where e.period_id in(select id from periods)),
    'sales',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(s) order by s.id),'[]') from public.venta_animal s where s.id in(select id from sales)),
    'bajas',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(b) order by b.id),'[]') from public.bajas_animales b
      where b.id in(select baja_id from sales) and b.id is distinct from p_baja),
    'bindings',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(b) order by b.sale_id),'[]') from economics_v2.group_period_sale_bindings b
      where b.period_id in(select id from periods) and b.sale_id is distinct from p_sale),
    'snapshots',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(s) order by s.id),'[]') from economics_v2.group_meat_snapshots s
      where s.period_id in(select id from periods) and (not p_final or s.period_id<>p_period)),
    'cycles',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(c) order by c.id),'[]') from economics_v2.cycles c where c.id in(select id from cycles)),
    'cycle_animals',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(a) order by a.cycle_id,a.animal_id),'[]') from economics_v2.cycle_animals a where a.cycle_id in(select id from cycles)),
    'cycle_feeds',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(f) order by f.id),'[]') from economics_v2.cycle_feeds f where f.cycle_id in(select id from cycles)),
    'cycle_expenses',(select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(e) order by e.id),'[]') from economics_v2.cycle_expenses e where e.cycle_id in(select id from cycles)));
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.record_group_meat_sale_impl(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',$group_meat_ddl$
create function economics_v2.record_group_meat_sale_impl(
  p_granja_id uuid,p_operation_id uuid,p_period_id uuid,p_animal_ids uuid[],p_sold_on date,
  p_saleable_kg numeric,p_total_amount numeric,p_razon_baja_id uuid,p_notes text
) returns jsonb language plpgsql volatile security definer set search_path='' set timezone='UTC' as $$
<<sale_write>>
declare actor uuid; ids uuid[]; active_ids uuid[]; physical_ids uuid[]; all_ids uuid[]; quantity integer;
  request jsonb; result jsonb; core_request jsonb; domain text; final_sale boolean;
  period economics_v2.group_occupancy_periods%rowtype; group_row public.grupos%rowtype;
  animal public.animales%rowtype; member economics_v2.group_occupancy_memberships%rowtype;
  basis economics_v2.group_animal_acquisition_basis%rowtype; feed economics_v2.group_period_feed_allocations%rowtype;
  reason public.cat_razon_baja%rowtype; sale public.venta_animal%rowtype; baja public.bajas_animales%rowtype;
  v_id uuid; event_id uuid; sale_id uuid; baja_id uuid; position bigint; snapshot_id uuid;
  original jsonb; manifest text; clock timestamptz; prior record; exclusions jsonb:='{}';
  retained jsonb; selected_before jsonb; selected_row jsonb; expected_row jsonb; expected_metrics jsonb;
  metrics_before jsonb; expected_revenue numeric; expected_kg numeric; before_period jsonb;
begin
  actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  if p_animal_ids is null or pg_catalog.array_ndims(p_animal_ids) is distinct from 1
    or pg_catalog.cardinality(p_animal_ids)=0 or pg_catalog.array_position(p_animal_ids,null) is not null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_ids',null);
  end if;
  select pg_catalog.array_agg(distinct u order by u) into ids from pg_catalog.unnest(p_animal_ids) u;
  quantity:=pg_catalog.cardinality(ids);
  if quantity<>pg_catalog.cardinality(p_animal_ids) or p_period_id is null or p_sold_on is null
    or not pg_catalog.isfinite(p_sold_on) or p_sold_on>current_date
    or p_saleable_kg is null or p_saleable_kg<=0 or p_saleable_kg in('NaN','Infinity','-Infinity')
    or p_total_amount is null or p_total_amount<0 or p_total_amount in('NaN','Infinity','-Infinity') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sale',p_period_id);
  end if;
  request:=pg_catalog.jsonb_build_object('period_id',p_period_id,'animal_ids',ids,'sold_on',p_sold_on,
    'saleable_kg',p_saleable_kg,'total_amount',p_total_amount,'razon_baja_id',p_razon_baja_id,'notes',p_notes);
  perform economics_v2.lock_group_meat_gateway(p_granja_id,actor);
  result:=economics_v2.read_group_meat_gateway_receipt(p_granja_id,p_operation_id,actor,'sale',request);
  if result is not null then
    result:=economics_v2.inspect_operational_group_meat_sale(p_granja_id,p_period_id,p_operation_id,(result->>'sale_id')::uuid,true);
    perform economics_v2.inspect_group_meat_source_pins(p_granja_id,ids);
    perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
    return result||pg_catalog.jsonb_build_object('replayed',true);
  end if;
  select * into period from economics_v2.group_occupancy_periods where id=p_period_id and granja_id=p_granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  select * into group_row from public.grupos where id=period.group_id and granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',period.group_id); end if;
  perform 1 from public.cat_proposito_animal where id=period.purpose_id and granja_id=p_granja_id for share;
  perform 1 from public.tipo_animal where id=group_row.tipo_animal_id and granja_id=p_granja_id for share;
  select * into period from economics_v2.group_occupancy_periods where id=p_period_id and granja_id=p_granja_id for update;
  if period.end_position is not null or period.closed_on is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  select pg_catalog.array_agg(animal_id order by animal_id) into all_ids
    from economics_v2.group_occupancy_memberships where period_id=p_period_id;
  perform 1 from public.animales where id=any(all_ids) order by id for update;
  perform 1 from economics_v2.group_animal_acquisition_basis where animal_id=any(all_ids) order by animal_id for update;
  perform 1 from economics_v2.group_occupancy_memberships where period_id=p_period_id order by id for update;
  select pg_catalog.array_agg(animal_id order by animal_id) into active_ids
    from economics_v2.group_occupancy_memberships where period_id=p_period_id and end_position is null;
  select pg_catalog.array_agg(id order by id) into physical_ids from public.animales
    where granja_id=p_granja_id and grupo_id=period.group_id and proposito_id=period.purpose_id and activo;
  if active_ids is null or active_ids is distinct from physical_ids or not(ids<@active_ids) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  final_sale:=ids=active_ids;
  if exists(select 1 from economics_v2.group_meat_snapshots s where s.period_id=p_period_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  perform economics_v2.inspect_group_meat_source_pins(p_granja_id,all_ids);
  if period.starts_on>p_sold_on or exists(select 1 from public.animales where id=any(ids) and fecha_adquisicion>p_sold_on)
    or exists(select 1 from economics_v2.group_occupancy_events where period_id=p_period_id and effective_on>p_sold_on) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_period_id);
  end if;
  select * into reason from public.cat_razon_baja where id=p_razon_baja_id
    and (granja_id=p_granja_id or granja_id is null) for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','razon_baja_id',p_razon_baja_id); end if;
  if not reason.activo or not reason.genera_ingreso then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','razon_baja_id',p_razon_baja_id);
  end if;
  for prior in select b.sale_id,e.operation_id from economics_v2.group_period_sale_bindings b
    join lateral(select distinct e0.operation_id from economics_v2.group_occupancy_events e0 where e0.sale_id=b.sale_id) e on true
    where b.period_id=p_period_id order by b.sale_id loop
    perform economics_v2.inspect_operational_group_meat_sale(p_granja_id,p_period_id,prior.operation_id,prior.sale_id,true);
  end loop;
  -- Stabilize real source components and expenses before close inspection. Only
  -- this selected purpose's allocation is finalized, never another open purpose.
  perform 1 from economics_v2.group_period_feed_allocations where period_id=p_period_id order by id for update;
  perform 1 from public.mezcla where id in(select mixture_id from economics_v2.group_period_feed_allocations
    where period_id=p_period_id) order by id for update;
  perform 1 from public.mezcla_comida where mezcla_id in(select mixture_id from economics_v2.group_period_feed_allocations
    where period_id=p_period_id) order by id for update;
  perform 1 from public.comida where id in(select comida_id from public.mezcla_comida where mezcla_id in(
    select mixture_id from economics_v2.group_period_feed_allocations where period_id=p_period_id)) order by id for update;
  perform 1 from economics_v2.group_period_expenses where period_id=p_period_id order by id for update;
  if exists(select 1 from economics_v2.group_period_expenses where period_id=p_period_id and occurred_on>p_sold_on) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_period_id);
  end if;
  if final_sale then
    select excluded_sources into exclusions from economics_v2.group_meat_baselines
      where granja_id=p_granja_id and period_id=p_period_id;
    exclusions:=coalesce(exclusions,'{}');
    if exists(select 1 from public.venta_animal s where s.granja_id=p_granja_id
      and (s.grupo_id=period.group_id or s.animal_id=any(all_ids))
      and not exists(select 1 from economics_v2.group_period_sale_bindings b where b.sale_id=s.id)
      and not exists(select 1 from pg_catalog.jsonb_array_elements(coalesce(exclusions->'sales','[]')) x
        where x->>'id'=s.id::text)) then
      perform economics_v2.raise_group_writer_error('23514','period_close_unfinalized_facts','period_id',p_period_id);
    end if;
    for feed in select * from economics_v2.group_period_feed_allocations where period_id=p_period_id order by id loop
      perform economics_v2.validate_group_feed_allocation_for_close(p_granja_id,p_period_id,feed.id);
    end loop;
  end if;
  perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
  retained:=economics_v2.retain_group_meat_sale_scope(p_granja_id,period.group_id,p_period_id,ids,p_operation_id,null,null,final_sale);
  before_period:=pg_catalog.to_jsonb(period);
  select pg_catalog.jsonb_object_agg(a.id::text,pg_catalog.jsonb_build_object(
    'animal',pg_catalog.to_jsonb(a),'basis',pg_catalog.to_jsonb(b),'member',pg_catalog.to_jsonb(m))) into selected_before
  from public.animales a join economics_v2.group_animal_acquisition_basis b on b.animal_id=a.id and b.granja_id=a.granja_id
  join economics_v2.group_occupancy_memberships m on m.animal_id=a.id and m.period_id=p_period_id and m.end_position is null
  where a.id=any(ids);
  metrics_before:=economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id);
  expected_revenue:=(metrics_before->>'animal_sale_revenue')::numeric+p_total_amount;
  expected_kg:=(metrics_before->>'saleable_kg')::numeric+p_saleable_kg;
  expected_metrics:=metrics_before||pg_catalog.jsonb_build_object(
    'active_animal_count',(metrics_before->>'active_animal_count')::bigint-quantity,
    'exited_animal_count',(metrics_before->>'exited_animal_count')::bigint+quantity,
    'sold_animal_count',(metrics_before->>'sold_animal_count')::bigint+quantity,
    'sale_count',(metrics_before->>'sale_count')::bigint+1,'saleable_kg',expected_kg,
    'animal_sale_revenue',expected_revenue,'profit',expected_revenue-(metrics_before->>'total_cost')::numeric,
    'realized_price_per_kg',expected_revenue/expected_kg,
    'break_even_kg',case when expected_revenue>0 then (metrics_before->>'total_cost')::numeric/(expected_revenue/expected_kg) end,
    'balance_per_animal',(expected_revenue-(metrics_before->>'total_cost')::numeric)/(metrics_before->>'animal_count')::numeric);
  perform economics_v2.set_group_meat_source_constraints(true);
  if quantity>=2 and not final_sale then
    -- Exact retained private producer and hashes, including historical partial batches.
    result:=economics_v2.record_group_meat_sale_nonclosing(p_granja_id,p_operation_id,p_period_id,ids,
      p_sold_on,p_saleable_kg,p_total_amount,p_razon_baja_id,p_notes);
  else
    -- The retained final-single producer updates the period before inserting its
    -- snapshot and therefore needs the old closure constraint deferred. This
    -- gateway supports callers with ALL IMMEDIATE without changing that old mode;
    -- its same-proof native branch below publishes the snapshot before closure.
    domain:=case when quantity>=2 then 'group-meat-sale-batch-closing.v1'
      when final_sale then 'group-meat-sale-individual-closing.v1' else 'group-meat-sale-individual.v1' end;
    core_request:=(request-'animal_ids')||case when quantity>=2 then pg_catalog.jsonb_build_object('animal_ids',ids)
      else pg_catalog.jsonb_build_object('animal_id',ids[1]) end;
    position:=pg_catalog.nextval('economics_v2.group_economics_event_position_seq');
    sale_id:=pg_catalog.gen_random_uuid(); baja_id:=pg_catalog.gen_random_uuid();
    insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
    values(p_granja_id,p_operation_id,economics_v2.group_meat_request_hash(p_granja_id,p_operation_id,actor,domain,core_request),'{}',sale_write.position);
    insert into public.bajas_animales(id,granja_id,tipo_animal_id,razon_baja_id,fecha_baja,cantidad_animales,importe_total,notas,created_by)
    values(sale_write.baja_id,p_granja_id,group_row.tipo_animal_id,p_razon_baja_id,p_sold_on,sale_write.quantity,p_total_amount,p_notes,actor) returning * into baja;
    insert into public.venta_animal(id,granja_id,grupo_id,tipo_animal_id,animal_id,fecha_venta,precio,peso,created_by,baja_id,record_kind,quantity,total_amount)
    values(sale_write.sale_id,p_granja_id,period.group_id,group_row.tipo_animal_id,case when sale_write.quantity=1 then ids[1] end,
      p_sold_on,null,p_saleable_kg,actor,sale_write.baja_id,case when sale_write.quantity=1 then 'individual' else 'group' end,sale_write.quantity,p_total_amount) returning * into sale;
    perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
    if not exists(select 1 from public.bajas_animales b where b.id=baja.id and pg_catalog.to_jsonb(b)=pg_catalog.to_jsonb(baja))
      or not exists(select 1 from public.venta_animal s where s.id=sale.id and pg_catalog.to_jsonb(s)=pg_catalog.to_jsonb(sale)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    insert into economics_v2.group_period_sale_bindings(sale_id,granja_id,period_id,record_kind,quantity,saleable_kg,total_amount,source_digest)
    values(sale_write.sale_id,p_granja_id,p_period_id,sale.record_kind,sale_write.quantity,p_saleable_kg,p_total_amount,'pending');
    manifest:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object('provenance_version',
      case when quantity>=2 then 'group-sale-disposition.v1' else 'group-individual-sale-disposition.v1' end,
      'sale_id',sale_write.sale_id,'baja_id',sale_write.baja_id,'period_id',p_period_id)||pg_catalog.jsonb_build_object(
      case when quantity>=2 then 'animal_ids' else 'animal_id' end,
      case when quantity>=2 then pg_catalog.to_jsonb(ids) else pg_catalog.to_jsonb(ids[1]) end))::text;
    foreach v_id in array ids loop
      select * into animal from public.animales where id=v_id;
      original:=pg_catalog.to_jsonb(animal);
      update public.animales a set activo=false,baja_id=sale_write.baja_id where a.id=v_id;
      if not exists(select 1 from public.animales a where a.id=v_id and (pg_catalog.to_jsonb(a)-'updated_at')=
        ((original||pg_catalog.jsonb_build_object('activo',false,'baja_id',sale_write.baja_id))-'updated_at')) then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      select * into member from economics_v2.group_occupancy_memberships where period_id=p_period_id and animal_id=v_id and end_position is null;
      select * into basis from economics_v2.group_animal_acquisition_basis where granja_id=p_granja_id and animal_id=v_id;
      update economics_v2.group_occupancy_memberships set end_position=sale_write.position where id=member.id;
      event_id:=pg_catalog.gen_random_uuid();
      insert into economics_v2.group_occupancy_events(id,granja_id,period_id,membership_id,animal_id,event_position,effective_on,action,operation_id,sale_id,reason)
      values(event_id,p_granja_id,p_period_id,member.id,v_id,sale_write.position,p_sold_on,'exit',p_operation_id,sale_write.sale_id,manifest);
      update economics_v2.group_animal_acquisition_basis set remaining_basis=0,status='disposed',current_account_kind='disposed',
        current_period_id=null,disposed_event_id=event_id,version=basis.version+1 where granja_id=p_granja_id and animal_id=v_id;
    end loop;
    if final_sale then
      clock:=pg_catalog.clock_timestamp();
      for feed in select * from economics_v2.group_period_feed_allocations where period_id=p_period_id order by id loop
        perform economics_v2.validate_group_feed_allocation_for_close(p_granja_id,p_period_id,feed.id);
        update economics_v2.group_period_feed_allocations set finalized_at=clock,updated_at=clock where id=feed.id;
      end loop;
      insert into economics_v2.group_meat_snapshots(granja_id,period_id,snapshot_version,payload)
      values(p_granja_id,p_period_id,'group-meat-snapshot.forward.v3',pg_catalog.jsonb_build_object(
        'group_name',group_row.nombre,'purpose_code','carne','metrics',economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id)))
      returning id into sale_write.snapshot_id;
      -- Existing immediate closure validation now sees the actual finalized feed,
      -- zero active members and actual snapshot. No old constraint is deferred,
      -- disabled, bypassed or treated as a caller-controlled capability.
      update economics_v2.group_occupancy_periods set closed_on=p_sold_on,end_position=sale_write.position where id=p_period_id;
    end if;
    result:=economics_v2.inspect_operational_group_meat_sale(p_granja_id,p_period_id,p_operation_id,sale_write.sale_id,false);
    update economics_v2.group_period_sale_bindings b set source_digest=sale_write.result->>'source_digest' where b.sale_id=sale_write.sale_id;
    update economics_v2.group_occupancy_operations set result=sale_write.result
      where granja_id=p_granja_id and operation_id=p_operation_id;
  end if;
  perform economics_v2.complete_group_meat_gateway(p_granja_id,p_operation_id,actor,'sale',request,result);
  sale_id:=(result->>'sale_id')::uuid; baja_id:=(result->>'baja_id')::uuid; position:=(result->>'event_position')::bigint;
  if economics_v2.retain_group_meat_sale_scope(p_granja_id,period.group_id,p_period_id,ids,p_operation_id,sale_write.sale_id,sale_write.baja_id,final_sale)
    is distinct from retained or economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id) is distinct from expected_metrics then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  foreach v_id in array ids loop
    selected_row:=selected_before->v_id::text;
    expected_row:=(selected_row->'animal')||pg_catalog.jsonb_build_object('activo',false,'baja_id',sale_write.baja_id);
    if not exists(select 1 from public.animales a where a.id=v_id
      and (pg_catalog.to_jsonb(a)-'updated_at')=(expected_row-'updated_at')) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    select e.id into event_id from economics_v2.group_occupancy_events e where e.sale_id=sale_write.sale_id and e.animal_id=v_id;
    expected_row:=(selected_row->'basis')||pg_catalog.jsonb_build_object('remaining_basis',0,'status','disposed',
      'current_account_kind','disposed','current_period_id',null,'disposed_event_id',event_id,
      'version',(selected_row->'basis'->>'version')::bigint+1);
    if not exists(select 1 from economics_v2.group_animal_acquisition_basis b where b.granja_id=p_granja_id
      and b.animal_id=v_id and pg_catalog.to_jsonb(b)=expected_row) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
    expected_row:=(selected_row->'member')||pg_catalog.jsonb_build_object('end_position',sale_write.position,
      'position_span',pg_catalog.int8range((selected_row->'member'->>'start_position')::bigint,sale_write.position,'[)'));
    if not exists(select 1 from economics_v2.group_occupancy_memberships m
      where m.id=(selected_row->'member'->>'id')::uuid and pg_catalog.to_jsonb(m)=expected_row) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
  end loop;
  expected_row:=before_period;
  if final_sale then
    expected_row:=expected_row||pg_catalog.jsonb_build_object('closed_on',p_sold_on,'end_position',sale_write.position,
      'position_span',pg_catalog.int8range(period.start_position,sale_write.position,'[)'));
    if exists(select 1 from economics_v2.group_period_feed_allocations a where a.period_id=p_period_id
      and (a.finalized_at is distinct from clock or a.updated_at is distinct from clock)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
    end if;
  end if;
  if not exists(select 1 from economics_v2.group_occupancy_periods p where p.id=p_period_id and pg_catalog.to_jsonb(p)=expected_row) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  if economics_v2.inspect_operational_group_meat_sale(p_granja_id,p_period_id,p_operation_id,(result->>'sale_id')::uuid,true)
    is distinct from result then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  perform economics_v2.inspect_group_meat_source_pins(p_granja_id,all_ids);
  perform economics_v2.set_group_meat_source_constraints(false);
  perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
  return result;
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('public.registrar_alta_grupo_carne_v1(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',$group_meat_ddl$
create function public.registrar_alta_grupo_carne_v1(
  p_granja_id uuid,p_operation_id uuid,p_grupo_id uuid,p_tipo_animal_id uuid,
  p_tipo_adquisicion_id uuid,p_fecha_adquisicion date,p_animales jsonb,
  p_costo_total numeric,p_proveedor text,p_notas text
) returns jsonb language sql volatile security invoker set search_path='' set timezone='UTC' as $$
  select economics_v2.record_group_meat_admission_impl(p_granja_id,p_operation_id,p_grupo_id,p_tipo_animal_id,
    p_tipo_adquisicion_id,p_fecha_adquisicion,p_animales,p_costo_total,p_proveedor,p_notas);
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('public.activar_base_grupo_carne_v1(uuid,uuid,uuid,jsonb)',$group_meat_ddl$
create function public.activar_base_grupo_carne_v1(
  p_granja_id uuid,p_operation_id uuid,p_grupo_id uuid,p_costos jsonb
) returns jsonb language sql volatile security invoker set search_path='' set timezone='UTC' as $$
  select economics_v2.activate_group_meat_baseline_impl(p_granja_id,p_operation_id,p_grupo_id,p_costos);
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('public.registrar_venta_grupo_carne_v1(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',$group_meat_ddl$
create function public.registrar_venta_grupo_carne_v1(
  p_granja_id uuid,p_operation_id uuid,p_period_id uuid,p_animal_ids uuid[],p_sold_on date,
  p_saleable_kg numeric,p_total_amount numeric,p_razon_baja_id uuid,p_notes text
) returns jsonb language sql volatile security invoker set search_path='' set timezone='UTC' as $$
  select economics_v2.record_group_meat_sale_impl(p_granja_id,p_operation_id,p_period_id,p_animal_ids,
    p_sold_on,p_saleable_kg,p_total_amount,p_razon_baja_id,p_notes);
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('public.obtener_contexto_mezcla_grupo_v1(uuid,uuid)',$group_meat_ddl$
create function public.obtener_contexto_mezcla_grupo_v1(p_granja_id uuid,p_mezcla_id uuid)
returns jsonb language sql stable security invoker set search_path='' set timezone='UTC' as $$
  select economics_v2.get_group_feed_context_impl(p_granja_id,p_mezcla_id);
$$;

$group_meat_ddl$);
-- Apply ACLs to the precise newly-created inventory, never all old functions.
-- Authenticated execution on the four authorized implementations is necessary
-- for INVOKER delegation; those entry points perform the same actor validation.
do $new_capabilities$
declare p record; client boolean; allowed_definer boolean;
begin
  for p in select p0.oid,p0.proname,p0.prosecdef,n.nspname
    from pg_catalog.pg_proc p0 join pg_catalog.pg_namespace n on n.oid=p0.pronamespace
    where n.nspname in('public','economics_v2') and p0.prokind='f'
      and exists(select 1 from pg_temp.group_meat_expected_functions e where e.function_oid=p0.oid)
      and not exists(select 1 from pg_temp.group_meat_install_functions b where b.oid=p0.oid) loop
    client:=p.proname in('registrar_alta_grupo_carne_v1','activar_base_grupo_carne_v1',
      'registrar_venta_grupo_carne_v1','obtener_contexto_mezcla_grupo_v1',
      'record_group_meat_admission_impl','activate_group_meat_baseline_impl',
      'record_group_meat_sale_impl','get_group_feed_context_impl');
    allowed_definer:=p.nspname='economics_v2' and p.proname in(
      'record_group_meat_admission_impl','activate_group_meat_baseline_impl',
      'record_group_meat_sale_impl','get_group_feed_context_impl','guard_group_meat_operational_consistency');
    if p.prosecdef is distinct from allowed_definer then raise exception 'Unexpected new definer: %',p.oid::pg_catalog.regprocedure; end if;
    execute pg_catalog.format('alter function %s owner to postgres',p.oid::pg_catalog.regprocedure);
    execute pg_catalog.format('alter function %s set timezone=%L',p.oid::pg_catalog.regprocedure,'UTC');
    execute pg_catalog.format('revoke all on function %s from public,anon,authenticated,service_role',p.oid::pg_catalog.regprocedure);
    if client then execute pg_catalog.format('grant execute on function %s to authenticated',p.oid::pg_catalog.regprocedure); end if;
  end loop;
end;
$new_capabilities$;

-- Nullable association is source identity, NOT an authorization token. Legacy rows
-- are not backfilled. The qualified creator supplies its explicit requested period;
-- existing client guards continue rejecting direct captured header writes.
alter table public.mezcla add column group_meat_period_id uuid;
alter table public.mezcla add constraint mezcla_group_meat_period_farm_fkey
  foreign key(granja_id,group_meat_period_id)
  references economics_v2.group_occupancy_periods(granja_id,id);
create index mezcla_group_meat_period_idx on public.mezcla(granja_id,group_meat_period_id);
comment on column public.mezcla.group_meat_period_id is
  'Immutable explicit MEAT feed period source identity; null for retained unbound legacy headers.';

-- Narrow replacement manifest. Complete replacement bodies appear below, not
-- synthesized from runtime source text. All old owners, ACLs and signatures stay.
create temporary table group_meat_install_replacement_targets(
  function_oid oid primary key,
  expected_source bytea
) on commit drop;
insert into group_meat_install_replacement_targets(function_oid) values
  ('public.enforce_group_active_mixture()'::pg_catalog.regprocedure),
  ('group_feed_integrity.check_group(uuid)'::pg_catalog.regprocedure),
  ('economics_v2.create_group_feed_allocation(uuid,uuid,uuid,uuid,date,uuid,jsonb)'::pg_catalog.regprocedure),
  ('economics_v2.update_group_feed_allocation(uuid,uuid,uuid,uuid,timestamptz,timestamptz,text,date,date,jsonb)'::pg_catalog.regprocedure),
  ('economics_v2.update_group_feed_impl(uuid,uuid,uuid,uuid,timestamptz,date,date,uuid,jsonb)'::pg_catalog.regprocedure);

select pg_temp.install_group_meat_function('group_feed_integrity.check_group(uuid)',$group_meat_ddl$
create or replace function group_feed_integrity.check_group(p_group uuid)
returns void language plpgsql volatile security invoker set search_path='' as $$
declare v_farm uuid; v_period economics_v2.group_occupancy_periods%rowtype;
  v_header public.mezcla%rowtype;
begin
  select g.granja_id into v_farm from public.grupos g where g.id=p_group;
  -- Explicit source association disambiguates purpose; a different open purpose
  -- must neither expire this source nor trigger the legacy singleton fallback.
  for v_header in select m.* from public.mezcla m where m.grupo_id=p_group
    and (m.group_meat_period_id is not null or exists(select 1
      from economics_v2.group_period_feed_allocations a where a.mixture_id=m.id)) loop
    select p.* into v_period from economics_v2.group_occupancy_periods p
      join public.cat_proposito_animal c on c.id=p.purpose_id and c.granja_id=p.granja_id
      where p.id=coalesce(v_header.group_meat_period_id,(select a.period_id
        from economics_v2.group_period_feed_allocations a where a.mixture_id=v_header.id)) and p.granja_id=v_farm
        and p.group_id=p_group and c.codigo_calculo='carne';
    if not found or v_header.granja_id is distinct from v_farm
      or exists(select 1 from economics_v2.group_period_feed_allocations a
        where a.mixture_id=v_header.id and (a.granja_id is distinct from v_farm
          or a.period_id is distinct from v_period.id)) then
      raise exception using errcode='23514',message='Bound food period identity changed';
    end if;
    if v_period.end_position is not null then
      if not group_feed_integrity.is_closed_feed_history(v_header) then
        raise exception using errcode='23514',message='Bound closed food history is incomplete';
      end if;
    elsif v_header.fecha_inicio is null or not pg_catalog.isfinite(v_header.fecha_inicio)
      or v_header.fecha_inicio<v_period.starts_on or v_header.fecha_inicio>current_date
      or (v_header.fecha_termino is not null and (not pg_catalog.isfinite(v_header.fecha_termino)
        or v_header.fecha_termino<v_header.fecha_inicio or v_header.fecha_termino>current_date)) then
      raise exception using errcode='23514',message='Bound food dates are not admissible';
    end if;
  end loop;
  -- Retain the original closed-history/singleton behavior for unbound sources.
  v_period:=group_feed_integrity.meat_period(p_group,v_farm);
  if (select pg_catalog.count(*) from public.mezcla m
    where m.grupo_id=p_group and m.group_meat_period_id is null and m.fecha_termino is null
      and not exists(select 1 from economics_v2.group_period_feed_allocations a where a.mixture_id=m.id)
      and not group_feed_integrity.is_closed_feed_history(m))>1
    and (v_period.id is null or exists(select 1 from public.mezcla m
      where m.grupo_id=p_group and m.group_meat_period_id is null and m.fecha_termino is null
        and not exists(select 1 from economics_v2.group_period_feed_allocations a where a.mixture_id=m.id)
        and not group_feed_integrity.is_closed_feed_history(m)
        and (m.granja_id is distinct from v_farm
          or m.fecha_inicio is null or not pg_catalog.isfinite(m.fecha_inicio)
          or m.fecha_inicio<v_period.starts_on or m.fecha_inicio>current_date
          or exists(select 1 from economics_v2.group_occupancy_periods p
            where p.granja_id=v_farm and p.group_id=p_group
              and p.purpose_id=v_period.purpose_id and p.starts_on>m.fecha_inicio)))) then
    raise exception using errcode='23514',
      message='Metadata change would remove the multiple-mixture meat exemption';
  end if;
  update public.mezcla m set group_feed_meat_exempt=false
  where m.grupo_id=p_group and m.group_meat_period_id is null and m.group_feed_meat_exempt
    and not exists(select 1 from economics_v2.group_period_feed_allocations a where a.mixture_id=m.id)
    and not group_feed_integrity.is_closed_feed_history(m)
    and (v_period.id is null or m.granja_id is distinct from v_farm
      or m.fecha_inicio is null or not pg_catalog.isfinite(m.fecha_inicio)
      or m.fecha_inicio<v_period.starts_on or m.fecha_inicio>current_date
      or exists(select 1 from economics_v2.group_occupancy_periods p
        where p.granja_id=v_farm and p.group_id=p_group
          and p.purpose_id=v_period.purpose_id and p.starts_on>m.fecha_inicio)
      or (m.fecha_termino is not null and (not pg_catalog.isfinite(m.fecha_termino)
        or m.fecha_termino<m.fecha_inicio or m.fecha_termino>current_date)));
end;
$$;

$group_meat_ddl$);
select pg_temp.install_group_meat_function('public.enforce_group_active_mixture()',$group_meat_ddl$
create or replace function public.enforce_group_active_mixture()
returns trigger language plpgsql volatile security definer set search_path='' as $$
declare
  v_groups uuid[];
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_admissible boolean;
  v_business_change boolean:=true;
begin
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    raise exception using errcode='40001',message='Feed header writes require a Read Committed transaction';
  end if;
  if tg_op='INSERT' then
    v_groups:=array[new.grupo_id];
  elsif tg_op='DELETE' then
    v_groups:=array[old.grupo_id];
  else
    v_groups:=array[old.grupo_id,new.grupo_id];
    v_business_change:=new.grupo_id is distinct from old.grupo_id
      or new.granja_id is distinct from old.granja_id
      or new.fecha_inicio is distinct from old.fecha_inicio
      or new.fecha_termino is distinct from old.fecha_termino;
    if new.group_meat_period_id is distinct from old.group_meat_period_id then
      raise exception using errcode='23514',message='Bound food period identity is immutable';
    end if;
  end if;
  perform group_feed_integrity.touch('group',v_groups);
  -- OLD classification stays first: changing NEW cannot demote closed history.
  if tg_op<>'INSERT' then
    if group_feed_integrity.is_closed_feed_history(old) then
      if tg_op='DELETE' then
        raise exception using errcode='23514',message='Closed feed history is immutable';
      end if;
      if new is distinct from old then
        raise exception using errcode='23514',message='Closed feed history is immutable';
      end if;
      return old;
    end if;
  end if;
  if tg_op='DELETE' then return old; end if;
  new.group_feed_meat_exempt:=false;
  if new.grupo_id is null then
    if new.group_meat_period_id is not null then
      raise exception using errcode='23514',message='Bound food requires its physical Group';
    end if;
    return new;
  end if;
  if not exists(select 1 from public.grupos g where g.id=new.grupo_id and g.granja_id=new.granja_id) then
    raise exception using errcode='23503',message='Feed mixture group must belong to the same farm';
  end if;
  if new.group_meat_period_id is not null then
    select p.* into v_period from economics_v2.group_occupancy_periods p
      join public.cat_proposito_animal c on c.id=p.purpose_id and c.granja_id=p.granja_id
      where p.id=new.group_meat_period_id and p.granja_id=new.granja_id
        and p.group_id=new.grupo_id and p.end_position is null and p.closed_on is null
        and c.codigo_calculo='carne';
    if not found then
      raise exception using errcode='23514',message='Bound food requires its actual open MEAT purpose period';
    end if;
    if exists(select 1 from economics_v2.group_period_feed_allocations a where a.mixture_id=new.id
      and (a.period_id is distinct from v_period.id or a.granja_id is distinct from new.granja_id)) then
      raise exception using errcode='23514',message='Bound food assignment disagrees with source identity';
    end if;
  elsif exists(select 1 from economics_v2.group_period_feed_allocations a where a.mixture_id=new.id) then
    -- Retained captured sources already have canonical purpose identity. Read
    -- that assignment without rewriting/backfilling any old header column.
    select p.* into v_period from economics_v2.group_period_feed_allocations a
      join economics_v2.group_occupancy_periods p on p.id=a.period_id and p.granja_id=a.granja_id
      join public.cat_proposito_animal c on c.id=p.purpose_id and c.granja_id=p.granja_id
      where a.mixture_id=new.id and a.granja_id=new.granja_id and p.group_id=new.grupo_id
        and p.end_position is null and p.closed_on is null and c.codigo_calculo='carne';
    if not found then
      raise exception using errcode='23514',message='Captured food requires its actual open MEAT purpose period';
    end if;
  else
    v_period:=group_feed_integrity.meat_period(new.grupo_id,new.granja_id);
  end if;
  if v_period.id is not null then
    v_admissible:=group_feed_integrity.admissible(v_period,new.fecha_inicio,new.fecha_termino);
    if v_admissible is distinct from true and v_business_change then
      raise exception using errcode='22023',message='Feed mixture dates are not admissible for the open meat period';
    end if;
    new.group_feed_meat_exempt:=v_admissible is true;
    return new;
  end if;
  if new.fecha_termino is not null or not v_business_change then return new; end if;
  if exists(select 1 from public.mezcla m
    where m.grupo_id=new.grupo_id and m.granja_id=new.granja_id
      and m.fecha_termino is null and m.id<>new.id
      and not group_feed_integrity.is_closed_feed_history(m)
      and m.fecha_inicio>new.fecha_inicio) then
    raise exception using errcode='22023',message='An active mixture cannot start before the current group mixture';
  end if;
  -- Unchanged legacy fallback; captured bound headers cannot be silently ended
  -- through a different-purpose native CREATE, which already returned above.
  update public.mezcla m set fecha_termino=new.fecha_inicio,updated_at=pg_catalog.now()
  where m.grupo_id=new.grupo_id and m.granja_id=new.granja_id
    and m.fecha_termino is null and m.id<>new.id
    and not group_feed_integrity.is_closed_feed_history(m);
  return new;
end;
$$;

-- Retained creator body: only the purpose cardinality predicate and the explicit
-- header association differ. Request grammar/hash, historical receipt and costs
-- are unchanged. In particular this still creates real food/header/component rows.
$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.create_group_feed_allocation(uuid,uuid,uuid,uuid,date,uuid,jsonb)',$group_meat_ddl$
create or replace function economics_v2.create_group_feed_allocation(
  p_granja_id uuid,p_operation_id uuid,p_period_id uuid,p_mixture_id uuid,
  p_fecha_inicio date,p_grupo_id uuid,p_ingredientes jsonb
) returns jsonb language plpgsql volatile security invoker set search_path='' as $$
declare
  v_actor uuid;
  v_hash text;
  v_stored economics_v2.group_occupancy_operations%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_mixture public.mezcla%rowtype;
  v_allocation economics_v2.group_period_feed_allocations%rowtype;
  v_group uuid;
  v_id uuid;
  v_food uuid;
  v_item jsonb;
  v_category uuid;
  v_quantity numeric;
  v_cost numeric;
  v_sum_quantity numeric:=0;
  v_sum_cost numeric:=0;
  v_categories uuid[]:='{}'::uuid[];
  v_recipe jsonb:='[]'::jsonb;
  v_context jsonb;
  v_result jsonb;
  v_affected bigint;
begin
  v_actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  if p_operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_mixture_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','mixture_id',null);
  end if;
  if p_grupo_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','group_id',null);
  end if;
  if p_fecha_inicio is null or not pg_catalog.isfinite(p_fecha_inicio) or p_fecha_inicio>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_mixture_id);
  end if;
  if pg_catalog.jsonb_typeof(p_ingredientes) is distinct from 'array' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
  end if;
  if pg_catalog.jsonb_array_length(p_ingredientes)=0 then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
  end if;
  for v_item in select a.value from pg_catalog.jsonb_array_elements(p_ingredientes) a loop
    if pg_catalog.jsonb_typeof(v_item) is distinct from 'object' then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end if;
    if not v_item ?& array['categoria_id','cantidad_kg','costo_total']
      or (select count(*) from pg_catalog.jsonb_object_keys(v_item))<>3 then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end if;
    begin
      v_category:=nullif(v_item->>'categoria_id','')::uuid;
      v_quantity:=nullif(v_item->>'cantidad_kg','')::numeric;
      v_cost:=nullif(v_item->>'costo_total','')::numeric;
    exception when invalid_text_representation or numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end;
    if v_category is null or v_category=any(v_categories) or v_quantity is null or v_quantity<=0
      or v_quantity in('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
      or v_cost is null or v_cost<0 or v_cost in('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end if;
    begin
      v_sum_quantity:=v_sum_quantity+v_quantity;
      v_sum_cost:=v_sum_cost+v_cost;
    exception when numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end;
    v_categories:=pg_catalog.array_append(v_categories,v_category);
    v_recipe:=v_recipe||pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
      'categoria_id',v_category,'cantidad_kg',v_quantity,'costo_total',v_cost));
  end loop;
  v_hash:=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(
    economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
      'contract_version','group-economics.forward.v3','operation_domain','group-feed-create.v1',
      'granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,
      'request',pg_catalog.jsonb_build_object('action','feed_create','period_id',p_period_id,
        'mixture_id',p_mixture_id,'fecha_inicio',p_fecha_inicio,'grupo_id',p_grupo_id,
        'ingredientes',v_recipe)))::text,'UTF8')),'hex');
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select o.* into v_stored from economics_v2.group_occupancy_operations o
    where o.granja_id=p_granja_id and o.operation_id=p_operation_id for update;
  if found then
    if v_stored.payload_hash is distinct from v_hash then
      perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation_id);
    end if;
    if pg_catalog.jsonb_typeof(v_stored.result) is distinct from 'object' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    if v_stored.event_position is not null or not v_stored.result ?& array[
      'contract_version','operation_id','mixture_id','period_id','allocation_id','updated_at',
      'component_count','quantity_kg','total_cost','source_digest','replayed']
      or (select count(*) from pg_catalog.jsonb_object_keys(v_stored.result))<>11
      or v_stored.result->>'contract_version' is distinct from 'group-economics.forward.v3'
      or v_stored.result->>'operation_id' is distinct from p_operation_id::text
      or v_stored.result->>'mixture_id' is distinct from p_mixture_id::text
      or v_stored.result->>'period_id' is distinct from p_period_id::text
      or v_stored.result->'replayed' is distinct from 'false'::jsonb
      or pg_catalog.jsonb_typeof(v_stored.result->'allocation_id') is distinct from 'string'
      or pg_catalog.jsonb_typeof(v_stored.result->'updated_at') is distinct from 'string'
      or pg_catalog.jsonb_typeof(v_stored.result->'source_digest') is distinct from 'string'
      or pg_catalog.jsonb_typeof(v_stored.result->'component_count') is distinct from 'number'
      or pg_catalog.jsonb_typeof(v_stored.result->'quantity_kg') is distinct from 'number'
      or pg_catalog.jsonb_typeof(v_stored.result->'total_cost') is distinct from 'number' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    return v_stored.result||pg_catalog.jsonb_build_object('replayed',true);
  end if;
  select p.* into v_period from economics_v2.group_occupancy_periods p
    where p.id=p_period_id and p.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  if v_period.group_id is distinct from p_grupo_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',p_grupo_id);
  end if;
  v_group:=v_period.group_id;
  for v_id in select g.id from pg_catalog.unnest(array[v_group]) g(id) order by g.id loop
    perform g.id from public.grupos g where g.id=v_id and g.granja_id=p_granja_id for update;
    if not found then
      perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_id);
    end if;
  end loop;
  select p.* into v_period from economics_v2.group_occupancy_periods p
    where p.id=p_period_id and p.granja_id=p_granja_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  if v_period.group_id is distinct from v_group then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if v_period.closed_on is not null or v_period.end_position is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  perform c.id from public.cat_proposito_animal c where c.id=v_period.purpose_id order by c.id for share;
  perform t.id from public.tipo_animal t where t.id in(
    select g.tipo_animal_id from public.grupos g where g.id=v_group) order by t.id for share;
  perform cc.id from public.cat_comida cc where cc.id=any(v_categories) order by cc.id for share;
  perform f.entity_id from group_feed_integrity.fences f
    where f.scope='purpose' and f.entity_id=v_period.purpose_id for update;
  perform f.entity_id from group_feed_integrity.fences f
    where f.scope='group' and f.entity_id=v_group for update;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  if not exists(select 1 from public.grupos g join public.tipo_animal t
    on t.id=g.tipo_animal_id and t.granja_id=g.granja_id
    where g.id=v_group and g.granja_id=p_granja_id) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_group);
  end if;
  if not exists(select 1 from public.cat_proposito_animal c where c.id=v_period.purpose_id and c.granja_id=p_granja_id) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_period.purpose_id);
  end if;
  if not exists(select 1 from public.cat_proposito_animal c
    where c.id=v_period.purpose_id and c.granja_id=p_granja_id and c.codigo_calculo='carne') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  if (select count(*) from economics_v2.group_occupancy_periods p
    where p.granja_id=p_granja_id and p.group_id=v_group and p.purpose_id=v_period.purpose_id
      and p.closed_on is null and p.end_position is null)<>1
    or v_period.starts_on is null or not pg_catalog.isfinite(v_period.starts_on)
    or v_period.starts_on>current_date then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  if p_fecha_inicio<v_period.starts_on
    or exists(select 1 from economics_v2.group_occupancy_events e where e.granja_id=p_granja_id
      and e.period_id=p_period_id and e.effective_on>p_fecha_inicio)
    or exists(select 1 from economics_v2.group_occupancy_periods p where p.granja_id=p_granja_id
      and p.group_id=v_group and p.purpose_id=v_period.purpose_id and p.starts_on>p_fecha_inicio) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_mixture_id);
  end if;
  foreach v_id in array v_categories loop
    if not exists(select 1 from public.cat_comida cc where cc.id=v_id and cc.granja_id=p_granja_id) then
      perform economics_v2.raise_group_writer_error('42501','forbidden','category_id',v_id);
    end if;
    if not exists(select 1 from public.cat_comida cc where cc.id=v_id and cc.granja_id=p_granja_id and cc.activo) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','category_id',v_id);
    end if;
  end loop;
  if exists(select 1 from public.mezcla m where m.id=p_mixture_id)
    or exists(select 1 from economics_v2.group_period_feed_allocations a where a.mixture_id=p_mixture_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by,updated_at,group_meat_period_id)
  values(p_mixture_id,p_granja_id,p_grupo_id,p_fecha_inicio,null,v_actor,pg_catalog.clock_timestamp(),p_period_id)
  returning * into v_mixture;
  if not found or v_mixture.group_feed_meat_exempt is distinct from true
    or v_mixture.fecha_termino is not null or v_mixture.grupo_id is distinct from p_grupo_id
    or v_mixture.granja_id is distinct from p_granja_id or v_mixture.created_by is distinct from v_actor
    or v_mixture.fecha_inicio is distinct from p_fecha_inicio
    or v_mixture.group_meat_period_id is distinct from p_period_id then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;
  for v_item in select a.value from pg_catalog.jsonb_array_elements(v_recipe) a loop
    v_food:=pg_catalog.gen_random_uuid();
    insert into public.comida(id,granja_id,cat_comida_id,precio,cantidad)
    values(v_food,p_granja_id,(v_item->>'categoria_id')::uuid,
      (v_item->>'costo_total')::numeric,(v_item->>'cantidad_kg')::numeric);
    get diagnostics v_affected=row_count;
    if v_affected<>1 then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','food_id',v_food);
    end if;
    insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
    values(pg_catalog.gen_random_uuid(),p_granja_id,p_mixture_id,v_food,(v_item->>'cantidad_kg')::numeric);
    get diagnostics v_affected=row_count;
    if v_affected<>1 then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
    end if;
  end loop;
  v_context:=economics_v2.validate_group_feed_source(p_granja_id,p_period_id,p_mixture_id,v_mixture.updated_at);
  if (v_context->>'component_count')::integer is distinct from pg_catalog.cardinality(v_categories)
    or (v_context->>'quantity_kg')::numeric is distinct from v_sum_quantity
    or (v_context->>'total_cost')::numeric is distinct from v_sum_cost then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;
  insert into economics_v2.group_period_feed_allocations(
    id,granja_id,period_id,mixture_id,occurred_on,source_updated_at,
    component_count,quantity_kg,total_cost,source_digest,finalized_at,updated_at)
  values(pg_catalog.gen_random_uuid(),p_granja_id,p_period_id,p_mixture_id,(v_context->>'occurred_on')::date,
    (v_context->>'source_updated_at')::timestamptz,(v_context->>'component_count')::integer,
    (v_context->>'quantity_kg')::numeric,(v_context->>'total_cost')::numeric,
    v_context->>'source_digest',null,pg_catalog.clock_timestamp()) returning * into v_allocation;
  if not found or v_allocation.granja_id is distinct from p_granja_id
    or v_allocation.period_id is distinct from p_period_id or v_allocation.mixture_id is distinct from p_mixture_id
    or v_allocation.occurred_on is distinct from (v_context->>'occurred_on')::date
    or v_allocation.source_updated_at is distinct from v_mixture.updated_at
    or v_allocation.component_count is distinct from (v_context->>'component_count')::integer
    or v_allocation.quantity_kg is distinct from (v_context->>'quantity_kg')::numeric
    or v_allocation.total_cost is distinct from (v_context->>'total_cost')::numeric
    or v_allocation.source_digest is distinct from v_context->>'source_digest' or v_allocation.finalized_at is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',p_mixture_id);
  end if;
  v_result:=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3','operation_id',p_operation_id,
    'mixture_id',v_allocation.mixture_id,'period_id',v_allocation.period_id,'allocation_id',v_allocation.id,
    'updated_at',v_allocation.updated_at,'component_count',v_allocation.component_count,
    'quantity_kg',v_allocation.quantity_kg,'total_cost',v_allocation.total_cost,
    'source_digest',v_allocation.source_digest,'replayed',false);
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
  values(p_granja_id,p_operation_id,v_hash,v_result,null);
  get diagnostics v_affected=row_count;
  if v_affected<>1 then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  return v_result;
end;
$$;

-- Retained UPDATE core body. The eligibility count alone is narrowed to the
-- explicitly selected purpose; version/digest clocks and recipe replacement stay.
$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.update_group_feed_allocation(uuid,uuid,uuid,uuid,timestamptz,timestamptz,text,date,date,jsonb)',$group_meat_ddl$
create or replace function economics_v2.update_group_feed_allocation(
  p_granja_id uuid,p_operation_id uuid,p_period_id uuid,p_mixture_id uuid,
  p_expected_allocation_updated_at timestamptz,p_expected_source_updated_at timestamptz,
  p_expected_source_digest text,p_fecha_inicio date,p_fecha_termino date,p_ingredientes jsonb
) returns jsonb language plpgsql volatile security invoker set search_path='' as $$
declare
  v_actor uuid;
  v_hash text;
  v_stored economics_v2.group_occupancy_operations%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_allocation economics_v2.group_period_feed_allocations%rowtype;
  v_mixture public.mezcla%rowtype;
  v_period_group uuid;
  v_source_group uuid;
  v_id uuid;
  v_food uuid;
  v_item jsonb;
  v_category uuid;
  v_quantity numeric;
  v_cost numeric;
  v_sum_quantity numeric:=0;
  v_sum_cost numeric:=0;
  v_categories uuid[]:='{}'::uuid[];
  v_old_categories uuid[];
  v_old_foods uuid[];
  v_recipe jsonb:='[]'::jsonb;
  v_context jsonb;
  v_result jsonb;
  v_version timestamptz;
begin
  v_actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  if p_operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_mixture_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','mixture_id',null);
  end if;
  if p_expected_allocation_updated_at is null or not isfinite(p_expected_allocation_updated_at) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_allocation_updated_at',p_mixture_id);
  end if;
  if p_expected_source_updated_at is null or not isfinite(p_expected_source_updated_at) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_source_updated_at',p_mixture_id);
  end if;
  if p_expected_source_digest is null or p_expected_source_digest !~ '^[0-9a-f]{64}$' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','source_digest',p_mixture_id);
  end if;
  if p_fecha_inicio is null or not isfinite(p_fecha_inicio) or p_fecha_inicio>current_date
    or (p_fecha_termino is not null and (not isfinite(p_fecha_termino)
      or p_fecha_termino<p_fecha_inicio or p_fecha_termino>current_date)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_mixture_id);
  end if;
  if jsonb_typeof(p_ingredientes) is distinct from 'array' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
  end if;
  if jsonb_array_length(p_ingredientes)=0 then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
  end if;
  for v_item in select a.value from jsonb_array_elements(p_ingredientes) a loop
    if jsonb_typeof(v_item) is distinct from 'object' then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end if;
    if not v_item ?& array['categoria_id','cantidad_kg','costo_total']
      or (select count(*) from jsonb_object_keys(v_item))<>3 then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end if;
    begin
      v_category:=nullif(v_item->>'categoria_id','')::uuid;
      v_quantity:=nullif(v_item->>'cantidad_kg','')::numeric;
      v_cost:=nullif(v_item->>'costo_total','')::numeric;
    exception when invalid_text_representation or numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end;
    if v_category is null or v_category=any(v_categories) or v_quantity is null or v_quantity<=0
      or v_quantity in('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
      or v_cost is null or v_cost<0 or v_cost in('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end if;
    begin
      v_sum_quantity:=v_sum_quantity+v_quantity;
      v_sum_cost:=v_sum_cost+v_cost;
    exception when numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','ingredientes',p_mixture_id);
    end;
    v_categories:=array_append(v_categories,v_category);
    v_recipe:=v_recipe||jsonb_build_array(jsonb_build_object(
      'categoria_id',v_category,'cantidad_kg',v_quantity,'costo_total',v_cost));
  end loop;
  v_hash:=encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'contract_version','group-economics.forward.v3','operation_domain','group-feed-update.v1',
    'granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,
    'request',jsonb_build_object('action','feed_update','period_id',p_period_id,'mixture_id',p_mixture_id,
      'expected_allocation_updated_at_utc',to_char(p_expected_allocation_updated_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
      'expected_source_updated_at_utc',to_char(p_expected_source_updated_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
      'expected_source_digest',p_expected_source_digest,'fecha_inicio',p_fecha_inicio,
      'fecha_termino',p_fecha_termino,'ingredientes',v_recipe)))::text,'UTF8')),'hex');
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select o.* into v_stored from economics_v2.group_occupancy_operations o
    where o.granja_id=p_granja_id and o.operation_id=p_operation_id for update;
  if found then
    if v_stored.payload_hash is distinct from v_hash then
      perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation_id);
    end if;
    if jsonb_typeof(v_stored.result) is distinct from 'object' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    if v_stored.event_position is not null or not v_stored.result ?& array[
      'contract_version','operation_id','mixture_id','period_id','allocation_id','updated_at',
      'component_count','quantity_kg','total_cost','source_digest','replayed']
      or (select count(*) from jsonb_object_keys(v_stored.result))<>11
      or v_stored.result->>'contract_version' is distinct from 'group-economics.forward.v3'
      or v_stored.result->>'operation_id' is distinct from p_operation_id::text
      or v_stored.result->>'mixture_id' is distinct from p_mixture_id::text
      or v_stored.result->>'period_id' is distinct from p_period_id::text
      or v_stored.result->'replayed' is distinct from 'false'::jsonb
      or jsonb_typeof(v_stored.result->'allocation_id') is distinct from 'string'
      or jsonb_typeof(v_stored.result->'updated_at') is distinct from 'string'
      or jsonb_typeof(v_stored.result->'source_digest') is distinct from 'string'
      or jsonb_typeof(v_stored.result->'component_count') is distinct from 'number'
      or jsonb_typeof(v_stored.result->'quantity_kg') is distinct from 'number'
      or jsonb_typeof(v_stored.result->'total_cost') is distinct from 'number' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    return v_stored.result||jsonb_build_object('replayed',true);
  end if;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  select p.* into v_period from economics_v2.group_occupancy_periods p
    where p.id=p_period_id and p.granja_id=p_granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  select m.* into v_mixture from public.mezcla m where m.id=p_mixture_id and m.granja_id=p_granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','mixture_id',p_mixture_id); end if;
  v_period_group:=v_period.group_id;
  v_source_group:=v_mixture.grupo_id;
  for v_id in select distinct g.id from unnest(array[v_period_group,v_source_group]) g(id) order by g.id loop
    perform g.id from public.grupos g where g.id=v_id and g.granja_id=p_granja_id for update;
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_id); end if;
  end loop;
  select p.* into v_period from economics_v2.group_occupancy_periods p
    where p.id=p_period_id and p.granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  if v_period.group_id is distinct from v_period_group then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if v_period.closed_on is not null or v_period.end_position is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  select a.* into v_allocation from economics_v2.group_period_feed_allocations a
    where a.mixture_id=p_mixture_id and a.granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',p_mixture_id); end if;
  if v_allocation.period_id is distinct from p_period_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  if v_allocation.finalized_at is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',v_allocation.id);
  end if;
  if v_allocation.updated_at is distinct from p_expected_allocation_updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','allocation_id',v_allocation.id);
  end if;
  select m.* into v_mixture from public.mezcla m where m.id=p_mixture_id and m.granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','mixture_id',p_mixture_id); end if;
  if v_mixture.grupo_id is distinct from v_source_group then
    perform economics_v2.raise_group_writer_error('40001','stale_write','mixture_id',p_mixture_id);
  end if;
  perform mc.id from public.mezcla_comida mc where mc.mezcla_id=p_mixture_id order by mc.id for update;
  select array_agg(mc.comida_id order by mc.comida_id) into v_old_foods from public.mezcla_comida mc where mc.mezcla_id=p_mixture_id;
  perform c.id from public.comida c where c.id=any(v_old_foods) order by c.id for update;
  select array_agg(distinct c.cat_comida_id) into v_old_categories from public.comida c where c.id=any(v_old_foods);
  perform cc.id from public.cat_comida cc where cc.id=any(v_categories||coalesce(v_old_categories,'{}'::uuid[])) order by cc.id for share;
  perform t.id from public.tipo_animal t where t.id in(
    select g.tipo_animal_id from public.grupos g where g.id=any(array[v_period_group,v_source_group])) order by t.id for share;
  perform c.id from public.cat_proposito_animal c where c.id=v_period.purpose_id for share;
  perform f.entity_id from group_feed_integrity.fences f where f.scope='purpose' and f.entity_id=v_period.purpose_id for update;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  for v_id in select distinct g.id from unnest(array[v_period_group,v_source_group]) g(id) order by g.id loop
    perform f.entity_id from group_feed_integrity.fences f where f.scope='group' and f.entity_id=v_id for update;
    if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  end loop;
  if (select count(*) from economics_v2.group_occupancy_periods p
    where p.granja_id=p_granja_id and p.group_id=v_period.group_id and p.purpose_id=v_period.purpose_id
      and p.closed_on is null and p.end_position is null)<>1 then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  v_context:=economics_v2.validate_group_feed_source(p_granja_id,p_period_id,p_mixture_id,p_expected_source_updated_at);
  if v_context->>'source_digest' is distinct from p_expected_source_digest then
    perform economics_v2.raise_group_writer_error('40001','stale_write','source_digest',p_mixture_id);
  end if;
  if p_fecha_inicio<v_period.starts_on
    or exists(select 1 from economics_v2.group_occupancy_events e where e.granja_id=p_granja_id
      and e.period_id=p_period_id and e.effective_on>p_fecha_inicio)
    or exists(select 1 from economics_v2.group_occupancy_periods p where p.granja_id=p_granja_id
      and p.group_id=v_period.group_id and p.purpose_id=v_period.purpose_id and p.starts_on>p_fecha_inicio) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_mixture_id);
  end if;
  foreach v_id in array v_categories loop
    if not exists(select 1 from public.cat_comida cc where cc.id=v_id and cc.granja_id=p_granja_id) then
      perform economics_v2.raise_group_writer_error('42501','forbidden','category_id',v_id);
    end if;
    if not exists(select 1 from public.cat_comida cc where cc.id=v_id and cc.granja_id=p_granja_id
      and (cc.activo or cc.id=any(coalesce(v_old_categories,'{}'::uuid[])))) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','category_id',v_id);
    end if;
  end loop;
  if exists(select 1 from economics_v2.cycle_feeds cf where cf.mezcla_id=p_mixture_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;
  v_version:=clock_timestamp();
  if v_version<=v_mixture.updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','mixture_id',p_mixture_id);
  end if;
  if v_version<=v_allocation.updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','allocation_id',v_allocation.id);
  end if;
  update public.mezcla set fecha_inicio=p_fecha_inicio,fecha_termino=p_fecha_termino,updated_at=v_version
    where id=p_mixture_id and granja_id=p_granja_id returning * into v_mixture;
  if not found or v_mixture.group_feed_meat_exempt is distinct from true
    or v_mixture.fecha_inicio is distinct from p_fecha_inicio or v_mixture.fecha_termino is distinct from p_fecha_termino
    or v_mixture.updated_at is distinct from v_version then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;
  delete from public.mezcla_comida where mezcla_id=p_mixture_id and granja_id=p_granja_id;
  delete from public.comida where id=any(v_old_foods) and granja_id=p_granja_id;
  for v_item in select a.value from jsonb_array_elements(v_recipe) a loop
    v_food:=gen_random_uuid();
    insert into public.comida(id,granja_id,cat_comida_id,precio,cantidad)
    values(v_food,p_granja_id,(v_item->>'categoria_id')::uuid,(v_item->>'costo_total')::numeric,(v_item->>'cantidad_kg')::numeric);
    insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
    values(gen_random_uuid(),p_granja_id,p_mixture_id,v_food,(v_item->>'cantidad_kg')::numeric);
  end loop;
  v_context:=economics_v2.validate_group_feed_source(p_granja_id,p_period_id,p_mixture_id,v_version);
  if (v_context->>'component_count')::integer is distinct from cardinality(v_categories)
    or (v_context->>'quantity_kg')::numeric is distinct from v_sum_quantity
    or (v_context->>'total_cost')::numeric is distinct from v_sum_cost then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;
  update economics_v2.group_period_feed_allocations set occurred_on=(v_context->>'occurred_on')::date,
    source_updated_at=(v_context->>'source_updated_at')::timestamptz,
    component_count=(v_context->>'component_count')::integer,quantity_kg=(v_context->>'quantity_kg')::numeric,
    total_cost=(v_context->>'total_cost')::numeric,source_digest=v_context->>'source_digest',updated_at=v_version
  where id=v_allocation.id and granja_id=p_granja_id and period_id=p_period_id and mixture_id=p_mixture_id
    and updated_at=p_expected_allocation_updated_at and finalized_at is null returning * into v_allocation;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',null); end if;
  v_result:=jsonb_build_object('contract_version','group-economics.forward.v3','operation_id',p_operation_id,
    'mixture_id',v_allocation.mixture_id,'period_id',v_allocation.period_id,'allocation_id',v_allocation.id,
    'updated_at',v_allocation.updated_at,'component_count',v_allocation.component_count,
    'quantity_kg',v_allocation.quantity_kg,'total_cost',v_allocation.total_cost,
    'source_digest',v_allocation.source_digest,'replayed',false);
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
  values(p_granja_id,p_operation_id,v_hash,v_result,null);
  return v_result;
end;
$$;

-- Retained public UPDATE implementation. Only fresh CLOSED precedence changes;
-- historical replay still resolves immutable completion before any mutable target.
$group_meat_ddl$);
select pg_temp.install_group_meat_function('economics_v2.update_group_feed_impl(uuid,uuid,uuid,uuid,timestamptz,date,date,uuid,jsonb)',$group_meat_ddl$
create or replace function economics_v2.update_group_feed_impl(
  p_mezcla_id uuid,p_granja_id uuid,p_operation_id uuid,p_period_id uuid,
  p_expected_updated_at timestamptz,p_fecha_inicio date,p_fecha_termino date,
  p_grupo_id uuid,p_ingredientes jsonb
) returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare
  v_actor uuid;
  v_recipe jsonb;
  v_public_hash text;
  v_core_hash text;
  v_result_hash text;
  v_result jsonb;
  v_ledger economics_v2.group_occupancy_operations%rowtype;
  v_completion economics_v2.group_feed_api_completions%rowtype;
  v_has_ledger boolean;
  v_has_completion boolean;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_allocation economics_v2.group_period_feed_allocations%rowtype;
  v_mixture public.mezcla%rowtype;
  v_period_group uuid;
  v_source_group uuid;
  v_id uuid;
  v_predecessor_stamp timestamptz;
  v_predecessor_digest text;
begin
  v_actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  v_recipe:=economics_v2.normalize_group_feed_api_ingredients(p_ingredientes,p_mezcla_id);
  v_public_hash:=economics_v2.group_feed_api_payload_hash(
    'feed_update',p_granja_id,p_operation_id,v_actor,p_period_id,p_mezcla_id,
    p_expected_updated_at,p_fecha_inicio,p_fecha_termino,p_grupo_id,v_recipe);
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select o.* into v_ledger from economics_v2.group_occupancy_operations o
    where o.granja_id=p_granja_id and o.operation_id=p_operation_id for update;
  v_has_ledger:=found;
  select c.* into v_completion from economics_v2.group_feed_api_completions c
    where c.granja_id=p_granja_id and c.operation_id=p_operation_id for update;
  v_has_completion:=found;
  if v_has_ledger and not v_has_completion then
    perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation_id);
  end if;
  if v_has_completion and not v_has_ledger then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  if v_has_ledger then
    if v_completion.operation_kind is distinct from 'feed_update'
      or v_completion.actor_id is distinct from v_actor
      or v_completion.period_id is distinct from p_period_id
      or v_completion.mixture_id is distinct from p_mezcla_id
      or v_completion.group_id is distinct from p_grupo_id
      or v_completion.expected_allocation_updated_at is distinct from p_expected_updated_at
      or v_completion.public_payload_hash is distinct from v_public_hash then
      perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation_id);
    end if;
    if v_completion.bridge_version is distinct from 'group-feed-api-completion.v1'
      or v_completion.predecessor_source_updated_at is null
      or not pg_catalog.isfinite(v_completion.predecessor_source_updated_at)
      or v_completion.predecessor_source_digest is null
      or v_completion.predecessor_source_digest !~ '^[0-9a-f]{64}$' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    v_predecessor_stamp:=v_completion.predecessor_source_updated_at;
    v_predecessor_digest:=v_completion.predecessor_source_digest;
  else
    if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
      perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
    end if;
    select p.* into v_period from economics_v2.group_occupancy_periods p
      where p.id=p_period_id and p.granja_id=p_granja_id;
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
    select m.* into v_mixture from public.mezcla m where m.id=p_mezcla_id and m.granja_id=p_granja_id;
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','mixture_id',p_mezcla_id); end if;
    v_period_group:=v_period.group_id;
    v_source_group:=v_mixture.grupo_id;
    if v_period_group is distinct from p_grupo_id or v_source_group is distinct from p_grupo_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',p_grupo_id);
    end if;
    for v_id in select distinct g.id from pg_catalog.unnest(array[v_period_group,v_source_group]) g(id) order by g.id loop
      perform g.id from public.grupos g where g.id=v_id and g.granja_id=p_granja_id for update;
      if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_id); end if;
    end loop;
    select p.* into v_period from economics_v2.group_occupancy_periods p
      where p.id=p_period_id and p.granja_id=p_granja_id for update;
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
    if v_period.group_id is distinct from v_period_group then
      perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
    end if;
    if v_period.closed_on is not null or v_period.end_position is not null then
      perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
    end if;
    select a.* into v_allocation from economics_v2.group_period_feed_allocations a
      where a.mixture_id=p_mezcla_id and a.granja_id=p_granja_id for update;
    if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',p_mezcla_id); end if;
    if v_allocation.period_id is distinct from p_period_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
    end if;
    if v_allocation.finalized_at is not null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',v_allocation.id);
    end if;
    if v_allocation.updated_at is distinct from p_expected_updated_at then
      perform economics_v2.raise_group_writer_error('40001','stale_write','allocation_id',v_allocation.id);
    end if;
    v_predecessor_stamp:=v_allocation.source_updated_at;
    v_predecessor_digest:=v_allocation.source_digest;
    select m.* into v_mixture from public.mezcla m where m.id=p_mezcla_id and m.granja_id=p_granja_id for update;
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','mixture_id',p_mezcla_id); end if;
    if v_mixture.grupo_id is distinct from v_source_group or v_mixture.updated_at is distinct from v_predecessor_stamp then
      perform economics_v2.raise_group_writer_error('40001','stale_write','mixture_id',p_mezcla_id);
    end if;
  end if;
  v_core_hash:=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(
    economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
      'contract_version','group-economics.forward.v3','operation_domain','group-feed-update.v1',
      'granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,
      'request',pg_catalog.jsonb_build_object(
        'action','feed_update','period_id',p_period_id,'mixture_id',p_mezcla_id,
        'expected_allocation_updated_at_utc',pg_catalog.to_char(p_expected_updated_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'expected_source_updated_at_utc',pg_catalog.to_char(v_predecessor_stamp at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'expected_source_digest',v_predecessor_digest,'fecha_inicio',p_fecha_inicio,
        'fecha_termino',p_fecha_termino,'ingredientes',v_recipe)))::text,'UTF8')),'hex');
  if v_has_ledger then
    v_result_hash:=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(
      economics_v2.canonical_group_request(v_ledger.result)::text,'UTF8')),'hex');
    if v_completion.core_payload_hash is distinct from v_core_hash
      or v_ledger.payload_hash is distinct from v_core_hash
      or v_completion.core_result_hash is distinct from v_result_hash or v_ledger.event_position is not null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
  end if;
  v_result:=economics_v2.update_group_feed_allocation(
    p_granja_id=>p_granja_id,p_operation_id=>p_operation_id,p_period_id=>p_period_id,p_mixture_id=>p_mezcla_id,
    p_expected_allocation_updated_at=>p_expected_updated_at,p_expected_source_updated_at=>v_predecessor_stamp,
    p_expected_source_digest=>v_predecessor_digest,p_fecha_inicio=>p_fecha_inicio,
    p_fecha_termino=>p_fecha_termino,p_ingredientes=>v_recipe);
  if not v_has_ledger then
    select o.* into v_ledger from economics_v2.group_occupancy_operations o
      where o.granja_id=p_granja_id and o.operation_id=p_operation_id for update;
    if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id); end if;
    if v_ledger.payload_hash is distinct from v_core_hash or v_ledger.event_position is not null
      or v_ledger.result is distinct from v_result or pg_catalog.jsonb_typeof(v_result) is distinct from 'object'
      or v_result->'replayed' is distinct from 'false'::jsonb then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    v_result_hash:=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(
      economics_v2.canonical_group_request(v_ledger.result)::text,'UTF8')),'hex');
    insert into economics_v2.group_feed_api_completions(
      granja_id,operation_id,bridge_version,operation_kind,actor_id,period_id,mixture_id,group_id,
      expected_allocation_updated_at,predecessor_source_updated_at,predecessor_source_digest,
      public_payload_hash,core_payload_hash,core_result_hash)
    values(p_granja_id,p_operation_id,'group-feed-api-completion.v1','feed_update',v_actor,
      p_period_id,p_mezcla_id,p_grupo_id,p_expected_updated_at,v_predecessor_stamp,
      v_predecessor_digest,v_public_hash,v_core_hash,v_result_hash);
    if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id); end if;
  end if;
  return v_result;
end;
$$;

$group_meat_ddl$);
-- Record complete replacement bodies for preservation checks.
update pg_temp.group_meat_install_replacement_targets t
set expected_source=e.source_bytes
from pg_temp.group_meat_expected_functions e where e.function_oid=t.function_oid and t.function_oid in(
  'public.enforce_group_active_mixture()'::pg_catalog.regprocedure,
  'group_feed_integrity.check_group(uuid)'::pg_catalog.regprocedure,
  'economics_v2.create_group_feed_allocation(uuid,uuid,uuid,uuid,date,uuid,jsonb)'::pg_catalog.regprocedure,
  'economics_v2.update_group_feed_allocation(uuid,uuid,uuid,uuid,timestamptz,timestamptz,text,date,date,jsonb)'::pg_catalog.regprocedure,
  'economics_v2.update_group_feed_impl(uuid,uuid,uuid,uuid,timestamptz,date,date,uuid,jsonb)'::pg_catalog.regprocedure);

do $unchanged_baseline$
begin
  if exists(select 1 from pg_temp.group_meat_install_functions b
    left join pg_catalog.pg_proc p on p.oid=b.oid
    left join pg_temp.group_meat_install_replacement_targets t on t.function_oid=b.oid
    where p.oid is null
      or (t.function_oid is null and (pg_catalog.to_jsonb(p) is distinct from b.metadata
        or pg_catalog.convert_to(p.prosrc,'UTF8') is distinct from b.source_bytes))
      or (t.function_oid is not null and ((pg_catalog.to_jsonb(p)-'prosrc') is distinct from (b.metadata-'prosrc')
        or t.expected_source is null or pg_catalog.convert_to(p.prosrc,'UTF8') is distinct from t.expected_source))) then
    raise exception 'Untargeted retained function body/metadata changed';
  end if;
  if exists(select 1 from pg_temp.group_meat_install_triggers b
    left join pg_catalog.pg_trigger t on t.oid=b.oid where t.oid is null
      or pg_catalog.to_jsonb(t) is distinct from b.metadata
      or pg_catalog.pg_get_triggerdef(t.oid) is distinct from b.definition) then
    raise exception 'Untargeted retained trigger changed';
  end if;
  if exists(select 1 from pg_temp.group_meat_install_relations b left join pg_catalog.pg_class c on c.oid=b.oid
    where c.oid is null or row(c.relname,c.relnamespace,c.relowner,c.relacl,c.relrowsecurity,c.relforcerowsecurity)
      is distinct from row(b.relname,b.relnamespace,b.relowner,b.relacl,b.relrowsecurity,b.relforcerowsecurity)
      or c.relnatts<>b.relnatts+case when b.oid='public.mezcla'::pg_catalog.regclass then 1 else 0 end) then
    raise exception 'Untargeted relation shape/owner/ACL/RLS changed';
  end if;
  if exists(select 1 from pg_temp.group_meat_install_attributes b
    left join pg_catalog.pg_attribute a on a.attrelid=b.attrelid and a.attnum=b.attnum
    left join pg_catalog.pg_attrdef d on d.adrelid=a.attrelid and d.adnum=a.attnum
    where a.attrelid is null or pg_catalog.to_jsonb(a) is distinct from b.metadata
      or pg_catalog.pg_get_expr(d.adbin,d.adrelid) is distinct from b.default_expression) then
    raise exception 'Original column type/default/metadata changed';
  end if;
  if exists(select 1 from pg_temp.group_meat_install_constraints b left join pg_catalog.pg_constraint c on c.oid=b.oid
    where c.oid is null or pg_catalog.to_jsonb(c) is distinct from b.metadata
      or pg_catalog.pg_get_constraintdef(c.oid) is distinct from b.definition) then
    raise exception 'Original constraint metadata/deferrability changed';
  end if;
  if exists(select 1 from pg_temp.group_meat_install_indexes b left join pg_catalog.pg_index i on i.indexrelid=b.indexrelid
    where i.indexrelid is null or pg_catalog.to_jsonb(i) is distinct from b.metadata
      or pg_catalog.pg_get_indexdef(i.indexrelid) is distinct from b.definition) then
    raise exception 'Original supporting index changed';
  end if;
  if exists(select 1 from pg_temp.group_meat_install_policies b left join pg_catalog.pg_policy p on p.oid=b.oid
    where p.oid is null or pg_catalog.to_jsonb(p) is distinct from b.metadata) then
    raise exception 'Original RLS policy changed';
  end if;
  if exists(select 1 from pg_temp.group_meat_expected_functions e left join pg_catalog.pg_proc p on p.oid=e.function_oid
    where p.oid is null or pg_catalog.convert_to(p.prosrc,'UTF8') is distinct from e.source_bytes) then
    raise exception 'Reviewed literal and actual complete function bytes differ';
  end if;
end;
$unchanged_baseline$;

create temporary table group_meat_security_manifest(
  signature text primary key,is_definer boolean not null,client_execute boolean not null,volatility "char" not null,
  result_type regtype not null
) on commit drop;
insert into group_meat_security_manifest values
 ('public.registrar_alta_grupo_carne_v1(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',false,true,'v','jsonb'),
 ('public.activar_base_grupo_carne_v1(uuid,uuid,uuid,jsonb)',false,true,'v','jsonb'),
 ('public.registrar_venta_grupo_carne_v1(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',false,true,'v','jsonb'),
 ('public.obtener_contexto_mezcla_grupo_v1(uuid,uuid)',false,true,'s','jsonb'),
 ('economics_v2.record_group_meat_admission_impl(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',true,true,'v','jsonb'),
 ('economics_v2.activate_group_meat_baseline_impl(uuid,uuid,uuid,jsonb)',true,true,'v','jsonb'),
 ('economics_v2.record_group_meat_sale_impl(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',true,true,'v','jsonb'),
 ('economics_v2.get_group_feed_context_impl(uuid,uuid)',true,true,'s','jsonb'),
 ('economics_v2.guard_group_meat_operational_consistency()',true,false,'v','trigger'),
 ('economics_v2.group_meat_request_hash(uuid,uuid,uuid,text,jsonb)',false,false,'i','text'),
 ('economics_v2.group_meat_result_hash(jsonb)',false,false,'i','text'),
 ('economics_v2.assert_group_meat_same_actor(uuid,uuid)',false,false,'v','void'),
 ('economics_v2.lock_group_meat_gateway(uuid,uuid)',false,false,'v','void'),
 ('economics_v2.set_group_meat_source_constraints(boolean)',false,false,'v','void'),
 ('economics_v2.read_group_meat_gateway_receipt(uuid,uuid,uuid,text,jsonb)',false,false,'v','jsonb'),
 ('economics_v2.complete_group_meat_gateway(uuid,uuid,uuid,text,jsonb,jsonb)',false,false,'v','void'),
 ('economics_v2.inspect_group_meat_source_pins(uuid,uuid[])',false,false,'v','void'),
 ('economics_v2.capture_group_meat_legacy_exclusions(uuid,uuid)',false,false,'s','jsonb'),
 ('economics_v2.inspect_operational_group_meat_sale(uuid,uuid,uuid,uuid,boolean)',false,false,'v','jsonb'),
 ('economics_v2.retain_group_meat_sale_scope(uuid,uuid,uuid,uuid[],uuid,uuid,uuid,boolean)',false,false,'s','jsonb');
do $final_security$
declare v_manifest record; v_proc record; v_table_name text; guard_oid oid:='economics_v2.guard_group_meat_operational_consistency()'::pg_catalog.regprocedure;
begin
  if (select count(*) from pg_temp.group_meat_expected_functions)<>25
    or (select count(*) from pg_temp.group_meat_install_replacement_targets)<>5 then
    raise exception 'Function installation inventory is incomplete';
  end if;
  for v_manifest in select * from pg_temp.group_meat_security_manifest loop
    select * into v_proc from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure(v_manifest.signature);
    if not found or v_proc.prosecdef is distinct from v_manifest.is_definer or v_proc.provolatile<>v_manifest.volatility
      or v_proc.prorettype<>v_manifest.result_type or v_proc.proretset or v_proc.pronargdefaults<>0
      or v_proc.proowner<>'postgres'::pg_catalog.regrole
      or not v_proc.proconfig @> array['search_path=""','TimeZone=UTC']
      or pg_catalog.has_function_privilege('authenticated',v_proc.oid,'EXECUTE') is distinct from v_manifest.client_execute
      or pg_catalog.has_function_privilege('anon',v_proc.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('service_role',v_proc.oid,'EXECUTE')
      or exists(select 1 from pg_catalog.aclexplode(coalesce(v_proc.proacl,pg_catalog.acldefault('f',v_proc.proowner))) a
        where a.grantee=0 and a.privilege_type='EXECUTE') then
      raise exception 'New function security manifest mismatch: %',v_manifest.signature;
    end if;
    if (select count(*) from pg_catalog.pg_proc x where x.pronamespace=v_proc.pronamespace and x.proname=v_proc.proname)<>1 then
      raise exception 'Ambiguous new function overload: %',v_manifest.signature;
    end if;
  end loop;
  if exists(select 1 from pg_catalog.pg_proc p
    where p.prokind='f' and p.pronamespace in('public'::pg_catalog.regnamespace,'economics_v2'::pg_catalog.regnamespace,'group_feed_integrity'::pg_catalog.regnamespace)
      and not exists(select 1 from pg_temp.group_meat_install_functions b where b.oid=p.oid)
      and not exists(select 1 from pg_temp.group_meat_security_manifest m where pg_catalog.to_regprocedure(m.signature)=p.oid)) then
    raise exception 'Unexpected new persistent function outside the scoped manifest';
  end if;
  foreach v_table_name in array array['group_meat_gateway_operations','group_meat_source_pins','group_meat_baselines'] loop
    if not exists(select 1 from pg_catalog.pg_class c where c.oid=pg_catalog.to_regclass('economics_v2.'||v_table_name)
      and c.relowner='postgres'::pg_catalog.regrole and c.relrowsecurity and c.relforcerowsecurity
      and not pg_catalog.has_table_privilege('authenticated',c.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not pg_catalog.has_table_privilege('anon',c.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not pg_catalog.has_table_privilege('service_role',c.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not exists(select 1 from pg_catalog.pg_policy p where p.polrelid=c.oid)) then
      raise exception 'Private table owner/RLS/ACL mismatch: %',v_table_name;
    end if;
    if exists(select 1 from pg_catalog.pg_constraint c where c.conrelid=pg_catalog.to_regclass('economics_v2.'||v_table_name)
      and not c.convalidated) then raise exception 'Unvalidated private table constraint: %',v_table_name; end if;
  end loop;
  for v_manifest in select * from (values
    ('animales','group_meat_operational_animals_consistency'),
    ('altas_animales','group_meat_operational_altas_consistency'),
    ('venta_animal','group_meat_operational_sales_consistency'),
    ('bajas_animales','group_meat_operational_bajas_consistency'),
    ('grupos','group_meat_operational_groups_consistency'),
    ('cat_proposito_animal','group_meat_operational_purposes_consistency'),
    ('tipo_animal','group_meat_operational_types_consistency')) guards(relation_name,trigger_name) loop
    if not exists(select 1 from pg_catalog.pg_trigger t where t.tgrelid=pg_catalog.to_regclass('public.'||v_manifest.relation_name)
      and t.tgname=v_manifest.trigger_name and t.tgfoid=guard_oid and t.tgenabled='O'
      and t.tgdeferrable and not t.tginitdeferred and t.tgconstraint<>0 and (t.tgtype & 1)=1 and (t.tgtype & 2)=0) then
      raise exception 'Named consistency constraint mismatch: %',v_manifest.trigger_name;
    end if;
  end loop;
  if (select count(*) from pg_catalog.pg_trigger where tgfoid=guard_oid)<>7 then
    raise exception 'Unexpected consistency guard attachment';
  end if;
  if not exists(select 1 from pg_catalog.pg_attribute where attrelid='public.mezcla'::pg_catalog.regclass
    and attname='group_meat_period_id' and atttypid='uuid'::pg_catalog.regtype and not attnotnull and not atthasdef and not attisdropped)
    or not exists(select 1 from pg_catalog.pg_constraint where conrelid='public.mezcla'::pg_catalog.regclass
      and conname='mezcla_group_meat_period_farm_fkey' and contype='f' and convalidated)
    or exists(select 1 from pg_catalog.pg_index i where not exists(select 1 from pg_temp.group_meat_install_indexes b where b.indexrelid=i.indexrelid)
      and i.indrelid in('public.mezcla'::pg_catalog.regclass,'public.altas_animales'::pg_catalog.regclass,
        'economics_v2.group_meat_gateway_operations'::pg_catalog.regclass,'economics_v2.group_meat_source_pins'::pg_catalog.regclass,
        'economics_v2.group_meat_baselines'::pg_catalog.regclass,'economics_v2.group_animal_acquisition_basis'::pg_catalog.regclass)
      and (not i.indisvalid or not i.indisready)) then
    raise exception 'Coupled source association/index/FK qualification failed';
  end if;
end;
$final_security$;

-- Installation evidence is catalog-only. It proves full-byte equality to the
-- literals received by PostgreSQL, not transport equality to the parent's file.
-- Parent must independently re-read the LOCAL file and compare complete prosrc
-- after tool submission; never substitute the submitted SQL as that reference.
select e.signature,p.prosecdef,p.proowner::pg_catalog.regrole,p.proconfig,p.proacl,
  pg_catalog.convert_to(p.prosrc,'UTF8')=e.source_bytes as full_source_bytes_match,
  pg_catalog.octet_length(e.source_bytes) as source_bytes,
  exists(select 1 from pg_temp.group_meat_install_functions b where b.oid=p.oid) as replaces_existing
from pg_temp.group_meat_expected_functions e join pg_catalog.pg_proc p on p.oid=e.function_oid
order by e.signature;

-- Independent post-install CATALOG-ONLY comparison template (do not invoke RPCs):
-- WITH expected(signature,local_source) AS (
--   VALUES ('qualified.function(actual_types)', $local_body$EXACT BODY RE-READ FROM THIS LOCAL FILE$local_body$)
-- ) SELECT e.signature, pg_catalog.convert_to(p.prosrc,'UTF8')=pg_catalog.convert_to(e.local_source,'UTF8') AS exact_bytes,
--     p.prosrc AS actual_complete_source,pg_catalog.pg_get_functiondef(p.oid) AS actual_complete_definition
--   FROM expected e LEFT JOIN pg_catalog.pg_proc p ON p.oid=pg_catalog.to_regprocedure(e.signature);
-- Use one bounded function per comparison if output limits would truncate proof.
-- Source readiness is not SQL/Flutter/HTTP/concurrency GREEN. Human R3 execution
-- remains the business verification gate after reviewed Sandbox installation.
commit;
