-- Private actual posture expenses: frozen 455-line fixture, whole-unit MAX950.
-- All new runtime bodies/DDL/ACL are here; no reused business helper body is free.
-- Platform auth.uid() and qualified financial-period/source tables are existing dependencies.
-- Parent-controlled Sandbox installation and human fixture execution; neither performed here.
begin;
do $preflight$
declare r record;
begin
  if current_user <> 'postgres' then raise exception 'Postgres installation role required'; end if;
  if pg_catalog.to_regclass('economics_v2.group_posture_financial_expenses') is not null
    or exists(select 1 from pg_catalog.pg_type where typnamespace='economics_v2'::regnamespace
      and typname='group_posture_financial_expenses')
    or exists(select 1 from pg_catalog.pg_proc where pronamespace='economics_v2'::regnamespace
      and proname in ('create_group_posture_financial_expense','read_group_posture_financial_expenses','guard_group_posture_financial_expense')) then
    raise exception 'Expense target names must all be absent';
  end if;
  if (select count(*) from pg_catalog.pg_roles where rolname in ('postgres','anon','authenticated','service_role')) <> 4
    or not exists(select 1 from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('auth.uid()')
      and prorettype='uuid'::regtype and provolatile='s' and not prosecdef and pronargs=0) then
    raise exception 'Required roles or stable invoker auth.uid() contract missing';
  end if;
  for r in select s.relation,x.col,x.kind from (values
    ('public.granjas',array['id','owner_id'],array['uuid','uuid']),
    ('public.miembros_granja',array['granja_id','user_id','rol'],array['uuid','uuid','public.rol_miembro']),
    ('economics_v2.feature_flags',array['granja_id','economics_v2_enabled'],array['uuid','boolean']),
    ('economics_v2.group_posture_financial_periods',array['id','granja_id','group_id','purpose_id','mixture_id','starts_on','status','ends_on','production_closed_on','created_at','updated_at'],
      array['uuid','uuid','uuid','uuid','uuid','date','text','date','date','timestamp with time zone','timestamp with time zone']),
    ('public.grupos',array['id','granja_id','tipo_animal_id'],array['uuid','uuid','uuid']),
    ('public.tipo_animal',array['id','granja_id'],array['uuid','uuid']),
    ('public.cat_proposito_animal',array['id','granja_id','codigo_calculo'],array['uuid','uuid','text']),
    ('public.mezcla',array['id','granja_id','grupo_id','fecha_inicio','fecha_termino'],array['uuid','uuid','uuid','date','date']),
    ('auth.users',array['id'],array['uuid'])) s(relation,cols,kinds)
    cross join lateral unnest(s.cols,s.kinds) x(col,kind) loop
    if not exists(select 1 from pg_catalog.pg_attribute a join pg_catalog.pg_class c on c.oid=a.attrelid
      where c.oid=pg_catalog.to_regclass(r.relation) and c.relkind in ('r','p') and a.attname=r.col
        and not a.attisdropped and a.atttypid=pg_catalog.to_regtype(r.kind)) then
      raise exception 'Missing dependency column/type: %.%',r.relation,r.col;
    end if;
  end loop;
  for r in select unnest(array['public.granjas','economics_v2.group_posture_financial_periods','auth.users']) relation loop
    if not exists(select 1 from pg_catalog.pg_constraint c where c.conrelid=pg_catalog.to_regclass(r.relation)
      and c.contype in ('p','u') and c.convalidated and not c.condeferrable
      and c.conkey=array[(select a.attnum from pg_catalog.pg_attribute a
        where a.attrelid=c.conrelid and a.attname='id' and not a.attisdropped)]::smallint[]) then
      raise exception 'Required immediate referenced UUID key missing: %',r.relation;
    end if;
  end loop;
end;
$preflight$;

