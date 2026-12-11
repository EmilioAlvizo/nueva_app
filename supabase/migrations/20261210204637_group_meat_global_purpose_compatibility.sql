-- Global MEAT purpose compatibility; exact catalog identity and farm-owned facts.
begin;

-- Fail closed on source drift; snapshot metadata before replacing any routine.
-- Temporary receipts are transaction-local, not additional business helpers.
create temporary table group_meat_global_targets (
  schema_name text not null, routine_name text not null, body_md5 text not null,
  primary key(schema_name,routine_name)
) on commit drop;
insert into pg_temp.group_meat_global_targets values
('economics_v2','record_group_meat_admission_impl','93662a603893a8c12e81d2d026aca18b'),
('economics_v2','enter_group_meat_initial','10ab79d9e8f6cf14b07f2400583e2ce5'),
('economics_v2','inspect_group_meat_source_pins','0887a19294150481698b60243d2ce498'),
('economics_v2','activate_group_meat_baseline_impl','50cbe732f2e602d940d087cfe5a7212e'),
('economics_v2','record_group_meat_sale_impl','1a74427884638d9f28191ad39cd97f5f'),
('economics_v2','validate_group_meat_nonclosing_source','1ae50d16434d40363f2fcf4673c16bbb'),
('economics_v2','get_group_feed_context_impl','9f65ea5f8d883a8fc1f3bba431954e1c'),
('economics_v2','create_group_feed_allocation','61a301d6b8690283696571a5874251ef'),
('economics_v2','validate_group_feed_source','f55d725185b917f095ca9fb9cba83cbc'),
('economics_v2','validate_group_feed_allocation_for_close','5c2821507b128214df1265474e891505'),
('group_feed_integrity','meat_period','070b89dbf48cb66376b9bce0a077ebaa'),
('group_feed_integrity','check_group','32e497e7f6be00eacbf053064bcc5977'),
('public','enforce_group_active_mixture','e2006305da128b0fb4c7c7614cfc14e8'),
('group_feed_integrity','is_closed_feed_history','9a086261eb0e293829073770d8e152e9'),
('group_feed_integrity','is_feed_closure_transition','1150996b5d65c3ae3251f17bfb666ce3'),
('economics_v2','read_group_finance_expenses_impl','51ee7e4d3a0da64038e57f6c3019bad2'),
('economics_v2','create_group_finance_expense_impl','8daa400904934804dffd833f12803d8d'),
('economics_v2','update_group_finance_expense_impl','2cac2cd6cbc748b8d2e24fe3b5e5c9e9'),
('economics_v2','delete_group_finance_expense_impl','3c581154d7a210550d4f2602880c17aa'),
('economics_v2','list_group_economics_impl','84ae1c9463050291e6eb4f0fd2ae47bb'),
('economics_v2','assert_legacy_feed_create_allowed','6ed51937661d06ccb9f3ebbd486f0e9f'),
('economics_v2','assert_legacy_feed_update_allowed','66c38b201ccaa639ee6b2aa7beb56465'),
('economics_v2','assert_legacy_feed_delete_allowed','3c494dea80db6218c922df3197852097'),
('economics_v2','assert_direct_feed_header_allowed','19c44eb5c10c496f593f630bae6edd17'),
('economics_v2','assert_direct_feed_component_allowed','ca55057804df7aee2dc67cfdd106cbb6'),
('economics_v2','assert_direct_feed_food_allowed','1d24a3f1e1a75b98205450d875310a0f'),
('group_feed_integrity','period_before','1ffae8cecabdd0c8a4b3f48091443622'),
('group_feed_integrity','purpose_before','47fab09e0b467efff17749ef32f0314c');

create temporary table group_meat_global_receipts (
  kind text not null, object_id oid not null, payload jsonb not null,
  primary key(kind,object_id)
) on commit drop;

do $preflight$
begin
  if (select count(*) from pg_temp.group_meat_global_targets t
      join pg_catalog.pg_namespace n on n.nspname=t.schema_name
      join pg_catalog.pg_proc p on p.pronamespace=n.oid and p.proname=t.routine_name
        and (p.proname<>'list_group_economics_impl' or p.pronargs=5)
      where pg_catalog.md5(p.prosrc)=t.body_md5)<>28 then
    raise exception 'Global MEAT migration requires the exact frozen 28 source bodies';
  end if;
  if pg_catalog.to_regprocedure('economics_v2.assert_group_meat_baseline_identity()') is not null
    or exists(select 1 from pg_catalog.pg_trigger
      where tgrelid='economics_v2.group_meat_baselines'::regclass
        and tgname='group_meat_baseline_identity_guard')
    or exists(select 1 from pg_catalog.pg_constraint
      where conrelid='economics_v2.group_meat_baselines'::regclass
        and conname='group_meat_baselines_purpose_id_fkey') then
    raise exception 'Global MEAT baseline identity objects already exist';
  end if;
  if (select count(*) from pg_catalog.pg_constraint
      where contype='f' and convalidated and confrelid='public.cat_proposito_animal'::regclass
        and ((conrelid='economics_v2.group_occupancy_periods'::regclass
              and conname='group_occupancy_periods_granja_purpose_fkey')
          or (conrelid='economics_v2.group_meat_baselines'::regclass
              and conname='group_meat_baselines_granja_id_purpose_id_fkey')))<>2
    or not exists(select 1 from pg_catalog.pg_constraint
      where conrelid='economics_v2.group_occupancy_periods'::regclass
        and conname='group_occupancy_periods_purpose_id_fkey'
        and contype='f' and convalidated
        and confrelid='public.cat_proposito_animal'::regclass)
    or not exists(select 1 from pg_catalog.pg_trigger
      where tgrelid='economics_v2.group_meat_baselines'::regclass
        and tgname='group_meat_baselines_immutable' and tgenabled='O') then
    raise exception 'Global MEAT purpose FK or immutable-trigger baseline differs';
  end if;

  -- All existing application routines: bodies excluded ONLY for the exact 28.
  -- This also protects every public wrapper and the retained four-argument reader.
  insert into pg_temp.group_meat_global_receipts
  select 'routine',p.oid,case when t.routine_name is not null
      and (p.proname<>'list_group_economics_impl' or p.pronargs=5)
    then pg_catalog.to_jsonb(p)-'prosrc' else pg_catalog.to_jsonb(p) end
  from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace
  left join pg_temp.group_meat_global_targets t
    on t.schema_name=n.nspname and t.routine_name=p.proname
  where n.nspname in ('public','economics_v2','group_feed_integrity');

  insert into pg_temp.group_meat_global_receipts
  select 'relation',c.oid,pg_catalog.jsonb_build_object(
    'owner',c.relowner,'acl',c.relacl,'rls',c.relrowsecurity,'force_rls',c.relforcerowsecurity)
  from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace
  where n.nspname in ('public','economics_v2','group_feed_integrity');
  insert into pg_temp.group_meat_global_receipts
  select 'policy',p.oid,pg_catalog.to_jsonb(p) from pg_catalog.pg_policy p;
  insert into pg_temp.group_meat_global_receipts
  select 'fk',c.oid,pg_catalog.to_jsonb(c) from pg_catalog.pg_constraint c
  where c.contype='f' and not (
    (c.conrelid='economics_v2.group_occupancy_periods'::regclass
      and c.conname='group_occupancy_periods_granja_purpose_fkey')
    or (c.conrelid='economics_v2.group_meat_baselines'::regclass
      and c.conname='group_meat_baselines_granja_id_purpose_id_fkey'));
  insert into pg_temp.group_meat_global_receipts
  select 'trigger',t.oid,pg_catalog.to_jsonb(t) from pg_catalog.pg_trigger t
  where not t.tgisinternal;
end;
$preflight$;

