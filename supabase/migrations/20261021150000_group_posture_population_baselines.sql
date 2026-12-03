-- Private observation at T only; parent-controlled Sandbox installation, human-run fixture443.
-- Complete implementation here; reused error8 + canonical17 charged separately within340.
-- No history import, continuous tracking, coverage, Cycle/financial lookup or public API.
begin;

-- Read-only dependency preflight; never replace or repair existing objects here.
do $dependencies$
declare d record;
begin
  for d in select * from (values
    ('economics_v2.raise_group_writer_error(text,text,text,uuid)','void','v'),
    ('economics_v2.canonical_group_request(jsonb)','jsonb','i')) x(signature,result_type,volatility) loop
    if not exists(select 1 from pg_catalog.pg_proc p where p.oid=pg_catalog.to_regprocedure(d.signature)
      and p.prorettype=d.result_type::pg_catalog.regtype and not p.prosecdef
      and p.provolatile::text=d.volatility and p.proconfig @> array['search_path=""']) then
      raise exception using errcode='55000',message='Missing or incompatible private baseline dependency: ' || d.signature;
    end if;
  end loop;
  if not exists(select 1 from pg_catalog.pg_proc p where p.oid=pg_catalog.to_regprocedure('auth.uid()')
    and p.prorettype='uuid'::pg_catalog.regtype) then
    raise exception using errcode='55000',message='Missing or incompatible baseline dependency: auth.uid()';
  end if;
end;
$dependencies$;

create table economics_v2.group_posture_population_baselines (
  id uuid primary key,
  operation_id uuid not null unique,
  granja_id uuid not null references public.granjas(id),
  group_id uuid not null,
  purpose_id uuid not null,
  actor_id uuid not null references auth.users(id),
  observed_on date not null,
  observed_at timestamptz not null,
  bird_count integer not null,
  source_snapshot jsonb not null,
  source_digest text not null,
  unique (granja_id, group_id, purpose_id),
  foreign key (granja_id, group_id) references public.grupos(granja_id, id),
  foreign key (granja_id, purpose_id) references public.cat_proposito_animal(granja_id, id),
  constraint posture_population_clock_check check (
    pg_catalog.isfinite(observed_on) and pg_catalog.isfinite(observed_at)),
  constraint posture_population_count_check check (bird_count >= 0),
  constraint posture_population_snapshot_check check (
    pg_catalog.jsonb_typeof(source_snapshot) = 'object'
    and source_snapshot ?& array['source_version','group','purpose','animals']
    and source_snapshot @> '{"source_version":"group-posture-population-baseline.v1"}'::jsonb
    and pg_catalog.jsonb_typeof(source_snapshot->'group') is not distinct from 'object'
    and pg_catalog.jsonb_typeof(source_snapshot->'purpose') is not distinct from 'object'
    and pg_catalog.jsonb_typeof(source_snapshot->'animals') is not distinct from 'array'
    and bird_count = pg_catalog.jsonb_array_length(source_snapshot->'animals')),
  constraint posture_population_digest_check check (source_digest ~ '^[0-9a-f]{64}$')
);
alter table economics_v2.group_posture_population_baselines owner to postgres;
create index posture_population_purpose_idx
  on economics_v2.group_posture_population_baselines(granja_id, purpose_id);
create index posture_population_actor_idx
  on economics_v2.group_posture_population_baselines(actor_id);
alter table economics_v2.group_posture_population_baselines enable row level security;
alter table economics_v2.group_posture_population_baselines force row level security;
revoke all on table economics_v2.group_posture_population_baselines
  from public, anon, authenticated, service_role;
comment on table economics_v2.group_posture_population_baselines is
  'Immutable server-observed roster at T, including empty; not continuous population coverage or an activation gateway.';

create function economics_v2.assert_group_posture_population_actor(p_granja_id uuid)
returns uuid language plpgsql volatile security invoker set search_path = '' as $$
declare v_actor uuid := auth.uid();
begin
  if v_actor is null then
    perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_granja_id);
  end if;
  if p_granja_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','granja_id',null);
  end if;
  if not exists (
    select 1 from public.granjas f
    join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
    where f.id=p_granja_id and (f.owner_id=v_actor or exists (
      select 1 from public.miembros_granja m where m.granja_id=f.id
        and m.user_id=v_actor and m.rol::text in ('owner','editor')))
  ) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_granja_id);
  end if;
  return v_actor;
end;
$$;

create function economics_v2.guard_group_posture_population_baseline()
returns trigger language plpgsql volatile security invoker
set search_path = '' set timezone = 'UTC' as $$
declare
  v_actor uuid;
  v_group jsonb;
  v_purpose jsonb;
  v_animals jsonb;
  v_animal jsonb;
  v_type_farm uuid;
