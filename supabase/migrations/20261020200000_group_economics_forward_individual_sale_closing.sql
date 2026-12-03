-- Private final individual sale only. No public API, legacy writer or guard changes.
-- Complete unit: frozen fixture671 + this entire migration (including both helpers).
-- Durable inspection reconstructs history under CURRENT authorization, never by
-- impersonating the original actor or executing an old actor-bound sale producer.
create function economics_v2.inspect_group_sale_closing_receipt(
  p_granja_id uuid,p_period_id uuid,p_sale_id uuid,p_operation_id uuid,
  p_batch boolean,p_completed boolean
) returns jsonb language plpgsql volatile security invoker set search_path='' as $$
declare
  v_sale public.venta_animal%rowtype;
  v_baja public.bajas_animales%rowtype;
  v_binding economics_v2.group_period_sale_bindings%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_operation economics_v2.group_occupancy_operations%rowtype;
  v_snapshot economics_v2.group_meat_snapshots%rowtype;
  v_event economics_v2.group_occupancy_events%rowtype;
  v_member economics_v2.group_occupancy_memberships%rowtype;
  v_ids uuid[];
  v_lineage jsonb:='[]';
  v_dispositions jsonb:='[]';
  v_request jsonb;
  v_result jsonb;
  v_manifest text;
  v_hash text;
  v_digest text;
  v_before numeric;
  v_version bigint;
  v_old record;
  v_old_operation uuid;
  v_metric_keys text[]:=array['acquisition_cost','active_animal_count','animal_count','animal_sale_revenue',
    'balance_per_animal','break_even_kg','direct_expense_total','exited_animal_count','feed_cost',
    'feed_kg_total','feed_source_count','profit','realized_price_per_kg','sale_count','saleable_kg','sold_animal_count','total_cost'];
