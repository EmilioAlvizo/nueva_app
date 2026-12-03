-- Private posture financial identity only; no occupancy, Cycle or public API writes.
-- Parent-controlled Sandbox installation; the frozen 466-line fixture is human-run.
-- Every implementation body, constraint, index, trigger, owner and ACL is in this unit.
begin;

create table economics_v2.group_posture_financial_periods (
  id uuid constraint group_posture_financial_periods_pkey primary key default pg_catalog.gen_random_uuid(),
  granja_id uuid not null constraint group_posture_financial_periods_farm_fk references public.granjas(id),
  group_id uuid not null,
  purpose_id uuid not null,
  mixture_id uuid not null constraint group_posture_financial_periods_mixture_id_key unique,
  starts_on date not null,
  status text not null,
  ends_on date,
  production_closed_on date,
  created_at timestamptz not null default pg_catalog.clock_timestamp(),
  updated_at timestamptz not null default pg_catalog.clock_timestamp(),
  constraint group_posture_financial_periods_group_fk
    foreign key (granja_id, group_id) references public.grupos(granja_id, id),
  constraint group_posture_financial_periods_purpose_fk
    foreign key (granja_id, purpose_id) references public.cat_proposito_animal(granja_id, id),
  constraint group_posture_financial_periods_mixture_fk
    foreign key (granja_id, mixture_id) references public.mezcla(granja_id, id),
  constraint group_posture_financial_periods_start_check
    check (pg_catalog.isfinite(starts_on) and starts_on <= current_date),
  constraint group_posture_financial_periods_boundary_check check (
    (status = 'open' and ends_on is null and production_closed_on is null)
    or (status = 'production_closed' and ends_on is not null and production_closed_on is not null
      and pg_catalog.isfinite(ends_on) and pg_catalog.isfinite(production_closed_on)
      and ends_on > starts_on and ends_on <= current_date and production_closed_on = ends_on - 1)
  ),
  constraint group_posture_financial_periods_clock_check
    check (pg_catalog.isfinite(created_at) and pg_catalog.isfinite(updated_at) and updated_at >= created_at)
);
alter table economics_v2.group_posture_financial_periods owner to postgres;
create index group_posture_financial_periods_group_idx
  on economics_v2.group_posture_financial_periods(granja_id, group_id);
create index group_posture_financial_periods_purpose_idx
  on economics_v2.group_posture_financial_periods(granja_id, purpose_id);
alter table economics_v2.group_posture_financial_periods enable row level security;
alter table economics_v2.group_posture_financial_periods force row level security;
revoke all on table economics_v2.group_posture_financial_periods from public, anon, authenticated, service_role;
comment on table economics_v2.group_posture_financial_periods is
  'One actual posture mixture per financial identity; first qualifying production close, independent of occupancy.';

create function economics_v2.guard_group_posture_financial_period()
returns trigger language plpgsql volatile security invoker set search_path = '' as $$
declare
  v_source public.mezcla%rowtype;
  v_closed boolean;
