-- Private current-source read only; parent-controlled Sandbox installation.
-- Contract: frozen group_economics_posture_feed_source_test.sql, unchanged440.
-- Existing canonical_group_request(jsonb) declaration/body17 lines is charged
-- separately to the complete producer280 budget; no new helper or hidden DDL.
-- STABLE uses one calling-statement snapshot for authorization and every source.
-- UTC to_jsonb preserves the frozen +00:00 representation, not fixed-width Z.
-- No row/advisory locks, DML, sequence calls, Cycle, occupancy or population reads.
begin;

create function economics_v2.read_group_posture_feed_source(
  p_granja_id uuid, p_period_id uuid
) returns jsonb language plpgsql stable security invoker
set search_path = '' set timezone = 'UTC' as $$
declare
  v_actor uuid := auth.uid();
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_group public.grupos%rowtype;
  v_purpose public.cat_proposito_animal%rowtype;
  v_mixture public.mezcla%rowtype;
  v_link record;
  v_components jsonb := '[]';
  v_snapshot jsonb;
  v_count integer := 0;
  v_quantity numeric := 0;
  v_cost numeric := 0;
  v_state text := '42501';
  v_code text := 'forbidden';
  v_field text := 'granja_id';
  v_entity uuid;
begin
  -- A single refusal exit keeps exact reader errors without a VOLATILE helper.
  <<read_source>>
  begin
    if v_actor is not null and p_granja_id is null then
      v_state := '22023'; v_code := 'invalid_request'; exit read_source;
    end if;
    if v_actor is null or not exists (
      select 1 from public.granjas farm
      join economics_v2.feature_flags flag on flag.granja_id=farm.id and flag.economics_v2_enabled
      left join public.miembros_granja member on member.granja_id=farm.id and member.user_id=v_actor
      where farm.id=p_granja_id
        and (farm.owner_id=v_actor or member.rol::text in ('owner','editor','viewer'))
    ) then exit read_source; end if;

    v_field := 'period_id'; v_entity := p_period_id;
    if p_period_id is null then
      v_state := '22023'; v_code := 'invalid_request'; exit read_source;
    end if;
    select p.* into v_period from economics_v2.group_posture_financial_periods p
    where p.id=p_period_id and p.granja_id=p_granja_id;
    if not found then exit read_source; end if;

    v_field := 'group_id'; v_entity := v_period.group_id;
    select g.* into v_group from public.grupos g
    where g.id=v_period.group_id and g.granja_id=p_granja_id;
    if not found or not exists (select 1 from public.tipo_animal t
      where t.id=v_group.tipo_animal_id and t.granja_id=p_granja_id) then exit read_source; end if;
    v_field := 'purpose_id'; v_entity := v_period.purpose_id;
    select c.* into v_purpose from public.cat_proposito_animal c
    where c.id=v_period.purpose_id and c.granja_id=p_granja_id;
    if not found then exit read_source; end if;
    if v_purpose.codigo_calculo is distinct from 'postura' then
      v_state := '22023'; v_code := 'invalid_request'; exit read_source;
    end if;
    v_field := 'mixture_id'; v_entity := v_period.mixture_id;
    select m.* into v_mixture from public.mezcla m
    where m.id=v_period.mixture_id and m.granja_id=p_granja_id;
    if not found then exit read_source; end if;

    v_state := '22023'; v_code := 'invalid_request'; v_field := 'occurred_on';
    if v_mixture.fecha_inicio is null or not pg_catalog.isfinite(v_mixture.fecha_inicio)
      or v_mixture.fecha_inicio>current_date
      or (v_mixture.fecha_termino is not null and (not pg_catalog.isfinite(v_mixture.fecha_termino)
        or v_mixture.fecha_termino<v_mixture.fecha_inicio or v_mixture.fecha_termino>current_date)) then
      exit read_source;
    end if;
    v_state := '23514'; v_code := 'invariant_violation';
    v_field := 'period_id'; v_entity := v_period.id;
    if v_period.starts_on is null or not pg_catalog.isfinite(v_period.starts_on)
      or v_period.starts_on>current_date
      or v_mixture.fecha_inicio is distinct from v_period.starts_on
      or v_mixture.grupo_id is distinct from v_period.group_id
      or v_period.created_at is null or v_period.updated_at is null
      or not pg_catalog.isfinite(v_period.created_at) or not pg_catalog.isfinite(v_period.updated_at)
      or v_period.updated_at<v_period.created_at then exit read_source; end if;
    if v_period.status='open' then
      if v_period.ends_on is not null or v_period.production_closed_on is not null
        or v_mixture.fecha_termino>v_period.starts_on then exit read_source; end if;
    elsif v_period.status='production_closed' then
      if v_period.ends_on is null or not pg_catalog.isfinite(v_period.ends_on)
        or v_period.ends_on<=v_period.starts_on or v_period.ends_on>current_date
        or v_period.production_closed_on is null
        or not pg_catalog.isfinite(v_period.production_closed_on) then exit read_source; end if;
      if v_period.production_closed_on is distinct from v_period.ends_on-1 then exit read_source; end if;
      -- First financial close is retained; a later valid source end may differ or be NULL.
    else exit read_source;
    end if;

    v_field := 'mixture_id'; v_entity := v_mixture.id;
    if v_mixture.created_at is null or v_mixture.updated_at is null
      or not pg_catalog.isfinite(v_mixture.created_at) or not pg_catalog.isfinite(v_mixture.updated_at)
      or v_mixture.updated_at<v_mixture.created_at then exit read_source; end if;
    begin
      -- UUID-only LEFT joins expose malformed ownership instead of dropping components.
      for v_link in
        select mc.id as component_id,mc.granja_id as component_farm,mc.mezcla_id as mixture_id,
          mc.comida_id as referenced_food,mc.cantidad as quantity_kg,
          c.id as food_id,c.granja_id as food_farm,c.cantidad as stock_kg,c.precio as total_cost,
          c.cat_comida_id as referenced_category,cc.id as category_id,cc.granja_id as category_farm,
          pg_catalog.to_jsonb(mc) as component_row,pg_catalog.to_jsonb(c) as food_row,
          pg_catalog.to_jsonb(cc) as category_row
        from public.mezcla_comida mc
        left join public.comida c on c.id=mc.comida_id
        left join public.cat_comida cc on cc.id=c.cat_comida_id
        where mc.mezcla_id=v_mixture.id order by mc.id,c.id
      loop
        v_state := '42501'; v_code := 'forbidden';
        v_field := 'component_id'; v_entity := v_link.component_id;
        if v_link.component_farm is distinct from p_granja_id then exit read_source; end if;
        v_state := '23514'; v_code := 'invariant_violation';
        v_field := 'mixture_id'; v_entity := v_mixture.id;
        if v_link.mixture_id is distinct from v_mixture.id or v_link.food_id is null
          or v_link.referenced_food is distinct from v_link.food_id then exit read_source; end if;
        v_state := '42501'; v_code := 'forbidden';
        v_field := 'food_id'; v_entity := v_link.food_id;
        if v_link.food_farm is distinct from p_granja_id then exit read_source; end if;
        v_state := '23514'; v_code := 'invariant_violation';
        v_field := 'mixture_id'; v_entity := v_mixture.id;
        if v_link.category_id is null
          or v_link.referenced_category is distinct from v_link.category_id then exit read_source; end if;
        v_state := '42501'; v_code := 'forbidden';
        v_field := 'category_id'; v_entity := v_link.category_id;
        if v_link.category_farm is distinct from p_granja_id then exit read_source; end if;
        v_state := '23514'; v_code := 'invariant_violation';
        v_field := 'mixture_id'; v_entity := v_mixture.id;
        if (v_link.quantity_kg is not null and (v_link.quantity_kg<=0
            or v_link.quantity_kg in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)))
          or (v_link.total_cost is not null and (v_link.total_cost<0
            or v_link.total_cost in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)))
          or v_link.stock_kg is null or v_link.stock_kg<=0
          or v_link.stock_kg in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then exit read_source; end if;
        -- Legacy SUM ignores NULL kg/prices. Food price is total cost, not a unit rate.
        v_count := v_count+1;
        v_quantity := v_quantity+coalesce(v_link.quantity_kg,0);
        v_cost := v_cost+coalesce(v_link.total_cost,0);
        v_components := v_components||pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
          'component',v_link.component_row,'food',v_link.food_row,'category',v_link.category_row));
      end loop;
    exception when numeric_value_out_of_range then
      v_state := '23514'; v_code := 'invariant_violation';
      v_field := 'mixture_id'; v_entity := v_mixture.id; exit read_source;
    end;
    if v_count=0 or v_quantity<=0 or v_quantity in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
      or v_cost<0 or v_cost in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then exit read_source; end if;

    -- Complete actual rows include mutable metadata and source clocks; no creator filter.
    v_snapshot := economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
      'source_version','group-posture-feed-source.v1','period',pg_catalog.to_jsonb(v_period),
      'group',pg_catalog.to_jsonb(v_group),'purpose',pg_catalog.to_jsonb(v_purpose),
      'mixture',pg_catalog.to_jsonb(v_mixture),'components',v_components));
    return pg_catalog.jsonb_build_object('context_version','group-posture-feed-source-context.v1',
      'actor_id',v_actor,'granja_id',p_granja_id,'period_id',v_period.id,'mixture_id',v_mixture.id,
      'mixture_count',1,'component_count',v_count,'quantity_kg',v_quantity,'total_cost',v_cost,
      'source_snapshot',v_snapshot,
      'source_digest',pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_snapshot::text,'UTF8')),'hex'));
  end read_source;
  raise exception using errcode=v_state,message='Invalid Group economics read',
    detail=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
      'code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;

alter function economics_v2.read_group_posture_feed_source(uuid,uuid) owner to postgres;
revoke all on function economics_v2.read_group_posture_feed_source(uuid,uuid)
  from public,anon,authenticated,service_role;
-- Digest is provenance of this statement's current rows, not a future-write fence.
-- No persisted projection, historical population, HTTP or concurrency proof is claimed.
commit;
