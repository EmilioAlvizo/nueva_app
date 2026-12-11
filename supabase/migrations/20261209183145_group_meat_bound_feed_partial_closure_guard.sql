-- Treat either closure marker as closed bound food history.
begin;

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

commit;