begin
  if tg_op = 'DELETE' then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', old.id);
  end if;
  if tg_op = 'UPDATE' then
    if row(new.id, new.granja_id, new.group_id, new.purpose_id, new.mixture_id, new.starts_on, new.created_at)
      is distinct from row(old.id, old.granja_id, old.group_id, old.purpose_id, old.mixture_id, old.starts_on, old.created_at) then
      perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', old.id);
    end if;
    if new is not distinct from old then return new; end if;
    -- Closed history never reopens or retimes, even when source dates are corrected.
    if old.status <> 'open' or new.status is distinct from 'production_closed'
      or new.updated_at < old.updated_at then
      perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', old.id);
    end if;
  end if;
  if new.id is null or new.granja_id is null or new.group_id is null or new.purpose_id is null
    or new.mixture_id is null or new.starts_on is null or not pg_catalog.isfinite(new.starts_on)
    or new.starts_on > current_date or new.created_at is null or new.updated_at is null
    or not pg_catalog.isfinite(new.created_at) or not pg_catalog.isfinite(new.updated_at)
    or new.updated_at < new.created_at or new.updated_at > pg_catalog.clock_timestamp() then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', new.id);
  end if;
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    perform economics_v2.raise_group_writer_error('40001', 'stale_write', 'period_id', new.id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:' || new.granja_id::text, 0));
  perform g.id from public.grupos g
  where g.id = new.group_id and g.granja_id = new.granja_id for key share;
  if not found then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', new.id);
  end if;
  perform c.id from public.cat_proposito_animal c
  where c.id = new.purpose_id and c.granja_id = new.granja_id and c.codigo_calculo = 'postura' for share;
  if not found then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', new.id);
  end if;
  select m.* into v_source from public.mezcla m
  where m.id = new.mixture_id and m.granja_id = new.granja_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', new.id);
  end if;
  if v_source.grupo_id is distinct from new.group_id or v_source.fecha_inicio is distinct from new.starts_on
    or (v_source.fecha_termino is not null and (not pg_catalog.isfinite(v_source.fecha_termino)
      or v_source.fecha_termino < new.starts_on or v_source.fecha_termino > current_date)) then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', new.id);
  end if;
  v_closed := v_source.fecha_termino is not null and v_source.fecha_termino > new.starts_on;
  if (row(new.status, new.ends_on, new.production_closed_on) is distinct from row(
    case when v_closed then 'production_closed' else 'open' end,
    case when v_closed then v_source.fecha_termino else null::date end,
    case when v_closed then v_source.fecha_termino - 1 else null::date end)) then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', new.id);
  end if;
  return new;
end;
$$;

create function economics_v2.admit_group_posture_financial_period(
  p_granja_id uuid, p_group_id uuid, p_purpose_id uuid, p_mixture_id uuid
) returns jsonb language plpgsql volatile security invoker set search_path = '' as $$
declare
  v_source public.mezcla%rowtype;
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_code text;
  v_closed boolean;
  v_now timestamptz;
begin
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  if p_group_id is null then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'group_id', null);
  end if;
  if p_purpose_id is null then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'purpose_id', null);
  end if;
  if p_mixture_id is null then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'mixture_id', null);
  end if;
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    perform economics_v2.raise_group_writer_error('40001', 'stale_write', 'granja_id', p_granja_id);
  end if;
  -- Same farm serialization as current Group writers; no fence or operation DML.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:' || p_granja_id::text, 0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  perform g.id from public.grupos g
  where g.id = p_group_id and g.granja_id = p_granja_id for key share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501', 'forbidden', 'group_id', p_group_id);
  end if;
  select c.codigo_calculo into v_code from public.cat_proposito_animal c
  where c.id = p_purpose_id and c.granja_id = p_granja_id for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501', 'forbidden', 'purpose_id', p_purpose_id);
  end if;
  if v_code is distinct from 'postura' then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'purpose_id', p_purpose_id);
  end if;
  select m.* into v_source from public.mezcla m
  where m.id = p_mixture_id and m.granja_id = p_granja_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501', 'forbidden', 'mixture_id', p_mixture_id);
  end if;
  select p.* into v_period from economics_v2.group_posture_financial_periods p
  where p.mixture_id = p_mixture_id for update;
  if found then
    if row(v_period.granja_id, v_period.group_id, v_period.purpose_id)
      is distinct from row(p_granja_id, p_group_id, p_purpose_id) then
      perform economics_v2.raise_group_writer_error('23514', 'binding_conflict', 'mixture_id', p_mixture_id);
    end if;
  end if;
  if v_source.grupo_id is distinct from p_group_id then
    perform economics_v2.raise_group_writer_error('42501', 'forbidden', 'mixture_id', p_mixture_id);
  end if;
  if v_source.fecha_inicio is null or not pg_catalog.isfinite(v_source.fecha_inicio)
    or v_source.fecha_inicio > current_date
    or (v_source.fecha_termino is not null and (not pg_catalog.isfinite(v_source.fecha_termino)
      or v_source.fecha_termino < v_source.fecha_inicio or v_source.fecha_termino > current_date)) then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'occurred_on', p_mixture_id);
  end if;
  -- Reauthorize after any parent/source row-lock wait, including equivalent admission.
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  if v_period.id is not null then
    if v_period.starts_on is distinct from v_source.fecha_inicio then
      perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', v_period.id);
    end if;
    -- Return CURRENT stored row, including retained first closure; never issue a no-op UPDATE.
    return pg_catalog.to_jsonb(v_period);
  end if;
  v_closed := v_source.fecha_termino is not null and v_source.fecha_termino > v_source.fecha_inicio;
  v_now := pg_catalog.clock_timestamp();
  insert into economics_v2.group_posture_financial_periods(
    granja_id, group_id, purpose_id, mixture_id, starts_on, status,
    ends_on, production_closed_on, created_at, updated_at
  ) values (
    p_granja_id, p_group_id, p_purpose_id, p_mixture_id, v_source.fecha_inicio,
    case when v_closed then 'production_closed' else 'open' end,
    case when v_closed then v_source.fecha_termino else null::date end,
    case when v_closed then v_source.fecha_termino - 1 else null::date end, v_now, v_now
  ) returning * into v_period;
  if not found then
    perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'mixture_id', p_mixture_id);
  end if;
  return pg_catalog.to_jsonb(v_period);
end;
$$;

create function economics_v2.sync_group_posture_financial_mixture()
returns trigger language plpgsql volatile security definer set search_path = '' as $$
declare
  v_period economics_v2.group_posture_financial_periods%rowtype;
