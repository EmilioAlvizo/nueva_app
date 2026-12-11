-- Allow active global acquisition catalogs in native MEAT admissions.
begin;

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

commit;