create table economics_v2.group_posture_financial_expenses (
  id uuid primary key,
  granja_id uuid not null references public.granjas(id),
  period_id uuid not null references economics_v2.group_posture_financial_periods(id),
  occurred_on date not null,
  amount numeric not null,
  category text,
  note text,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint group_posture_expense_amount_check check (amount > 0 and amount not in ('NaN','Infinity','-Infinity')),
  constraint group_posture_expense_date_check check (
    pg_catalog.isfinite(occurred_on) and occurred_on <= pg_catalog.timezone('UTC',current_timestamp)::date),
  constraint group_posture_expense_text_check check (
    (category is null or (category=pg_catalog.btrim(category) and category<>''))
    and (note is null or (note=pg_catalog.btrim(note) and note<>''))),
  constraint group_posture_expense_clock_check check (
    pg_catalog.isfinite(created_at) and pg_catalog.isfinite(updated_at) and created_at=updated_at)
);
alter table economics_v2.group_posture_financial_expenses owner to postgres;
create index group_posture_expenses_period_idx
  on economics_v2.group_posture_financial_expenses(granja_id,period_id,occurred_on,id);
create index group_posture_expenses_actor_idx on economics_v2.group_posture_financial_expenses(created_by);
alter table economics_v2.group_posture_financial_expenses enable row level security;
alter table economics_v2.group_posture_financial_expenses force row level security;
revoke all on table economics_v2.group_posture_financial_expenses from public,anon,authenticated,service_role;
comment on table economics_v2.group_posture_financial_expenses is
  'Observed actual financial-period expenses only; not complete historical costs, not occupancy or a production cutoff.';

create function economics_v2.read_group_posture_financial_expenses(p_granja_id uuid,p_period_id uuid)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare
  v_actor uuid := auth.uid();
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_group public.grupos%rowtype;
  v_mixture public.mezcla%rowtype;
  v_expense economics_v2.group_posture_financial_expenses%rowtype;
  v_purpose text;
  v_rows jsonb := '[]';
  v_count integer := 0;
  v_total numeric := 0;
  v_state text := '42501';
  v_code text := 'forbidden';
  v_field text := 'granja_id';
  v_entity uuid;