begin
  -- Trigger-only invariant maintenance, not an editing permission check or a gateway.
  -- The separate invoker header guard still captures the actual SQL caller on entry.
  if tg_table_schema <> 'public' or tg_table_name <> 'mezcla' or tg_op not in ('UPDATE', 'DELETE') then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'mixture_id', null);
  end if;
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    perform economics_v2.raise_group_writer_error('40001', 'stale_write', 'mixture_id', old.id);
  end if;
  -- Even an absent binding is serialized with first admission. No marker/flag grants authority.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:' || old.granja_id::text, 0));
  select p.* into v_period from economics_v2.group_posture_financial_periods p
  where p.mixture_id = old.id for update;
  if not found then
    if tg_op = 'DELETE' then return old; end if;
    return new;
  end if;
  if tg_op = 'DELETE' then
    perform economics_v2.raise_group_writer_error('23514', 'binding_conflict', 'mixture_id', old.id);
  end if;
  if row(new.id, new.granja_id, new.grupo_id, new.fecha_inicio)
    is distinct from row(old.id, v_period.granja_id, v_period.group_id, v_period.starts_on) then
    perform economics_v2.raise_group_writer_error('23514', 'binding_conflict', 'mixture_id', old.id);
  end if;
  if new.fecha_inicio is null or not pg_catalog.isfinite(new.fecha_inicio) or new.fecha_inicio > current_date
    or (new.fecha_termino is not null and (not pg_catalog.isfinite(new.fecha_termino)
      or new.fecha_termino < new.fecha_inicio or new.fecha_termino > current_date)) then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'occurred_on', old.id);
  end if;
  -- Initial same-day ends remain open. Closed rows intentionally ignore later valid corrections,
  -- matching legacy first qualifying end>start behavior without changing source reopening policy.
  if tg_when = 'AFTER' and v_period.status = 'open'
    and new.fecha_termino is not null and new.fecha_termino > v_period.starts_on then
    update economics_v2.group_posture_financial_periods
    set status = 'production_closed', ends_on = new.fecha_termino,
        production_closed_on = new.fecha_termino - 1, updated_at = pg_catalog.clock_timestamp()
    where id = v_period.id;
    if not found then
      perform economics_v2.raise_group_writer_error('23514', 'invariant_violation', 'period_id', v_period.id);
    end if;
  end if;
  return new;
end;
$$;

create function economics_v2.guard_group_posture_financial_metadata()
returns trigger language plpgsql volatile security definer set search_path = '' as $$
declare
  v_bound boolean;
  v_field text;
begin
  if tg_table_schema <> 'public' or tg_table_name not in ('grupos', 'cat_proposito_animal')
    or tg_op not in ('UPDATE', 'DELETE') then
    perform economics_v2.raise_group_writer_error('22023', 'invalid_request', 'scope', null);
  end if;
  -- Names and other nonidentity metadata remain editable under existing SQL rights/RLS.
  if tg_op = 'UPDATE' then
    if tg_table_name = 'grupos' then
      if row(new.id, new.granja_id) is not distinct from row(old.id, old.granja_id) then return new; end if;
    else
      if row(new.id, new.granja_id, new.codigo_calculo)
        is not distinct from row(old.id, old.granja_id, old.codigo_calculo) then return new; end if;
    end if;
  end if;
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    perform economics_v2.raise_group_writer_error('40001', 'stale_write', 'granja_id', old.granja_id);
  end if;
  if old.granja_id is not null then
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:' || old.granja_id::text, 0));
  end if;
  if tg_table_name = 'grupos' then
    v_field := 'group_id';
    select exists(select 1 from economics_v2.group_posture_financial_periods p
      where p.granja_id = old.granja_id and p.group_id = old.id) into v_bound;
  else
    v_field := 'purpose_id';
    select exists(select 1 from economics_v2.group_posture_financial_periods p
      where p.granja_id = old.granja_id and p.purpose_id = old.id) into v_bound;
  end if;
  if v_bound then
    perform economics_v2.raise_group_writer_error('23514', 'binding_conflict', v_field, old.id);
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;

alter function economics_v2.guard_group_posture_financial_period() owner to postgres;
alter function economics_v2.admit_group_posture_financial_period(uuid, uuid, uuid, uuid) owner to postgres;
alter function economics_v2.sync_group_posture_financial_mixture() owner to postgres;
alter function economics_v2.guard_group_posture_financial_metadata() owner to postgres;
revoke all on function economics_v2.guard_group_posture_financial_period(),
  economics_v2.admit_group_posture_financial_period(uuid, uuid, uuid, uuid),
  economics_v2.sync_group_posture_financial_mixture(), economics_v2.guard_group_posture_financial_metadata()
from public, anon, authenticated, service_role;

create trigger group_posture_financial_period_integrity
before insert or update or delete on economics_v2.group_posture_financial_periods
for each row execute function economics_v2.guard_group_posture_financial_period();
-- Invariants run before the retained caller-authority guard; they never grant SQL rights.
create trigger mezcla_financial_posture_guard
before update or delete on public.mezcla
for each row execute function economics_v2.sync_group_posture_financial_mixture();
create trigger mezcla_posture_financial_sync
after update on public.mezcla
for each row execute function economics_v2.sync_group_posture_financial_mixture();
create trigger group_posture_financial_group_guard
before update or delete on public.grupos
for each row execute function economics_v2.guard_group_posture_financial_metadata();
create trigger group_posture_financial_purpose_guard
before update or delete on public.cat_proposito_animal
for each row execute function economics_v2.guard_group_posture_financial_metadata();

-- Lock-order contention may abort; no retries, stronger-isolation or concurrency proof is claimed.
-- Existing public functions/grants, source cardinality and legacy Cycle synchronization are unchanged.
commit;
