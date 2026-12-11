-- SANDBOX ONLY: R4-SALE-IDENTIFIER-FIX. Prepared, not installed or business-verified.
-- Parent must read this ENTIRE artifact and the canonical target body before installation.
-- Requires the human fixture transaction to have been ROLLED BACK on its own connection.
-- No business calls, role changes, grants, constraint changes or fixture waivers.
-- The old literal is the complete pre-edit local body, checked against the catalog.
-- The new literal is copied from the canonical migration, not learned after replacement.
begin isolation level read committed;
set local lock_timeout='5s';
set local search_path='';
set local timezone='UTC';

do $sale_identifier_repair$
declare
  v_signature constant text:='economics_v2.record_group_meat_sale_impl(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)';
  v_expected_oid constant oid:=84012;
  v_operational_signatures constant text[]:=array[
    'economics_v2.group_meat_request_hash(uuid,uuid,uuid,text,jsonb)',
    'economics_v2.group_meat_result_hash(jsonb)',
    'economics_v2.assert_group_meat_same_actor(uuid,uuid)',
    'economics_v2.lock_group_meat_gateway(uuid,uuid)',
    'economics_v2.set_group_meat_source_constraints(boolean)',
    'economics_v2.read_group_meat_gateway_receipt(uuid,uuid,uuid,text,jsonb)',
    'economics_v2.complete_group_meat_gateway(uuid,uuid,uuid,text,jsonb,jsonb)',
    'economics_v2.inspect_group_meat_source_pins(uuid,uuid[])',
    'economics_v2.guard_group_meat_operational_consistency()',
    'economics_v2.record_group_meat_admission_impl(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',
    'economics_v2.capture_group_meat_legacy_exclusions(uuid,uuid)',
    'economics_v2.activate_group_meat_baseline_impl(uuid,uuid,uuid,jsonb)',
    'economics_v2.get_group_feed_context_impl(uuid,uuid)',
    'economics_v2.inspect_operational_group_meat_sale(uuid,uuid,uuid,uuid,boolean)',
    'economics_v2.retain_group_meat_sale_scope(uuid,uuid,uuid,uuid[],uuid,uuid,uuid,boolean)',
    'economics_v2.record_group_meat_sale_impl(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',
    'public.registrar_alta_grupo_carne_v1(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',
    'public.activar_base_grupo_carne_v1(uuid,uuid,uuid,jsonb)',
    'public.registrar_venta_grupo_carne_v1(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',
    'public.obtener_contexto_mezcla_grupo_v1(uuid,uuid)',
    'group_feed_integrity.check_group(uuid)',
    'public.enforce_group_active_mixture()',
    'economics_v2.create_group_feed_allocation(uuid,uuid,uuid,uuid,date,uuid,jsonb)',
    'economics_v2.update_group_feed_allocation(uuid,uuid,uuid,uuid,timestamptz,timestamptz,text,date,date,jsonb)',
    'economics_v2.update_group_feed_impl(uuid,uuid,uuid,uuid,timestamptz,date,date,uuid,jsonb)'
  ];
  v_expected_metadata constant jsonb:=$metadata${
    "oid":"84012","proacl":["postgres=X/postgres","authenticated=X/postgres"],
    "probin":null,"procost":100,"prokind":"f","prolang":"13619",
    "proname":"record_group_meat_sale_impl","prorows":0,"pronargs":9,"proowner":"16388",
    "proconfig":["search_path=\"\"","TimeZone=UTC"],"proretset":false,"prosecdef":true,
    "prorettype":"3802","prosqlbody":null,"prosupport":"-","proargmodes":null,
    "proargnames":["p_granja_id","p_operation_id","p_period_id","p_animal_ids","p_sold_on","p_saleable_kg","p_total_amount","p_razon_baja_id","p_notes"],
    "proargtypes":["2950","2950","2950","2951","1082","1700","1700","2950","25"],
    "proisstrict":false,"proparallel":"u","protrftypes":null,"provariadic":"0",
    "provolatile":"v","proleakproof":false,"pronamespace":"56937","proallargtypes":null,
    "proargdefaults":null,"pronargdefaults":0
  }$metadata$::jsonb;
  v_old_source constant text:=$old_source$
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
    values(p_granja_id,p_operation_id,economics_v2.group_meat_request_hash(p_granja_id,p_operation_id,actor,domain,core_request),'{}',position);
    insert into public.bajas_animales(id,granja_id,tipo_animal_id,razon_baja_id,fecha_baja,cantidad_animales,importe_total,notas,created_by)
    values(baja_id,p_granja_id,group_row.tipo_animal_id,p_razon_baja_id,p_sold_on,quantity,p_total_amount,p_notes,actor) returning * into baja;
    insert into public.venta_animal(id,granja_id,grupo_id,tipo_animal_id,animal_id,fecha_venta,precio,peso,created_by,baja_id,record_kind,quantity,total_amount)
    values(sale_id,p_granja_id,period.group_id,group_row.tipo_animal_id,case when quantity=1 then ids[1] end,
      p_sold_on,null,p_saleable_kg,actor,baja_id,case when quantity=1 then 'individual' else 'group' end,quantity,p_total_amount) returning * into sale;
    perform economics_v2.assert_group_meat_same_actor(p_granja_id,actor);
    if not exists(select 1 from public.bajas_animales b where b.id=baja.id and pg_catalog.to_jsonb(b)=pg_catalog.to_jsonb(baja))
      or not exists(select 1 from public.venta_animal s where s.id=sale.id and pg_catalog.to_jsonb(s)=pg_catalog.to_jsonb(sale)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    insert into economics_v2.group_period_sale_bindings(sale_id,granja_id,period_id,record_kind,quantity,saleable_kg,total_amount,source_digest)
    values(sale_id,p_granja_id,p_period_id,sale.record_kind,quantity,p_saleable_kg,p_total_amount,'pending');
    manifest:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object('provenance_version',
      case when quantity>=2 then 'group-sale-disposition.v1' else 'group-individual-sale-disposition.v1' end,
      'sale_id',sale_id,'baja_id',baja_id,'period_id',p_period_id)||pg_catalog.jsonb_build_object(
      case when quantity>=2 then 'animal_ids' else 'animal_id' end,
      case when quantity>=2 then pg_catalog.to_jsonb(ids) else pg_catalog.to_jsonb(ids[1]) end))::text;
    foreach v_id in array ids loop
      select * into animal from public.animales where id=v_id;
      original:=pg_catalog.to_jsonb(animal);
      update public.animales a set activo=false,baja_id=sale_write.baja_id where a.id=v_id;
      if not exists(select 1 from public.animales a where a.id=v_id and (pg_catalog.to_jsonb(a)-'updated_at')=
        ((original||pg_catalog.jsonb_build_object('activo',false,'baja_id',baja_id))-'updated_at')) then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      select * into member from economics_v2.group_occupancy_memberships where period_id=p_period_id and animal_id=v_id and end_position is null;
      select * into basis from economics_v2.group_animal_acquisition_basis where granja_id=p_granja_id and animal_id=v_id;
      update economics_v2.group_occupancy_memberships set end_position=position where id=member.id;
      event_id:=pg_catalog.gen_random_uuid();
      insert into economics_v2.group_occupancy_events(id,granja_id,period_id,membership_id,animal_id,event_position,effective_on,action,operation_id,sale_id,reason)
      values(event_id,p_granja_id,p_period_id,member.id,v_id,position,p_sold_on,'exit',p_operation_id,sale_id,manifest);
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
      returning id into snapshot_id;
      -- Existing immediate closure validation now sees the actual finalized feed,
      -- zero active members and actual snapshot. No old constraint is deferred,
      -- disabled, bypassed or treated as a caller-controlled capability.
      update economics_v2.group_occupancy_periods set closed_on=p_sold_on,end_position=position where id=p_period_id;
    end if;
    result:=economics_v2.inspect_operational_group_meat_sale(p_granja_id,p_period_id,p_operation_id,sale_id,false);
    update economics_v2.group_period_sale_bindings b set source_digest=result->>'source_digest' where b.sale_id=sale_write.sale_id;
    update economics_v2.group_occupancy_operations set result=sale_write.result
      where granja_id=p_granja_id and operation_id=p_operation_id;
  end if;
  perform economics_v2.complete_group_meat_gateway(p_granja_id,p_operation_id,actor,'sale',request,result);
  sale_id:=(result->>'sale_id')::uuid; baja_id:=(result->>'baja_id')::uuid; position:=(result->>'event_position')::bigint;
  if economics_v2.retain_group_meat_sale_scope(p_granja_id,period.group_id,p_period_id,ids,p_operation_id,sale_id,baja_id,final_sale)
    is distinct from retained or economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id) is distinct from expected_metrics then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  foreach v_id in array ids loop
    selected_row:=selected_before->v_id::text;
    expected_row:=(selected_row->'animal')||pg_catalog.jsonb_build_object('activo',false,'baja_id',baja_id);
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
    expected_row:=(selected_row->'member')||pg_catalog.jsonb_build_object('end_position',position,
      'position_span',pg_catalog.int8range((selected_row->'member'->>'start_position')::bigint,position,'[)'));
    if not exists(select 1 from economics_v2.group_occupancy_memberships m
      where m.id=(selected_row->'member'->>'id')::uuid and pg_catalog.to_jsonb(m)=expected_row) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
  end loop;
  expected_row:=before_period;
  if final_sale then
    expected_row:=expected_row||pg_catalog.jsonb_build_object('closed_on',p_sold_on,'end_position',position,
      'position_span',pg_catalog.int8range(period.start_position,position,'[)'));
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
$old_source$;
  v_new_ddl constant text:=$new_ddl$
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
$new_ddl$;
  v_new_source bytea;
  v_actual_source bytea;
  v_actual_metadata jsonb;
  v_functions_before jsonb;
  v_functions_after jsonb;
  v_triggers_before jsonb;
  v_triggers_after jsonb;