begin
  <<read_expenses>>
  begin
    if v_actor is not null and p_granja_id is null then
      v_state:='22023'; v_code:='invalid_request'; exit read_expenses;
    end if;
    if v_actor is null or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
      left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
      where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor','viewer'))) then
      exit read_expenses;
    end if;
    v_field:='period_id'; v_entity:=p_period_id;
    if p_period_id is null then
      v_state:='22023'; v_code:='invalid_request'; exit read_expenses;
    end if;
    select p.* into v_period from economics_v2.group_posture_financial_periods p
    where p.id=p_period_id and p.granja_id=p_granja_id;
    if not found then exit read_expenses; end if;
    v_field:='group_id'; v_entity:=v_period.group_id;
    select g.* into v_group from public.grupos g where g.id=v_period.group_id and g.granja_id=p_granja_id;
    if not found or not exists(select 1 from public.tipo_animal t
      where t.id=v_group.tipo_animal_id and t.granja_id=p_granja_id) then exit read_expenses; end if;
    v_field:='purpose_id'; v_entity:=v_period.purpose_id;
    select c.codigo_calculo into v_purpose from public.cat_proposito_animal c
    where c.id=v_period.purpose_id and c.granja_id=p_granja_id;
    if not found then exit read_expenses; end if;
    if v_purpose is distinct from 'postura' then
      v_state:='22023'; v_code:='invalid_request'; exit read_expenses;
    end if;
    v_field:='mixture_id'; v_entity:=v_period.mixture_id;
    select m.* into v_mixture from public.mezcla m where m.id=v_period.mixture_id and m.granja_id=p_granja_id;
    if not found then exit read_expenses; end if;
    v_state:='22023'; v_code:='invalid_request'; v_field:='occurred_on';
    if v_mixture.fecha_inicio is null or not pg_catalog.isfinite(v_mixture.fecha_inicio)
      or v_mixture.fecha_inicio>current_date or (v_mixture.fecha_termino is not null
        and (not pg_catalog.isfinite(v_mixture.fecha_termino) or v_mixture.fecha_termino<v_mixture.fecha_inicio
          or v_mixture.fecha_termino>current_date)) then exit read_expenses; end if;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='period_id'; v_entity:=p_period_id;
    if v_period.starts_on is null or not pg_catalog.isfinite(v_period.starts_on) or v_period.starts_on>current_date
      or v_period.starts_on is distinct from v_mixture.fecha_inicio or v_period.group_id is distinct from v_mixture.grupo_id
      or v_period.created_at is null or v_period.updated_at is null or not pg_catalog.isfinite(v_period.created_at)
      or not pg_catalog.isfinite(v_period.updated_at) or v_period.updated_at<v_period.created_at
      or v_period.updated_at>pg_catalog.clock_timestamp() then exit read_expenses; end if;
    if v_period.status='open' then
      if v_period.ends_on is not null or v_period.production_closed_on is not null
        or v_mixture.fecha_termino>v_period.starts_on then exit read_expenses; end if;
    elsif v_period.status='production_closed' then
      if v_period.ends_on is null or not pg_catalog.isfinite(v_period.ends_on) or v_period.ends_on<=v_period.starts_on
        or v_period.ends_on>current_date or v_period.production_closed_on is null
        or not pg_catalog.isfinite(v_period.production_closed_on)
        or v_period.production_closed_on is distinct from v_period.ends_on-1 then exit read_expenses; end if;
      -- Retained first closure may differ from a later valid source correction, including NULL.
    else exit read_expenses;
    end if;
    v_field:='expense_id';
    -- Do not filter by farm: a corrupted farm/period pair must fail, not disappear.
    for v_expense in select e.* from economics_v2.group_posture_financial_expenses e
      where e.period_id=p_period_id order by e.occurred_on,e.id loop
      v_entity:=v_expense.id;
      if v_expense.id is null or v_expense.granja_id is distinct from p_granja_id
        or v_expense.period_id is distinct from p_period_id or v_expense.occurred_on is null
        or not pg_catalog.isfinite(v_expense.occurred_on) or v_expense.occurred_on<v_period.starts_on
        or v_expense.occurred_on>current_date or v_expense.amount is null or v_expense.amount<=0
        or v_expense.amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
        or v_expense.category is distinct from nullif(pg_catalog.btrim(v_expense.category),'')
        or v_expense.note is distinct from nullif(pg_catalog.btrim(v_expense.note),'')
        or v_expense.created_by is null or not exists(select 1 from auth.users u where u.id=v_expense.created_by)
        or v_expense.created_at is null or v_expense.updated_at is null or not pg_catalog.isfinite(v_expense.created_at)
        or not pg_catalog.isfinite(v_expense.updated_at) or v_expense.updated_at is distinct from v_expense.created_at
        or v_expense.created_at>pg_catalog.clock_timestamp() then exit read_expenses; end if;
      v_rows:=v_rows||pg_catalog.jsonb_build_array(pg_catalog.to_jsonb(v_expense));
      v_count:=v_count+1; v_total:=v_total+v_expense.amount;
    end loop;
    return pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
      'granja_id',p_granja_id,'period_id',p_period_id,'period',pg_catalog.to_jsonb(v_period),
      'ledger_scope','observed_only','historical_costs_complete',false,'observed_count',v_count,
      'ledger_total',v_total,'expenses',v_rows);
  end read_expenses;
  raise exception using errcode=v_state,message='Invalid posture expense read',detail=pg_catalog.jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;

create function economics_v2.guard_group_posture_financial_expense()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare
  v_actor uuid;
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_stored economics_v2.group_posture_financial_expenses%rowtype;
  v_scope jsonb;
  v_start date;
  v_now timestamptz;
  v_state text := '23514';
  v_code text := 'invariant_violation';
  v_field text := 'expense_id';
  v_entity uuid;