begin
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select * into v_operation from economics_v2.group_occupancy_operations
    where granja_id=p_granja_id and operation_id=p_operation_id for share;
  if not found or p_batch is null or p_completed is null or (p_batch and not p_completed)
    or v_operation.event_position is null or v_operation.event_position<=0 then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select * into v_period from economics_v2.group_occupancy_periods where id=p_period_id and granja_id=p_granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id); end if;
  select * into v_sale from public.venta_animal where id=p_sale_id for share;
  if not found or v_sale.granja_id is distinct from p_granja_id or v_sale.grupo_id is distinct from v_period.group_id
    or v_sale.record_kind is distinct from (case when p_batch then 'group' else 'individual' end)
    or v_sale.quantity is null or (p_batch and v_sale.quantity<2) or (not p_batch and v_sale.quantity<>1)
    or (p_batch and v_sale.animal_id is not null) or (not p_batch and v_sale.animal_id is null)
    or v_sale.precio is not null or v_sale.peso is null or v_sale.peso<=0 or v_sale.peso in ('NaN','Infinity','-Infinity')
    or v_sale.total_amount is null or v_sale.total_amount<0 or v_sale.total_amount in ('NaN','Infinity','-Infinity')
    or v_sale.created_by is null or not isfinite(v_sale.created_at) or not isfinite(v_sale.fecha_venta)
    or v_sale.fecha_venta<v_period.starts_on or not exists(select 1 from public.tipo_animal
      where id=v_sale.tipo_animal_id and granja_id=p_granja_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select * into v_baja from public.bajas_animales where id=v_sale.baja_id for share;
  if not found or row(v_baja.granja_id,v_baja.tipo_animal_id,v_baja.fecha_baja,v_baja.cantidad_animales,v_baja.importe_total,v_baja.created_by)
    is distinct from row(p_granja_id,v_sale.tipo_animal_id,v_sale.fecha_venta,v_sale.quantity,v_sale.total_amount,v_sale.created_by)
    or not isfinite(v_baja.created_at) or not exists(select 1 from public.cat_razon_baja
      where id=v_baja.razon_baja_id and (granja_id=p_granja_id or granja_id is null)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select * into v_binding from economics_v2.group_period_sale_bindings where sale_id=p_sale_id for share;
  if not found or row(v_binding.granja_id,v_binding.period_id,v_binding.record_kind,v_binding.quantity,v_binding.saleable_kg,v_binding.total_amount)
    is distinct from row(p_granja_id,p_period_id,v_sale.record_kind,v_sale.quantity,v_sale.peso,v_sale.total_amount)
    or not isfinite(v_binding.created_at) or (select count(*) from economics_v2.group_occupancy_events
      where sale_id=p_sale_id or (granja_id=p_granja_id and operation_id=p_operation_id))<>v_sale.quantity then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  select array_agg(distinct animal_id order by animal_id) into v_ids from economics_v2.group_occupancy_events where sale_id=p_sale_id;
  if cardinality(v_ids) is distinct from v_sale.quantity or (not p_batch and v_ids[1] is distinct from v_sale.animal_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  v_manifest:=economics_v2.canonical_group_request(jsonb_build_object('provenance_version',
    case when p_batch then 'group-sale-disposition.v1' else 'group-individual-sale-disposition.v1' end,
    'sale_id',p_sale_id,'baja_id',v_baja.id,'period_id',p_period_id)||jsonb_build_object(
    case when p_batch then 'animal_ids' else 'animal_id' end,case when p_batch then to_jsonb(v_ids) else to_jsonb(v_ids[1]) end))::text;
  for v_event in select * from economics_v2.group_occupancy_events where sale_id=p_sale_id order by animal_id for share loop
    select * into v_member from economics_v2.group_occupancy_memberships where id=v_event.membership_id for share;
    if not found or row(v_member.granja_id,v_member.period_id,v_member.animal_id,v_member.end_position)
      is distinct from row(p_granja_id,p_period_id,v_event.animal_id,v_operation.event_position)
      or v_member.start_position>=v_operation.event_position or not(v_member.position_span<@v_period.position_span)
      or row(v_event.granja_id,v_event.period_id,v_event.event_position,v_event.effective_on,v_event.action,v_event.operation_id,v_event.basis_transfer_id,v_event.reason)
      is distinct from row(p_granja_id,p_period_id,v_operation.event_position,v_sale.fecha_venta,'exit',p_operation_id,null::uuid,v_manifest)
      or not isfinite(v_event.created_at) or (select count(*) from economics_v2.group_occupancy_events e
        where e.membership_id=v_member.id and e.animal_id=v_event.animal_id and e.period_id=p_period_id and e.granja_id=p_granja_id
          and e.event_position=v_member.start_position and e.action in('enter','transfer','purpose_change')
          and isfinite(e.effective_on) and e.effective_on<=v_sale.fecha_venta)<>1 then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    select sum(signed_amount) into v_before from economics_v2.group_acquisition_basis_entries
      where granja_id=p_granja_id and animal_id=v_event.animal_id and account_kind='period' and period_id=p_period_id;
    select count(distinct operation_id) into v_version from economics_v2.group_occupancy_events
      where granja_id=p_granja_id and animal_id=v_event.animal_id and event_position<=v_operation.event_position
        and action in('transfer','purpose_change','exit','delete','reactivate');
    if v_before is null or v_before<0 or v_before in ('NaN','Infinity','-Infinity') or v_version<=0 then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    v_dispositions:=v_dispositions||jsonb_build_array(jsonb_build_object('animal_id',v_event.animal_id,'membership_id',v_member.id,
      'exit_event_id',v_event.id,'basis_before',v_before,'basis_after',0,'state_version',v_version));
    v_lineage:=v_lineage||jsonb_build_array(jsonb_build_object('animal_id',v_event.animal_id,'membership',to_jsonb(v_member),
      'event',to_jsonb(v_event)||jsonb_build_object('created_at',to_char(v_event.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'))));
  end loop;
  -- Whole typed rows; ONLY the four created_at representations are normalized.
  v_digest:=encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'digest_version',case when p_batch then 'group-meat-sale-source.v1' else 'group-meat-sale-individual-source.v1' end,
    'sale',to_jsonb(v_sale)||jsonb_build_object('created_at',to_char(v_sale.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'baja',to_jsonb(v_baja)||jsonb_build_object('created_at',to_char(v_baja.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'binding',(to_jsonb(v_binding)-'source_digest')||jsonb_build_object('created_at',to_char(v_binding.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')))
    ||jsonb_build_object(case when p_batch then 'dispositions' else 'disposition' end,
      case when p_batch then v_lineage else v_lineage->0 end))::text,'UTF8')),'hex');
  v_request:=jsonb_build_object('period_id',p_period_id,'sold_on',v_sale.fecha_venta,'saleable_kg',v_sale.peso,
    'total_amount',v_sale.total_amount,'razon_baja_id',v_baja.razon_baja_id,'notes',v_baja.notas)||jsonb_build_object(
    case when p_batch then 'animal_ids' else 'animal_id' end,case when p_batch then to_jsonb(v_ids) else to_jsonb(v_ids[1]) end);
  v_hash:=encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object('contract_version','group-economics.forward.v3',
    'operation_domain',case when p_batch then 'group-meat-sale-nonclosing.v1' else 'group-meat-sale-individual-closing.v1' end,
    'granja_id',p_granja_id,'actor_id',v_sale.created_by,'operation_id',p_operation_id,'request',v_request))::text,'UTF8')),'hex');
  if not p_batch then
    select * into v_snapshot from economics_v2.group_meat_snapshots where period_id=p_period_id and granja_id=p_granja_id for share;
    if not found or v_period.end_position is distinct from v_operation.event_position or v_period.closed_on is distinct from v_sale.fecha_venta
      or v_snapshot.snapshot_version is distinct from 'group-meat-snapshot.forward.v3' or not isfinite(v_snapshot.created_at)
      or jsonb_typeof(v_snapshot.payload) is distinct from 'object' or jsonb_typeof(v_snapshot.payload->'group_name') is distinct from 'string'
      or v_snapshot.payload->>'purpose_code' is distinct from 'carne' or jsonb_typeof(v_snapshot.payload->'metrics') is distinct from 'object' then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
    if (select count(*) from jsonb_object_keys(v_snapshot.payload))<>3
      or (select array_agg(k order by k) from jsonb_object_keys(v_snapshot.payload->'metrics') k) is distinct from v_metric_keys
      or v_snapshot.payload->'metrics' is distinct from economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id)
      or v_snapshot.payload->'metrics'->'active_animal_count' is distinct from '0'::jsonb
      or exists(select 1 from economics_v2.group_occupancy_memberships where period_id=p_period_id and end_position is null)
      or exists(select 1 from economics_v2.group_period_feed_allocations a left join public.mezcla m on m.id=a.mixture_id
        where a.period_id=p_period_id and (a.finalized_at is null or m.id is null or not group_feed_integrity.is_closed_feed_history(m))) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end if;
  end if;
  v_result:=jsonb_build_object('contract_version','group-economics.forward.v3','receipt_version',
    case when p_batch then 'group-meat-sale-batch.v1' else 'group-meat-sale-individual-closing.v1' end,
    'operation_id',p_operation_id,'sale_id',p_sale_id,'baja_id',v_baja.id,'period_id',p_period_id,'group_id',v_period.group_id,
    'sold_on',v_sale.fecha_venta,'event_position',v_operation.event_position,'record_kind',v_sale.record_kind,'quantity',v_sale.quantity,
    'saleable_kg',v_sale.peso,'total_amount',v_sale.total_amount,'source_digest',v_digest,
    'source_status',case when p_batch then 'open' else 'closed' end,'snapshot_id',v_snapshot.id,'replayed',false)
    ||case when p_batch then jsonb_build_object('animal_ids',v_ids,'dispositions',v_dispositions)
      else jsonb_build_object('animal_id',v_ids[1],'disposition',v_dispositions->0) end;
  if v_operation.payload_hash is distinct from v_hash
    or (p_completed and (v_operation.result is distinct from v_result or v_binding.source_digest is distinct from v_digest))
    or (not p_completed and (v_operation.result is distinct from '{}'::jsonb or v_binding.source_digest is distinct from 'pending')) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  if not p_batch then
    -- A final individual receipt also retains its prior batches on durable replay.
    -- The batch branch does not recurse and never requires the original actor JWT.
    for v_old in select sale_id,record_kind from economics_v2.group_period_sale_bindings
      where period_id=p_period_id and sale_id<>p_sale_id order by sale_id for share loop
      select operation_id into v_old_operation from economics_v2.group_occupancy_events where sale_id=v_old.sale_id order by id limit 1;
      if v_old.record_kind is distinct from 'group' or v_old_operation is null then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
      end if;
      perform economics_v2.inspect_group_sale_closing_receipt(p_granja_id,p_period_id,v_old.sale_id,v_old_operation,true,true);
    end loop;
  end if;
  return v_result;
end;
$$;

-- Read-only before/after observation, not an authorization token. Only the selected
-- animal/member/basis, current period, feed timestamps and newly generated rows are
-- excluded; the writer separately verifies EVERY excluded row against its exact delta.
create function economics_v2.inspect_group_sale_closing_retained(
  p_animals uuid[],p_periods uuid[],p_headers uuid[],p_animal_id uuid,p_period_id uuid,
  p_member_id uuid,p_operation_id uuid,p_sale_id uuid
) returns jsonb language sql stable security invoker set search_path='' as $$
  with sales as (
    select s.id from public.venta_animal s where s.id<>p_sale_id and (s.animal_id=any(p_animals)
      or s.grupo_id in(select group_id from economics_v2.group_occupancy_periods where id=any(p_periods))
      or exists(select 1 from economics_v2.group_period_sale_bindings b where b.sale_id=s.id and b.period_id=any(p_periods)))
  ) select jsonb_build_object(
    'groups',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from public.grupos r
      where r.id in(select group_id from economics_v2.group_occupancy_periods where id=any(p_periods))),
    'animals',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from public.animales r where r.id=any(p_animals) and r.id<>p_animal_id),
    'basis',(select coalesce(jsonb_agg(to_jsonb(r) order by r.animal_id),'[]') from economics_v2.group_animal_acquisition_basis r
      where r.animal_id=any(p_animals) and r.animal_id<>p_animal_id),
    'entries',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from economics_v2.group_acquisition_basis_entries r
      where r.animal_id=any(p_animals) or r.period_id=any(p_periods)),
    'members',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from economics_v2.group_occupancy_memberships r
      where (r.animal_id=any(p_animals) or r.period_id=any(p_periods)) and r.id<>p_member_id),
    'periods',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from economics_v2.group_occupancy_periods r
      where r.id=any(p_periods) and r.id<>p_period_id),
    'allocations',(select coalesce(jsonb_agg(case when r.period_id=p_period_id then to_jsonb(r)-'finalized_at'-'updated_at' else to_jsonb(r) end
      order by r.id),'[]') from economics_v2.group_period_feed_allocations r where r.period_id=any(p_periods) or r.mixture_id=any(p_headers)),
    'headers',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from public.mezcla r where r.id=any(p_headers)),
    'components',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from public.mezcla_comida r where r.mezcla_id=any(p_headers)),
    'food',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from public.comida r
      where r.id in(select comida_id from public.mezcla_comida where mezcla_id=any(p_headers))),
    'expenses',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from economics_v2.group_period_expenses r where r.period_id=any(p_periods)),
    'sales',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from public.venta_animal r where r.id in(select id from sales)),
    'bajas',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from public.bajas_animales r
      where r.id in(select baja_id from public.venta_animal where id in(select id from sales))),
    'bindings',(select coalesce(jsonb_agg(to_jsonb(r) order by r.sale_id),'[]') from economics_v2.group_period_sale_bindings r
      where (r.period_id=any(p_periods) or r.sale_id in(select id from sales)) and r.sale_id<>p_sale_id),
    'events',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from economics_v2.group_occupancy_events r
      where (r.animal_id=any(p_animals) or r.period_id=any(p_periods)) and r.operation_id is distinct from p_operation_id),
    'operations',(select coalesce(jsonb_agg(to_jsonb(r) order by r.granja_id,r.operation_id),'[]') from economics_v2.group_occupancy_operations r
      where r.operation_id<>p_operation_id and exists(select 1 from economics_v2.group_occupancy_events e
        where e.granja_id=r.granja_id and e.operation_id=r.operation_id and (e.animal_id=any(p_animals) or e.period_id=any(p_periods)))),
    'snapshots',(select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') from economics_v2.group_meat_snapshots r
      where r.period_id=any(p_periods) and r.period_id<>p_period_id));