begin
  if current_user<>'postgres' or not exists(select 1 from pg_catalog.pg_roles v_role
    where v_role.rolname=current_user and (v_role.rolsuper or v_role.rolbypassrls))
    or pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    raise exception 'Repair requires postgres with RLS bypass and READ COMMITTED';
  end if;
  perform pg_catalog.pg_advisory_xact_lock(184729,84012);
  if pg_catalog.cardinality(v_operational_signatures)<>25 or exists(
    select 1 from pg_catalog.unnest(v_operational_signatures) as v_manifest(signature)
    where pg_catalog.to_regprocedure(v_manifest.signature) is null) then
    raise exception 'Repair requires all 25 original operational function signatures';
  end if;
  if pg_catalog.to_regprocedure(v_signature) is distinct from v_expected_oid then
    raise exception 'Repair target signature/OID differs from reviewed SANDBOX baseline';
  end if;
  select pg_catalog.to_jsonb(v_proc)-'prosrc',pg_catalog.convert_to(v_proc.prosrc,'UTF8')
    into v_actual_metadata,v_actual_source from pg_catalog.pg_proc v_proc where v_proc.oid=v_expected_oid;
  if v_actual_metadata is distinct from v_expected_metadata
    or pg_catalog.pg_get_userbyid((v_actual_metadata->>'proowner')::oid)<>'postgres' then
    raise exception 'Repair target metadata differs from reviewed SANDBOX baseline';
  end if;
  if pg_catalog.cardinality(pg_catalog.string_to_array(v_new_ddl,'$$'))<>3 then
    raise exception 'Repair requires exactly one fully visible replacement body';
  end if;
  v_new_source:=pg_catalog.convert_to(pg_catalog.split_part(v_new_ddl,'$$',2),'UTF8');
  if v_new_source=pg_catalog.convert_to(v_old_source,'UTF8') then
    raise exception 'Repair old/new literals must differ';
  end if;
  if v_actual_source=v_new_source then
    raise notice 'Exact reviewed replacement already installed; no DDL executed';
    return;
  end if;
  if v_actual_source is distinct from pg_catalog.convert_to(v_old_source,'UTF8') then
    raise exception 'Repair refused: installed full source is neither exact old nor exact new literal';
  end if;
  -- Snapshot full catalog records and UTF8 bytes, including all 25 operational functions.
  -- Only the target prosrc is excluded from the invariant; all other bodies remain exact.
  select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
    'metadata',pg_catalog.to_jsonb(v_proc)-'prosrc','source_bytes',case when v_proc.oid<>v_expected_oid
      then pg_catalog.convert_to(v_proc.prosrc,'UTF8') end) order by v_proc.oid)
    into v_functions_before
    from pg_catalog.pg_proc v_proc join pg_catalog.pg_namespace v_namespace on v_namespace.oid=v_proc.pronamespace
    where v_namespace.nspname in('public','economics_v2','group_feed_integrity','auth');
  select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
    'metadata',pg_catalog.to_jsonb(v_trigger),
    'definition_bytes',pg_catalog.convert_to(pg_catalog.pg_get_triggerdef(v_trigger.oid),'UTF8')) order by v_trigger.oid)
    into v_triggers_before
    from pg_catalog.pg_trigger v_trigger join pg_catalog.pg_class v_relation on v_relation.oid=v_trigger.tgrelid
    join pg_catalog.pg_namespace v_namespace on v_namespace.oid=v_relation.relnamespace
    where v_namespace.nspname in('public','economics_v2','group_feed_integrity','auth');
  execute v_new_ddl;
  if pg_catalog.to_regprocedure(v_signature) is distinct from v_expected_oid then
    raise exception 'Repair changed target signature/OID';
  end if;
  select pg_catalog.to_jsonb(v_proc)-'prosrc',pg_catalog.convert_to(v_proc.prosrc,'UTF8')
    into v_actual_metadata,v_actual_source from pg_catalog.pg_proc v_proc where v_proc.oid=v_expected_oid;
  if v_actual_metadata is distinct from v_expected_metadata or v_actual_source is distinct from v_new_source then
    raise exception 'Repair target metadata or complete source bytes changed unexpectedly';
  end if;
  select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
    'metadata',pg_catalog.to_jsonb(v_proc)-'prosrc','source_bytes',case when v_proc.oid<>v_expected_oid
      then pg_catalog.convert_to(v_proc.prosrc,'UTF8') end) order by v_proc.oid)
    into v_functions_after
    from pg_catalog.pg_proc v_proc join pg_catalog.pg_namespace v_namespace on v_namespace.oid=v_proc.pronamespace
    where v_namespace.nspname in('public','economics_v2','group_feed_integrity','auth');
  select pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
    'metadata',pg_catalog.to_jsonb(v_trigger),
    'definition_bytes',pg_catalog.convert_to(pg_catalog.pg_get_triggerdef(v_trigger.oid),'UTF8')) order by v_trigger.oid)
    into v_triggers_after
    from pg_catalog.pg_trigger v_trigger join pg_catalog.pg_class v_relation on v_relation.oid=v_trigger.tgrelid
    join pg_catalog.pg_namespace v_namespace on v_namespace.oid=v_relation.relnamespace
    where v_namespace.nspname in('public','economics_v2','group_feed_integrity','auth');
  if v_functions_after is distinct from v_functions_before or v_triggers_after is distinct from v_triggers_before then
    raise exception 'Repair changed another function/body/metadata or trigger; transaction must roll back';
  end if;
  raise notice 'Exact replacement installed; metadata/other function bytes/triggers preserved; NOT business proof';
end;
$sale_identifier_repair$;
commit;