create or replace function economics_v2.record_group_meat_admission_impl(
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
  perform 1 from public.cat_tipo_adquisicion where id=p_tipo_adquisicion_id and (granja_id=p_granja_id or granja_id is null) for share;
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
  perform 1 from public.cat_proposito_animal c where c.id=purpose
    and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')) for share;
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

create or replace function economics_v2.enter_group_meat_initial(
  p_granja_id uuid,p_operation_id uuid,p_animal_id uuid,p_effective_on date,
  p_group_id uuid,p_purpose_id uuid,p_payload jsonb
) returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  v_prepared jsonb;
  v_animal public.animales%rowtype;
  v_group public.grupos%rowtype;
  v_purpose public.cat_proposito_animal%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_position bigint;
  v_membership uuid;
  v_event uuid;
  v_entry uuid;
  v_cost numeric;
  v_result jsonb;
begin
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  if p_group_id is null or p_purpose_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','destination',null);
  end if;
  v_prepared:=economics_v2.prepare_group_operation(p_granja_id,p_operation_id,jsonb_build_object(
    'action','enter','animal_id',p_animal_id,'source_period_id',null,
    'destination_group_id',p_group_id,'destination_purpose_id',p_purpose_id,
    'sale_id',null,'effective_on',p_effective_on,'payload',p_payload));
  if (v_prepared->>'replayed')::boolean then return v_prepared->'result'; end if;

  -- The farm lock from preparation precedes scope discovery and the ordered row locks.
  select * into v_animal from public.animales where granja_id=p_granja_id and id=p_animal_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',p_animal_id);
  end if;
  select * into v_period from economics_v2.group_occupancy_periods
    where granja_id=p_granja_id and group_id=p_group_id and purpose_id=p_purpose_id and end_position is null;
  perform economics_v2.lock_group_writer_scope(p_granja_id,array[p_group_id],array[p_animal_id],
    case when v_period.id is null then '{}'::uuid[] else array[v_period.id] end,p_effective_on);
  select * into v_animal from public.animales where granja_id=p_granja_id and id=p_animal_id;
  select * into v_group from public.grupos where granja_id=p_granja_id and id=p_group_id;
  if v_group.tipo_animal_id<>v_animal.tipo_animal_id then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','group_id',p_group_id);
  end if;
  if not exists(select 1 from public.tipo_animal where granja_id=p_granja_id and id=v_animal.tipo_animal_id) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','tipo_animal_id',v_animal.tipo_animal_id);
  end if;
  if v_animal.grupo_id is distinct from p_group_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',p_group_id);
  end if;
  select * into v_purpose from public.cat_proposito_animal c where c.id=p_purpose_id
    and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'));
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',p_purpose_id);
  end if;
  if v_purpose.codigo_calculo is distinct from 'carne' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',p_purpose_id);
  end if;
  if v_animal.proposito_id is distinct from p_purpose_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',p_purpose_id);
  end if;
  if not v_animal.activo or v_animal.baja_id is not null
    or exists(select 1 from economics_v2.group_animal_acquisition_basis where granja_id=p_granja_id and animal_id=p_animal_id)
    or exists(select 1 from economics_v2.group_occupancy_memberships where granja_id=p_granja_id and animal_id=p_animal_id)
    or exists(select 1 from economics_v2.group_occupancy_events where granja_id=p_granja_id and animal_id=p_animal_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  v_cost:=v_animal.costo_adquisicion;
  if v_cost is null then
    perform economics_v2.raise_group_writer_error('23514','incomplete_acquisition_basis','costo_adquisicion',p_animal_id);
  end if;
  if v_cost<0 or v_cost in ('NaN','Infinity','-Infinity') then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','costo_adquisicion',p_animal_id);
  end if;
  if exists(select 1 from economics_v2.group_occupancy_periods t
    left join economics_v2.group_occupancy_events e on e.period_id=t.id and e.granja_id=t.granja_id
    where t.granja_id=p_granja_id and t.group_id=p_group_id and t.purpose_id=p_purpose_id
      and (t.starts_on>p_effective_on or t.closed_on>p_effective_on or e.effective_on>p_effective_on)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','effective_on',p_animal_id);
  end if;
  if exists(select 1 from economics_v2.group_occupancy_periods t
    where t.granja_id=p_granja_id and t.group_id=p_group_id and t.purpose_id=p_purpose_id
      and t.end_position is not null and not exists(select 1 from economics_v2.group_meat_snapshots s
        where s.granja_id=t.granja_id and s.period_id=t.id and s.snapshot_version='group-meat-snapshot.forward.v3')) then
    perform economics_v2.raise_group_writer_error('23514','missing_closed_snapshot','group_id',p_group_id);
  end if;

  -- All validation, including unknown acquisition cost, precedes position issuance and writes.
  v_position:=nextval('economics_v2.group_economics_event_position_seq');
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
    values(p_granja_id,p_operation_id,v_prepared->>'payload_hash','{}',v_position);
  if v_period.id is null then
    insert into economics_v2.group_occupancy_periods(granja_id,group_id,purpose_id,starts_on,start_position)
      values(p_granja_id,p_group_id,p_purpose_id,p_effective_on,v_position) returning * into v_period;
  end if;
  insert into economics_v2.group_occupancy_memberships(granja_id,period_id,animal_id,start_position)
    values(p_granja_id,v_period.id,p_animal_id,v_position) returning id into v_membership;
  insert into economics_v2.group_occupancy_events(granja_id,period_id,membership_id,animal_id,
    event_position,effective_on,action,operation_id)
    values(p_granja_id,v_period.id,v_membership,p_animal_id,v_position,p_effective_on,'enter',p_operation_id)
    returning id into v_event;
  insert into economics_v2.group_animal_acquisition_basis(granja_id,animal_id,initial_basis,remaining_basis,
    status,current_account_kind,current_period_id,source_cost)
    values(p_granja_id,p_animal_id,v_cost,v_cost,'active','period',v_period.id,v_cost);
  insert into economics_v2.group_acquisition_basis_entries(granja_id,animal_id,operation_id,event_id,
    entry_kind,account_kind,period_id,signed_amount)
    values(p_granja_id,p_animal_id,p_operation_id,v_event,'initial','period',v_period.id,v_cost) returning id into v_entry;
  v_result:=jsonb_build_object('contract_version','group-economics.forward.v3','operation_id',p_operation_id,
    'action','enter','animal_id',p_animal_id,'source_period_id',null,'destination_period_id',v_period.id,
    'membership_event_ids',jsonb_build_array(v_event),'effective_on',p_effective_on,'event_position',v_position,
    'source_end_position',null,'destination_start_position',v_period.start_position,
    'basis_entry_ids',jsonb_build_array(v_entry),'basis_before',0,'basis_after',v_cost,
    'source_status',null,'destination_status','open','snapshot_id',null,'state_version',0,'replayed',false);
  update economics_v2.group_occupancy_operations set result=v_result
    where granja_id=p_granja_id and operation_id=p_operation_id;
  return v_result;
end;
$$;

create or replace function economics_v2.inspect_group_meat_source_pins(p_farm uuid,p_animals uuid[])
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
    if period.id is null or period.granja_id is distinct from p_farm
      or animal.grupo_id is distinct from period.group_id
      or animal.proposito_id is distinct from period.purpose_id
      or not exists(select 1 from public.grupos g join public.tipo_animal t
        on t.id=g.tipo_animal_id and t.granja_id=g.granja_id
        where g.id=period.group_id and g.granja_id=p_farm and t.id=animal.tipo_animal_id)
      or not exists(select 1 from public.cat_proposito_animal p where p.id=period.purpose_id
        and (p.granja_id=p_farm or (p.granja_id is null and p.codigo_calculo='carne'))
        and p.codigo_calculo='carne' and p.activo) then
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

create or replace function economics_v2.activate_group_meat_baseline_impl(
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
  perform 1 from public.cat_proposito_animal c where c.id=purpose
    and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')) for share;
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

create or replace function economics_v2.record_group_meat_sale_impl(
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
  perform 1 from public.cat_proposito_animal c where c.id=period.purpose_id
    and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')) for share;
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

create or replace function economics_v2.validate_group_meat_nonclosing_source(
  p_granja_id uuid,p_animal_id uuid,p_effective_on date
) returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  v_actor uuid;
  v_animal public.animales%rowtype;
  v_group public.grupos%rowtype;
  v_source economics_v2.group_occupancy_periods%rowtype;
  v_member economics_v2.group_occupancy_memberships%rowtype;
  v_basis economics_v2.group_animal_acquisition_basis%rowtype;
  v_source_id uuid;
  v_member_id uuid;
  v_group_ids uuid[];
  v_scope jsonb;
  v_count bigint;
  v_active_count bigint;
  v_member_on date;
  v_net numeric;
begin
  v_actor := economics_v2.assert_group_writer_actor(p_granja_id);
  if p_animal_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_id',null);
  end if;
  if p_effective_on is null or not isfinite(p_effective_on) or p_effective_on>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','effective_on',p_animal_id);
  end if;

  -- Serialize scope discovery before delegating the complete ordered F2A row-lock prefix.
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||p_granja_id::text,0));
  select * into v_animal from public.animales where granja_id=p_granja_id and id=p_animal_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',p_animal_id);
  end if;
  select count(*) into v_count from economics_v2.group_occupancy_memberships
    where granja_id=p_granja_id and animal_id=p_animal_id and end_position is null;
  if v_count<>1 then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  select * into v_member from economics_v2.group_occupancy_memberships
    where granja_id=p_granja_id and animal_id=p_animal_id and end_position is null;
  select * into v_source from economics_v2.group_occupancy_periods
    where granja_id=p_granja_id and id=v_member.period_id;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  if v_animal.grupo_id is null then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',null);
  end if;
  v_source_id := v_source.id;
  v_member_id := v_member.id;
  v_group_ids := array[v_source.group_id,v_animal.grupo_id];
  v_scope := economics_v2.lock_group_writer_scope(p_granja_id,v_group_ids,array[p_animal_id],
    array[v_source_id],p_effective_on);

  -- Reread the locked scope. The membership lock follows Group/animal/period/basis locks.
  select * into v_animal from public.animales where granja_id=p_granja_id and id=p_animal_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',p_animal_id);
  end if;
  select count(*) into v_count from economics_v2.group_occupancy_memberships
    where granja_id=p_granja_id and animal_id=p_animal_id and end_position is null;
  if v_count<>1 then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  select * into v_member from economics_v2.group_occupancy_memberships
    where granja_id=p_granja_id and animal_id=p_animal_id and end_position is null for update;
  select * into v_source from economics_v2.group_occupancy_periods
    where granja_id=p_granja_id and id=v_source_id;
  if not found or v_member.id is distinct from v_member_id
    or v_member.period_id is distinct from v_source_id
    or v_member.granja_id is distinct from v_source.granja_id
    or not (v_member.position_span<@v_source.position_span) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  if v_source.end_position is not null or v_source.closed_on is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',v_source_id);
  end if;
  if v_animal.grupo_id is distinct from v_source.group_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_animal.grupo_id);
  end if;
  select * into v_group from public.grupos where granja_id=p_granja_id and id=v_source.group_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_source.group_id);
  end if;
  if v_group.tipo_animal_id is distinct from v_animal.tipo_animal_id then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','group_id',v_source.group_id);
  end if;
  if not exists(select 1 from public.tipo_animal
    where granja_id=p_granja_id and id=v_animal.tipo_animal_id) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','tipo_animal_id',v_animal.tipo_animal_id);
  end if;

  -- Check both real catalog identities before equality: a foreign purpose is not a meat pin.
  if not exists(select 1 from public.cat_proposito_animal c
    where c.id=v_source.purpose_id
      and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')))
    or not exists(select 1 from public.cat_proposito_animal c
      where c.id=v_animal.proposito_id
        and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_animal.proposito_id);
  end if;
  if exists(select 1 from public.cat_proposito_animal c
    where (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
      and c.id in (v_source.purpose_id,v_animal.proposito_id)
      and c.codigo_calculo is distinct from 'carne') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_source.purpose_id);
  end if;
  if v_animal.proposito_id is distinct from v_source.purpose_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_animal.proposito_id);
  end if;
  if v_animal.activo is distinct from true or v_animal.baja_id is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;

  -- Stored acquisition provenance is authoritative; mutable public cost is deliberately unused.
  select * into v_basis from economics_v2.group_animal_acquisition_basis
    where granja_id=p_granja_id and animal_id=p_animal_id;
  if not found or v_basis.status is distinct from 'active'
    or v_basis.current_account_kind is distinct from 'period'
    or v_basis.current_period_id is distinct from v_source_id or v_basis.disposed_event_id is not null
    or v_basis.initial_basis is null or v_basis.source_cost is null or v_basis.remaining_basis is null
    or v_basis.initial_basis<0 or v_basis.source_cost<0 or v_basis.remaining_basis<0
    or v_basis.initial_basis in ('NaN','Infinity','-Infinity')
    or v_basis.source_cost in ('NaN','Infinity','-Infinity')
    or v_basis.remaining_basis in ('NaN','Infinity','-Infinity')
    or v_basis.initial_basis is distinct from v_basis.source_cost
    or v_basis.remaining_basis is distinct from v_basis.initial_basis
    or exists(select 1 from economics_v2.group_occupancy_events
      where granja_id=p_granja_id and animal_id=p_animal_id and action in ('exit','delete','reactivate')) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  select sum(signed_amount) into v_net from economics_v2.group_acquisition_basis_entries
    where granja_id=p_granja_id and animal_id=p_animal_id and account_kind='period' and period_id=v_source_id;
  if v_net is distinct from v_basis.remaining_basis then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;

  -- The membership must have a real matching start event, not an inferred acquisition date.
  select count(*),min(effective_on) into v_count,v_member_on from economics_v2.group_occupancy_events
    where granja_id=p_granja_id and animal_id=p_animal_id and period_id=v_source_id
      and membership_id=v_member.id and event_position=v_member.start_position
      and action in ('enter','transfer','purpose_change');
  if v_count<>1 then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  if not isfinite(v_animal.fecha_adquisicion) or not isfinite(v_source.starts_on)
    or not isfinite(v_member_on) or v_animal.fecha_adquisicion>p_effective_on
    or v_source.starts_on>p_effective_on or v_member_on>p_effective_on
    or exists(select 1 from economics_v2.group_occupancy_events
      where granja_id=p_granja_id and (animal_id=p_animal_id or period_id=v_source_id)
        and (not isfinite(effective_on) or effective_on>p_effective_on)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','effective_on',p_animal_id);
  end if;
  select count(*) into v_active_count from economics_v2.group_occupancy_memberships
    where granja_id=p_granja_id and period_id=v_source_id and end_position is null;
  if v_active_count<=1 then
    perform economics_v2.raise_group_writer_error('23514','period_close_unfinalized_facts','source_period_id',v_source_id);
  end if;

  -- Future mutators obtain this internally before caller DML, never accept it from a client.
  return jsonb_build_object('context_version','group-disposition-source-context.v1',
    'actor_id',v_actor,'granja_id',p_granja_id,'animal_id',p_animal_id,'effective_on',p_effective_on,
    'source_period_id',v_source_id,'membership_id',v_member.id,'group_id',v_source.group_id,
    'purpose_id',v_source.purpose_id,'tipo_animal_id',v_animal.tipo_animal_id,
    'basis',to_jsonb(v_basis),'active_member_count',v_active_count,'scope',v_scope);
end;
$$;

create or replace function economics_v2.get_group_feed_context_impl(p_granja_id uuid,p_mezcla_id uuid)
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
    join public.cat_proposito_animal purpose on purpose.id=p.purpose_id
      and (purpose.granja_id=p.granja_id or (purpose.granja_id is null and purpose.codigo_calculo='carne'))
      and purpose.codigo_calculo='carne'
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
  perform c.id from public.cat_proposito_animal c where c.id=v_period.purpose_id
    and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')) order by c.id for share;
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
  if not exists(select 1 from public.cat_proposito_animal c where c.id=v_period.purpose_id
    and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_period.purpose_id);
  end if;
  if not exists(select 1 from public.cat_proposito_animal c
    where c.id=v_period.purpose_id
      and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
      and c.codigo_calculo='carne') then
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

create or replace function economics_v2.validate_group_feed_source(
  p_granja_id uuid, p_period_id uuid, p_mixture_id uuid,
  p_expected_updated_at timestamptz
) returns jsonb language plpgsql volatile security invoker set search_path='' as $$
declare
  v_actor uuid;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_mixture public.mezcla%rowtype;
  v_component record;
  v_categories uuid[] := '{}'::uuid[];
  v_components jsonb := '[]'::jsonb;
  v_count integer := 0;
  v_quantity numeric := 0;
  v_cost numeric := 0;
  v_snapshot jsonb;
begin
  v_actor := economics_v2.assert_group_writer_actor(p_granja_id);
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_mixture_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','mixture_id',null);
  end if;
  if p_expected_updated_at is null or not isfinite(p_expected_updated_at) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_updated_at',p_mixture_id);
  end if;

  select p.* into v_period from economics_v2.group_occupancy_periods p
  where p.id=p_period_id and p.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  if v_period.closed_on is not null or v_period.end_position is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  if not exists(select 1 from public.grupos g join public.tipo_animal t
    on t.id=g.tipo_animal_id and t.granja_id=g.granja_id
    where g.id=v_period.group_id and g.granja_id=p_granja_id) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_period.group_id);
  end if;
  if not exists(select 1 from public.cat_proposito_animal c
    where c.id=v_period.purpose_id
      and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_period.purpose_id);
  end if;
  if not exists(select 1 from public.cat_proposito_animal c
    where c.id=v_period.purpose_id
      and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
      and c.codigo_calculo='carne') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  if v_period.starts_on is null or not isfinite(v_period.starts_on) or v_period.starts_on>current_date then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;

  select m.* into v_mixture from public.mezcla m
  where m.id=p_mixture_id and m.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','mixture_id',p_mixture_id);
  end if;
  if v_mixture.grupo_id is distinct from v_period.group_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_mixture.grupo_id);
  end if;
  -- An ended mixture is still a legitimate historical source for this OPEN period.
  -- Date admission precedes stale-version refusal, including corrupted source dates.
  if v_mixture.fecha_inicio is null or not isfinite(v_mixture.fecha_inicio)
    or v_mixture.fecha_inicio>current_date or v_mixture.fecha_inicio<v_period.starts_on
    or (v_mixture.fecha_termino is not null and (not isfinite(v_mixture.fecha_termino)
      or v_mixture.fecha_termino>current_date or v_mixture.fecha_termino<v_mixture.fecha_inicio)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_mixture_id);
  end if;
  if exists(select 1 from economics_v2.group_occupancy_events e
    where e.granja_id=p_granja_id and e.period_id=p_period_id and e.effective_on>v_mixture.fecha_inicio)
    or exists(select 1 from economics_v2.group_occupancy_periods p
      where p.granja_id=p_granja_id and p.group_id=v_period.group_id and p.purpose_id=v_period.purpose_id
        and p.starts_on>v_mixture.fecha_inicio) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_mixture_id);
  end if;
  if v_mixture.updated_at is null or not isfinite(v_mixture.updated_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;
  if v_mixture.updated_at is distinct from p_expected_updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','mixture_id',p_mixture_id);
  end if;

  -- LEFT joins retain incomplete components rather than silently excluding them.
  -- No creator filter: current farm authorization is independent of source authorship.
  for v_component in
    select mc.id as component_id, mc.granja_id as component_farm, mc.comida_id as referenced_food,
      mc.cantidad as quantity_kg, c.id as food_id, c.granja_id as food_farm,
      c.cat_comida_id as category_id, c.precio as total_cost,
      cc.id as category_row_id, cc.granja_id as category_farm
    from public.mezcla_comida mc
    left join public.comida c on c.id=mc.comida_id
    left join public.cat_comida cc on cc.id=c.cat_comida_id
    where mc.mezcla_id=p_mixture_id order by mc.id
  loop
    if v_component.component_farm is distinct from p_granja_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','component_id',v_component.component_id);
    end if;
    if v_component.food_id is null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
    end if;
    if v_component.food_farm is distinct from p_granja_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','food_id',v_component.food_id);
    end if;
    if v_component.category_row_id is null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
    end if;
    if v_component.category_farm is distinct from p_granja_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','category_id',v_component.category_id);
    end if;
    -- Dedicated purchases cannot be shared, even through a foreign-farm component.
    if exists(select 1 from public.mezcla_comida other_component
      where other_component.comida_id=v_component.food_id and other_component.mezcla_id<>p_mixture_id)
      or v_component.category_id=any(v_categories) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
    end if;
    if v_component.quantity_kg is null or v_component.quantity_kg<=0
      or v_component.quantity_kg in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
      or v_component.total_cost is null or v_component.total_cost<0
      or v_component.total_cost in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
    end if;
    -- Archived referenced categories remain valid. Stock c.cantidad and cc.activo
    -- are neither ingredient kg nor economic cost and never enter this snapshot.
    v_categories := array_append(v_categories,v_component.category_id);
    v_count := v_count+1;
    begin
      v_quantity := v_quantity+v_component.quantity_kg;
      v_cost := v_cost+v_component.total_cost;
    exception when numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
    end;
    v_components := v_components||jsonb_build_array(jsonb_build_object(
      'component_id',v_component.component_id,'food_id',v_component.food_id,
      'category_id',v_component.category_id,'quantity_kg',v_component.quantity_kg,
      'total_cost',v_component.total_cost));
  end loop;
  if v_count=0 or v_quantity<=0 or v_quantity in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
    or v_cost<0 or v_cost in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',p_mixture_id);
  end if;

  v_snapshot := economics_v2.canonical_group_request(jsonb_build_object(
    'source_version','group-feed-source.v1','granja_id',p_granja_id,
    'mixture_id',v_mixture.id,'group_id',v_mixture.grupo_id,
    'fecha_inicio',v_mixture.fecha_inicio,'fecha_termino',v_mixture.fecha_termino,
    'updated_at_utc',to_char(v_mixture.updated_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
    'components',v_components));
  return jsonb_build_object(
    'context_version','group-feed-source-context.v1','actor_id',v_actor,
    'granja_id',p_granja_id,'period_id',v_period.id,'mixture_id',v_mixture.id,
    'source_updated_at',v_mixture.updated_at,'occurred_on',v_mixture.fecha_inicio,
    'component_count',v_count,'quantity_kg',v_quantity,'total_cost',v_cost,
    'source_digest',encode(sha256(convert_to(v_snapshot::text,'UTF8')),'hex'),
    'source_snapshot',v_snapshot);
end;
$$;

create or replace function economics_v2.validate_group_feed_allocation_for_close(
  p_granja_id uuid, p_period_id uuid, p_allocation_id uuid
) returns jsonb language plpgsql stable security invoker set search_path='' as $$
declare
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_allocation economics_v2.group_period_feed_allocations%rowtype;
  v_mixture public.mezcla%rowtype;
  v_component record;
  v_categories uuid[] := '{}'::uuid[];
  v_components jsonb := '[]'::jsonb;
  v_count integer := 0;
  v_quantity numeric := 0;
  v_cost numeric := 0;
  v_digest text;
begin
  if p_granja_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','granja_id',null);
  end if;
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_allocation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','allocation_id',null);
  end if;
  -- Even a postgres invoker must supply a real authorized owner/editor JWT.
  -- The retained actor/error helpers only read or raise; no mutator is called.
  perform economics_v2.assert_group_writer_actor(p_granja_id);

  select p.* into v_period from economics_v2.group_occupancy_periods p
  where p.id=p_period_id and p.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  select a.* into v_allocation from economics_v2.group_period_feed_allocations a
  where a.id=p_allocation_id and a.granja_id=p_granja_id and a.period_id=p_period_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','allocation_id',p_allocation_id);
  end if;
  if v_period.closed_on is not null or v_period.end_position is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  if not exists(select 1 from public.grupos g join public.tipo_animal t
    on t.id=g.tipo_animal_id and t.granja_id=g.granja_id
    where g.id=v_period.group_id and g.granja_id=p_granja_id) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_period.group_id);
  end if;
  if not exists(select 1 from public.cat_proposito_animal c
    where c.id=v_period.purpose_id
      and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_period.purpose_id);
  end if;
  if not exists(select 1 from public.cat_proposito_animal c
    where c.id=v_period.purpose_id
      and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
      and c.codigo_calculo='carne') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  if v_period.starts_on is null or not isfinite(v_period.starts_on) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  -- A finalized allocation in an OPEN period is not a valid pre-close fact.
  if v_allocation.finalized_at is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',p_allocation_id);
  end if;

  select m.* into v_mixture from public.mezcla m
  where m.id=v_allocation.mixture_id and m.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','mixture_id',v_allocation.mixture_id);
  end if;
  if v_mixture.grupo_id is distinct from v_period.group_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_mixture.grupo_id);
  end if;
  -- Retain source date integrity, not calendar or occupancy admission policy.
  -- Later legitimate entries and other periods do not invalidate captured feed.
  if v_mixture.fecha_inicio is null or not isfinite(v_mixture.fecha_inicio)
    or v_mixture.fecha_inicio<v_period.starts_on
    or (v_mixture.fecha_termino is not null and (not isfinite(v_mixture.fecha_termino)
      or v_mixture.fecha_termino<v_mixture.fecha_inicio)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',v_mixture.id);
  end if;
  if v_mixture.updated_at is null or not isfinite(v_mixture.updated_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',v_mixture.id);
  end if;

  -- LEFT joins preserve missing references for explicit refusal. Joining only
  -- primary-key parents avoids fanout; sharing is checked separately below.
  for v_component in
    select mc.id as component_id, mc.granja_id as component_farm,
      mc.cantidad as quantity_kg, c.id as food_id, c.granja_id as food_farm,
      c.cat_comida_id as category_id, c.precio as total_cost,
      cc.id as category_row_id, cc.granja_id as category_farm
    from public.mezcla_comida mc
    left join public.comida c on c.id=mc.comida_id
    left join public.cat_comida cc on cc.id=c.cat_comida_id
    where mc.mezcla_id=v_mixture.id order by mc.id
  loop
    if v_component.component_farm is distinct from p_granja_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','component_id',v_component.component_id);
    end if;
    if v_component.food_id is null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',v_mixture.id);
    end if;
    if v_component.food_farm is distinct from p_granja_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','food_id',v_component.food_id);
    end if;
    if v_component.category_row_id is null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',v_mixture.id);
    end if;
    if v_component.category_farm is distinct from p_granja_id then
      perform economics_v2.raise_group_writer_error('42501','forbidden','category_id',v_component.category_id);
    end if;
    -- A purchase must remain dedicated, including against foreign-farm references.
    if exists(select 1 from public.mezcla_comida other_component
      where other_component.comida_id=v_component.food_id and other_component.id<>v_component.component_id)
      or v_component.category_id=any(v_categories) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',v_mixture.id);
    end if;
    if v_component.quantity_kg is null or v_component.quantity_kg<=0
      or v_component.quantity_kg in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
      or v_component.total_cost is null or v_component.total_cost<0
      or v_component.total_cost in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',v_mixture.id);
    end if;
    -- comida.precio is TOTAL purchase cost, never a unit price multiplier.
    -- Stock and category archival status are deliberately not inspected/hashed.
    v_categories := array_append(v_categories,v_component.category_id);
    begin
      v_count := v_count+1;
      v_quantity := v_quantity+v_component.quantity_kg;
      v_cost := v_cost+v_component.total_cost;
    exception when numeric_value_out_of_range then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',v_mixture.id);
    end;
    v_components := v_components||jsonb_build_array(jsonb_build_object(
      'component_id',v_component.component_id,'food_id',v_component.food_id,
      'category_id',v_component.category_id,'quantity_kg',v_component.quantity_kg,
      'total_cost',v_component.total_cost));
  end loop;
  if v_count=0 or v_quantity<=0 or v_quantity in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
    or v_cost<0 or v_cost in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','mixture_id',v_mixture.id);
  end if;

  -- Preserve group-feed-source.v1 exactly: eight header keys, five component
  -- keys in UUID order, numeric normalization and opaque strings unchanged.
  v_digest := encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'source_version','group-feed-source.v1','granja_id',v_mixture.granja_id,
    'mixture_id',v_mixture.id,'group_id',v_mixture.grupo_id,
    'fecha_inicio',v_mixture.fecha_inicio,'fecha_termino',v_mixture.fecha_termino,
    'updated_at_utc',to_char(v_mixture.updated_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
    'components',v_components))::text,'UTF8')),'hex');
  -- Never trust cached allocation values as inputs to the independent digest.
  if v_allocation.occurred_on is distinct from v_mixture.fecha_inicio
    or v_allocation.source_updated_at is distinct from v_mixture.updated_at
    or v_allocation.source_digest is distinct from v_digest
    or v_allocation.component_count is distinct from v_count
    or v_allocation.quantity_kg is distinct from v_quantity
    or v_allocation.total_cost is distinct from v_cost then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',p_allocation_id);
  end if;
  return jsonb_build_object(
    'contract_version','group-economics.forward.v3','allocation_id',v_allocation.id,
    'mixture_id',v_mixture.id,'period_id',v_period.id,
    'source_updated_at',v_mixture.updated_at,'source_digest',v_digest,
    'component_count',v_count,'quantity_kg',v_quantity,'total_cost',v_cost);