$$;

create function economics_v2.record_group_meat_sale_individual_closing(
  p_granja_id uuid,p_operation_id uuid,p_period_id uuid,p_animal_id uuid,p_sold_on date,
  p_saleable_kg numeric,p_total_amount numeric,p_razon_baja_id uuid,p_notes text
) returns jsonb language plpgsql volatile security invoker set search_path='' as $$
declare
  v_actor uuid;
  v_animal public.animales%rowtype;
  v_group public.grupos%rowtype;
  v_period economics_v2.group_occupancy_periods%rowtype;
  v_member economics_v2.group_occupancy_memberships%rowtype;
  v_basis economics_v2.group_animal_acquisition_basis%rowtype;
  v_operation economics_v2.group_occupancy_operations%rowtype;
  v_snapshot economics_v2.group_meat_snapshots%rowtype;
  v_feed economics_v2.group_period_feed_allocations%rowtype;
  v_sale public.venta_animal%rowtype;
  v_baja public.bajas_animales%rowtype;
  v_binding economics_v2.group_period_sale_bindings%rowtype;
  v_event economics_v2.group_occupancy_events%rowtype;
  v_reason public.cat_razon_baja%rowtype;
  v_animals uuid[];
  v_periods uuid[];
  v_groups uuid[];
  v_headers uuid[];
  v_group_id uuid;
  v_member_id uuid;
  v_sale_id uuid;
  v_baja_id uuid;
  v_event_id uuid;
  v_id uuid;
  v_old_operation uuid;
  v_position bigint;
  v_version bigint;
  v_before numeric;
  v_revenue numeric;
  v_kg numeric;
  v_cost numeric;
  v_hash text;
  v_result jsonb;
  v_original jsonb;
  v_expected jsonb;
  v_metrics jsonb;
  v_retained jsonb;
  v_feed_rows jsonb:='[]';
  v_clock timestamptz;