begin
  if tg_op = 'TRUNCATE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','baseline_id',null);
  elsif tg_op in ('UPDATE','DELETE') then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','baseline_id',old.id);
  end if;
  if new.id is not null or new.actor_id is not null or new.observed_on is not null
    or new.observed_at is not null or new.bird_count is not null
    or new.source_snapshot is not null or new.source_digest is not null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','baseline_id',new.id);
  end if;
  v_actor := economics_v2.assert_group_posture_population_actor(new.granja_id);
  if new.group_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','group_id',null);
  end if;
  if new.purpose_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',null);
  end if;
  if new.operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',new.granja_id);
  end if;
  -- Same ordering on direct private INSERT and producer; existing writers share farm lock.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
    'group-posture-population-operation:' || new.operation_id::text,0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
    'group-economics:' || new.granja_id::text,0));
  v_actor := economics_v2.assert_group_posture_population_actor(new.granja_id);
  -- ONE source statement snapshot, including foreign candidates instead of filtering them out.
  select pg_catalog.to_jsonb(g),pg_catalog.to_jsonb(p),t.granja_id,
    (select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(a) order by a.id),'[]'::jsonb)
      from public.animales a where a.grupo_id=new.group_id
        and a.proposito_id=new.purpose_id and a.activo is true)
  into v_group,v_purpose,v_type_farm,v_animals
  from (values(1)) seed(n)
  left join public.grupos g on g.id=new.group_id
  left join public.tipo_animal t on t.id=g.tipo_animal_id
  left join public.cat_proposito_animal p on p.id=new.purpose_id;
  if v_group->>'id' is null or (v_group->>'granja_id')::uuid is distinct from new.granja_id
    or v_type_farm is distinct from new.granja_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',new.group_id);
  end if;
  if v_purpose->>'id' is null or (v_purpose->>'granja_id')::uuid is distinct from new.granja_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',new.purpose_id);
  end if;
  if v_purpose->>'codigo_calculo' is distinct from 'postura' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',new.purpose_id);
  end if;
  for v_animal in select value from pg_catalog.jsonb_array_elements(v_animals) loop
    if (v_animal->>'granja_id')::uuid is distinct from new.granja_id
      or v_animal->>'tipo_animal_id' is distinct from v_group->>'tipo_animal_id' then
      perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',(v_animal->>'id')::uuid);
    end if;
  end loop;
  new.id := pg_catalog.gen_random_uuid();
  new.actor_id := v_actor;
  new.observed_on := current_date;
  new.observed_at := pg_catalog.clock_timestamp();
  new.bird_count := pg_catalog.jsonb_array_length(v_animals);
  new.source_snapshot := economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
    'source_version','group-posture-population-baseline.v1',
    'group',v_group,'purpose',v_purpose,'animals',v_animals));
  new.source_digest := pg_catalog.encode(pg_catalog.sha256(
    pg_catalog.convert_to(new.source_snapshot::text,'UTF8')),'hex');
  return new;
end;
$$;

create function economics_v2.admit_group_posture_population_baseline(
  p_granja_id uuid, p_group_id uuid, p_purpose_id uuid, p_operation_id uuid
) returns jsonb language plpgsql volatile security invoker
set search_path = '' set timezone = 'UTC' as $$
declare
  v_row economics_v2.group_posture_population_baselines%rowtype;
  v_stored economics_v2.group_posture_population_baselines%rowtype;
begin
  perform economics_v2.assert_group_posture_population_actor(p_granja_id);
  if p_group_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','group_id',null);
  end if;
  if p_purpose_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',null);
  end if;
  if p_operation_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','operation_id',null);
  end if;
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',p_granja_id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
    'group-posture-population-operation:' || p_operation_id::text,0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
    'group-economics:' || p_granja_id::text,0));
  perform economics_v2.assert_group_posture_population_actor(p_granja_id);
  select b.* into v_row from economics_v2.group_posture_population_baselines b
    where b.operation_id=p_operation_id;
  if found then
    if row(v_row.granja_id,v_row.group_id,v_row.purpose_id)
      is distinct from row(p_granja_id,p_group_id,p_purpose_id) then
      perform economics_v2.raise_group_writer_error('23514','operation_conflict','operation_id',p_operation_id);
    end if;
    -- Return original provenance, not current sources or the replaying actor. No DML.
    return pg_catalog.to_jsonb(v_row);
  end if;
  if exists(select 1 from economics_v2.group_posture_population_baselines b
    where b.granja_id=p_granja_id and b.group_id=p_group_id and b.purpose_id=p_purpose_id) then
    perform economics_v2.raise_group_writer_error('23514','baseline_conflict','group_id',p_group_id);
  end if;
  insert into economics_v2.group_posture_population_baselines(granja_id,group_id,purpose_id,operation_id)
    values(p_granja_id,p_group_id,p_purpose_id,p_operation_id) returning * into v_row;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','baseline_id',null);
  end if;
  -- Observe actual storage after all INSERT triggers; errors propagate atomically.
  select b.* into v_stored from economics_v2.group_posture_population_baselines b where b.id=v_row.id;
  if not found or v_stored is distinct from v_row then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','baseline_id',v_row.id);
  end if;
  perform economics_v2.assert_group_posture_population_actor(p_granja_id);
  return pg_catalog.to_jsonb(v_stored);
end;
$$;

alter function economics_v2.assert_group_posture_population_actor(uuid) owner to postgres;
alter function economics_v2.guard_group_posture_population_baseline() owner to postgres;
alter function economics_v2.admit_group_posture_population_baseline(uuid,uuid,uuid,uuid) owner to postgres;
revoke all on function economics_v2.assert_group_posture_population_actor(uuid),
  economics_v2.guard_group_posture_population_baseline(),
  economics_v2.admit_group_posture_population_baseline(uuid,uuid,uuid,uuid)
  from public, anon, authenticated, service_role;
create trigger posture_population_baseline_integrity
before insert or update or delete on economics_v2.group_posture_population_baselines
for each row execute function economics_v2.guard_group_posture_population_baseline();
create trigger posture_population_baseline_truncate_guard
before truncate on economics_v2.group_posture_population_baselines
for each statement execute function economics_v2.guard_group_posture_population_baseline();

-- Ordinary owner SQL is guarded; privileged DDL can remove guards. No GUC bypass.
-- Source animals/metadata remain editable; future canonical journaling is a separate unit.
-- Advisory ordering can contend with transactions already holding locks; no concurrency proof.
commit;
