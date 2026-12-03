-- Private partial Group batch sale only. No wrapper, closing or individual branch.
-- One transaction owns source admission, fiscal rows, dispositions and completion.
create function economics_v2.record_group_meat_sale_nonclosing(
  p_granja_id uuid,p_operation_id uuid,p_period_id uuid,p_animal_ids uuid[],
  p_sold_on date,p_saleable_kg numeric,p_total_amount numeric,p_razon_baja_id uuid,p_notes text
) returns jsonb language plpgsql volatile security invoker set search_path='' as $$
declare
  v_actor uuid;
  v_ids uuid[];
  v_groups uuid[];
  v_periods uuid[];
  v_id uuid;
  v_sale_id uuid;
  v_baja_id uuid;
  v_event_id uuid;
  v_position bigint;
  v_quantity integer;
  v_version bigint;
  v_before numeric;
  v_replayed boolean;
  v_hash text;
  v_digest text;
  v_manifest text;
  v_context jsonb;
  v_contexts jsonb:='[]';
  v_dispositions jsonb:='[]';
  v_lineage jsonb;
  v_expected jsonb;
  v_result jsonb;
  v_original_period jsonb;
  v_original_entries jsonb;
  v_expected_rows jsonb:='{}';
  v_metrics jsonb;
  v_revenue numeric;
  v_kg numeric;
  v_cost numeric;
  v_operation economics_v2.group_occupancy_operations%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_animal public.animales%rowtype;
  v_member economics_v2.group_occupancy_memberships%rowtype;
  v_basis economics_v2.group_animal_acquisition_basis%rowtype;
  v_event economics_v2.group_occupancy_events%rowtype;
  v_sale public.venta_animal%rowtype;
  v_baja public.bajas_animales%rowtype;
  v_binding economics_v2.group_period_sale_bindings%rowtype;
  v_reason public.cat_razon_baja%rowtype;
