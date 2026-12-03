-- Private UPDATE only; parent-controlled Sandbox installation, not executed by author.
-- MAX1100: frozen fixture517 + full runtime<=430 + old adaptation<=60 + contingency40.
-- Qualified 20261021200000 CREATE body stays unchanged. No new business helper.
-- Parent must compare installed old bodies to qualified source before installation.
begin;
set local search_path='';
set local timezone='UTC';
do $preflight$
declare p record; q record; v_table oid:=pg_catalog.to_regclass('economics_v2.group_posture_financial_expenses');
  v_expression text; v_valid boolean;
begin
  if current_user<>'postgres' or v_table is null or exists(select 1 from pg_catalog.pg_proc
    where pronamespace='economics_v2'::regnamespace and proname='update_group_posture_financial_expense')
    or exists(select 1 from pg_catalog.pg_trigger where tgrelid=v_table and tgname='group_posture_expense_after_update') then
    raise exception 'Qualified expense table and absent UPDATE targets required';
  end if;
  if not exists(select 1 from pg_catalog.pg_class where oid=v_table and relkind='r'
    and relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity)
    or exists(select 1 from pg_catalog.pg_policy where polrelid=v_table)
    or exists(select 1 from pg_catalog.pg_class c,
      lateral pg_catalog.aclexplode(coalesce(c.relacl,pg_catalog.acldefault('r',c.relowner))) a
      where c.oid=v_table and a.grantee=0)
    or not exists(select 1 from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('auth.uid()')
      and prorettype='uuid'::regtype and provolatile='s' and not prosecdef and pronargs=0) then
    raise exception 'Qualified private storage and stable invoker auth.uid() required';
  end if;
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    if pg_catalog.has_table_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      or pg_catalog.has_any_column_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,REFERENCES') then
      raise exception 'Private expense table/column ACL required';
    end if;
  end loop;
  for q in select * from (values
    ('create_group_posture_financial_expense','uuid,uuid,date,numeric,text,text','uuid','v',array['p_granja_id','p_period_id','p_occurred_on','p_amount','p_category','p_note']),
    ('read_group_posture_financial_expenses','uuid,uuid','jsonb','s',array['p_granja_id','p_period_id']),
    ('guard_group_posture_financial_expense','','trigger','v','{}'::text[])) x(name,args,result,volatility,argnames) loop
    select * into p from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure(format('economics_v2.%s(%s)',q.name,q.args));
    if not found or p.proowner<>'postgres'::regrole or p.prosecdef or p.provolatile::text<>q.volatility
      or p.prorettype<>q.result::regtype or p.pronargdefaults<>0 or p.proretset
      or p.prolang<>(select oid from pg_catalog.pg_language where lanname='plpgsql')
      or coalesce(p.proargnames,'{}')<>q.argnames
      or (p.proconfig @> array['search_path=""','TimeZone=UTC']) is not true
      or (select count(*) from pg_catalog.pg_proc where pronamespace='economics_v2'::regnamespace and proname=q.name)<>1
      or exists(select 1 from pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a
        where a.grantee=0 and a.privilege_type='EXECUTE')
      or pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE') then
      raise exception 'Qualified private function contract required: %',q.name;
    end if;
  end loop;
  if not exists(select 1 from pg_catalog.pg_constraint c where c.conrelid=v_table
    and c.conname='group_posture_expense_clock_check' and c.contype='c' and c.convalidated
    and not c.connoinherit and (select array_agg(a.attname::text order by a.attnum)
      from unnest(c.conkey) k(att) join pg_catalog.pg_attribute a on a.attrelid=v_table and a.attnum=k.att)
        =array['created_at','updated_at']) then raise exception 'Qualified clock CHECK required'; end if;
  select pg_catalog.pg_get_expr(conbin,conrelid) into strict v_expression from pg_catalog.pg_constraint
    where conrelid=v_table and conname='group_posture_expense_clock_check' and contype='c';
  -- Catalog expression truth table, not a deparser-spelling or business-row probe.
  for q in select * from (values
    ('2020-01-01T00:00:00+00','2020-01-01T00:00:00+00',true),
    ('2020-01-01T00:00:00+00','2020-01-01T00:00:00.000001+00',false),
    ('2020-01-01T00:00:00+00','2019-12-31T23:59:59.999999+00',false),
    ('infinity','infinity',false),('-infinity','-infinity',false)) x(created,updated,accepted) loop
    execute format('select (%s) from (select $1::timestamptz created_at,$2::timestamptz updated_at) r',v_expression)
      into v_valid using q.created,q.updated;
    if v_valid is distinct from q.accepted then raise exception 'Qualified equal-clock CHECK required'; end if;
  end loop;
  for q in select * from (values ('group_posture_expense_before',31),('group_posture_expense_after',5),
    ('group_posture_expense_truncate',34)) x(name,kind) loop
    if not exists(select 1 from pg_catalog.pg_trigger where tgrelid=v_table and tgname=q.name and tgtype=q.kind
      and tgenabled='O' and not tgisinternal and tgnargs=0 and tgqual is null
      and tgconstraint=0 and not tgdeferrable and not tginitdeferred
      and tgfoid='economics_v2.guard_group_posture_financial_expense()'::regprocedure) then
      raise exception 'Qualified integrity trigger required: %',q.name;
    end if;
  end loop;