begin
  <<validate_expense>>
  begin
    if tg_table_schema<>'economics_v2' or tg_table_name<>'group_posture_financial_expenses' then exit validate_expense; end if;
    if tg_op='TRUNCATE' then exit validate_expense; end if;
    if tg_op in ('UPDATE','DELETE') then v_entity:=old.id; exit validate_expense; end if;
    if tg_op<>'INSERT' or tg_level<>'ROW' then exit validate_expense; end if;
    for v_pass in 1..2 loop
      v_actor:=auth.uid(); v_state:='42501'; v_code:='forbidden'; v_field:='granja_id'; v_entity:=null;
      if v_actor is not null and new.granja_id is null then
        v_state:='22023'; v_code:='invalid_request'; exit validate_expense;
      end if;
      if v_actor is null or not exists(select 1 from public.granjas f
        join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
        left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
        where f.id=new.granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit validate_expense; end if;
      v_field:='period_id'; v_entity:=new.period_id;
      if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
        v_state:='40001'; v_code:='stale_write'; exit validate_expense;
      end if;
      if tg_when='BEFORE' and v_pass=1 then
        if new.id is not null or new.created_by is not null or new.created_at is not null or new.updated_at is not null then
          v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id'; v_entity:=new.id; exit validate_expense;
        end if;
        perform economics_v2.read_group_posture_financial_expenses(new.granja_id,new.period_id);
        perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||new.granja_id::text,0));
        -- Fresh context after the farm wait; lock the actual source before its financial row.
        perform economics_v2.read_group_posture_financial_expenses(new.granja_id,new.period_id);
        select p.* into v_period from economics_v2.group_posture_financial_periods p
        where p.id=new.period_id and p.granja_id=new.granja_id;
        perform g.id from public.grupos g where g.id=v_period.group_id and g.granja_id=new.granja_id for share;
        perform t.id from public.tipo_animal t join public.grupos g on g.tipo_animal_id=t.id
        where g.id=v_period.group_id and g.granja_id=new.granja_id and t.granja_id=new.granja_id for share of t;
        perform c.id from public.cat_proposito_animal c where c.id=v_period.purpose_id and c.granja_id=new.granja_id for share;
        perform m.id from public.mezcla m where m.id=v_period.mixture_id and m.granja_id=new.granja_id for update;
        perform p.id from economics_v2.group_posture_financial_periods p
        where p.id=new.period_id and p.granja_id=new.granja_id for update;
      else
        -- The second pass reauthorizes after every preceding row-lock wait, with fresh reads.
        v_scope:=economics_v2.read_group_posture_financial_expenses(new.granja_id,new.period_id);
        v_start:=(v_scope #>> '{period,starts_on}')::date;
        exit;
      end if;
    end loop;
    v_state:='22023'; v_code:='invalid_request'; v_entity:=new.period_id; v_field:='occurred_on';
    if new.occurred_on is null or not pg_catalog.isfinite(new.occurred_on)
      or new.occurred_on<v_start or new.occurred_on>current_date then exit validate_expense; end if;
    v_field:='amount';
    if new.amount is null or new.amount<=0 or new.amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then exit validate_expense; end if;
    if tg_when='BEFORE' then
      v_now:=pg_catalog.clock_timestamp();
      new.id:=pg_catalog.gen_random_uuid(); new.created_by:=v_actor;
      new.created_at:=v_now; new.updated_at:=v_now;
      new.category:=nullif(pg_catalog.btrim(new.category),''); new.note:=nullif(pg_catalog.btrim(new.note),'');
    end if;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id'; v_entity:=new.id;
    if new.id is null or new.created_by is distinct from v_actor or new.created_at is null or new.updated_at is null
      or not pg_catalog.isfinite(new.created_at) or not pg_catalog.isfinite(new.updated_at)
      or new.updated_at is distinct from new.created_at or new.created_at<pg_catalog.statement_timestamp()
      or new.created_at>pg_catalog.clock_timestamp()
      or new.category is distinct from nullif(pg_catalog.btrim(new.category),'')
      or new.note is distinct from nullif(pg_catalog.btrim(new.note),'') then exit validate_expense; end if;
    if tg_when='AFTER' then
      select e.* into v_stored from economics_v2.group_posture_financial_expenses e where e.id=new.id;
      if not found or v_stored is distinct from new then exit validate_expense; end if;
    end if;
    return new;
  end validate_expense;
  raise exception using errcode=v_state,message='Invalid posture expense storage',detail=pg_catalog.jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;

create function economics_v2.create_group_posture_financial_expense(
  p_granja_id uuid,p_period_id uuid,p_occurred_on date,p_amount numeric,p_category text,p_note text
) returns uuid language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare
  v_actor uuid := auth.uid();
  v_started timestamptz := pg_catalog.clock_timestamp();
  v_inserted economics_v2.group_posture_financial_expenses%rowtype;
  v_stored economics_v2.group_posture_financial_expenses%rowtype;
  v_state text := '42501';
  v_code text := 'forbidden';
  v_field text := 'granja_id';
  v_entity uuid;
begin
  <<create_expense>>
  begin
    -- Guard owns the same inline authorization both before and after its ordered locks.
    if v_actor is not null and p_granja_id is null then
      v_state:='22023'; v_code:='invalid_request'; exit create_expense;
    end if;
    if v_actor is null or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
      left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
      where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit create_expense; end if;
    insert into economics_v2.group_posture_financial_expenses(granja_id,period_id,occurred_on,amount,category,note)
    values(p_granja_id,p_period_id,p_occurred_on,p_amount,p_category,p_note) returning * into v_inserted;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id'; v_entity:=v_inserted.id;
    if not found or v_inserted.id is null
      or row(v_inserted.granja_id,v_inserted.period_id,v_inserted.occurred_on,v_inserted.amount,v_inserted.category,v_inserted.note,v_inserted.created_by)
        is distinct from row(p_granja_id,p_period_id,p_occurred_on,p_amount,nullif(pg_catalog.btrim(p_category),''),nullif(pg_catalog.btrim(p_note),''),v_actor)
      or v_inserted.created_at is null or v_inserted.updated_at is null or not pg_catalog.isfinite(v_inserted.created_at)
      or v_inserted.updated_at is distinct from v_inserted.created_at or v_inserted.created_at<v_started
      or v_inserted.created_at>pg_catalog.clock_timestamp() then exit create_expense; end if;
    -- RETURNING alone does not prove what AFTER triggers left physically stored.
    select e.* into v_stored from economics_v2.group_posture_financial_expenses e where e.id=v_inserted.id;
    if not found or v_stored is distinct from v_inserted then exit create_expense; end if;
    perform economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id);
    v_state:='42501'; v_code:='forbidden'; v_field:='granja_id'; v_entity:=null;
    if auth.uid() is distinct from v_actor or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
      left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
      where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit create_expense; end if;
    return v_stored.id;
  end create_expense;
  raise exception using errcode=v_state,message='Invalid posture expense creation',detail=pg_catalog.jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;