begin
  v_actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  if p_operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_animal_ids is null or array_ndims(p_animal_ids) is distinct from 1
    or cardinality(p_animal_ids)<2 then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_ids',null);
  end if;
  -- Do not call the one-dimensional array helper until dimensionality is known.
  if array_position(p_animal_ids,null) is not null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_ids',null);
  end if;
  select array_agg(distinct id order by id) into v_ids from unnest(p_animal_ids) id;
  v_quantity:=cardinality(v_ids);
  if v_quantity<>cardinality(p_animal_ids) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_ids',null);
  end if;
  if p_sold_on is null or not isfinite(p_sold_on) or p_sold_on>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_period_id);
  end if;
  if p_saleable_kg is null or p_saleable_kg<=0 or p_saleable_kg in ('NaN','Infinity','-Infinity') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','saleable_kg',p_period_id);
  end if;
  if p_total_amount is null or p_total_amount<0 or p_total_amount in ('NaN','Infinity','-Infinity') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','total_amount',p_period_id);
  end if;
  if p_razon_baja_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','razon_baja_id',null);
  end if;
  v_hash:=encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'contract_version','group-economics.forward.v3','operation_domain','group-meat-sale-nonclosing.v1',
    'granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,'request',jsonb_build_object(
      'period_id',p_period_id,'animal_ids',v_ids,'sold_on',p_sold_on,'saleable_kg',p_saleable_kg,
      'total_amount',p_total_amount,'razon_baja_id',p_razon_baja_id,'notes',p_notes)))::text,'UTF8')),'hex');
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select * into v_operation from economics_v2.group_occupancy_operations
    where granja_id=p_granja_id and operation_id=p_operation_id for update;
  v_replayed:=found;
  if v_replayed then
    if v_operation.payload_hash is distinct from v_hash then
      perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation_id);
    end if;
    -- Only stored-data decoding is caught; business and trigger errors propagate.
    begin
      v_sale_id:=(v_operation.result->>'sale_id')::uuid;
      v_baja_id:=(v_operation.result->>'baja_id')::uuid;
      v_position:=(v_operation.result->>'event_position')::bigint;
    exception when data_exception then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end;
    if v_sale_id is null or v_baja_id is null or v_position is null or v_position<=0
      or v_operation.event_position is distinct from v_position
      or jsonb_typeof(v_operation.result->'dispositions') is distinct from 'array' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
  else
    if current_setting('transaction_isolation')<>'read committed' then
      perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
    end if;
    -- Discover the COMPLETE selected scope before any source validator takes locks.
    select array_agg(distinct id order by id) into v_periods from (
      select p_period_id id union select period_id from economics_v2.group_occupancy_memberships
        where granja_id=p_granja_id and animal_id=any(v_ids) and end_position is null) scope;
    select coalesce(array_agg(distinct id order by id),'{}'::uuid[]) into v_groups from (
      select grupo_id id from public.animales where granja_id=p_granja_id and id=any(v_ids) and grupo_id is not null
      union select group_id from economics_v2.group_occupancy_periods
        where granja_id=p_granja_id and id=any(v_periods)) scope;
    perform economics_v2.lock_group_writer_scope(p_granja_id,v_groups,v_ids,v_periods,p_sold_on);
    perform 1 from economics_v2.group_occupancy_memberships
      where granja_id=p_granja_id and (animal_id=any(v_ids) or period_id=any(v_periods)) order by id for update;
    perform 1 from economics_v2.group_occupancy_events
      where granja_id=p_granja_id and (animal_id=any(v_ids) or period_id=any(v_periods)) order by id for share;
    perform 1 from economics_v2.group_acquisition_basis_entries
      where granja_id=p_granja_id and animal_id=any(v_ids) order by id for share;
    if (select array_agg(distinct id order by id) from (
        select p_period_id id union select period_id from economics_v2.group_occupancy_memberships
          where granja_id=p_granja_id and animal_id=any(v_ids) and end_position is null) scope) is distinct from v_periods
      or (select coalesce(array_agg(distinct id order by id),'{}'::uuid[]) from (
        select grupo_id id from public.animales where granja_id=p_granja_id and id=any(v_ids) and grupo_id is not null
        union select group_id from economics_v2.group_occupancy_periods
          where granja_id=p_granja_id and id=any(v_periods)) scope) is distinct from v_groups then
      perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
    end if;
    select * into v_period from economics_v2.group_occupancy_periods where id=p_period_id and granja_id=p_granja_id;
    foreach v_id in array v_ids loop
      v_context:=economics_v2.validate_group_meat_nonclosing_source(p_granja_id,v_id,p_sold_on);
      if v_context->>'source_period_id' is distinct from p_period_id::text
        or v_context->>'group_id' is distinct from v_period.group_id::text
        or v_context->>'purpose_id' is distinct from v_period.purpose_id::text
        or (v_contexts<>'[]'::jsonb and v_context->'tipo_animal_id' is distinct from v_contexts->0->'tipo_animal_id') then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
      end if;
      if (v_context->'basis'->>'version')::bigint=9223372036854775807
        or not isfinite((v_context->'basis'->>'captured_at')::timestamptz)
        or (v_context->'basis'->>'version')::bigint is distinct from
          (select count(distinct operation_id) from economics_v2.group_occupancy_events where granja_id=p_granja_id
            and animal_id=v_id and action in ('transfer','purpose_change')) then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      v_contexts:=v_contexts||jsonb_build_array(v_context);
    end loop;
    if v_quantity>=(v_context->>'active_member_count')::bigint then
      perform economics_v2.raise_group_writer_error('23514','period_close_unfinalized_facts','period_id',p_period_id);
    end if;
    -- An open membership alone must not fabricate a surviving active animal.
    if exists(select 1 from economics_v2.group_occupancy_memberships m left join public.animales a on a.id=m.animal_id
      where m.period_id=p_period_id and m.end_position is null and (a.id is null or a.activo is distinct from true
        or a.baja_id is not null or a.granja_id is distinct from p_granja_id or a.grupo_id is distinct from v_period.group_id
        or a.proposito_id is distinct from v_period.purpose_id
        or a.tipo_animal_id is distinct from (v_context->>'tipo_animal_id')::uuid)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
    end if;
    select * into v_reason from public.cat_razon_baja
      where id=p_razon_baja_id and (granja_id=p_granja_id or granja_id is null) for share;
    if not found then
      perform economics_v2.raise_group_writer_error('42501','forbidden','razon_baja_id',p_razon_baja_id);
    end if;
    if v_reason.activo is distinct from true or v_reason.genera_ingreso is distinct from true then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','razon_baja_id',p_razon_baja_id);
    end if;
    v_original_period:=to_jsonb(v_period);
    select coalesce(jsonb_agg(to_jsonb(e) order by e.id),'[]'::jsonb) into v_original_entries
      from economics_v2.group_acquisition_basis_entries e where animal_id=any(v_ids);
    v_metrics:=economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id);
    v_sale_id:=gen_random_uuid(); v_baja_id:=gen_random_uuid();
    -- All refusals precede this single nontransactional issue and first DML.
    v_position:=nextval('economics_v2.group_economics_event_position_seq');
    insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
      values(p_granja_id,p_operation_id,v_hash,'{}',v_position) returning * into v_operation;
    if not found or v_operation.result is distinct from '{}'::jsonb or v_operation.payload_hash is distinct from v_hash
      or v_operation.event_position is distinct from v_position then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    insert into public.bajas_animales(id,granja_id,tipo_animal_id,razon_baja_id,fecha_baja,
      cantidad_animales,importe_total,notas,created_by)
      values(v_baja_id,p_granja_id,(v_context->>'tipo_animal_id')::uuid,p_razon_baja_id,p_sold_on,
        v_quantity,p_total_amount,p_notes,v_actor) returning * into v_baja;
    if not found then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    insert into public.venta_animal(id,granja_id,grupo_id,tipo_animal_id,animal_id,fecha_venta,precio,peso,
      created_by,baja_id,record_kind,quantity,total_amount)
      values(v_sale_id,p_granja_id,v_period.group_id,(v_context->>'tipo_animal_id')::uuid,null,p_sold_on,null,
        p_saleable_kg,v_actor,v_baja_id,'group',v_quantity,p_total_amount) returning * into v_sale;
    if not found then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    -- The placeholder is internal to the transaction and never a completed receipt.
    insert into economics_v2.group_period_sale_bindings(sale_id,granja_id,period_id,record_kind,quantity,
      saleable_kg,total_amount,source_digest) values(v_sale_id,p_granja_id,p_period_id,'group',v_quantity,
        p_saleable_kg,p_total_amount,'pending') returning * into v_binding;
    if not found then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
  end if;
  v_manifest:=economics_v2.canonical_group_request(jsonb_build_object('provenance_version','group-sale-disposition.v1',
    'sale_id',v_sale_id,'baja_id',v_baja_id,'period_id',p_period_id,'animal_ids',v_ids))::text;
  if not v_replayed then
    for v_context in select value from jsonb_array_elements(v_contexts) loop
      v_id:=(v_context->>'animal_id')::uuid;
      select * into v_animal from public.animales where id=v_id and granja_id=p_granja_id;
      v_expected:=(to_jsonb(v_animal)||jsonb_build_object('activo',false,'baja_id',v_baja_id))-'updated_at';
      update public.animales set activo=false,baja_id=v_baja_id where id=v_id and granja_id=p_granja_id returning * into v_animal;
      if not found or to_jsonb(v_animal)-'updated_at' is distinct from v_expected then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      v_expected_rows:=v_expected_rows||jsonb_build_object(v_id::text,jsonb_build_object('animal',to_jsonb(v_animal)));
      select * into v_member from economics_v2.group_occupancy_memberships where id=(v_context->>'membership_id')::uuid;
      v_expected:=to_jsonb(v_member)||jsonb_build_object('end_position',v_position,
        'position_span',int8range(v_member.start_position,v_position,'[)'));
      update economics_v2.group_occupancy_memberships set end_position=v_position where id=v_member.id returning * into v_member;
      if not found or to_jsonb(v_member) is distinct from v_expected then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      v_event_id:=gen_random_uuid();
      insert into economics_v2.group_occupancy_events(id,granja_id,period_id,membership_id,animal_id,event_position,
        effective_on,action,operation_id,sale_id,basis_transfer_id,reason)
        values(v_event_id,p_granja_id,p_period_id,v_member.id,v_id,v_position,p_sold_on,'exit',p_operation_id,
          v_sale_id,null,v_manifest) returning * into v_event;
      if not found or v_event.id is distinct from v_event_id then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      v_before:=(v_context->'basis'->>'remaining_basis')::numeric;
      v_version:=(v_context->'basis'->>'version')::bigint+1;
      v_expected:=v_context->'basis'||jsonb_build_object('remaining_basis',0,'status','disposed',
        'current_account_kind','disposed','current_period_id',null,'disposed_event_id',v_event_id,'version',v_version);
      update economics_v2.group_animal_acquisition_basis set remaining_basis=0,status='disposed',current_account_kind='disposed',
        current_period_id=null,disposed_event_id=v_event_id,version=v_version
        where granja_id=p_granja_id and animal_id=v_id returning * into v_basis;
      if not found or to_jsonb(v_basis) is distinct from v_expected then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
      end if;
      v_expected_rows:=jsonb_set(v_expected_rows,array[v_id::text],v_expected_rows->v_id::text||
        jsonb_build_object('membership',to_jsonb(v_member),'event',to_jsonb(v_event),'basis',to_jsonb(v_basis)));
      v_dispositions:=v_dispositions||jsonb_build_array(jsonb_build_object('animal_id',v_id,'membership_id',v_member.id,
        'exit_event_id',v_event_id,'basis_before',v_before,'basis_after',0,'state_version',v_version));
    end loop;
  else
    v_dispositions:=v_operation.result->'dispositions';
  end if;

  -- Shared durable verification: replay never validates current ACTIVE/OPEN state.
  select * into v_period from economics_v2.group_occupancy_periods where id=p_period_id and granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select * into v_sale from public.venta_animal where id=v_sale_id for share;
  if not found or row(v_sale.granja_id,v_sale.grupo_id,v_sale.animal_id,v_sale.fecha_venta,v_sale.precio,v_sale.peso,
    v_sale.created_by,v_sale.baja_id,v_sale.record_kind,v_sale.quantity,v_sale.total_amount)
    is distinct from row(p_granja_id,v_period.group_id,null::uuid,p_sold_on,null::numeric,p_saleable_kg,
      v_actor,v_baja_id,'group',v_quantity,p_total_amount) or not isfinite(v_sale.created_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  if not exists(select 1 from public.tipo_animal where id=v_sale.tipo_animal_id and granja_id=p_granja_id)
    or (not v_replayed and v_sale.tipo_animal_id is distinct from (v_contexts->0->>'tipo_animal_id')::uuid) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select * into v_baja from public.bajas_animales where id=v_baja_id for share;
  if not found or row(v_baja.granja_id,v_baja.tipo_animal_id,v_baja.razon_baja_id,v_baja.fecha_baja,
    v_baja.cantidad_animales,v_baja.importe_total,v_baja.notas,v_baja.created_by)
    is distinct from row(p_granja_id,v_sale.tipo_animal_id,p_razon_baja_id,p_sold_on,v_quantity,p_total_amount,p_notes,v_actor)
    or not isfinite(v_baja.created_at) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select * into v_binding from economics_v2.group_period_sale_bindings where sale_id=v_sale_id for update;
  if not found or row(v_binding.granja_id,v_binding.period_id,v_binding.record_kind,v_binding.quantity,
    v_binding.saleable_kg,v_binding.total_amount) is distinct from row(p_granja_id,p_period_id,'group',v_quantity,p_saleable_kg,p_total_amount)
    or not isfinite(v_binding.created_at) or jsonb_array_length(v_dispositions)<>v_quantity
    or (select count(*) from economics_v2.group_occupancy_events where sale_id=v_sale_id or
      (granja_id=p_granja_id and operation_id=p_operation_id))<>v_quantity then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  v_lineage:='[]';
  for v_context in select value from jsonb_array_elements(v_dispositions) with ordinality d(value,n) order by n loop
    begin
      v_id:=(v_context->>'animal_id')::uuid;
      v_event_id:=(v_context->>'exit_event_id')::uuid;
      v_version:=(v_context->>'state_version')::bigint;
      v_before:=(v_context->>'basis_before')::numeric;
    exception when data_exception then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end;
    if v_id is distinct from v_ids[jsonb_array_length(v_lineage)+1] or v_event_id is null
      or v_version is null or v_version<=0 or v_before is null or v_before<0 or v_before in ('NaN','Infinity','-Infinity') then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    select * into v_event from economics_v2.group_occupancy_events where id=v_event_id for share;
    if not found or row(v_event.granja_id,v_event.period_id,v_event.animal_id,v_event.event_position,
      v_event.effective_on,v_event.action,v_event.operation_id,v_event.sale_id,v_event.basis_transfer_id,v_event.reason)
      is distinct from row(p_granja_id,p_period_id,v_id,v_position,p_sold_on,'exit',p_operation_id,v_sale_id,null::uuid,v_manifest)
      or not isfinite(v_event.created_at) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    select * into v_member from economics_v2.group_occupancy_memberships where id=v_event.membership_id for share;
    if not found or row(v_member.granja_id,v_member.period_id,v_member.animal_id,v_member.end_position)
      is distinct from row(p_granja_id,p_period_id,v_id,v_position) or v_member.start_position>=v_position
      or not(v_member.position_span<@v_period.position_span)
      or (select count(*) from economics_v2.group_occupancy_events where membership_id=v_member.id
        and animal_id=v_id and granja_id=p_granja_id and period_id=p_period_id
        and event_position=v_member.start_position and action in ('enter','transfer','purpose_change'))<>1
      or v_context is distinct from jsonb_build_object('animal_id',v_id,'membership_id',v_member.id,
        'exit_event_id',v_event_id,'basis_before',v_before,'basis_after',0,'state_version',v_version)
      or v_version is distinct from (select count(distinct operation_id) from economics_v2.group_occupancy_events
        where granja_id=p_granja_id and animal_id=v_id and event_position<=v_position
          and action in ('transfer','purpose_change','exit','delete','reactivate'))
      or (select sum(signed_amount) from economics_v2.group_acquisition_basis_entries where granja_id=p_granja_id
        and animal_id=v_id and account_kind='period' and period_id=p_period_id) is distinct from v_before then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    if not v_replayed and (not exists(select 1 from public.animales a where a.id=v_id
        and to_jsonb(a)=v_expected_rows->v_id::text->'animal')
      or to_jsonb(v_member) is distinct from v_expected_rows->v_id::text->'membership'
      or to_jsonb(v_event) is distinct from v_expected_rows->v_id::text->'event'
      or not exists(select 1 from economics_v2.group_animal_acquisition_basis b where b.granja_id=p_granja_id
        and b.animal_id=v_id and to_jsonb(b)=v_expected_rows->v_id::text->'basis')) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    v_lineage:=v_lineage||jsonb_build_array(jsonb_build_object('animal_id',v_id,'membership',to_jsonb(v_member),
      'event',to_jsonb(v_event)||jsonb_build_object('created_at',to_char(v_event.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'))));
  end loop;
  -- Entire actual rows, changing ONLY the four typed created_at representations.
  v_digest:=encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'digest_version','group-meat-sale-source.v1',
    'sale',to_jsonb(v_sale)||jsonb_build_object('created_at',to_char(v_sale.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'baja',to_jsonb(v_baja)||jsonb_build_object('created_at',to_char(v_baja.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'binding',(to_jsonb(v_binding)-'source_digest')||jsonb_build_object('created_at',to_char(v_binding.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'dispositions',v_lineage))::text,'UTF8')),'hex');
  v_result:=jsonb_build_object('contract_version','group-economics.forward.v3','receipt_version','group-meat-sale-batch.v1',
    'operation_id',p_operation_id,'sale_id',v_sale_id,'baja_id',v_baja_id,'period_id',p_period_id,'group_id',v_period.group_id,
    'animal_ids',v_ids,'dispositions',v_dispositions,'sold_on',p_sold_on,'event_position',v_position,'record_kind','group',
    'quantity',v_quantity,'saleable_kg',p_saleable_kg,'total_amount',p_total_amount,'source_digest',v_digest,
    'source_status','open','snapshot_id',null,'replayed',false);
  if v_replayed then
    if v_binding.source_digest is distinct from v_digest or v_operation.result is distinct from v_result then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    return v_operation.result||jsonb_build_object('replayed',true);
  end if;
  v_expected:=to_jsonb(v_binding)||jsonb_build_object('source_digest',v_digest);
  update economics_v2.group_period_sale_bindings set source_digest=v_digest where sale_id=v_sale_id returning * into v_binding;
  if not found or to_jsonb(v_binding) is distinct from v_expected then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  v_revenue:=(v_metrics->>'animal_sale_revenue')::numeric+p_total_amount;
  v_kg:=(v_metrics->>'saleable_kg')::numeric+p_saleable_kg;
  v_cost:=(v_metrics->>'total_cost')::numeric;
  v_expected:=v_metrics||jsonb_build_object('active_animal_count',(v_metrics->>'active_animal_count')::bigint-v_quantity,
    'exited_animal_count',(v_metrics->>'exited_animal_count')::bigint+v_quantity,
    'sold_animal_count',(v_metrics->>'sold_animal_count')::numeric+v_quantity,'sale_count',(v_metrics->>'sale_count')::bigint+1,
    'saleable_kg',v_kg,'animal_sale_revenue',v_revenue,'profit',v_revenue-v_cost,'realized_price_per_kg',v_revenue/v_kg,
    'break_even_kg',case when v_revenue>0 then v_cost/(v_revenue/v_kg) end,
    'balance_per_animal',(v_revenue-v_cost)/(v_metrics->>'animal_count')::numeric);
  if economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id) is distinct from v_expected
    or to_jsonb(v_period) is distinct from v_original_period
    or (select to_jsonb(p) from economics_v2.group_occupancy_periods p where id=p_period_id) is distinct from v_original_period
    or (select coalesce(jsonb_agg(to_jsonb(e) order by e.id),'[]'::jsonb) from economics_v2.group_acquisition_basis_entries e
      where animal_id=any(v_ids)) is distinct from v_original_entries
    or not exists(select 1 from economics_v2.group_period_sale_bindings x where sale_id=v_sale_id and to_jsonb(x)=to_jsonb(v_binding))
    or not exists(select 1 from public.venta_animal s where id=v_sale_id and to_jsonb(s)=to_jsonb(v_sale))
    or not exists(select 1 from public.bajas_animales b where id=v_baja_id and to_jsonb(b)=to_jsonb(v_baja))
    or exists(select 1 from jsonb_each(v_expected_rows) r where
      not exists(select 1 from public.animales a where a.id=r.key::uuid and to_jsonb(a)=r.value->'animal')
      or not exists(select 1 from economics_v2.group_animal_acquisition_basis b
        where b.granja_id=p_granja_id and b.animal_id=r.key::uuid and to_jsonb(b)=r.value->'basis')
      or not exists(select 1 from economics_v2.group_occupancy_memberships m
        where m.id=(r.value->'membership'->>'id')::uuid and to_jsonb(m)=r.value->'membership')
      or not exists(select 1 from economics_v2.group_occupancy_events e
        where e.id=(r.value->'event'->>'id')::uuid and to_jsonb(e)=r.value->'event')) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  -- Completion LAST. In particular, no handler swallows AFTER-storage failures.
  update economics_v2.group_occupancy_operations set result=v_result
    where granja_id=p_granja_id and operation_id=p_operation_id returning * into v_operation;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select * into v_operation from economics_v2.group_occupancy_operations where granja_id=p_granja_id and operation_id=p_operation_id;
  if not found or v_operation.result is distinct from v_result or v_operation.payload_hash is distinct from v_hash
    or v_operation.event_position is distinct from v_position then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  return v_result;
end;
$$;

alter function economics_v2.record_group_meat_sale_nonclosing(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text) owner to postgres;
revoke all on function economics_v2.record_group_meat_sale_nonclosing(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)
  from public,anon,authenticated,service_role;