end; $preflight$;
alter table economics_v2.group_posture_financial_expenses drop constraint group_posture_expense_clock_check,
  add constraint group_posture_expense_clock_check check (
    pg_catalog.isfinite(created_at) and pg_catalog.isfinite(updated_at) and updated_at>=created_at);
create or replace function economics_v2.read_group_posture_financial_expenses(p_granja_id uuid,p_period_id uuid)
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
        or not pg_catalog.isfinite(v_expense.updated_at) or v_expense.updated_at<v_expense.created_at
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
create or replace function economics_v2.guard_group_posture_financial_expense()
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
    if tg_op='DELETE' then v_entity:=old.id; exit validate_expense; end if;
    if tg_op not in ('INSERT','UPDATE') or tg_level<>'ROW' then exit validate_expense; end if;
    if tg_op='UPDATE' then
      v_entity:=old.id;
      if row(new.id,new.granja_id,new.period_id,new.created_by,new.created_at)
        is distinct from row(old.id,old.granja_id,old.period_id,old.created_by,old.created_at)
        or (tg_when='BEFORE' and new.updated_at is distinct from old.updated_at) then exit validate_expense; end if;
    end if;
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
        if tg_op='INSERT' and (new.id is not null or new.created_by is not null or new.created_at is not null or new.updated_at is not null) then
          v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id'; v_entity:=new.id; exit validate_expense;
        end if;
        perform economics_v2.read_group_posture_financial_expenses(new.granja_id,new.period_id);
        perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||new.granja_id::text,0));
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
        -- Fresh authorization above and fresh source checks after every preceding wait.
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
    v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id'; v_entity:=new.id;
    if tg_op='UPDATE' then
      begin
        v_now:=old.updated_at+interval '1 microsecond';
      exception when datetime_field_overflow then exit validate_expense;
      end;
    end if;
    if tg_when='BEFORE' then
      if tg_op='INSERT' then
        v_now:=pg_catalog.clock_timestamp();
        new.id:=pg_catalog.gen_random_uuid(); new.created_by:=v_actor;
        new.created_at:=v_now; new.updated_at:=v_now; v_entity:=new.id;
      else
        new.updated_at:=greatest(pg_catalog.clock_timestamp(),v_now);
      end if;
      new.category:=nullif(pg_catalog.btrim(new.category),''); new.note:=nullif(pg_catalog.btrim(new.note),'');
    end if;
    if new.id is null or new.created_by is null or new.created_at is null or new.updated_at is null
      or not pg_catalog.isfinite(new.created_at) or not pg_catalog.isfinite(new.updated_at)
      or new.created_at>pg_catalog.clock_timestamp()
      or new.category is distinct from nullif(pg_catalog.btrim(new.category),'')
      or new.note is distinct from nullif(pg_catalog.btrim(new.note),'') then exit validate_expense; end if;
    if tg_op='INSERT' then
      if new.created_by is distinct from v_actor or new.updated_at is distinct from new.created_at
        or new.created_at<pg_catalog.statement_timestamp() then exit validate_expense; end if;
    -- The upper bound admits OLD+1us ahead of wall clock, unlike updated_at<=now().
    elsif new.updated_at<v_now or new.updated_at<new.created_at
      or new.updated_at>greatest(pg_catalog.clock_timestamp(),v_now) then exit validate_expense;
    end if;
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
create function economics_v2.update_group_posture_financial_expense(
  p_granja_id uuid,p_expense_id uuid,p_period_id uuid,p_expected_updated_at timestamptz,
  p_occurred_on date,p_amount numeric,p_category text,p_note text
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare
  v_actor uuid := auth.uid();
  v_old economics_v2.group_posture_financial_expenses%rowtype;
  v_expected economics_v2.group_posture_financial_expenses%rowtype;
  v_written economics_v2.group_posture_financial_expenses%rowtype;
  v_stored economics_v2.group_posture_financial_expenses%rowtype;
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_state text := '42501';
  v_code text := 'forbidden';
  v_field text := 'granja_id';
  v_entity uuid;
begin
  <<update_expense>>
  begin
    for v_pass in 1..2 loop
      v_state:='42501'; v_code:='forbidden'; v_field:='granja_id'; v_entity:=null;
      if v_actor is not null and p_granja_id is null then
        v_state:='22023'; v_code:='invalid_request'; exit update_expense;
      end if;
      if auth.uid() is distinct from v_actor or v_actor is null or not exists(select 1 from public.granjas f
        join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
        left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
        where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit update_expense; end if;
      v_field:='expense_id'; v_entity:=p_expense_id;
      if p_expense_id is null then v_state:='22023'; v_code:='invalid_request'; exit update_expense; end if;
      if p_period_id is null then
        v_state:='22023'; v_code:='invalid_request'; v_field:='period_id'; v_entity:=null; exit update_expense;
      end if;
      select e.* into v_old from economics_v2.group_posture_financial_expenses e
      where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id;
      if not found or not exists(select 1 from economics_v2.group_posture_financial_periods p
        where p.id=p_period_id and p.granja_id=p_granja_id) then exit update_expense; end if;
      v_state:='22023'; v_code:='invalid_request'; v_field:='expected_updated_at';
      if p_expected_updated_at is null or not pg_catalog.isfinite(p_expected_updated_at) then exit update_expense; end if;
      v_state:='40001'; v_code:='stale_write'; v_field:='period_id'; v_entity:=p_period_id;
      if pg_catalog.current_setting('transaction_isolation')<>'read committed' then exit update_expense; end if;
      perform economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id);
      if v_pass=2 then exit; end if;
      perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_granja_id::text,0));
      perform economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id);
      select p.* into v_period from economics_v2.group_posture_financial_periods p
      where p.id=p_period_id and p.granja_id=p_granja_id;
      perform g.id from public.grupos g where g.id=v_period.group_id and g.granja_id=p_granja_id for share;
      perform t.id from public.tipo_animal t join public.grupos g on g.tipo_animal_id=t.id
      where g.id=v_period.group_id and g.granja_id=p_granja_id and t.granja_id=p_granja_id for share of t;
      perform c.id from public.cat_proposito_animal c where c.id=v_period.purpose_id and c.granja_id=p_granja_id for share;
      perform m.id from public.mezcla m where m.id=v_period.mixture_id and m.granja_id=p_granja_id for update;
      perform p.id from economics_v2.group_posture_financial_periods p
      where p.id=p_period_id and p.granja_id=p_granja_id for update;
      perform e.id from economics_v2.group_posture_financial_expenses e
      where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id for update;
    end loop;
    v_state:='40001'; v_code:='stale_write'; v_field:='expected_updated_at'; v_entity:=p_expense_id;
    if v_old.updated_at is distinct from p_expected_updated_at then exit update_expense; end if;
    v_expected:=v_old;
    v_expected.occurred_on:=p_occurred_on; v_expected.amount:=p_amount;
    v_expected.category:=nullif(pg_catalog.btrim(p_category),''); v_expected.note:=nullif(pg_catalog.btrim(p_note),'');
    update economics_v2.group_posture_financial_expenses e
    set occurred_on=p_occurred_on,amount=p_amount,category=p_category,note=p_note
    where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id
      and e.updated_at=p_expected_updated_at returning e.* into v_written;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id';
    if not found or v_written.updated_at is null or not pg_catalog.isfinite(v_written.updated_at)
      or v_written.updated_at<=v_old.updated_at then exit update_expense; end if;
    v_expected.updated_at:=v_written.updated_at;
    if v_written is distinct from v_expected then exit update_expense; end if;
    select e.* into v_stored from economics_v2.group_posture_financial_expenses e where e.id=p_expense_id;
    if not found or v_stored is distinct from v_written then exit update_expense; end if;
    perform economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id);
    v_state:='42501'; v_code:='forbidden'; v_field:='granja_id'; v_entity:=null;
    if auth.uid() is distinct from v_actor or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
      left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
      where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit update_expense; end if;
    return pg_catalog.jsonb_build_object('expense_id',v_stored.id,'updated_at',v_stored.updated_at);
  end update_expense;
  raise exception using errcode=v_state,message='Invalid posture expense update',detail=pg_catalog.jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;
alter function economics_v2.update_group_posture_financial_expense(uuid,uuid,uuid,timestamptz,date,numeric,text,text) owner to postgres;
revoke all on function economics_v2.update_group_posture_financial_expense(uuid,uuid,uuid,timestamptz,date,numeric,text,text),
  economics_v2.read_group_posture_financial_expenses(uuid,uuid),economics_v2.guard_group_posture_financial_expense()
from public,anon,authenticated,service_role;
create trigger group_posture_expense_after_update after update on economics_v2.group_posture_financial_expenses
for each row execute function economics_v2.guard_group_posture_financial_expense();
-- Optimistic predicate belongs to UPDATE function only; raw owner SQL is not versioned.
-- Raw UPDATE already holds its target before triggers; lock contention may abort.
-- No source writes, backfill, retry, public API, idempotency or concurrency proof.
commit;