alter function economics_v2.read_group_posture_financial_expenses(uuid,uuid) owner to postgres;
alter function economics_v2.guard_group_posture_financial_expense() owner to postgres;
alter function economics_v2.create_group_posture_financial_expense(uuid,uuid,date,numeric,text,text) owner to postgres;
revoke all on function economics_v2.read_group_posture_financial_expenses(uuid,uuid),
  economics_v2.guard_group_posture_financial_expense(),
  economics_v2.create_group_posture_financial_expense(uuid,uuid,date,numeric,text,text)
from public,anon,authenticated,service_role;
create trigger group_posture_expense_before before insert or update or delete
on economics_v2.group_posture_financial_expenses for each row execute function economics_v2.guard_group_posture_financial_expense();
create trigger group_posture_expense_after after insert
on economics_v2.group_posture_financial_expenses for each row execute function economics_v2.guard_group_posture_financial_expense();
create trigger group_posture_expense_truncate before truncate
on economics_v2.group_posture_financial_expenses for each statement execute function economics_v2.guard_group_posture_financial_expense();
-- No idempotency, settlement, active-population gate, source DML or public gateway.
-- Storage mutation refusal is deliberately extendable by future UPDATE/DELETE units.
-- Existing source guards may cause lock contention/abort; no deadlock immunity is claimed.
commit;