begin
  v_actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  if p_operation_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null); end if;
  if p_period_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null); end if;
  if p_animal_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_id',null); end if;
  if p_sold_on is null or not isfinite(p_sold_on) or p_sold_on>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_period_id);
  end if;
  if p_saleable_kg is null or p_saleable_kg<=0 or p_saleable_kg in ('NaN','Infinity','-Infinity') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','saleable_kg',p_period_id);
  end if;
  if p_total_amount is null or p_total_amount<0 or p_total_amount in ('NaN','Infinity','-Infinity') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','total_amount',p_period_id);
  end if;
  if p_razon_baja_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','razon_baja_id',null); end if;
  v_hash:=encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object('contract_version','group-economics.forward.v3',
    'operation_domain','group-meat-sale-individual-closing.v1','granja_id',p_granja_id,'actor_id',v_actor,'operation_id',p_operation_id,
    'request',jsonb_build_object('period_id',p_period_id,'animal_id',p_animal_id,'sold_on',p_sold_on,'saleable_kg',p_saleable_kg,
      'total_amount',p_total_amount,'razon_baja_id',p_razon_baja_id,'notes',p_notes)))::text,'UTF8')),'hex');
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||p_granja_id::text,0));
  perform 1 from public.miembros_granja where granja_id=p_granja_id and user_id=v_actor for share;
  perform 1 from economics_v2.feature_flags where granja_id=p_granja_id for share;
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select * into v_operation from economics_v2.group_occupancy_operations where granja_id=p_granja_id and operation_id=p_operation_id for update;
  if found then
    if v_operation.payload_hash is distinct from v_hash then
      perform economics_v2.raise_group_writer_error('22023','operation_payload_conflict','operation_id',p_operation_id);
    end if;
    -- Only stored scalar decoding is caught; no business/trigger exception is caught.
    begin v_sale_id:=(v_operation.result->>'sale_id')::uuid;
    exception when data_exception then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
    end;
    v_result:=economics_v2.inspect_group_sale_closing_receipt(p_granja_id,p_period_id,v_sale_id,p_operation_id,false,true);
    return v_result||jsonb_build_object('replayed',true);
  end if;
  if current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  select * into v_period from economics_v2.group_occupancy_periods where id=p_period_id and granja_id=p_granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  select * into v_animal from public.animales where id=p_animal_id and granja_id=p_granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',p_animal_id); end if;
  if v_period.end_position is not null or v_period.closed_on is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  v_group_id:=v_period.group_id;
  -- Discover source Group history plus every affected animal's historical periods.
  select array_agg(distinct id order by id) into v_animals from (
    select id from public.animales where grupo_id=v_group_id union select m.animal_id
    from economics_v2.group_occupancy_memberships m join economics_v2.group_occupancy_periods p on p.id=m.period_id
      where p.group_id=v_group_id union select p_animal_id) scope;
  select array_agg(distinct id order by id) into v_periods from (
    select id from economics_v2.group_occupancy_periods where group_id=v_group_id union
    select period_id from economics_v2.group_occupancy_memberships where animal_id=any(v_animals)) scope;
  select array_agg(distinct id order by id) into v_groups from (
    select group_id id from economics_v2.group_occupancy_periods where id=any(v_periods) union
    select grupo_id from public.animales where id=any(v_animals) and grupo_id is not null) scope;
  foreach v_id in array v_groups loop
    perform 1 from public.grupos where id=v_id and granja_id=p_granja_id for update;
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_id); end if;
  end loop;
  perform 1 from public.animales where id=any(v_animals) order by id for update;
  perform 1 from economics_v2.group_occupancy_periods where id=any(v_periods) order by id for update;
  perform 1 from economics_v2.group_animal_acquisition_basis where animal_id=any(v_animals) order by animal_id for update;
  perform 1 from economics_v2.group_occupancy_memberships where animal_id=any(v_animals) or period_id=any(v_periods) order by id for update;
  perform 1 from economics_v2.group_occupancy_events where animal_id=any(v_animals) or period_id=any(v_periods) order by id for share;
  perform 1 from economics_v2.group_acquisition_basis_entries where animal_id=any(v_animals) or period_id=any(v_periods) order by id for share;
  perform 1 from economics_v2.group_occupancy_operations o where exists(select 1 from economics_v2.group_occupancy_events e
    where e.operation_id=o.operation_id and e.granja_id=o.granja_id and (e.animal_id=any(v_animals) or e.period_id=any(v_periods)))
    order by o.granja_id,o.operation_id for share;
  if (select array_agg(distinct id order by id) from (select id from public.animales where grupo_id=v_group_id union
      select m.animal_id from economics_v2.group_occupancy_memberships m join economics_v2.group_occupancy_periods p on p.id=m.period_id
      where p.group_id=v_group_id union select p_animal_id) scope) is distinct from v_animals
    or (select array_agg(distinct id order by id) from (select id from economics_v2.group_occupancy_periods where group_id=v_group_id union
      select period_id from economics_v2.group_occupancy_memberships where animal_id=any(v_animals)) scope) is distinct from v_periods
    or (select array_agg(distinct id order by id) from (select group_id id from economics_v2.group_occupancy_periods where id=any(v_periods) union
      select grupo_id from public.animales where id=any(v_animals) and grupo_id is not null) scope) is distinct from v_groups then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  select * into v_period from economics_v2.group_occupancy_periods where id=p_period_id;
  select * into v_animal from public.animales where id=p_animal_id;
  select * into v_group from public.grupos where id=v_group_id;
  if v_period.granja_id is distinct from p_granja_id or v_period.group_id is distinct from v_group_id then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if v_period.end_position is not null or v_period.closed_on is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  if v_animal.granja_id is distinct from p_granja_id or v_animal.grupo_id is distinct from v_group_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_animal.grupo_id);
  end if;
  if v_group.nombre is null or v_group.tipo_animal_id is distinct from v_animal.tipo_animal_id then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','group_id',v_group_id);
  end if;
  perform 1 from public.tipo_animal where id=v_animal.tipo_animal_id and granja_id=p_granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','tipo_animal_id',v_animal.tipo_animal_id); end if;
  perform 1 from public.cat_proposito_animal where id in(v_period.purpose_id,v_animal.proposito_id) order by id for share;
  if not exists(select 1 from public.cat_proposito_animal where id=v_period.purpose_id and granja_id=p_granja_id)
    or not exists(select 1 from public.cat_proposito_animal where id=v_animal.proposito_id and granja_id=p_granja_id)
    or v_animal.proposito_id is distinct from v_period.purpose_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',v_animal.proposito_id);
  end if;
  if exists(select 1 from public.cat_proposito_animal where id=v_period.purpose_id and codigo_calculo is distinct from 'carne') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  if v_animal.activo is distinct from true or v_animal.baja_id is not null
    or (select count(*) from economics_v2.group_occupancy_memberships where animal_id=p_animal_id and end_position is null)<>1 then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  select * into v_member from economics_v2.group_occupancy_memberships where animal_id=p_animal_id and period_id=p_period_id and end_position is null;
  if not found or v_member.granja_id is distinct from p_granja_id or not(v_member.position_span<@v_period.position_span) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  v_member_id:=v_member.id;
  if v_animal.fecha_adquisicion is null or not isfinite(v_animal.fecha_adquisicion) or not isfinite(v_period.starts_on)
    or v_animal.fecha_adquisicion>p_sold_on or v_period.starts_on>p_sold_on
    or exists(select 1 from economics_v2.group_occupancy_events where (animal_id=any(v_animals) or period_id=any(v_periods))
      and (not isfinite(effective_on) or effective_on>p_sold_on)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_period_id);
  end if;
  if (select count(*) from economics_v2.group_occupancy_memberships where period_id=p_period_id and end_position is null)<>1
    or exists(select 1 from public.animales a where a.grupo_id=v_group_id and a.proposito_id=v_period.purpose_id and a.activo
      and not exists(select 1 from economics_v2.group_occupancy_memberships m where m.period_id=p_period_id and m.animal_id=a.id and m.end_position is null)) then
    perform economics_v2.raise_group_writer_error('23514','period_close_unfinalized_facts','period_id',p_period_id);
  end if;
  -- Acquisition lineage is singular; sale lineage is deliberately inspected separately.
  foreach v_id in array v_animals loop
    select * into v_basis from economics_v2.group_animal_acquisition_basis where animal_id=v_id;
    if not found or v_basis.granja_id is distinct from p_granja_id or not isfinite(v_basis.captured_at)
      or v_basis.initial_basis is distinct from v_basis.source_cost
      or v_basis.version is distinct from (select count(distinct operation_id) from economics_v2.group_occupancy_events
        where animal_id=v_id and action in('transfer','purpose_change','exit','delete','reactivate'))
      or (v_basis.status='disposed' and (v_basis.remaining_basis<>0 or v_basis.current_account_kind<>'disposed'
        or v_basis.current_period_id is not null or not exists(select 1 from economics_v2.group_occupancy_events e
          where e.id=v_basis.disposed_event_id and e.granja_id=p_granja_id and e.animal_id=v_id and e.action in('exit','delete'))))
      or (v_basis.status='active' and (v_basis.remaining_basis is distinct from v_basis.initial_basis
        or v_basis.disposed_event_id is not null or v_basis.current_account_kind='disposed'
        or (select sum(signed_amount) from economics_v2.group_acquisition_basis_entries a where a.animal_id=v_id
          and a.account_kind=v_basis.current_account_kind and a.period_id is not distinct from v_basis.current_period_id)
            is distinct from v_basis.remaining_basis))
      or (select count(*) from economics_v2.group_acquisition_basis_entries where animal_id=v_id and entry_kind='initial')<>1
      or (select sum(signed_amount) from economics_v2.group_acquisition_basis_entries where animal_id=v_id and entry_kind='initial') is distinct from v_basis.initial_basis
      or (select sum(signed_amount) from economics_v2.group_acquisition_basis_entries where animal_id=v_id) is distinct from v_basis.initial_basis
      or exists(select 1 from economics_v2.group_acquisition_basis_entries a left join economics_v2.group_occupancy_events e on e.id=a.event_id
        left join economics_v2.group_occupancy_operations o on o.granja_id=a.granja_id and o.operation_id=a.operation_id
        where a.animal_id=v_id and (a.granja_id is distinct from p_granja_id or not isfinite(a.created_at)
          or e.granja_id is distinct from a.granja_id or e.animal_id is distinct from a.animal_id or e.operation_id is distinct from a.operation_id
          or o.result->>'contract_version' is distinct from 'group-economics.forward.v3' or o.result->'replayed' is distinct from 'false'::jsonb
          or o.result->'animal_id' is distinct from to_jsonb(v_id) or o.result->>'action' is distinct from e.action
          or o.result->'effective_on' is distinct from to_jsonb(e.effective_on) or o.result->'event_position' is distinct from to_jsonb(e.event_position)
          or o.event_position is distinct from e.event_position or e.basis_transfer_id is distinct from a.entry_pair_id
          or not coalesce(o.result->'basis_entry_ids' @> jsonb_build_array(a.id),false)
          or not coalesce(o.result->'membership_event_ids' @> jsonb_build_array(e.id),false)
          or (a.account_kind='period' and a.period_id is distinct from e.period_id)
          or (a.entry_kind='initial' and (e.action<>'enter' or a.entry_pair_id is not null or a.signed_amount<0))
          or (a.entry_kind<>'initial' and e.action is distinct from case when a.entry_kind like 'purpose_%' then 'purpose_change' else 'transfer' end)))
      or exists(select 1 from economics_v2.group_acquisition_basis_entries a where a.animal_id=v_id and a.entry_kind<>'initial'
        and (a.entry_pair_id is null or (select count(*) from economics_v2.group_acquisition_basis_entries q where q.entry_pair_id=a.entry_pair_id)<>2
          or (select sum(signed_amount) from economics_v2.group_acquisition_basis_entries q where q.entry_pair_id=a.entry_pair_id)<>0
          or exists(select 1 from economics_v2.group_acquisition_basis_entries q where q.entry_pair_id=a.entry_pair_id
            and row(q.granja_id,q.animal_id,q.operation_id) is distinct from row(a.granja_id,a.animal_id,a.operation_id))
          or (select count(*) from economics_v2.group_acquisition_basis_entries q where q.entry_pair_id=a.entry_pair_id
            and q.entry_kind in('transfer_in','purpose_in') and q.signed_amount>=0)<>1
          or (select count(*) from economics_v2.group_acquisition_basis_entries q where q.entry_pair_id=a.entry_pair_id
            and q.entry_kind in('transfer_out','purpose_out') and q.signed_amount<=0)<>1)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
  end loop;
  select * into v_basis from economics_v2.group_animal_acquisition_basis where animal_id=p_animal_id and granja_id=p_granja_id;
  if v_basis.status is distinct from 'active' or v_basis.current_account_kind is distinct from 'period'
    or v_basis.current_period_id is distinct from p_period_id or v_basis.disposed_event_id is not null
    or v_basis.remaining_basis is distinct from v_basis.initial_basis or v_basis.version=9223372036854775807
    or v_basis.version is distinct from (select count(distinct operation_id) from economics_v2.group_occupancy_events
      where animal_id=p_animal_id and action in('transfer','purpose_change'))
    or exists(select 1 from economics_v2.group_occupancy_events where animal_id=p_animal_id and action in('exit','delete','reactivate'))
    or (select sum(signed_amount) from economics_v2.group_acquisition_basis_entries
      where animal_id=p_animal_id and account_kind='period' and period_id=p_period_id) is distinct from v_basis.remaining_basis then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  if exists(select 1 from economics_v2.group_occupancy_events e left join economics_v2.group_occupancy_operations o
    on o.granja_id=e.granja_id and o.operation_id=e.operation_id where (e.animal_id=any(v_animals) or e.period_id=any(v_periods)) and e.sale_id is null
    and (e.granja_id is distinct from p_granja_id or not isfinite(e.created_at) or o.event_position is distinct from e.event_position
      or o.result->>'contract_version' is distinct from 'group-economics.forward.v3' or o.result->'animal_id' is distinct from to_jsonb(e.animal_id)
      or o.result->>'action' is distinct from e.action or o.result->'effective_on' is distinct from to_jsonb(e.effective_on)
      or o.result->'event_position' is distinct from to_jsonb(e.event_position) or o.result->'replayed' is distinct from 'false'::jsonb
      or not coalesce(o.result->'membership_event_ids' @> jsonb_build_array(e.id),false)))
    or exists(select 1 from economics_v2.group_occupancy_memberships m left join public.animales a on a.id=m.animal_id
      where m.period_id=p_period_id and (m.granja_id is distinct from p_granja_id or a.granja_id is distinct from p_granja_id
        or not(m.position_span<@v_period.position_span) or (select count(*) from economics_v2.group_occupancy_events e
          where e.membership_id=m.id and e.animal_id=m.animal_id and e.period_id=m.period_id and e.granja_id=m.granja_id
            and e.event_position=m.start_position and e.action in('enter','transfer','purpose_change'))<>1)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  select * into v_reason from public.cat_razon_baja where id=p_razon_baja_id and (granja_id=p_granja_id or granja_id is null) for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','razon_baja_id',p_razon_baja_id); end if;
  if v_reason.activo is distinct from true or v_reason.genera_ingreso is distinct from true then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','razon_baja_id',p_razon_baja_id);
  end if;
  -- Complete factual locks, including misbound allocations and unbound legacy sales.
  perform 1 from economics_v2.group_period_feed_allocations a where a.period_id=any(v_periods)
    or exists(select 1 from public.mezcla m where m.id=a.mixture_id and m.grupo_id=any(v_groups)) order by a.id for update;
  select coalesce(array_agg(id order by id),'{}'::uuid[]) into v_headers from public.mezcla m where m.grupo_id=any(v_groups)
    or exists(select 1 from economics_v2.group_period_feed_allocations a where a.period_id=any(v_periods) and a.mixture_id=m.id);
  perform 1 from public.mezcla where id=any(v_headers) order by id for update;
  perform 1 from public.mezcla_comida where mezcla_id=any(v_headers) order by id for update;
  perform 1 from public.comida where id in(select comida_id from public.mezcla_comida where mezcla_id=any(v_headers)) order by id for update;
  perform 1 from public.cat_comida where id in(select c.cat_comida_id from public.comida c join public.mezcla_comida mc on mc.comida_id=c.id
    where mc.mezcla_id=any(v_headers)) order by id for share;
  perform 1 from economics_v2.group_period_expenses where period_id=any(v_periods) order by id for update;
  perform 1 from economics_v2.group_period_sale_bindings b where b.period_id=any(v_periods)
    or exists(select 1 from public.venta_animal s where s.id=b.sale_id and (s.grupo_id=any(v_groups) or s.animal_id=any(v_animals))) order by b.sale_id for update;
  perform 1 from public.venta_animal s where s.grupo_id=any(v_groups) or s.animal_id=any(v_animals)
    or exists(select 1 from economics_v2.group_period_sale_bindings b where b.sale_id=s.id and b.period_id=any(v_periods)) order by s.id for update;
  perform 1 from public.bajas_animales b where exists(select 1 from public.venta_animal s where s.baja_id=b.id
    and (s.grupo_id=any(v_groups) or s.animal_id=any(v_animals) or exists(select 1 from economics_v2.group_period_sale_bindings x
      where x.sale_id=s.id and x.period_id=any(v_periods)))) order by b.id for share;
  perform 1 from economics_v2.group_meat_snapshots where period_id=any(v_periods) order by id for share;
  perform 1 from group_feed_integrity.fences where scope='purpose' and entity_id=v_period.purpose_id for update;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  perform 1 from group_feed_integrity.fences where scope='group' and entity_id=v_group_id for update;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  if (select coalesce(array_agg(id order by id),'{}'::uuid[]) from public.mezcla m where m.grupo_id=any(v_groups)
    or exists(select 1 from economics_v2.group_period_feed_allocations a where a.period_id=any(v_periods) and a.mixture_id=m.id))
      is distinct from v_headers then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if exists(select 1 from economics_v2.group_meat_snapshots where period_id=p_period_id)
    or exists(select 1 from public.mezcla m where m.grupo_id=v_group_id and not group_feed_integrity.is_closed_feed_history(m)
      and not exists(select 1 from economics_v2.group_period_feed_allocations a where a.period_id=p_period_id and a.mixture_id=m.id and a.granja_id=p_granja_id))
    or exists(select 1 from economics_v2.group_period_expenses where period_id=p_period_id
      and (granja_id<>p_granja_id or not isfinite(occurred_on) or occurred_on<v_period.starts_on or not isfinite(created_at) or not isfinite(updated_at)))
    or exists(select 1 from public.venta_animal s where (s.grupo_id=any(v_groups) or s.animal_id=any(v_animals))
      and not exists(select 1 from economics_v2.group_period_sale_bindings b where b.sale_id=s.id and b.granja_id=p_granja_id and b.period_id=any(v_periods)))
    or exists(select 1 from economics_v2.group_occupancy_events e where (e.animal_id=any(v_animals) or e.period_id=any(v_periods))
      and e.sale_id is not null and not exists(select 1 from economics_v2.group_period_sale_bindings b
        where b.sale_id=e.sale_id and b.period_id=e.period_id and b.granja_id=e.granja_id and b.period_id=any(v_periods))) then
    perform economics_v2.raise_group_writer_error('23514','period_close_unfinalized_facts','period_id',p_period_id);
  end if;
  if exists(select 1 from economics_v2.group_period_expenses where period_id=p_period_id and occurred_on>p_sold_on)
    or exists(select 1 from public.mezcla m where m.grupo_id=v_group_id and not group_feed_integrity.is_closed_feed_history(m)
      and (m.fecha_inicio>p_sold_on or m.fecha_termino>p_sold_on))
    or exists(select 1 from public.venta_animal where (grupo_id=any(v_groups) or animal_id=any(v_animals)) and fecha_venta>p_sold_on) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_period_id);
  end if;
  for v_binding in select * from economics_v2.group_period_sale_bindings where period_id=any(v_periods) order by sale_id loop
    select operation_id into v_old_operation from economics_v2.group_occupancy_events where sale_id=v_binding.sale_id order by id limit 1;
    if v_old_operation is null then perform economics_v2.raise_group_writer_error('23514','period_close_unfinalized_facts','period_id',p_period_id); end if;
    perform economics_v2.inspect_group_sale_closing_receipt(p_granja_id,v_binding.period_id,v_binding.sale_id,v_old_operation,v_binding.record_kind='group',true);
  end loop;
  -- Sale inspectors run FIRST so a corrupted batch member reports its historical op.
  if exists(select 1 from economics_v2.group_occupancy_memberships m where m.period_id=p_period_id and m.end_position is not null
    and (select count(*) from economics_v2.group_occupancy_events e where e.membership_id=m.id and e.animal_id=m.animal_id
      and e.period_id=m.period_id and e.granja_id=m.granja_id and e.event_position=m.end_position
      and e.action in('exit','delete','transfer','purpose_change'))<>1) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  for v_feed in select * from economics_v2.group_period_feed_allocations where period_id=p_period_id order by id loop
    perform economics_v2.validate_group_feed_allocation_for_close(p_granja_id,p_period_id,v_feed.id);
  end loop;
  if economics_v2.assert_group_writer_actor(p_granja_id) is distinct from v_actor then
    perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_granja_id);
  end if;
  v_before:=v_basis.remaining_basis; v_version:=v_basis.version+1;
  if (select last_value from economics_v2.group_economics_event_position_seq)<(select coalesce(max(event_position),0)
    from economics_v2.group_occupancy_events where animal_id=any(v_animals) or period_id=any(v_periods)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  v_sale_id:=gen_random_uuid(); v_baja_id:=gen_random_uuid(); v_event_id:=gen_random_uuid();
  v_retained:=economics_v2.inspect_group_sale_closing_retained(v_animals,v_periods,v_headers,p_animal_id,p_period_id,v_member_id,p_operation_id,v_sale_id);
  v_metrics:=economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id);
  v_revenue:=(v_metrics->>'animal_sale_revenue')::numeric+p_total_amount;
  v_kg:=(v_metrics->>'saleable_kg')::numeric+p_saleable_kg; v_cost:=(v_metrics->>'total_cost')::numeric;
  v_metrics:=v_metrics||jsonb_build_object('active_animal_count',0,'exited_animal_count',(v_metrics->>'exited_animal_count')::bigint+1,
    'sold_animal_count',(v_metrics->>'sold_animal_count')::numeric+1,'sale_count',(v_metrics->>'sale_count')::bigint+1,
    'saleable_kg',v_kg,'animal_sale_revenue',v_revenue,'profit',v_revenue-v_cost,'realized_price_per_kg',v_revenue/v_kg,
    'break_even_kg',case when v_revenue>0 then v_cost/(v_revenue/v_kg) end,
    'balance_per_animal',(v_revenue-v_cost)/(v_metrics->>'animal_count')::numeric);
  -- ALL admission above precedes this one nontransactional position and first DML.
  v_position:=nextval('economics_v2.group_economics_event_position_seq');
  insert into economics_v2.group_occupancy_operations(granja_id,operation_id,payload_hash,result,event_position)
    values(p_granja_id,p_operation_id,v_hash,'{}',v_position) returning * into v_operation;
  if not found or v_operation.payload_hash is distinct from v_hash or v_operation.result is distinct from '{}'::jsonb
    or v_operation.event_position is distinct from v_position then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  insert into public.bajas_animales(id,granja_id,tipo_animal_id,razon_baja_id,fecha_baja,cantidad_animales,importe_total,notas,created_by)
    values(v_baja_id,p_granja_id,v_animal.tipo_animal_id,p_razon_baja_id,p_sold_on,1,p_total_amount,p_notes,v_actor) returning * into v_baja;
  if not found or row(v_baja.id,v_baja.granja_id,v_baja.tipo_animal_id,v_baja.razon_baja_id,v_baja.fecha_baja,
      v_baja.cantidad_animales,v_baja.importe_total,v_baja.notas,v_baja.created_by)
    is distinct from row(v_baja_id,p_granja_id,v_animal.tipo_animal_id,p_razon_baja_id,p_sold_on,1,p_total_amount,p_notes,v_actor) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  insert into public.venta_animal(id,granja_id,grupo_id,tipo_animal_id,animal_id,fecha_venta,precio,peso,created_by,baja_id,record_kind,quantity,total_amount)
    values(v_sale_id,p_granja_id,v_group_id,v_animal.tipo_animal_id,p_animal_id,p_sold_on,null,p_saleable_kg,v_actor,v_baja_id,'individual',1,p_total_amount)
    returning * into v_sale;
  if not found or row(v_sale.id,v_sale.granja_id,v_sale.grupo_id,v_sale.tipo_animal_id,v_sale.animal_id,v_sale.fecha_venta,
      v_sale.precio,v_sale.peso,v_sale.created_by,v_sale.baja_id,v_sale.record_kind,v_sale.quantity,v_sale.total_amount)
    is distinct from row(v_sale_id,p_granja_id,v_group_id,v_animal.tipo_animal_id,p_animal_id,p_sold_on,
      null::numeric,p_saleable_kg,v_actor,v_baja_id,'individual',1,p_total_amount) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  insert into economics_v2.group_period_sale_bindings(sale_id,granja_id,period_id,record_kind,quantity,saleable_kg,total_amount,source_digest)
    values(v_sale_id,p_granja_id,p_period_id,'individual',1,p_saleable_kg,p_total_amount,'pending') returning * into v_binding;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id); end if;
  v_original:=to_jsonb(v_animal);
  update public.animales set activo=false,baja_id=v_baja_id where id=p_animal_id and granja_id=p_granja_id returning * into v_animal;
  if not found or to_jsonb(v_animal)-'updated_at' is distinct from (v_original||jsonb_build_object('activo',false,'baja_id',v_baja_id))-'updated_at' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  v_expected:=to_jsonb(v_member)||jsonb_build_object('end_position',v_position,'position_span',int8range(v_member.start_position,v_position,'[)'));
  update economics_v2.group_occupancy_memberships set end_position=v_position where id=v_member_id returning * into v_member;
  if not found or to_jsonb(v_member) is distinct from v_expected then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  insert into economics_v2.group_occupancy_events(id,granja_id,period_id,membership_id,animal_id,event_position,effective_on,action,operation_id,sale_id,reason)
    values(v_event_id,p_granja_id,p_period_id,v_member_id,p_animal_id,v_position,p_sold_on,'exit',p_operation_id,v_sale_id,
      economics_v2.canonical_group_request(jsonb_build_object('provenance_version','group-individual-sale-disposition.v1',
        'sale_id',v_sale_id,'baja_id',v_baja_id,'period_id',p_period_id,'animal_id',p_animal_id))::text) returning * into v_event;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id); end if;
  v_expected:=to_jsonb(v_basis)||jsonb_build_object('remaining_basis',0,'status','disposed','current_account_kind','disposed',
    'current_period_id',null,'disposed_event_id',v_event_id,'version',v_version);
  update economics_v2.group_animal_acquisition_basis set remaining_basis=0,status='disposed',current_account_kind='disposed',
    current_period_id=null,disposed_event_id=v_event_id,version=v_version where granja_id=p_granja_id and animal_id=p_animal_id returning * into v_basis;
  if not found or to_jsonb(v_basis) is distinct from v_expected then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  -- Still OPEN during actual captured-source reinspection and feed finalization.
  v_clock:=clock_timestamp();
  for v_feed in select * from economics_v2.group_period_feed_allocations where period_id=p_period_id order by id loop
    perform economics_v2.validate_group_feed_allocation_for_close(p_granja_id,p_period_id,v_feed.id);
    v_expected:=to_jsonb(v_feed)||jsonb_build_object('finalized_at',v_clock,'updated_at',v_clock);
    update economics_v2.group_period_feed_allocations set finalized_at=v_clock,updated_at=v_clock where id=v_feed.id returning * into v_feed;
    if not found or to_jsonb(v_feed) is distinct from v_expected then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','allocation_id',v_feed.id);
    end if;
    v_feed_rows:=v_feed_rows||jsonb_build_array(to_jsonb(v_feed));
  end loop;
  v_expected:=to_jsonb(v_period)||jsonb_build_object('closed_on',p_sold_on,'end_position',v_position,'position_span',int8range(v_period.start_position,v_position,'[)'));
  update economics_v2.group_occupancy_periods set closed_on=p_sold_on,end_position=v_position where id=p_period_id returning * into v_period;
  if not found or to_jsonb(v_period) is distinct from v_expected
    or economics_v2.calculate_group_period_live_metrics(p_granja_id,p_period_id) is distinct from v_metrics then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  insert into economics_v2.group_meat_snapshots(period_id,granja_id,snapshot_version,payload)
    values(p_period_id,p_granja_id,'group-meat-snapshot.forward.v3',jsonb_build_object('group_name',v_group.nombre,'purpose_code','carne','metrics',v_metrics))
    returning * into v_snapshot;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  v_result:=economics_v2.inspect_group_sale_closing_receipt(p_granja_id,p_period_id,v_sale_id,p_operation_id,false,false);
  if v_result->'disposition' is distinct from jsonb_build_object('animal_id',p_animal_id,'membership_id',v_member_id,
    'exit_event_id',v_event_id,'basis_before',v_before,'basis_after',0,'state_version',v_version) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  v_expected:=to_jsonb(v_binding)||jsonb_build_object('source_digest',v_result->>'source_digest');
  update economics_v2.group_period_sale_bindings set source_digest=v_result->>'source_digest' where sale_id=v_sale_id returning * into v_binding;
  if not found or to_jsonb(v_binding) is distinct from v_expected then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  if economics_v2.inspect_group_sale_closing_retained(v_animals,v_periods,v_headers,p_animal_id,p_period_id,v_member_id,p_operation_id,v_sale_id) is distinct from v_retained
    or not exists(select 1 from public.animales a where a.id=p_animal_id and to_jsonb(a)=to_jsonb(v_animal))
    or not exists(select 1 from economics_v2.group_animal_acquisition_basis b where b.animal_id=p_animal_id and b.granja_id=p_granja_id and to_jsonb(b)=to_jsonb(v_basis))
    or not exists(select 1 from economics_v2.group_occupancy_memberships m where m.id=v_member_id and to_jsonb(m)=to_jsonb(v_member))
    or not exists(select 1 from economics_v2.group_occupancy_periods p where p.id=p_period_id and to_jsonb(p)=to_jsonb(v_period))
    or not exists(select 1 from economics_v2.group_occupancy_events e where e.id=v_event_id and to_jsonb(e)=to_jsonb(v_event))
    or not exists(select 1 from public.venta_animal s where s.id=v_sale_id and to_jsonb(s)=to_jsonb(v_sale))
    or not exists(select 1 from public.bajas_animales b where b.id=v_baja_id and to_jsonb(b)=to_jsonb(v_baja))
    or not exists(select 1 from economics_v2.group_period_sale_bindings b where b.sale_id=v_sale_id and to_jsonb(b)=to_jsonb(v_binding))
    or not exists(select 1 from economics_v2.group_meat_snapshots s where s.id=v_snapshot.id and to_jsonb(s)=to_jsonb(v_snapshot))
    or (select coalesce(jsonb_agg(to_jsonb(a) order by a.id),'[]'::jsonb) from economics_v2.group_period_feed_allocations a where a.period_id=p_period_id) is distinct from v_feed_rows
    or exists(select 1 from public.mezcla m where m.grupo_id=v_group_id and not group_feed_integrity.is_closed_feed_history(m)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  -- Completion LAST. No exception handler can swallow an AFTER-storage fault.
  update economics_v2.group_occupancy_operations set result=v_result where granja_id=p_granja_id and operation_id=p_operation_id returning * into v_operation;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id); end if;
  if economics_v2.inspect_group_sale_closing_receipt(p_granja_id,p_period_id,v_sale_id,p_operation_id,false,true) is distinct from v_result
    or economics_v2.inspect_group_sale_closing_retained(v_animals,v_periods,v_headers,p_animal_id,p_period_id,v_member_id,p_operation_id,v_sale_id) is distinct from v_retained
    or not exists(select 1 from public.animales a where a.id=p_animal_id and to_jsonb(a)=to_jsonb(v_animal))
    or not exists(select 1 from economics_v2.group_animal_acquisition_basis b where b.animal_id=p_animal_id and b.granja_id=p_granja_id and to_jsonb(b)=to_jsonb(v_basis))
    or not exists(select 1 from economics_v2.group_occupancy_memberships m where m.id=v_member_id and to_jsonb(m)=to_jsonb(v_member))
    or not exists(select 1 from economics_v2.group_occupancy_periods p where p.id=p_period_id and to_jsonb(p)=to_jsonb(v_period))
    or not exists(select 1 from economics_v2.group_occupancy_events e where e.id=v_event_id and to_jsonb(e)=to_jsonb(v_event))
    or not exists(select 1 from public.venta_animal s where s.id=v_sale_id and to_jsonb(s)=to_jsonb(v_sale))
    or not exists(select 1 from public.bajas_animales b where b.id=v_baja_id and to_jsonb(b)=to_jsonb(v_baja))
    or not exists(select 1 from economics_v2.group_period_sale_bindings b where b.sale_id=v_sale_id and to_jsonb(b)=to_jsonb(v_binding))
    or not exists(select 1 from economics_v2.group_meat_snapshots s where s.id=v_snapshot.id and to_jsonb(s)=to_jsonb(v_snapshot))
    or (select coalesce(jsonb_agg(to_jsonb(a) order by a.id),'[]'::jsonb) from economics_v2.group_period_feed_allocations a where a.period_id=p_period_id) is distinct from v_feed_rows then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','operation_id',p_operation_id);
  end if;
  return v_result;
end;
$$;

alter function economics_v2.inspect_group_sale_closing_receipt(uuid,uuid,uuid,uuid,boolean,boolean) owner to postgres;
revoke all on function economics_v2.inspect_group_sale_closing_receipt(uuid,uuid,uuid,uuid,boolean,boolean) from public,anon,authenticated,service_role;
alter function economics_v2.inspect_group_sale_closing_retained(uuid[],uuid[],uuid[],uuid,uuid,uuid,uuid,uuid) owner to postgres;
revoke all on function economics_v2.inspect_group_sale_closing_retained(uuid[],uuid[],uuid[],uuid,uuid,uuid,uuid,uuid) from public,anon,authenticated,service_role;
alter function economics_v2.record_group_meat_sale_individual_closing(uuid,uuid,uuid,uuid,date,numeric,numeric,uuid,text) owner to postgres;
revoke all on function economics_v2.record_group_meat_sale_individual_closing(uuid,uuid,uuid,uuid,date,numeric,numeric,uuid,text) from public,anon,authenticated,service_role;