end;
$$;

create or replace function group_feed_integrity.meat_period(p_group uuid, p_farm uuid)
returns economics_v2.group_occupancy_periods
language plpgsql volatile security invoker set search_path='' as $$
declare v_period economics_v2.group_occupancy_periods%rowtype;
begin
  if (select pg_catalog.count(*) from economics_v2.group_occupancy_periods p
    where p.group_id=p_group and p.granja_id=p_farm
      and p.closed_on is null and p.end_position is null) <> 1 then
    return null;
  end if;
  select p.* into v_period
  from economics_v2.group_occupancy_periods p
  join public.cat_proposito_animal c on c.id=p.purpose_id and (c.granja_id=p.granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
  join public.grupos g on g.id=p.group_id and g.granja_id=p.granja_id
  where p.group_id=p_group and p.granja_id=p_farm
    and p.closed_on is null and p.end_position is null
    and c.codigo_calculo='carne'
    and pg_catalog.isfinite(p.starts_on) and p.starts_on<=current_date;
  return v_period;
end;
$$;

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
      join public.cat_proposito_animal c on c.id=p.purpose_id and (c.granja_id=p.granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
      where p.id=coalesce(v_header.group_meat_period_id,(select a.period_id
        from economics_v2.group_period_feed_allocations a where a.mixture_id=v_header.id)) and p.granja_id=v_farm
        and p.group_id=p_group and c.codigo_calculo='carne';
    if not found or v_header.granja_id is distinct from v_farm
      or exists(select 1 from economics_v2.group_period_feed_allocations a
        where a.mixture_id=v_header.id and (a.granja_id is distinct from v_farm
          or a.period_id is distinct from v_period.id)) then
      raise exception using errcode='23514',message='Bound food period identity changed';
    end if;
    if v_period.end_position is not null or v_period.closed_on is not null then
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
      join public.cat_proposito_animal c on c.id=p.purpose_id and (c.granja_id=p.granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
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
      join public.cat_proposito_animal c on c.id=p.purpose_id and (c.granja_id=p.granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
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

create or replace function group_feed_integrity.is_closed_feed_history(p_header public.mezcla)
returns boolean language plpgsql volatile security invoker set search_path='' as $$
begin
  return exists (
    select 1 from economics_v2.group_period_feed_allocations a
    join economics_v2.group_occupancy_periods p
      on p.id=a.period_id and p.granja_id=a.granja_id
    join public.grupos g on g.id=p.group_id and g.granja_id=p.granja_id
    join public.cat_proposito_animal c on c.id=p.purpose_id and (c.granja_id=p.granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
    join economics_v2.group_meat_snapshots s
      on s.period_id=p.id and s.granja_id=p.granja_id
    where a.mixture_id=p_header.id and a.granja_id=p_header.granja_id
      and p.group_id=p_header.grupo_id and c.codigo_calculo='carne'
      and p.closed_on is not null and p.end_position is not null
      and pg_catalog.isfinite(p.starts_on) and pg_catalog.isfinite(p.closed_on)
      and p.starts_on<=p.closed_on and p.end_position>p.start_position
      and a.finalized_at is not null and pg_catalog.isfinite(a.finalized_at)
      and pg_catalog.isfinite(p_header.fecha_inicio)
      and p_header.fecha_inicio between p.starts_on and p.closed_on
      and a.occurred_on=p_header.fecha_inicio
      and pg_catalog.isfinite(p_header.updated_at)
      and a.source_updated_at=p_header.updated_at
      and s.snapshot_version='group-meat-snapshot.forward.v3'
      and pg_catalog.jsonb_typeof(s.payload->'group_name')='string'
      and s.payload->>'purpose_code'='carne'
      -- CASE, not planner-dependent AND order, protects object_keys from arrays.
      and case when pg_catalog.jsonb_typeof(s.payload->'metrics')='object' then
        (select pg_catalog.array_agg(k order by k)
         from pg_catalog.jsonb_object_keys(s.payload->'metrics') k)
        = array['acquisition_cost','active_animal_count','animal_count','animal_sale_revenue',
          'balance_per_animal','break_even_kg','direct_expense_total','exited_animal_count','feed_cost',
          'feed_kg_total','feed_source_count','profit','realized_price_per_kg','sale_count','saleable_kg',
          'sold_animal_count','total_cost']::text[]
      else false end
  );
end;
$$;

create or replace function group_feed_integrity.is_feed_closure_transition(
  p_old economics_v2.group_occupancy_periods, p_new economics_v2.group_occupancy_periods
) returns boolean language sql volatile security invoker set search_path='' as $$
  select p_old.closed_on is null and p_old.end_position is null
    and p_new.closed_on is not null and p_new.end_position is not null
    and row(p_old.id,p_old.granja_id,p_old.group_id,p_old.purpose_id,p_old.starts_on,p_old.start_position)
      is not distinct from
        row(p_new.id,p_new.granja_id,p_new.group_id,p_new.purpose_id,p_new.starts_on,p_new.start_position)
    and pg_catalog.isfinite(p_new.starts_on) and pg_catalog.isfinite(p_new.closed_on)
    and p_new.starts_on<=p_new.closed_on and p_new.end_position>p_new.start_position
    and exists(select 1 from public.cat_proposito_animal c
      join public.grupos g on g.id=p_new.group_id and g.granja_id=p_new.granja_id
      where c.id=p_new.purpose_id and (c.granja_id=p_new.granja_id or (c.granja_id is null and c.codigo_calculo='carne')) and c.codigo_calculo='carne')
    and exists(select 1 from economics_v2.group_period_feed_allocations a where a.period_id=p_new.id);
$$;

create or replace function economics_v2.read_group_finance_expenses_impl(
  p_granja_id uuid
) returns jsonb
language plpgsql
security definer
stable
set search_path = '' as $$
declare
  v_user_id uuid := auth.uid();
  v_role text;
  v_can_edit boolean;
  v_code text;
  v_state text := '42501';
  v_result jsonb;
begin
  -- Resolve the actual subject against farm ownership/membership, never JWT roles.
  select case when farm.owner_id = v_user_id then 'owner' else membership.rol::text end
  into v_role
  from public.granjas farm
  join economics_v2.feature_flags flag
    on flag.granja_id = farm.id and flag.economics_v2_enabled
  left join public.miembros_granja membership
    on membership.granja_id = farm.id and membership.user_id = v_user_id
  where farm.id = p_granja_id
    and (farm.owner_id = v_user_id or membership.rol::text in ('owner', 'editor', 'viewer'));

  if v_user_id is null or v_role is null then
    v_code := 'forbidden';
  end if;
  -- Preserve the Group reader's authenticated NULL-farm error precedence.
  if v_user_id is not null and p_granja_id is null then
    v_code := 'invalid_request';
    v_state := '22023';
  end if;
  if v_code is not null then
    raise exception using errcode = v_state, message = 'Invalid Group economics read',
      detail = jsonb_build_object(
        'contract_version', 'group-economics.forward.v3',
        'code', v_code,
        'field', 'granja_id',
        'entity_id', null
      )::text;
  end if;
  v_can_edit := v_role in ('owner', 'editor');

  -- One shared projection keeps expense and selectable target labels identical.
  -- Historical expenses do not require memberships, metrics or closure snapshots.
  with owned_meat_periods as (
    select
      period.id,
      period.granja_id,
      period.starts_on,
      period.closed_on,
      period.closed_on is null and period.end_position is null as is_open,
      'group-period:' || period.id as stable_key,
      animal_group.nombre || ' (' || to_char(period.starts_on, 'YYYY-MM-DD') || ')' as target_label
    from economics_v2.group_occupancy_periods period
    join public.grupos animal_group
      on animal_group.id = period.group_id and animal_group.granja_id = period.granja_id
    join public.cat_proposito_animal purpose
      on purpose.id = period.purpose_id and (purpose.granja_id = period.granja_id or (purpose.granja_id is null and purpose.codigo_calculo = 'carne'))
    where period.granja_id = p_granja_id and purpose.codigo_calculo = 'carne'
  ), targets as (
    select coalesce(
      jsonb_agg(
        jsonb_build_object(
          'target_kind', 'group_period',
          'target_id', period.id,
          'stable_key', period.stable_key,
          'target_label', period.target_label,
          'starts_on', period.starts_on,
          'closed_on', period.closed_on,
          'status', 'open',
          'can_mutate', v_can_edit
        ) order by period.starts_on desc, period.id
      ), '[]'::jsonb
    ) as items
    from owned_meat_periods period
    where period.is_open
  ), expenses as (
    select coalesce(
      jsonb_agg(
        jsonb_build_object(
          'expense_id', expense.id,
          'target_kind', 'group_period',
          'target_id', expense.period_id,
          'stable_target_key', period.stable_key,
          'target_label', period.target_label,
          'occurred_on', expense.occurred_on,
          'amount', expense.amount,
          'category', expense.category,
          'note', expense.note,
          'created_by', expense.created_by,
          'created_at', expense.created_at,
          'updated_at', expense.updated_at,
          'can_mutate', v_can_edit and period.is_open
        ) order by expense.occurred_on desc, expense.id
      ), '[]'::jsonb
    ) as items
    from economics_v2.group_period_expenses expense
    join owned_meat_periods period
      on period.id = expense.period_id and period.granja_id = expense.granja_id
    where expense.granja_id = p_granja_id
  )
  select jsonb_build_object(
    'contract_version', 'group-economics.forward.v3',
    'granja_id', p_granja_id,
    'role', v_role,
    'can_edit', v_can_edit,
    'targets', targets.items,
    'expenses', expenses.items
  ) into v_result
  from targets cross join expenses;

  return v_result;
end;
$$;

create or replace function economics_v2.create_group_finance_expense_impl(
  p_granja_id uuid, p_operation_id uuid, p_period_id uuid, p_occurred_on date,
  p_amount numeric, p_category text, p_note text
) returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare
  v_actor uuid;
  v_hash text;
  v_stored economics_v2.group_occupancy_operations%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_group public.grupos%rowtype;
  v_purpose public.cat_proposito_animal%rowtype;
  v_expense economics_v2.group_period_expenses%rowtype;
  v_group_id uuid;
  v_expense_id uuid;
  v_version timestamptz;
  v_receipt_version timestamptz;
  v_result jsonb;
begin
  v_actor := economics_v2.assert_group_writer_actor(p_granja_id);
  if p_operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_occurred_on is null or not isfinite(p_occurred_on) or p_occurred_on>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_period_id);
  end if;
  if p_amount is null or p_amount<=0
    or p_amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','amount',p_period_id);
  end if;
  if p_category is null or btrim(p_category)='' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','category',p_period_id);
  end if;
  -- Text is opaque: only numeric scale is canonicalized by the existing helper.
  v_hash := encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'contract_version','group-economics.forward.v3','operation_domain','group-expense-create.v1',
    'granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,
    'request',jsonb_build_object('action','expense_create','period_id',p_period_id,
      'occurred_on',p_occurred_on,'amount',p_amount,'category',p_category,'note',p_note)))::text,'UTF8')),'hex');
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
        'contract_version','operation_id','expense_id','period_id','updated_at','replayed']
      or (select count(*) from jsonb_object_keys(v_stored.result))<>6
      or v_stored.result->'contract_version' is distinct from to_jsonb('group-economics.forward.v3'::text)
      or v_stored.result->'operation_id' is distinct from to_jsonb(p_operation_id)
      or v_stored.result->'period_id' is distinct from to_jsonb(p_period_id)
      or v_stored.result->'replayed' is distinct from 'false'::jsonb
      or jsonb_typeof(v_stored.result->'expense_id') is distinct from 'string'
      or jsonb_typeof(v_stored.result->'updated_at') is distinct from 'string' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    if (v_stored.result->>'expense_id') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
      or (v_stored.result->>'updated_at') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]+)?(Z|[+-][0-9]{2}:[0-9]{2})$' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    -- Convert only inside this narrow block; malformed stored data is a typed invariant.
    begin
      v_expense_id := (v_stored.result->>'expense_id')::uuid;
      v_receipt_version := (v_stored.result->>'updated_at')::timestamptz;
    exception when data_exception then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end;
    if v_receipt_version is null or not isfinite(v_receipt_version) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    return v_stored.result||jsonb_build_object('replayed',true);
  end if;

  -- Fresh admission requires current history; replay above has no mutable target reads.
  if current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  select p.* into v_period from economics_v2.group_occupancy_periods p
  where p.id=p_period_id and p.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  v_group_id := v_period.group_id;
  -- There is one target Group, so its UUID-ordered lock set is a singleton.
  select g.* into v_group from public.grupos g
  where g.id=v_group_id and g.granja_id=p_granja_id order by g.id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_group_id);
  end if;
  select p.* into v_period from economics_v2.group_occupancy_periods p
  where p.id=p_period_id and p.granja_id=p_granja_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  if v_period.group_id is distinct from v_group_id then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if v_period.closed_on is not null or v_period.end_position is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  if v_group.tipo_animal_id is not null then
    perform t.id from public.tipo_animal t
    where t.id=v_group.tipo_animal_id and t.granja_id=p_granja_id for share;
    if not found then
      perform economics_v2.raise_group_writer_error('42501','forbidden','tipo_animal_id',v_group.tipo_animal_id);
    end if;
  end if;
  select c.* into v_purpose from public.cat_proposito_animal c
  where c.id=v_period.purpose_id and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')) for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_period.purpose_id);
  end if;
  if v_purpose.codigo_calculo is distinct from 'carne' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  if v_period.starts_on is null or not isfinite(v_period.starts_on) or v_period.starts_on>current_date then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  -- An explicit period is the discriminator; no unique-open-purpose or headcount gate.
  if p_occurred_on<v_period.starts_on
    or exists(select 1 from economics_v2.group_occupancy_events e
      where e.granja_id=p_granja_id and e.period_id=p_period_id and e.effective_on>p_occurred_on)
    or exists(select 1 from economics_v2.group_occupancy_periods p
      where p.granja_id=p_granja_id and p.group_id=v_group_id
        and p.purpose_id=v_period.purpose_id and p.starts_on>p_occurred_on) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_period_id);
  end if;

  v_expense_id := gen_random_uuid();
  v_version := clock_timestamp();
  insert into economics_v2.group_period_expenses(
    id,granja_id,period_id,occurred_on,amount,category,note,created_by,created_at,updated_at)
  values(v_expense_id,p_granja_id,p_period_id,p_occurred_on,p_amount,p_category,p_note,v_actor,v_version,v_version)
  returning * into v_expense;
  -- Check actual storage, including any typmod coercion or silent BEFORE-trigger refusal.
  if not found or v_expense.id is distinct from v_expense_id
    or v_expense.granja_id is distinct from p_granja_id or v_expense.period_id is distinct from p_period_id
    or v_expense.occurred_on is distinct from p_occurred_on or v_expense.amount is distinct from p_amount
    or v_expense.category is distinct from p_category or v_expense.note is distinct from p_note
    or v_expense.created_by is distinct from v_actor
    or v_expense.created_at is distinct from v_version or v_expense.updated_at is distinct from v_version
    or not isfinite(v_expense.created_at) or not isfinite(v_expense.updated_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',v_expense_id);
  end if;
  v_result := jsonb_build_object('contract_version','group-economics.forward.v3','operation_id',p_operation_id,
    'expense_id',v_expense.id,'period_id',v_expense.period_id,'updated_at',v_expense.updated_at,'replayed',false);
  -- Completion LAST. Errors propagate; expense and receipt share the caller's transaction.
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
  values(p_granja_id,p_operation_id,v_hash,v_result,null) returning * into v_stored;
  if not found or v_stored.granja_id is distinct from p_granja_id
    or v_stored.operation_id is distinct from p_operation_id or v_stored.payload_hash is distinct from v_hash
    or v_stored.result is distinct from v_result or v_stored.event_position is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  return v_result;
end;
$$;

create or replace function economics_v2.update_group_finance_expense_impl(
  p_granja_id uuid, p_operation_id uuid, p_expense_id uuid, p_period_id uuid,
  p_expected_updated_at timestamptz, p_occurred_on date,
  p_amount numeric, p_category text, p_note text
) returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare
  v_actor uuid;
  v_hash text;
  v_stored economics_v2.group_occupancy_operations%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_group public.grupos%rowtype;
  v_purpose public.cat_proposito_animal%rowtype;
  v_old economics_v2.group_period_expenses%rowtype;
  v_expense economics_v2.group_period_expenses%rowtype;
  v_group_id uuid;
  v_version timestamptz;
  v_receipt_version timestamptz;
  v_result jsonb;
begin
  v_actor := economics_v2.assert_group_writer_actor(p_granja_id);
  if p_operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if p_expense_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expense_id',null);
  end if;
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_expected_updated_at is null or not isfinite(p_expected_updated_at) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_updated_at',p_expense_id);
  end if;
  if p_occurred_on is null or not isfinite(p_occurred_on) or p_occurred_on>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_period_id);
  end if;
  if p_amount is null or p_amount<=0
    or p_amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','amount',p_expense_id);
  end if;
  if p_category is null or btrim(p_category)='' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','category',p_expense_id);
  end if;
  -- Text stays opaque; the expected instant uses UTC independent of session TimeZone.
  -- The existing canonicalizer normalizes numeric scale, never category/note text.
  v_hash := encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'contract_version','group-economics.forward.v3','operation_domain','group-expense-update.v1',
    'granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,
    'request',jsonb_build_object('action','expense_update','expense_id',p_expense_id,'period_id',p_period_id,
      'expected_updated_at',p_expected_updated_at at time zone 'UTC','occurred_on',p_occurred_on,
      'amount',p_amount,'category',p_category,'note',p_note)))::text,'UTF8')),'hex');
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
        'contract_version','operation_id','expense_id','period_id','updated_at','replayed']
      or (select count(*) from jsonb_object_keys(v_stored.result))<>6
      or v_stored.result->'contract_version' is distinct from to_jsonb('group-economics.forward.v3'::text)
      or v_stored.result->'operation_id' is distinct from to_jsonb(p_operation_id)
      or v_stored.result->'period_id' is distinct from to_jsonb(p_period_id)
      or v_stored.result->'replayed' is distinct from 'false'::jsonb
      or jsonb_typeof(v_stored.result->'expense_id') is distinct from 'string'
      or jsonb_typeof(v_stored.result->'updated_at') is distinct from 'string' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    if (v_stored.result->>'updated_at') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]+)?(Z|[+-][0-9]{2}:[0-9]{2})$' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    -- Only receipt conversion is caught; business/ledger failures must roll back.
    begin
      v_receipt_version := (v_stored.result->>'updated_at')::timestamptz;
    exception when data_exception then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end;
    if v_receipt_version is null or not isfinite(v_receipt_version) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    return v_stored.result||jsonb_build_object('replayed',true);
  end if;

  -- Fresh admission: farm advisory -> singleton Group -> period -> existing expense.
  if current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  select p.* into v_period from economics_v2.group_occupancy_periods p
  where p.id=p_period_id and p.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  v_group_id := v_period.group_id;
  select g.* into v_group from public.grupos g
  where g.id=v_group_id and g.granja_id=p_granja_id order by g.id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_group_id);
  end if;
  select p.* into v_period from economics_v2.group_occupancy_periods p
  where p.id=p_period_id and p.granja_id=p_granja_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  if v_period.group_id is distinct from v_group_id then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if v_period.closed_on is not null or v_period.end_position is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  if v_group.tipo_animal_id is not null then
    perform t.id from public.tipo_animal t
    where t.id=v_group.tipo_animal_id and t.granja_id=p_granja_id for share;
    if not found then
      perform economics_v2.raise_group_writer_error('42501','forbidden','tipo_animal_id',v_group.tipo_animal_id);
    end if;
  end if;
  select c.* into v_purpose from public.cat_proposito_animal c
  where c.id=v_period.purpose_id and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')) for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_period.purpose_id);
  end if;
  if v_purpose.codigo_calculo is distinct from 'carne' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  select e.* into v_old from economics_v2.group_period_expenses e
  where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','expense_id',p_expense_id);
  end if;
  if v_old.updated_at is null or not isfinite(v_old.updated_at)
    or v_old.created_at is null or not isfinite(v_old.created_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  if v_old.updated_at is distinct from p_expected_updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','expected_updated_at',p_expense_id);
  end if;
  if v_period.starts_on is null or not isfinite(v_period.starts_on) or v_period.starts_on>current_date then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  -- Explicit period identity, not headcount or unique-open-purpose admission.
  if p_occurred_on<v_period.starts_on
    or exists(select 1 from economics_v2.group_occupancy_events e
      where e.granja_id=p_granja_id and e.period_id=p_period_id and e.effective_on>p_occurred_on)
    or exists(select 1 from economics_v2.group_occupancy_periods p
      where p.granja_id=p_granja_id and p.group_id=v_group_id
        and p.purpose_id=v_period.purpose_id and p.starts_on>p_occurred_on) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',p_period_id);
  end if;

  -- No sleep: every accepted edit advances its server-owned token, even within one tick.
  begin
    v_version := greatest(clock_timestamp(),v_old.updated_at+interval '1 microsecond');
  exception when datetime_field_overflow then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end;
  if v_version is null or not isfinite(v_version) or v_version<=v_old.updated_at then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  update economics_v2.group_period_expenses e
  set occurred_on=p_occurred_on,amount=p_amount,category=p_category,note=p_note,updated_at=v_version
  where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id
    and e.updated_at=p_expected_updated_at
  returning e.* into v_expense;
  -- Validate actual storage, including BEFORE-trigger refusal or field rewriting.
  if not found or v_expense.id is distinct from v_old.id
    or v_expense.granja_id is distinct from v_old.granja_id or v_expense.period_id is distinct from v_old.period_id
    or v_expense.created_by is distinct from v_old.created_by or v_expense.created_at is distinct from v_old.created_at
    or v_expense.occurred_on is distinct from p_occurred_on or v_expense.amount is distinct from p_amount
    or v_expense.category is distinct from p_category or v_expense.note is distinct from p_note
    or v_expense.updated_at is distinct from v_version or not isfinite(v_expense.updated_at)
    or v_expense.updated_at<=v_old.updated_at then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  v_result := jsonb_build_object('contract_version','group-economics.forward.v3','operation_id',p_operation_id,
    'expense_id',v_expense.id,'period_id',v_expense.period_id,'updated_at',v_expense.updated_at,'replayed',false);
  -- Completion LAST. A late ledger fault rolls back both the real edit and receipt.
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
  values(p_granja_id,p_operation_id,v_hash,v_result,null) returning * into v_stored;
  if not found or v_stored.granja_id is distinct from p_granja_id
    or v_stored.operation_id is distinct from p_operation_id or v_stored.payload_hash is distinct from v_hash
    or v_stored.result is distinct from v_result or v_stored.event_position is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  return v_result;
end;
$$;

create or replace function economics_v2.delete_group_finance_expense_impl(
  p_granja_id uuid, p_operation_id uuid, p_expense_id uuid, p_period_id uuid,
  p_expected_updated_at timestamptz
) returns jsonb language plpgsql volatile security definer set search_path='' as $$
declare
  v_actor uuid;
  v_hash text;
  v_stored economics_v2.group_occupancy_operations%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_group public.grupos%rowtype;
  v_purpose public.cat_proposito_animal%rowtype;
  v_old economics_v2.group_period_expenses%rowtype;
  v_deleted economics_v2.group_period_expenses%rowtype;
  v_group_id uuid;
  v_result jsonb;
begin
  v_actor := economics_v2.assert_group_writer_actor(p_granja_id);
  if p_operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if p_expense_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expense_id',null);
  end if;
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_expected_updated_at is null or not isfinite(p_expected_updated_at) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_updated_at',p_expense_id);
  end if;
  -- Match UPDATE's UTC instant convention; the shared canonicalizer stays unchanged.
  v_hash := encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'contract_version','group-economics.forward.v3','operation_domain','group-expense-delete.v1',
    'granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,
    'request',jsonb_build_object('action','expense_delete','expense_id',p_expense_id,'period_id',p_period_id,
      'expected_updated_at',p_expected_updated_at at time zone 'UTC')))::text,'UTF8')),'hex');
  v_result := jsonb_build_object('contract_version','group-economics.forward.v3','operation_id',p_operation_id,
    'expense_id',p_expense_id,'period_id',p_period_id,'deleted',true,'replayed',false);
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select o.* into v_stored from economics_v2.group_occupancy_operations o
  where o.granja_id=p_granja_id and o.operation_id=p_operation_id for update;
  if found then
    if v_stored.payload_hash is distinct from v_hash then
      perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation_id);
    end if;
    -- Whole-object equality requires exactly six keys, their types, and original IDs.
    if v_stored.event_position is not null or v_stored.result is distinct from v_result then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    return v_stored.result||jsonb_build_object('replayed',true);
  end if;

  -- Fresh admission: farm advisory -> singleton Group -> period -> existing expense.
  if current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  select op.* into v_period from economics_v2.group_occupancy_periods op
  where op.id=p_period_id and op.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  v_group_id := v_period.group_id;
  select g.* into v_group from public.grupos g
  where g.id=v_group_id and g.granja_id=p_granja_id order by g.id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_group_id);
  end if;
  select op.* into v_period from economics_v2.group_occupancy_periods op
  where op.id=p_period_id and op.granja_id=p_granja_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  if v_period.group_id is distinct from v_group_id then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if v_period.closed_on is not null or v_period.end_position is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  if v_group.tipo_animal_id is not null then
    perform t.id from public.tipo_animal t
    where t.id=v_group.tipo_animal_id and t.granja_id=p_granja_id for share;
    if not found then
      perform economics_v2.raise_group_writer_error('42501','forbidden','tipo_animal_id',v_group.tipo_animal_id);
    end if;
  end if;
  select c.* into v_purpose from public.cat_proposito_animal c
  where c.id=v_period.purpose_id and (c.granja_id=p_granja_id or (c.granja_id is null and c.codigo_calculo='carne')) for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_period.purpose_id);
  end if;
  if v_purpose.codigo_calculo is distinct from 'carne' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  select e.* into v_old from economics_v2.group_period_expenses e
  where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','expense_id',p_expense_id);
  end if;
  if v_old.updated_at is null or not isfinite(v_old.updated_at)
    or v_old.created_at is null or not isfinite(v_old.created_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  if v_old.updated_at is distinct from p_expected_updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','expected_updated_at',p_expense_id);
  end if;
  if v_period.starts_on is null or not isfinite(v_period.starts_on) or v_period.starts_on>current_date then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;

  -- There is no delete date or new backdating rule: the explicit target must be OPEN.
  delete from economics_v2.group_period_expenses e
  where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id
    and e.updated_at=p_expected_updated_at
  returning e.* into v_deleted;
  -- Check the entire deleted original, including silent BEFORE-trigger suppression.
  if not found or v_deleted is distinct from v_old then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  -- AFTER triggers must not leave a replacement row with the same expense identity.
  if exists(select 1 from economics_v2.group_period_expenses e where e.id=p_expense_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  -- Completion LAST. No exception handler: a late fault restores deletion and receipt.
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
  values(p_granja_id,p_operation_id,v_hash,v_result,null) returning * into v_stored;
  if not found or v_stored.granja_id is distinct from p_granja_id
    or v_stored.operation_id is distinct from p_operation_id or v_stored.payload_hash is distinct from v_hash
    or v_stored.result is distinct from v_result or v_stored.event_position is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  return v_result;
end;
$$;

create or replace function economics_v2.list_group_economics_impl(
  p_granja_id uuid, p_page_size integer, p_cursor_starts_on date,
  p_cursor_period_id uuid, p_cursor_read_position bigint
) returns jsonb language plpgsql security definer stable set search_path = '' as $$
declare
  v_current_position bigint;
  v_read_position bigint;
  v_cursor_count integer := num_nonnulls(p_cursor_starts_on,p_cursor_period_id,p_cursor_read_position);
  v_code text;
  v_state text := '22023';
  v_field text;
  v_items jsonb := '[]';
  v_item jsonb;
  v_snapshot economics_v2.group_meat_snapshots%rowtype;
  v_period record;
  v_has_more boolean := false;
begin
  if auth.uid() is null or not exists (
    select 1 from public.miembros_granja m
    join economics_v2.feature_flags f on f.granja_id=m.granja_id and f.economics_v2_enabled
    where m.granja_id=p_granja_id and m.user_id=auth.uid() and m.rol::text in ('owner','editor','viewer')
  ) then
    v_code := 'forbidden';
    v_state := '42501';
    v_field := 'granja_id';
  end if;
  if auth.uid() is not null and p_granja_id is null then
    v_code := 'invalid_request';
    v_state := '22023';
    v_field := 'granja_id';
  end if;
  if v_code is null and (p_page_size is null or p_page_size not between 1 and 50) then
    v_code := 'invalid_request';
    v_field := 'page_size';
  end if;
  if v_code is not null then
    raise exception using errcode=v_state, message='Invalid Group economics read',
      detail=jsonb_build_object('contract_version','group-economics.forward.v3',
        'code',v_code,'field',v_field,'entity_id',null)::text;
  end if;
  select coalesce(max(event_position),0) into v_current_position
  from economics_v2.group_occupancy_events where granja_id=p_granja_id;
  v_read_position := coalesce(p_cursor_read_position,v_current_position);
  if v_cursor_count not in (0,3) or (v_cursor_count=3 and (
    p_cursor_read_position<=0 or p_cursor_read_position>v_current_position
    or p_cursor_starts_on>current_date or not exists (
      select 1 from economics_v2.group_occupancy_periods p
      join public.cat_proposito_animal purpose on purpose.id=p.purpose_id and (purpose.granja_id=p.granja_id or (purpose.granja_id is null and purpose.codigo_calculo='carne'))
      where p.id=p_cursor_period_id and p.granja_id=p_granja_id
        and p.starts_on=p_cursor_starts_on and purpose.codigo_calculo='carne'
        and p.start_position<=p_cursor_read_position
    )
  )) then
    raise exception using errcode='22023', message='Invalid Group economics cursor',
      detail=jsonb_build_object('contract_version','group-economics.forward.v3',
        'code','invalid_cursor','field','cursor','entity_id',p_cursor_period_id)::text;
  end if;

  for v_period in
    select p.*,g.nombre as group_name,purpose.codigo_calculo as purpose_code
    from economics_v2.group_occupancy_periods p
    join public.grupos g on g.id=p.group_id and g.granja_id=p.granja_id
    join public.cat_proposito_animal purpose on purpose.id=p.purpose_id and (purpose.granja_id=p.granja_id or (purpose.granja_id is null and purpose.codigo_calculo='carne'))
    where p.granja_id=p_granja_id and purpose.codigo_calculo='carne'
      and p.start_position<=v_read_position
      and (v_cursor_count=0 or (p.starts_on,p.id)<(p_cursor_starts_on,p_cursor_period_id))
    order by p.starts_on desc,p.id desc limit p_page_size+1
  loop
    if jsonb_array_length(v_items)=p_page_size then
      v_has_more := true;
      exit;
    end if;
    v_item := jsonb_build_object(
      'stable_key','group-period:' || v_period.id,'period_id',v_period.id,
      'granja_id',v_period.granja_id,'group_id',v_period.group_id,'purpose_id',v_period.purpose_id,
      'starts_on',v_period.starts_on,'closed_on',v_period.closed_on,
      'start_position',v_period.start_position,'end_position',v_period.end_position);
    if v_period.end_position is null then
      v_item := v_item || jsonb_build_object('status','open','group_name',v_period.group_name,
        'purpose_code',v_period.purpose_code,'metrics_source','live',
        'metrics_version','group-economics.forward.v3','snapshot_id',null,
        'metrics',economics_v2.calculate_group_period_live_metrics(p_granja_id,v_period.id));
    else
      select * into v_snapshot from economics_v2.group_meat_snapshots
      where period_id=v_period.id and granja_id=p_granja_id;
      if not found then
        raise exception using errcode='23514', message='Closed Group snapshot is missing',
          detail=jsonb_build_object('contract_version','group-economics.forward.v3',
            'code','missing_closed_snapshot','field','period_id','entity_id',v_period.id)::text;
      end if;
      if v_snapshot.snapshot_version<>'group-meat-snapshot.forward.v3'
        or jsonb_typeof(v_snapshot.payload->'group_name') is distinct from 'string'
        or v_snapshot.payload->>'purpose_code' is distinct from 'carne'
        or jsonb_typeof(v_snapshot.payload->'metrics') is distinct from 'object' then
        raise exception using errcode='23514', message='Closed Group snapshot is invalid',
          detail=jsonb_build_object('contract_version','group-economics.forward.v3',
            'code','invariant_violation','field','snapshot_id','entity_id',v_snapshot.id)::text;
      end if;
      if (select array_agg(k order by k) from jsonb_object_keys(v_snapshot.payload->'metrics') k)
        is distinct from array['acquisition_cost','active_animal_count','animal_count','animal_sale_revenue',
          'balance_per_animal','break_even_kg','direct_expense_total','exited_animal_count','feed_cost',
          'feed_kg_total','feed_source_count','profit','realized_price_per_kg','sale_count','saleable_kg',
          'sold_animal_count','total_cost'] then
        raise exception using errcode='23514', message='Closed Group metrics are incomplete',
          detail=jsonb_build_object('contract_version','group-economics.forward.v3',
            'code','invariant_violation','field','snapshot_id','entity_id',v_snapshot.id)::text;
      end if;
      v_item := v_item || jsonb_build_object('status','closed',
        'group_name',v_snapshot.payload->'group_name','purpose_code',v_snapshot.payload->'purpose_code',
        'metrics_source','snapshot','metrics_version',v_snapshot.snapshot_version,
        'snapshot_id',v_snapshot.id,'metrics',v_snapshot.payload->'metrics');
    end if;
    v_items := v_items || jsonb_build_array(v_item);
  end loop;
  return jsonb_build_object('contract_version','group-economics.forward.v3',
    'item_version','group-economics-item.forward.v3','cursor_version','period-start-id-position.v1',
    'read_position',v_read_position,'items',v_items,'has_more',v_has_more,
    'next_cursor',case when v_has_more then jsonb_build_object(
      'starts_on',v_item->'starts_on','period_id',v_item->'period_id','read_position',v_read_position) end);
end;
$$;

create or replace function economics_v2.assert_legacy_feed_create_allowed(
  p_granja_id uuid,
  p_grupo_id uuid
)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $guard$
begin
  -- Independently authorize direct SQL callers before reading private history.
  if (select auth.uid()) is null then
    raise exception using errcode = '42501', message = 'An authenticated session is required.';
  end if;
  if not coalesce(public.fn_es_miembro_granja(p_granja_id), false)
     or not coalesce(public.fn_puede_editar_granja(p_granja_id), false) then
    raise exception using errcode = '42501', message = 'Farm editing permission is required.';
  end if;
  if p_grupo_id is null then
    return;
  end if;

  -- The immediate Group foreign keys block new or reassigned period references.
  -- Scope locks to this Group, not the entire farm or unrelated Groups.
  perform g.id
  from public.grupos as g
  where g.id = p_grupo_id and g.granja_id = p_granja_id
  for update;
  if not found then
    raise exception using errcode = '42501', message = 'Group access is not authorized.';
  end if;

  -- Match the existing header admission requirement: fresh statement snapshots.
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    raise exception using errcode = '40001',
      message = 'Feed header writes require a Read Committed transaction';
  end if;

  -- Lock closed periods too: an existing row must not reopen after the check.
  perform p.id
  from economics_v2.group_occupancy_periods as p
  where p.granja_id = p_granja_id and p.group_id = p_grupo_id
  order by p.id
  for share;

  -- Stabilize purpose classification, including currently non-meat purposes.
  perform c.id
  from public.cat_proposito_animal as c
  where exists (
    select 1 from economics_v2.group_occupancy_periods as p
    where p.granja_id = p_granja_id and p.group_id = p_grupo_id
      and p.purpose_id = c.id
  )
  order by c.id
  for share;

  -- Join the existing metadata/header fence without creating or updating it.
  -- Row locks above cover first use when the Group fence does not yet exist.
  perform f.entity_id
  from group_feed_integrity.fences as f
  where f.scope = 'group' and f.entity_id = p_grupo_id
  for update;

  -- Any owned open meat period blocks bypass, even with ambiguous cardinality.
  -- No feature flag gate: disabling rollout must not erase forward history.
  -- Locks last until transaction end. Metadata lock-order conflicts may abort;
  -- concurrency is not proven by the sequential fixture and requires follow-up.
  if exists (
    select 1
    from economics_v2.group_occupancy_periods as p
    join public.cat_proposito_animal as c
      on c.id = p.purpose_id and (c.granja_id = p.granja_id
        or (c.granja_id is null and c.codigo_calculo = 'carne'))
    where p.granja_id = p_granja_id and p.group_id = p_grupo_id
      and p.closed_on is null and p.end_position is null
      and c.codigo_calculo = 'carne'
  ) then
    raise exception using
      errcode = '23514',
      message = 'Legacy feed creation requires the forward Group period path.',
      detail = pg_catalog.jsonb_build_object(
        'contract_version', 'group-economics.forward.v3',
        'code', 'forward_group_period_required',
        'field', 'group_id',
        'entity_id', p_grupo_id
      )::text;
  end if;
end;
$guard$;

create or replace function economics_v2.assert_legacy_feed_update_allowed(
  p_granja_id uuid,
  p_mixture_id uuid,
  p_destination_group_id uuid
)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $guard$
declare
  v_source_group_id uuid;
  v_groups uuid[];
begin
  -- Direct callers must pass authorization before any private history inspection.
  if (select auth.uid()) is null then
    raise exception using errcode = '42501', message = 'An authenticated session is required.';
  end if;
  if not coalesce(public.fn_es_miembro_granja(p_granja_id), false)
     or not coalesce(public.fn_puede_editar_granja(p_granja_id), false) then
    raise exception using errcode = '42501', message = 'Farm editing permission is required.';
  end if;

  -- Re-read the actual source Group under the same header lock held by the RPC.
  -- The immediate allocation/source FK also needs KEY SHARE on this header.
  select m.grupo_id into v_source_group_id
  from public.mezcla as m
  where m.id = p_mixture_id and m.granja_id = p_granja_id
  for update;
  if not found then
    raise exception using errcode = '42501', message = 'Mixture access is not authorized.';
  end if;
  v_groups := array[v_source_group_id, p_destination_group_id];

  -- Immediate period/Group FKs stabilize new or reassigned references.
  perform g.id
  from public.grupos as g
  where g.id = any(v_groups) and g.granja_id = p_granja_id
  order by g.id
  for update;
  if not exists (
    select 1 from public.grupos as g
    where g.id = p_destination_group_id and g.granja_id = p_granja_id
  ) or (v_source_group_id is not null and not exists (
    select 1 from public.grupos as g
    where g.id = v_source_group_id and g.granja_id = p_granja_id
  )) then
    raise exception using errcode = '42501', message = 'Group access is not authorized.';
  end if;

  -- VOLATILE queries need fresh statement snapshots, as in header admission.
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    raise exception using errcode = '40001',
      message = 'Feed header writes require a Read Committed transaction';
  end if;

  -- Include closed periods: do not allow an existing row to reopen after checking.
  perform p.id
  from economics_v2.group_occupancy_periods as p
  where p.granja_id = p_granja_id and p.group_id = any(v_groups)
  order by p.id
  for share;

  -- Stabilize every referenced purpose, including currently non-meat classification.
  perform c.id
  from public.cat_proposito_animal as c
  where exists (
    select 1 from economics_v2.group_occupancy_periods as p
    where p.granja_id = p_granja_id and p.group_id = any(v_groups)
      and p.purpose_id = c.id
  )
  order by c.id
  for share;

  -- Join existing Group fences without INSERT/UPDATE, including first-use absence.
  -- Header/Group/period/purpose locks above do not depend on a fence being present.
  perform f.entity_id
  from group_feed_integrity.fences as f
  where f.scope = 'group' and f.entity_id = any(v_groups)
  order by f.entity_id
  for update;

  -- Allocation protection is independent of period closure or current purpose code.
  -- Any owned open meat period blocks either Group; no flag or singleton gate.
  if exists (
    select 1 from economics_v2.group_period_feed_allocations as a
    where a.granja_id = p_granja_id and a.mixture_id = p_mixture_id
  ) or exists (
    select 1
    from economics_v2.group_occupancy_periods as p
    join public.cat_proposito_animal as c
      on c.id = p.purpose_id and (c.granja_id = p.granja_id
        or (c.granja_id is null and c.codigo_calculo = 'carne'))
    where p.granja_id = p_granja_id and p.group_id = any(v_groups)
      and p.closed_on is null and p.end_position is null
      and c.codigo_calculo = 'carne'
  ) then
    raise exception using
      errcode = '23514',
      message = 'Legacy feed update requires the forward Group period path.',
      detail = pg_catalog.jsonb_build_object(
        'contract_version', 'group-economics.forward.v3',
        'code', 'forward_group_period_required',
        'field', 'mixture_id',
        'entity_id', p_mixture_id
      )::text;
  end if;
  -- Locks last until transaction end. Metadata/header lock-order conflicts may abort;
  -- this is not concurrency proof, and no producer or fence writer is invoked here.
end;
$guard$;

create or replace function economics_v2.assert_legacy_feed_delete_allowed(
  p_granja_id uuid,
  p_mixture_id uuid
)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $guard$
declare
  v_source_group_id uuid;
begin
  -- Independently authorize direct callers before inspecting private history.
  if (select auth.uid()) is null then
    raise exception using errcode = '42501', message = 'An authenticated session is required.';
  end if;
  if not coalesce(public.fn_es_miembro_granja(p_granja_id), false)
     or not coalesce(public.fn_puede_editar_granja(p_granja_id), false) then
    raise exception using errcode = '42501', message = 'Farm editing permission is required.';
  end if;

  -- Reentrant with the RPC header lock. Immediate allocation/source FK checks
  -- require KEY SHARE on this source, conflicting with FOR UPDATE.
  select m.grupo_id into v_source_group_id
  from public.mezcla as m
  where m.id = p_mixture_id and m.granja_id = p_granja_id
  for update;
  if not found then
    raise exception using errcode = '42501', message = 'Mixture access is not authorized.';
  end if;

  -- Preserve ordinary older NULL-Group sources, but never skip allocation checks.
  -- A non-NULL Group must belong to the authorized farm before private reads.
  if v_source_group_id is not null then
    perform g.id
    from public.grupos as g
    where g.id = v_source_group_id and g.granja_id = p_granja_id
    for update;
    if not found then
      raise exception using errcode = '42501', message = 'Group access is not authorized.';
    end if;
  end if;

  -- Fresh VOLATILE statement snapshots match the existing header boundary.
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    raise exception using errcode = '40001',
      message = 'Feed header writes require a Read Committed transaction';
  end if;

  -- The immediate period/Group FK stabilizes new references. Lock closed rows
  -- too, so an existing period cannot reopen after classification is checked.
  perform p.id
  from economics_v2.group_occupancy_periods as p
  where p.granja_id = p_granja_id and p.group_id = v_source_group_id
  order by p.id
  for share;

  -- Stabilize every referenced purpose, including currently non-meat purposes.
  perform c.id
  from public.cat_proposito_animal as c
  where exists (
    select 1 from economics_v2.group_occupancy_periods as p
    where p.granja_id = p_granja_id and p.group_id = v_source_group_id
      and p.purpose_id = c.id
  )
  order by c.id
  for share;

  -- Join existing Group fences without writing or creating a missing fence.
  -- Source/Group/period/purpose locks do not depend on fence existence.
  perform f.entity_id
  from group_feed_integrity.fences as f
  where f.scope = 'group' and f.entity_id = v_source_group_id
  for update;

  -- ANY source allocation blocks deletion regardless of closure, purpose or flag.
  -- Source ownership was checked above; do not hide inconsistent allocation farms.
  -- ANY owned open meat period blocks an unallocated source, without a singleton gate.
  if exists (
    select 1 from economics_v2.group_period_feed_allocations as a
    where a.mixture_id = p_mixture_id
  ) or exists (
    select 1
    from economics_v2.group_occupancy_periods as p
    join public.cat_proposito_animal as c
      on c.id = p.purpose_id and (c.granja_id = p.granja_id
        or (c.granja_id is null and c.codigo_calculo = 'carne'))
    where p.granja_id = p_granja_id and p.group_id = v_source_group_id
      and p.closed_on is null and p.end_position is null
      and c.codigo_calculo = 'carne'
  ) then
    raise exception using
      errcode = '23514',
      message = 'Legacy feed deletion requires the forward Group period path.',
      detail = pg_catalog.jsonb_build_object(
        'contract_version', 'group-economics.forward.v3',
        'code', 'forward_group_period_required',
        'field', 'mixture_id',
        'entity_id', p_mixture_id
      )::text;
  end if;
  -- Locks last until transaction end. Other lock orders may deadlock and abort;
  -- concurrency is not proven here. No private producer or fence writer is called.
end;
$guard$;

create or replace function economics_v2.assert_direct_feed_header_allowed(
  p_operation text, p_old public.mezcla, p_new public.mezcla
)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $guard$
declare
  v_header public.mezcla%rowtype;
  v_source public.mezcla%rowtype;
  v_index integer;
  v_entity uuid;
  v_ids uuid[];
  v_groups uuid[];
  v_may_close_siblings boolean := false;
begin
  -- VOLATILE history reads require fresh statement snapshots, as at the boundary.
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    raise exception using errcode = '40001',
      message = 'Feed header writes require a Read Committed transaction';
  end if;
  -- Composite arguments enforce column types; reject invalid operation/row shapes.
  if p_operation is null or p_operation not in ('INSERT', 'UPDATE', 'DELETE')
    or (p_operation = 'INSERT' and p_old is distinct from null::public.mezcla)
    or (p_operation = 'DELETE' and p_new is distinct from null::public.mezcla)
    or (p_operation <> 'DELETE' and (p_new.id is null or p_new.granja_id is null))
    or (p_operation <> 'INSERT' and (p_old.id is null or p_old.granja_id is null)) then
    raise exception using errcode = '22023', message = 'Invalid direct header guard request';
  end if;
  if (select auth.uid()) is null then
    raise exception using errcode = '42501', message = 'An authenticated session is required';
  end if;

  -- NEW authorization comes first, including a changed farm or destination Group.
  -- Never trust a caller-supplied OLD/NEW farm as proof of source UUID ownership.
  for v_index in 1..2 loop
    if v_index = 1 then
      v_header := p_new;
    else
      v_header := p_old;
    end if;
    if v_header.id is null then
      continue;
    end if;
    if not coalesce(public.fn_es_miembro_granja(v_header.granja_id), false)
      or not coalesce(public.fn_puede_editar_granja(v_header.granja_id), false) then
      raise exception using errcode = '42501', message = 'Farm editing permission is required',
        detail = pg_catalog.jsonb_build_object(
          'contract_version', 'group-economics.forward.v3', 'code', 'forbidden',
          'field', 'granja_id', 'entity_id', v_header.granja_id)::text;
    end if;
    if v_header.grupo_id is not null and not exists (
      select 1 from public.grupos as g
      where g.id = v_header.grupo_id and g.granja_id = v_header.granja_id
    ) then
      raise exception using errcode = '42501', message = 'Group access is not authorized',
        detail = pg_catalog.jsonb_build_object(
          'contract_version', 'group-economics.forward.v3', 'code', 'forbidden',
          'field', 'group_id', 'entity_id', v_header.grupo_id)::text;
    end if;
  end loop;

  v_ids := array[p_old.id, p_new.id];
  v_groups := array[p_old.grupo_id, p_new.grupo_id];
  -- Reentrant with the incoming UPDATE/DELETE row lock. Immediate allocation FK
  -- KEY SHARE conflicts with FOR UPDATE, including NEW UUID collisions.
  for v_source in
    select m.* from public.mezcla as m
    where m.id = any(v_ids) order by m.id for update
  loop
    if p_operation <> 'INSERT' and v_source.id = p_old.id then
      if v_source.granja_id is distinct from p_old.granja_id
        or v_source.grupo_id is distinct from p_old.grupo_id then
        raise exception using errcode = '42501', message = 'Source identity is not authorized',
          detail = pg_catalog.jsonb_build_object(
            'contract_version', 'group-economics.forward.v3', 'code', 'forbidden',
            'field', 'mixture_id', 'entity_id', p_old.id)::text;
      end if;
    end if;
    if p_operation <> 'DELETE' and v_source.id = p_new.id then
      -- A destination UUID already owned by another farm is not a history oracle.
      if v_source.granja_id is distinct from p_new.granja_id then
        raise exception using errcode = '42501', message = 'Destination UUID is not authorized',
          detail = pg_catalog.jsonb_build_object(
            'contract_version', 'group-economics.forward.v3', 'code', 'forbidden',
            'field', 'mixture_id', 'entity_id', p_new.id)::text;
      end if;
    end if;
    if v_source.grupo_id is not null then
      if not exists (
        select 1 from public.grupos as g
        where g.id = v_source.grupo_id and g.granja_id = v_source.granja_id
      ) then
        raise exception using errcode = '42501', message = 'Source Group is not authorized',
          detail = pg_catalog.jsonb_build_object(
            'contract_version', 'group-economics.forward.v3', 'code', 'forbidden',
            'field', 'group_id', 'entity_id', v_source.grupo_id)::text;
      end if;
      v_groups := pg_catalog.array_append(v_groups, v_source.grupo_id);
    end if;
  end loop;
  if p_operation <> 'INSERT' and not exists (
    select 1 from public.mezcla as m
    where m.id = p_old.id and m.granja_id = p_old.granja_id
      and m.grupo_id is not distinct from p_old.grupo_id
  ) then
    raise exception using errcode = '42501', message = 'Source identity is not authorized',
      detail = pg_catalog.jsonb_build_object(
        'contract_version', 'group-economics.forward.v3', 'code', 'forbidden',
        'field', 'mixture_id', 'entity_id', p_old.id)::text;
  end if;

  -- Group FOR UPDATE also covers first-use absence of a fence or NEW header row.
  -- Immediate period references and qualified allocation creation lock this parent.
  perform g.id from public.grupos as g
  where g.id = any(v_groups) order by g.id for update;
  -- Recheck supplied Group ownership after a possible wait, before private history.
  for v_index in 1..2 loop
    if v_index = 1 then
      v_header := p_new;
    else
      v_header := p_old;
    end if;
    if v_header.grupo_id is not null and not exists (
      select 1 from public.grupos as g
      where g.id = v_header.grupo_id and g.granja_id = v_header.granja_id
    ) then
      raise exception using errcode = '42501', message = 'Group access is not authorized',
        detail = pg_catalog.jsonb_build_object(
          'contract_version', 'group-economics.forward.v3', 'code', 'forbidden',
          'field', 'group_id', 'entity_id', v_header.grupo_id)::text;
    end if;
  end loop;
  -- Actual collision-source Groups must also remain owned after parent lock waits.
  if exists (
    select 1 from public.mezcla as m
    where m.id = any(v_ids) and m.grupo_id is not null and not exists (
      select 1 from public.grupos as g
      where g.id = m.grupo_id and g.granja_id = m.granja_id
    )
  ) then
    raise exception using errcode = '42501', message = 'Source Group ownership changed';
  end if;

  -- Closed periods and non-meat purposes are locked too, preventing reopening or
  -- classification changes after inspection. Never INSERT/UPDATE a missing fence.
  perform p.id from economics_v2.group_occupancy_periods as p
  where p.group_id = any(v_groups) order by p.id for share;
  perform c.id from public.cat_proposito_animal as c
  where exists (
    select 1 from economics_v2.group_occupancy_periods as p
    where p.group_id = any(v_groups) and p.purpose_id = c.id
  ) order by c.id for share;
  perform f.entity_id from group_feed_integrity.fences as f
  where f.scope = 'group' and f.entity_id = any(v_groups)
  order by f.entity_id for update;

  if p_operation = 'INSERT' then
    v_entity := p_new.id;
    v_may_close_siblings := p_new.fecha_termino is null;
  elsif p_operation = 'UPDATE' then
    v_entity := p_old.id;
    -- Match all retained fallback business changes, not just movement/reopening.
    v_may_close_siblings := p_new.fecha_termino is null and (
      p_new.grupo_id is distinct from p_old.grupo_id
      or p_new.granja_id is distinct from p_old.granja_id
      or p_new.fecha_inicio is distinct from p_old.fecha_inicio
      or p_new.fecha_termino is distinct from p_old.fecha_termino
    );
  else
    v_entity := p_old.id;
  end if;
  if v_may_close_siblings then
    -- Do not silently omit corrupt foreign-farm siblings under an owned Group.
    -- Stabilize source classification/capture before the definer can auto-close.
    perform m.id from public.mezcla as m
    where m.grupo_id = p_new.grupo_id and m.fecha_termino is null
      and m.id <> p_new.id order by m.id for update;
  end if;

  -- Source ownership precedes ANY UUID allocation read: no allocation farm filter,
  -- marker exemption, feature flag gate, closure test or singleton meat shortcut.
  if exists (
    select 1 from economics_v2.group_period_feed_allocations as a
    where a.mixture_id = any(v_ids)
  ) or exists (
    select 1 from economics_v2.group_occupancy_periods as p
    join public.grupos as g on g.id = p.group_id and g.granja_id = p.granja_id
    join public.cat_proposito_animal as c
      on c.id = p.purpose_id and (c.granja_id = p.granja_id
        or (c.granja_id is null and c.codigo_calculo = 'carne'))
    where p.group_id = any(array[p_old.grupo_id, p_new.grupo_id])
      and p.closed_on is null and p.end_position is null and c.codigo_calculo = 'carne'
  ) or (v_may_close_siblings and exists (
    select 1 from public.mezcla as m
    join economics_v2.group_period_feed_allocations as a on a.mixture_id = m.id
    where m.grupo_id = p_new.grupo_id and m.fecha_termino is null and m.id <> p_new.id
  )) then
    raise exception using errcode = '23514',
      message = 'Direct feed header writes require the forward Group period path',
      detail = pg_catalog.jsonb_build_object(
        'contract_version', 'group-economics.forward.v3',
        'code', 'forward_group_period_required',
        'field', 'mixture_id', 'entity_id', v_entity)::text;
  end if;
  -- Locks last to transaction end. Incoming row/metadata lock orders may deadlock
  -- and abort, not bypass admission. Concurrency and stronger isolation are unproven.
end;
$guard$;

create or replace function economics_v2.assert_direct_feed_component_allowed(
  p_operation text, p_old public.mezcla_comida, p_new public.mezcla_comida
)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $guard$
declare
  v_component public.mezcla_comida;
  v_actual public.mezcla_comida;
  v_farm uuid;
  v_foods uuid[];
  v_parents uuid[];
  v_fresh_parents uuid[];
  v_groups uuid[];
  v_entity uuid;
  v_phase integer;
  v_index integer;
begin
  -- Lock waits do not refresh Repeatable Read snapshots. Fail before admission.
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    raise exception using errcode = '40001',
      message = 'Feed component writes require a Read Committed transaction';
  end if;
  if p_operation is null or p_operation not in ('INSERT', 'UPDATE', 'DELETE')
    or (p_operation = 'INSERT' and p_old is distinct from null::public.mezcla_comida)
    or (p_operation = 'DELETE' and p_new is distinct from null::public.mezcla_comida)
    or (p_operation <> 'INSERT' and (p_old.id is null or p_old.granja_id is null
      or p_old.mezcla_id is null or p_old.comida_id is null))
    or (p_operation <> 'DELETE' and (p_new.id is null or p_new.granja_id is null
      or p_new.mezcla_id is null or p_new.comida_id is null)) then
    raise exception using errcode = '22023', message = 'Invalid direct component guard request';
  end if;
  if (select auth.uid()) is null then
    raise exception using errcode = '42501', message = 'An authenticated session is required';
  end if;
  v_farm := coalesce(p_old.granja_id, p_new.granja_id);
  if p_operation = 'UPDATE' and p_new.granja_id is distinct from p_old.granja_id then
    raise exception using errcode = '42501', message = 'Component farm reassignment is not authorized';
  end if;
  if not coalesce(public.fn_es_miembro_granja(v_farm), false)
    or not coalesce(public.fn_puede_editar_granja(v_farm), false) then
    raise exception using errcode = '42501', message = 'Farm editing permission is required';
  end if;

  -- Reentrant incoming row lock and actual NEW UUID collision, never composite proof.
  for v_actual in
    select mc.* from public.mezcla_comida as mc
    where mc.id = any(array[p_old.id, p_new.id]) order by mc.id for update
  loop
    if v_actual.granja_id is distinct from v_farm then
      raise exception using errcode = '42501', message = 'Component identity is not authorized';
    end if;
  end loop;
  v_foods := array[p_old.comida_id, p_new.comida_id];

  -- Two bounded passes: authorize/discover, lock, then reread actual ownership/graph.
  -- Public reference lookups precede private allocation/period history on every path.
  for v_phase in 1..2 loop
    if not coalesce(public.fn_es_miembro_granja(v_farm), false)
      or not coalesce(public.fn_puede_editar_granja(v_farm), false) then
      raise exception using errcode = '42501', message = 'Farm editing permission is required';
    end if;
    if p_operation <> 'INSERT' then
      select mc.* into v_actual from public.mezcla_comida as mc where mc.id = p_old.id;
      if not found or v_actual is distinct from p_old then
        raise exception using errcode = '42501', message = 'Actual OLD component identity is not authorized';
      end if;
    end if;
    for v_index in 1..2 loop
      if v_index = 1 then
        v_component := p_old;
      else
        v_component := p_new;
      end if;
      if v_component.id is null then
        continue;
      end if;
      if v_component.granja_id is distinct from v_farm or not exists (
        select 1 from public.mezcla as m
        where m.id = v_component.mezcla_id and m.granja_id = v_component.granja_id
      ) or not exists (
        select 1 from public.comida as c
        where c.id = v_component.comida_id and c.granja_id = v_component.granja_id
      ) then
        raise exception using errcode = '42501', message = 'Component references are not authorized';
      end if;
    end loop;
    -- A collision must not expose another farm's pointers through a supplied NEW UUID.
    if exists (
      select 1 from public.mezcla_comida as mc
      left join public.mezcla as m on m.id = mc.mezcla_id
      left join public.comida as c on c.id = mc.comida_id
      where mc.id = p_new.id and (mc.granja_id is distinct from v_farm
        or m.granja_id is distinct from v_farm or c.granja_id is distinct from v_farm)
    ) then
      raise exception using errcode = '42501', message = 'Destination component identity is not authorized';
    end if;

    -- No component-farm filter: foreign linked parents must refuse, not disappear.
    if exists (
      select 1 from public.mezcla_comida as mc
      left join public.mezcla as m on m.id = mc.mezcla_id
      left join public.comida as c on c.id = mc.comida_id
      where mc.comida_id = any(v_foods) and (mc.granja_id is distinct from v_farm
        or m.granja_id is distinct from v_farm or c.granja_id is distinct from v_farm)
    ) then
      raise exception using errcode = '42501', message = 'Linked purchase ownership is not authorized';
    end if;
    select pg_catalog.array_agg(s.id order by s.id) into v_fresh_parents
    from (
      select p_old.mezcla_id as id where p_old.mezcla_id is not null
      union select p_new.mezcla_id where p_new.mezcla_id is not null
      union select mc.mezcla_id from public.mezcla_comida as mc
        where mc.comida_id = any(v_foods)
    ) as s;
    if exists (
      select 1 from public.mezcla as m
      where m.id = any(v_fresh_parents) and (m.granja_id is distinct from v_farm
        or (m.grupo_id is not null and not exists (
          select 1 from public.grupos as g
          where g.id = m.grupo_id and g.granja_id = m.granja_id
        )))
    ) then
      raise exception using errcode = '42501', message = 'Source Group ownership is not authorized';
    end if;

    if v_phase = 1 then
      v_parents := v_fresh_parents;
      -- Immediate FK KEY SHARE conflicts with these parent FOR UPDATE locks.
      perform m.id from public.mezcla as m
      where m.id = any(v_parents) order by m.id for update;
      perform c.id from public.comida as c
      where c.id = any(v_foods) order by c.id for update;
      select pg_catalog.array_agg(distinct m.grupo_id order by m.grupo_id) into v_groups
      from public.mezcla as m where m.id = any(v_parents) and m.grupo_id is not null;
      perform g.id from public.grupos as g
      where g.id = any(v_groups) order by g.id for update;
    elsif exists (
      select 1 from pg_catalog.unnest(v_fresh_parents) as s(id)
      where not s.id = any(v_parents)
    ) then
      -- A newly discovered parent was not locked. Retry; never use a stale graph.
      raise exception using errcode = '40001', message = 'Linked feed source graph changed; retry';
    end if;
  end loop;

  -- Lock closed periods/non-meat purposes too. Groups cover first-use fence absence.
  -- Only existing fences are locked: no business DML, reservation or counter issuance.
  perform p.id from economics_v2.group_occupancy_periods as p
  where p.group_id = any(v_groups) order by p.id for share;
  perform c.id from public.cat_proposito_animal as c
  where exists (
    select 1 from economics_v2.group_occupancy_periods as p
    where p.group_id = any(v_groups) and p.purpose_id = c.id
  ) order by c.id for share;
  perform f.entity_id from group_feed_integrity.fences as f
  where f.scope = 'group' and f.entity_id = any(v_groups)
  order by f.entity_id for update;

  -- Actual owned source UUIDs, not caller row ID, flag, closure or purpose shortcuts.
  -- Allocation protection is independent of classification and has no farm filter.
  select m.id into v_entity from public.mezcla as m
  where m.id = any(v_parents) and (
    exists (
      select 1 from economics_v2.group_period_feed_allocations as a
      where a.mixture_id = m.id
    ) or exists (
      select 1 from economics_v2.group_occupancy_periods as p
      join public.grupos as g on g.id = p.group_id and g.granja_id = p.granja_id
      join public.cat_proposito_animal as c
        on c.id = p.purpose_id and (c.granja_id = p.granja_id
          or (c.granja_id is null and c.codigo_calculo = 'carne'))
      where p.group_id = m.grupo_id and p.granja_id = m.granja_id
        and p.closed_on is null and p.end_position is null and c.codigo_calculo = 'carne'
    )
  ) order by m.id limit 1;
  if v_entity is not null then
    raise exception using errcode = '23514',
      message = 'Direct feed component writes require the forward Group period path',
      detail = pg_catalog.jsonb_build_object(
        'contract_version', 'group-economics.forward.v3',
        'code', 'forward_group_period_required',
        'field', 'mixture_id', 'entity_id', v_entity)::text;
  end if;
  -- Locks persist to transaction end. Component/header/core lock orders may deadlock
  -- and abort, never grant admission. Races and stronger isolation remain unproven.
end;
$guard$;

create or replace function economics_v2.assert_direct_feed_food_allowed(
  p_operation text, p_old public.comida, p_new public.comida
)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $guard$
declare
  v_actual public.comida;
  v_food public.comida;
  v_farm uuid;
  v_foods uuid[];
  v_parents uuid[];
  v_fresh_parents uuid[];
  v_groups uuid[];
  v_categories uuid[];
  v_entity uuid;
  v_phase integer;
  v_index integer;
begin
  -- Lock waits cannot refresh stronger-isolation snapshots. Refuse admission.
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    raise exception using errcode = '40001',
      message = 'Feed food writes require a Read Committed transaction';
  end if;
  if p_operation is null or p_operation not in ('INSERT', 'UPDATE', 'DELETE')
    or (p_operation = 'INSERT' and p_old is distinct from null::public.comida)
    or (p_operation = 'DELETE' and p_new is distinct from null::public.comida)
    or (p_operation <> 'INSERT' and (p_old.id is null or p_old.granja_id is null))
    or (p_operation <> 'DELETE' and (p_new.id is null or p_new.granja_id is null)) then
    raise exception using errcode = '22023', message = 'Invalid direct food guard request';
  end if;
  if (select auth.uid()) is null then
    raise exception using errcode = '42501', message = 'An authenticated session is required';
  end if;
  v_farm := coalesce(p_old.granja_id, p_new.granja_id);
  v_foods := array[p_old.id, p_new.id];
  if p_operation = 'UPDATE' and p_new.granja_id is distinct from p_old.granja_id then
    raise exception using errcode = '42501', message = 'Food farm reassignment is not authorized';
  end if;
  if not coalesce(public.fn_es_miembro_granja(v_farm), false)
    or not coalesce(public.fn_puede_editar_granja(v_farm), false) then
    raise exception using errcode = '42501', message = 'Farm editing permission is required';
  end if;

  -- Lock actual identities, including destination collisions, in UUID order.
  -- Incoming UPDATE/DELETE already owns its row lock; cross-order deadlocks may abort.
  for v_actual in
    select c.* from public.comida as c
    where c.id = any(v_foods) order by c.id for update
  loop
    if v_actual.granja_id is distinct from v_farm then
      raise exception using errcode = '42501', message = 'Food identity is not authorized';
    end if;
  end loop;

  -- Bounded discovery/locking, then fresh authorization after every public lock wait.
  -- No private allocation/period lookup precedes actual public graph authorization.
  for v_phase in 1..2 loop
    if not coalesce(public.fn_es_miembro_granja(v_farm), false)
      or not coalesce(public.fn_puede_editar_granja(v_farm), false) then
      raise exception using errcode = '42501', message = 'Farm editing permission is required';
    end if;
    if p_operation <> 'INSERT' then
      select c.* into v_actual from public.comida as c where c.id = p_old.id;
      if not found or v_actual is distinct from p_old then
        raise exception using errcode = '42501', message = 'Actual OLD food identity is not authorized';
      end if;
    end if;
    for v_index in 1..2 loop
      if v_index = 1 then
        v_food := p_old;
      else
        v_food := p_new;
      end if;
      if v_food.id is null then
        continue;
      end if;
      -- NULL category validity remains the existing table constraint's decision.
      -- Do not introduce new price/stock domain checks or infer a standalone Group.
      if v_food.granja_id is distinct from v_farm or (v_food.cat_comida_id is not null
        and not exists (
          select 1 from public.cat_comida as cc
          where cc.id = v_food.cat_comida_id and cc.granja_id = v_farm
        )) then
        raise exception using errcode = '42501', message = 'Food category ownership is not authorized';
      end if;
    end loop;
    if exists (
      select 1 from public.comida as c
      left join public.cat_comida as cc on cc.id = c.cat_comida_id
      where c.id = any(v_foods) and (c.granja_id is distinct from v_farm
        or (c.cat_comida_id is not null and cc.granja_id is distinct from v_farm))
    ) then
      raise exception using errcode = '42501', message = 'Actual food references are not authorized';
    end if;

    -- No farm filter: malformed foreign components/parents must not disappear.
    if exists (
      select 1 from public.mezcla_comida as mc
      left join public.mezcla as m on m.id = mc.mezcla_id
      left join public.comida as c on c.id = mc.comida_id
      left join public.cat_comida as cc on cc.id = c.cat_comida_id
      where mc.comida_id = any(v_foods) and (mc.granja_id is distinct from v_farm
        or m.granja_id is distinct from v_farm or c.granja_id is distinct from v_farm
        or (c.cat_comida_id is not null and cc.granja_id is distinct from v_farm))
    ) then
      raise exception using errcode = '42501', message = 'Linked purchase ownership is not authorized';
    end if;
    select coalesce(pg_catalog.array_agg(s.id order by s.id), '{}'::uuid[]) into v_fresh_parents
    from (
      select distinct mc.mezcla_id as id from public.mezcla_comida as mc
      where mc.comida_id = any(v_foods)
    ) as s;
    if exists (
      select 1 from public.mezcla as m
      where m.id = any(v_fresh_parents) and (m.granja_id is distinct from v_farm
        or (m.grupo_id is not null and not exists (
          select 1 from public.grupos as g
          where g.id = m.grupo_id and g.granja_id = m.granja_id
        )))
    ) then
      raise exception using errcode = '42501', message = 'Source Group ownership is not authorized';
    end if;

    if v_phase = 1 then
      v_parents := v_fresh_parents;
      -- Food FOR UPDATE blocks new immediate FK references. Existing reference
      -- rows need SHARE too: same-food unlink/reparent need not acquire a new FK lock.
      perform mc.id from public.mezcla_comida as mc
      where mc.comida_id = any(v_foods) order by mc.id for share;
      perform m.id from public.mezcla as m
      where m.id = any(v_parents) order by m.id for update;
      select coalesce(pg_catalog.array_agg(distinct m.grupo_id order by m.grupo_id), '{}'::uuid[])
        into v_groups from public.mezcla as m
      where m.id = any(v_parents) and m.grupo_id is not null;
      perform g.id from public.grupos as g
      where g.id = any(v_groups) order by g.id for update;
      select pg_catalog.array_agg(distinct s.id order by s.id) into v_categories
      from (
        select p_old.cat_comida_id as id union select p_new.cat_comida_id
        union select c.cat_comida_id from public.comida as c where c.id = any(v_foods)
      ) as s where s.id is not null;
      perform cc.id from public.cat_comida as cc
      where cc.id = any(v_categories) order by cc.id for share;
    elsif exists (
      select 1 from pg_catalog.unnest(v_fresh_parents) as s(id)
      where not s.id = any(v_parents)
    ) or exists (
      select 1 from public.mezcla as m where m.id = any(v_fresh_parents)
        and m.grupo_id is not null and not m.grupo_id = any(v_groups)
    ) then
      raise exception using errcode = '40001', message = 'Linked feed source graph changed; retry';
    end if;
  end loop;

  -- Groups stabilize first-use period/fence absence. Lock all periods, including
  -- closed/non-meat ones, their purposes, and only already-existing Group fences.
  perform p.id from economics_v2.group_occupancy_periods as p
  where p.group_id = any(v_groups) order by p.id for share;
  perform c.id from public.cat_proposito_animal as c
  where exists (
    select 1 from economics_v2.group_occupancy_periods as p
    where p.group_id = any(v_groups) and p.purpose_id = c.id
  ) order by c.id for share;
  perform f.entity_id from group_feed_integrity.fences as f
  where f.scope = 'group' and f.entity_id = any(v_groups)
  order by f.entity_id for update;

  -- ANY allocation protects independently of flags, purpose and closure, with no
  -- allocation farm filter. Shared egg/open-meat sources still protect the purchase.
  select m.id into v_entity from public.mezcla as m
  where m.id = any(v_fresh_parents) and (
    exists (
      select 1 from economics_v2.group_period_feed_allocations as a
      where a.mixture_id = m.id
    ) or exists (
      select 1 from economics_v2.group_occupancy_periods as p
      join public.grupos as g on g.id = p.group_id and g.granja_id = p.granja_id
      join public.cat_proposito_animal as c
        on c.id = p.purpose_id and (c.granja_id = p.granja_id
          or (c.granja_id is null and c.codigo_calculo = 'carne'))
      where p.group_id = m.grupo_id and p.granja_id = m.granja_id
        and p.closed_on is null and p.end_position is null and c.codigo_calculo = 'carne'
    )
  ) order by m.id limit 1;
  if v_entity is not null then
    raise exception using errcode = '23514',
      message = 'Direct feed food writes require the forward Group period path',
      detail = pg_catalog.jsonb_build_object(
        'contract_version', 'group-economics.forward.v3',
        'code', 'forward_group_period_required',
        'field', 'mixture_id', 'entity_id', v_entity)::text;
  end if;
  -- precio is TOTAL purchase cost, cantidad is stock, not component ingredient kg.
  -- Refuse every protected purchase mutation, not merely digest-changing fields.
  -- Read/lock/raise only: no receipt, counter, reservation, missing fence or authority.
  -- Locks last to transaction end; deadlocks abort. Concurrency remains unproven.
end;
$guard$;

create or replace function group_feed_integrity.period_before()
returns trigger language plpgsql volatile security definer set search_path='' as $$
declare v_groups uuid[]; v_purposes uuid[];
begin
  if tg_op='INSERT' then
    v_groups := array[new.group_id]; v_purposes := array[new.purpose_id];
  elsif tg_op='DELETE' then
    v_groups := array[old.group_id]; v_purposes := array[old.purpose_id];
  else
    v_groups := array[old.group_id,new.group_id];
    v_purposes := array[old.purpose_id,new.purpose_id];
  end if;
  perform group_feed_integrity.touch('purpose',v_purposes);
  perform group_feed_integrity.touch('group',v_groups);
  if tg_op='DELETE' then return old; end if;
  -- Replace only the removed purpose composite's scope protection. Activity is
  -- still checked at operational capture, not imposed forever on local history.
  if not exists (
    select 1 from public.grupos g
    join public.cat_proposito_animal c on c.id=new.purpose_id
    where g.id=new.group_id and g.granja_id=new.granja_id
      and (c.granja_id=new.granja_id
        or (c.granja_id is null and c.codigo_calculo='carne'))
  ) then
    raise exception using errcode='23514',
      message='Group period farm, Group and purpose identity is invalid';
  end if;
  if tg_op='UPDATE' then
    if exists (
      select 1 from economics_v2.group_meat_baselines b
      where b.period_id=old.id and (b.period_id is distinct from new.id
        or b.granja_id is distinct from new.granja_id
        or b.group_id is distinct from new.group_id
        or b.purpose_id is distinct from new.purpose_id)
    ) then
      raise exception using errcode='23514',
        message='Group period identity is pinned by its immutable baseline';
    end if;
  end if;
  return new;
end;
$$;

create or replace function group_feed_integrity.purpose_before()
returns trigger language plpgsql volatile security definer set search_path='' as $$
declare v_groups uuid[];
begin
  perform group_feed_integrity.touch('purpose',array[old.id]);
  select pg_catalog.array_agg(distinct r.group_id order by r.group_id) into v_groups
  from (
    select p.group_id from economics_v2.group_occupancy_periods p where p.purpose_id=old.id
    union
    select b.group_id from economics_v2.group_meat_baselines b where b.purpose_id=old.id
  ) r;
  perform group_feed_integrity.touch('group',v_groups);
  -- All references count, including empty/closed periods and every consuming farm.
  -- Never derive the consumer set from the nullable catalog owner or actor scope.
  if tg_op='DELETE' then
    if exists(select 1 from economics_v2.group_occupancy_periods p where p.purpose_id=old.id)
      or exists(select 1 from economics_v2.group_meat_baselines b where b.purpose_id=old.id) then
      raise exception using errcode='23514', message='Referenced Group purpose cannot be deleted';
    end if;
    return old;
  end if;
  if exists (
    select 1 from economics_v2.group_occupancy_periods p
    where p.purpose_id=old.id and (new.id is distinct from old.id
      or not coalesce((new.granja_id=p.granja_id
        or (new.granja_id is null and new.codigo_calculo='carne')),false))
  ) or exists (
    select 1 from economics_v2.group_meat_baselines b
    where b.purpose_id=old.id and (new.id is distinct from old.id
      or new.codigo_calculo is distinct from 'carne'
      or not coalesce((new.granja_id=b.granja_id
        or (new.granja_id is null and new.codigo_calculo='carne')),false))
  ) then
    raise exception using errcode='23514',
      message='Purpose mutation would invalidate a Group period or baseline identity';
  end if;
  return new;
end;
$$;

-- The sole new permanent routine is an invoker trigger, not a business endpoint.
create function economics_v2.assert_group_meat_baseline_identity()
returns trigger language plpgsql volatile security invoker set search_path='' as $$
begin
  -- Stabilize the referenced period identity through insertion. No metadata DML,
  -- authorization bypass, source remapping, or baseline/history repair occurs.
  perform p.id from economics_v2.group_occupancy_periods p
  join public.grupos g on g.id=p.group_id and g.granja_id=p.granja_id
  join public.cat_proposito_animal c on c.id=p.purpose_id
  where p.id=new.period_id and p.granja_id=new.granja_id
    and p.group_id=new.group_id and p.purpose_id=new.purpose_id
    and (c.granja_id=p.granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
  for share of p;
  if not found then
    raise exception using errcode='23514',
      message='Group MEAT baseline must match the exact farm, Group and purpose of its period';
  end if;
  return new;
end;
$$;
alter function economics_v2.assert_group_meat_baseline_identity() owner to postgres;

create trigger group_meat_baseline_identity_guard
before insert or update on economics_v2.group_meat_baselines
for each row execute function economics_v2.assert_group_meat_baseline_identity();

-- Guards are installed before the two approved composite-purpose FK removals.
-- Keep the existing period purpose-ID FK; add/validate the baseline ID FK first.
alter table economics_v2.group_meat_baselines
  add constraint group_meat_baselines_purpose_id_fkey
  foreign key(purpose_id) references public.cat_proposito_animal(id)
  on update no action on delete no action;
alter table economics_v2.group_occupancy_periods
  drop constraint group_occupancy_periods_granja_purpose_fkey;
alter table economics_v2.group_meat_baselines
  drop constraint group_meat_baselines_granja_id_purpose_id_fkey;

-- Revoke within the creating transaction, including any role-specific defaults.
revoke all on function economics_v2.assert_group_meat_baseline_identity()
  from public,anon,authenticated,service_role;

do $postflight$
declare v_new_guard oid := 'economics_v2.assert_group_meat_baseline_identity()'::regprocedure;
begin
  -- Exact OID and all pg_proc metadata must survive, not just signatures/ACLs.
  -- Untargeted routines retain their complete catalog row, including source text.
  if exists (
    select 1 from pg_temp.group_meat_global_receipts r
    left join pg_catalog.pg_proc p on p.oid=r.object_id
    left join pg_catalog.pg_namespace n on n.oid=p.pronamespace
    left join pg_temp.group_meat_global_targets t
      on t.schema_name=n.nspname and t.routine_name=p.proname
    where r.kind='routine' and r.payload is distinct from
      case when t.routine_name is not null
        and (p.proname<>'list_group_economics_impl' or p.pronargs=5)
      then pg_catalog.to_jsonb(p)-'prosrc' else pg_catalog.to_jsonb(p) end
  ) or exists (
    select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace
    where n.nspname in ('public','economics_v2','group_feed_integrity')
      and p.oid<>v_new_guard and not exists (
        select 1 from pg_temp.group_meat_global_receipts r
        where r.kind='routine' and r.object_id=p.oid)
  ) then
    raise exception 'Global MEAT routine metadata or untouched routine body changed';
  end if;
  if exists (
    select 1 from pg_temp.group_meat_global_receipts r
    left join pg_catalog.pg_class c on c.oid=r.object_id
    where r.kind='relation' and (c.oid is null or r.payload is distinct from
      pg_catalog.jsonb_build_object('owner',c.relowner,'acl',c.relacl,
        'rls',c.relrowsecurity,'force_rls',c.relforcerowsecurity))
  ) or exists (
    select 1 from pg_temp.group_meat_global_receipts r
    full join pg_catalog.pg_policy p on r.kind='policy' and p.oid=r.object_id
    where (r.kind='policy' or p.oid is not null)
      and r.payload is distinct from pg_catalog.to_jsonb(p)
  ) then
    raise exception 'Global MEAT relation security or RLS policies changed';
  end if;
  -- Every other FK is byte-for-byte catalog metadata stable, including the five
  -- non-MEAT purpose composites and all farm/Group/period/animal references.
  if exists (
    select 1 from pg_temp.group_meat_global_receipts r
    left join pg_catalog.pg_constraint c on c.oid=r.object_id
    where r.kind='fk' and r.payload is distinct from pg_catalog.to_jsonb(c)
  ) or exists (
    select 1 from pg_catalog.pg_constraint c
    where c.contype='f' and not (
      c.conrelid='economics_v2.group_meat_baselines'::regclass
      and c.conname='group_meat_baselines_purpose_id_fkey')
      and not exists(select 1 from pg_temp.group_meat_global_receipts r
        where r.kind='fk' and r.object_id=c.oid)
  ) or exists (
    select 1 from pg_catalog.pg_constraint c
    where (c.conrelid='economics_v2.group_occupancy_periods'::regclass
        and c.conname='group_occupancy_periods_granja_purpose_fkey')
      or (c.conrelid='economics_v2.group_meat_baselines'::regclass
        and c.conname='group_meat_baselines_granja_id_purpose_id_fkey')
  ) then
    raise exception 'Global MEAT changed an unapproved foreign key';
  end if;
  if not exists (
    select 1 from pg_catalog.pg_constraint c
    where c.conrelid='economics_v2.group_meat_baselines'::regclass
      and c.conname='group_meat_baselines_purpose_id_fkey'
      and c.contype='f' and c.convalidated and not c.condeferrable
      and c.confrelid='public.cat_proposito_animal'::regclass
      and c.confupdtype='a' and c.confdeltype='a'
      and c.conkey=array[(select attnum from pg_catalog.pg_attribute
        where attrelid=c.conrelid and attname='purpose_id')]::smallint[]
      and c.confkey=array[(select attnum from pg_catalog.pg_attribute
        where attrelid=c.confrelid and attname='id')]::smallint[]
  ) then
    raise exception 'Global MEAT baseline purpose-ID FK is missing or invalid';
  end if;
  -- Validate existing identities without repairing or backfilling any history.
  if exists (
    select 1 from economics_v2.group_occupancy_periods p
    where not exists (
      select 1 from public.grupos g
      join public.cat_proposito_animal c on c.id=p.purpose_id
      where g.id=p.group_id and g.granja_id=p.granja_id
        and (c.granja_id=p.granja_id or (c.granja_id is null and c.codigo_calculo='carne'))
    )
  ) or exists (
    select 1 from economics_v2.group_meat_baselines b
    where not exists (
      select 1 from economics_v2.group_occupancy_periods p
      where p.id=b.period_id and p.granja_id=b.granja_id
        and p.group_id=b.group_id and p.purpose_id=b.purpose_id
    )
  ) then
    raise exception 'Global MEAT existing period or baseline identity is inconsistent';
  end if;
  if exists (
    select 1 from pg_temp.group_meat_global_receipts r
    left join pg_catalog.pg_trigger t on t.oid=r.object_id
    where r.kind='trigger' and r.payload is distinct from pg_catalog.to_jsonb(t)
  ) or (select count(*) from pg_catalog.pg_trigger t
      where not t.tgisinternal and not exists (
        select 1 from pg_temp.group_meat_global_receipts r
        where r.kind='trigger' and r.object_id=t.oid))<>1
    or not exists (
      select 1 from pg_catalog.pg_trigger t
      where t.tgrelid='economics_v2.group_meat_baselines'::regclass
        and t.tgname='group_meat_baseline_identity_guard'
        and t.tgfoid=v_new_guard and t.tgtype=23 and t.tgenabled='O'
        and not t.tgisinternal and t.tgnargs=0 and t.tgqual is null
    ) or (select count(*) from pg_catalog.pg_trigger t where t.tgfoid=v_new_guard)<>1 then
    raise exception 'Global MEAT baseline binding or an existing trigger changed';
  end if;
  if not exists (
    select 1 from pg_catalog.pg_proc p
    where p.oid=v_new_guard and p.proowner='postgres'::regrole
      and p.prorettype='pg_catalog.trigger'::regtype and p.pronargs=0
      and not p.prosecdef and not p.proisstrict and not p.proleakproof
      and p.provolatile='v' and p.proparallel='u'
      and p.proconfig=array['search_path=""']::text[]
      and p.proacl is not null and not exists (
        select 1 from pg_catalog.aclexplode(p.proacl) a where a.grantee<>p.proowner)
  ) or pg_catalog.has_function_privilege('anon',v_new_guard,'EXECUTE')
    or pg_catalog.has_function_privilege('authenticated',v_new_guard,'EXECUTE')
    or pg_catalog.has_function_privilege('service_role',v_new_guard,'EXECUTE') then
    raise exception 'Global MEAT baseline trigger security metadata is invalid';
  end if;
end;
$postflight$;

revoke all on function economics_v2.assert_group_meat_baseline_identity()
  from public,anon,authenticated,service_role;
commit;
