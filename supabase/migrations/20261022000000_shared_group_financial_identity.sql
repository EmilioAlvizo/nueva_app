-- Private shared identity and ornamental production boundary; no public business-close gateway.
-- Frozen 511-line human fixture; author-only here, parent-controlled Sandbox installation.
-- Whole-unit ceiling1200 includes runtime550, coupled regressions70, contingency40, reused26.
-- Reused26: 20261002203000 lines2-27, error formatter and live writer actor, unchanged.
-- Parent installer must compare FULL existing function/trigger/catalog bytes before/after;
-- new bodies against this entire file, view structurally/canonically, never MD5-only evidence.
-- Existing posture authority/FKs/rowtypes/readers remain untouched. No backfill/business DML.
begin;
set local search_path='';
set local timezone='UTC';
do $preflight$
declare v_name text; v_role text; r record; q record; v_parent regclass; v_columns smallint[];
begin
  if current_user<>'postgres' then raise exception 'Private postgres installation required'; end if;
  if pg_catalog.current_setting('server_version_num')::integer<150000 then
    raise exception 'PostgreSQL15+ required for security-invoker identity view';
  end if;
  foreach v_role in array array['postgres','anon','authenticated','service_role'] loop
    if pg_catalog.to_regrole(v_role) is null then raise exception 'Missing required role: %',v_role; end if;
  end loop;
  if not exists(select 1 from pg_catalog.pg_roles where rolname='postgres' and (rolsuper or rolbypassrls)) then
    raise exception 'Qualified postgres FORCE-RLS bypass capability required';
  end if;
  for q in select * from (values('public.granjas','id','uuid'),('public.granjas','owner_id','uuid'),
    ('public.grupos','id','uuid'),('public.grupos','granja_id','uuid'),('public.grupos','tipo_animal_id','uuid'),
    ('public.tipo_animal','id','uuid'),('public.tipo_animal','granja_id','uuid'),
    ('public.cat_proposito_animal','id','uuid'),('public.cat_proposito_animal','granja_id','uuid'),
    ('public.cat_proposito_animal','codigo_calculo','text'),('public.cat_proposito_animal','activo','boolean'),
    ('public.miembros_granja','granja_id','uuid'),('public.miembros_granja','user_id','uuid'),
    ('public.miembros_granja','rol','public.rol_miembro'),('economics_v2.feature_flags','granja_id','uuid'),
    ('economics_v2.feature_flags','economics_v2_enabled','boolean')) x(relation,col,kind) loop
    if not exists(select 1 from pg_catalog.pg_class c join pg_catalog.pg_attribute a on a.attrelid=c.oid
      where c.oid=pg_catalog.to_regclass(q.relation) and c.relkind in ('r','p') and a.attname=q.col
      and a.atttypid=pg_catalog.to_regtype(q.kind) and a.attnum>0 and not a.attisdropped) then
      raise exception 'Incompatible parent/authorization column: %.%',q.relation,q.col;
    end if;
  end loop;
  if pg_catalog.to_regnamespace('economics_v2') is null then raise exception 'Missing economics_v2 schema'; end if;
  foreach v_name in array array['group_financial_periods','group_financial_period_identities',
    'group_financial_periods_pkey','group_financial_periods_group_idx','group_financial_periods_purpose_idx','group_financial_periods_page_idx'] loop
    if pg_catalog.to_regclass('economics_v2.'||v_name) is not null
      or pg_catalog.to_regtype('economics_v2.'||v_name) is not null then raise exception 'New relation/type name occupied: %',v_name; end if;
  end loop;
  foreach v_name in array array['open_group_financial_period','close_group_financial_period',
    'read_group_financial_period_identity','list_group_financial_period_identities','guard_group_financial_period','guard_group_financial_metadata'] loop
    if exists(select 1 from pg_catalog.pg_proc where pronamespace='economics_v2'::regnamespace and proname=v_name) then
      raise exception 'New function name occupied: %',v_name;
    end if;
  end loop;
  for r in select * from (values('public.granjas',array['id']),('auth.users',array['id']),
    ('public.grupos',array['granja_id','id']),('public.cat_proposito_animal',array['granja_id','id'])) x(parent,columns) loop
    v_parent:=pg_catalog.to_regclass(r.parent);
    select pg_catalog.array_agg(a.attnum order by k.ordinality) into v_columns
    from pg_catalog.unnest(r.columns) with ordinality k(name,ordinality)
    join pg_catalog.pg_attribute a on a.attrelid=v_parent and a.attname=k.name and not a.attisdropped;
    if pg_catalog.cardinality(v_columns) is distinct from pg_catalog.cardinality(r.columns)
      or not exists(select 1 from pg_catalog.pg_index i where i.indrelid=v_parent and i.indisunique
        and i.indisvalid and i.indisready and i.indimmediate and i.indpred is null and i.indexprs is null
        and i.indnkeyatts=pg_catalog.cardinality(v_columns) and (select pg_catalog.array_agg(k.attnum order by k.ordinality)
          from pg_catalog.unnest(i.indkey) with ordinality k(attnum,ordinality) where k.ordinality<=i.indnkeyatts)=v_columns) then
      raise exception 'Missing parent unique index/key: %',r.parent;
    end if;
  end loop;
  foreach v_name in array array['raise_group_writer_error(text,text,text,uuid)','assert_group_writer_actor(uuid)'] loop
    select * into r from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('economics_v2.'||v_name);
    if not found or r.prosecdef or r.proowner<>'postgres'::regrole or r.provolatile<>'v' or r.pronargdefaults<>0
      or r.prokind<>'f' or r.proretset or r.proisstrict or r.proleakproof
      or r.proargmodes is not null or r.prolang<>(select oid from pg_catalog.pg_language where lanname='plpgsql')
      or (select pg_catalog.count(*) from pg_catalog.pg_proc where pronamespace=r.pronamespace and proname=r.proname)<>1
      or r.prorettype<>(case when v_name like 'raise_%' then 'void'::regtype else 'uuid'::regtype end)
      or r.proargnames is distinct from (case when v_name like 'raise_%'
        then array['p_state','p_code','p_field','p_entity'] else array['p_granja_id'] end)
      or not coalesce(r.proconfig @> array['search_path=""'],false)
      or pg_catalog.cardinality(r.proconfig)<>1
      or exists(select 1 from pg_catalog.aclexplode(coalesce(r.proacl,pg_catalog.acldefault('f',r.proowner))) a where a.grantee=0)
      or pg_catalog.has_function_privilege('anon',r.oid,'EXECUTE') or pg_catalog.has_function_privilege('authenticated',r.oid,'EXECUTE') then
      raise exception 'Incompatible private writer dependency: %',v_name;
    end if;
  end loop;
  if not exists(select 1 from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('auth.uid()')
    and prorettype='uuid'::regtype and provolatile='s' and not prosecdef and pronargs=0) then
    raise exception 'Qualified stable invoker auth.uid required';
  end if;
  foreach v_name in array array['admit_group_posture_financial_period(uuid,uuid,uuid,uuid)',
    'guard_group_posture_financial_period()','sync_group_posture_financial_mixture()',
    'guard_group_posture_financial_metadata()','guard_group_posture_population_metadata()',
    'read_group_posture_feed_source(uuid,uuid)','read_group_posture_population_source(uuid,uuid)',
    'read_group_posture_financial_expenses(uuid,uuid)','read_group_posture_financial_result(uuid,uuid)'] loop
    if pg_catalog.to_regprocedure('economics_v2.'||v_name) is null then raise exception 'Missing qualified posture dependency: %',v_name; end if;
  end loop;
  if (select pg_catalog.array_agg(attname::text order by attnum) from pg_catalog.pg_attribute
    where attrelid='economics_v2.group_posture_financial_periods'::regclass and attnum>0 and not attisdropped)
    is distinct from array['id','granja_id','group_id','purpose_id','mixture_id','starts_on','status','ends_on','production_closed_on','created_at','updated_at'] then
    raise exception 'Qualified posture rowtype mismatch';
  end if;
  if exists(select 1 from pg_catalog.pg_attribute where attrelid='economics_v2.group_posture_financial_periods'::regclass
    and attnum>0 and not attisdropped and atttypid<>(case when attname in ('starts_on','ends_on','production_closed_on') then 'date'::regtype
      when attname in ('created_at','updated_at') then 'timestamptz'::regtype when attname='status' then 'text'::regtype else 'uuid'::regtype end)) then
    raise exception 'Qualified posture column type mismatch';
  end if;
  for q in select * from (values('admit_group_posture_financial_period(uuid,uuid,uuid,uuid)',false,'jsonb'),
    ('guard_group_posture_financial_period()',false,'trigger'),('sync_group_posture_financial_mixture()',true,'trigger'),
    ('guard_group_posture_financial_metadata()',true,'trigger'),('guard_group_posture_population_metadata()',true,'trigger')) x(signature,definer,result_type) loop
    select * into r from pg_catalog.pg_proc where oid=('economics_v2.'||q.signature)::regprocedure;
    if r.proowner<>'postgres'::regrole or r.prosecdef<>q.definer or r.prorettype<>q.result_type::regtype
      or r.provolatile<>'v' or (r.proconfig @> array['search_path=""']) is not true then
      raise exception 'Incompatible qualified posture helper: %',q.signature;
    end if;
  end loop;
  for q in select * from (values('group_posture_financial_period_integrity','economics_v2.group_posture_financial_periods',
    'guard_group_posture_financial_period()',31),('mezcla_financial_posture_guard','public.mezcla','sync_group_posture_financial_mixture()',27),
    ('mezcla_posture_financial_sync','public.mezcla','sync_group_posture_financial_mixture()',17),
    ('group_posture_financial_group_guard','public.grupos','guard_group_posture_financial_metadata()',27),
    ('group_posture_financial_purpose_guard','public.cat_proposito_animal','guard_group_posture_financial_metadata()',27)) x(name,relation,signature,kind) loop
    if not exists(select 1 from pg_catalog.pg_trigger where tgname=q.name and tgrelid=q.relation::regclass
      and tgfoid=('economics_v2.'||q.signature)::regprocedure and tgtype=q.kind and tgenabled='O'
      and not tgisinternal and tgqual is null and tgattr::text='') then
      raise exception 'Incompatible qualified posture trigger: %',q.name;
    end if;
  end loop;
  foreach v_name in array array['granjas','tipo_animal','grupos','cat_proposito_animal'] loop
    if not exists(select 1 from pg_catalog.pg_trigger where tgrelid=('public.'||v_name)::regclass
      and tgname='aa_gppt_'||v_name||'_barrier' and tgtype=62 and tgenabled='O'
      and not tgisinternal and tgqual is null and tgattr::text=''
      and tgfoid='economics_v2.guard_group_posture_population_metadata()'::regprocedure) then raise exception 'Missing population barrier: %',v_name; end if;
    if not exists(select 1 from pg_catalog.pg_trigger where tgrelid=('public.'||v_name)::regclass
      and tgname='aa_gppt_'||v_name||'_identity' and tgtype=27 and tgenabled='O' and not tgisinternal
      and tgqual is null and tgattr::text='' and tgfoid='economics_v2.guard_group_posture_population_metadata()'::regprocedure) then
      raise exception 'Missing population metadata identity guard: %',v_name;
    end if;
    if exists(select 1 from pg_catalog.pg_trigger where tgrelid=('public.'||v_name)::regclass
      and tgname in ('group_financial_'||v_name||'_identity','group_financial_'||v_name||'_truncate')) then raise exception 'New metadata trigger name occupied: %',v_name; end if;
  end loop;
  if exists(select 1 from pg_catalog.pg_trigger where tgname in
    ('group_financial_period_integrity','zzzz_group_financial_period_verified','group_financial_period_truncate')) then
    raise exception 'New native trigger name occupied';
  end if;
end; $preflight$;

create table economics_v2.group_financial_periods (
  id uuid primary key,
  granja_id uuid not null references public.granjas(id),
  group_id uuid not null,
  purpose_id uuid not null,
  starts_on date not null,
  production_closed_on date,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  created_by uuid not null references auth.users(id),
  updated_by uuid not null references auth.users(id),
  foreign key (granja_id,group_id) references public.grupos(granja_id,id),
  foreign key (granja_id,purpose_id) references public.cat_proposito_animal(granja_id,id),
  check (pg_catalog.isfinite(starts_on) and starts_on<=current_date),
  check (production_closed_on is null or (pg_catalog.isfinite(production_closed_on)
    and production_closed_on>=starts_on and production_closed_on<=current_date and production_closed_on<'5874897-12-31'::date)),
  check (pg_catalog.isfinite(created_at) and pg_catalog.isfinite(updated_at) and updated_at>=created_at)
);
alter table economics_v2.group_financial_periods owner to postgres;
alter table economics_v2.group_financial_periods enable row level security;
alter table economics_v2.group_financial_periods force row level security;
revoke all on table economics_v2.group_financial_periods from public,anon,authenticated,service_role;
create index group_financial_periods_group_idx on economics_v2.group_financial_periods(granja_id,group_id);
create index group_financial_periods_purpose_idx on economics_v2.group_financial_periods(granja_id,purpose_id);
create index group_financial_periods_page_idx on economics_v2.group_financial_periods(granja_id,starts_on desc,id desc);
comment on table economics_v2.group_financial_periods is
  'Native ornamental identity only; explicit immutable production boundary, not readiness, settlement or client Cycle replacement.';
create view economics_v2.group_financial_period_identities with (security_invoker=true) as
select 'posture_financial_period'::text source_kind,p.id period_id,'posture_financial_period:'||p.id::text stable_key,
  p.granja_id,p.group_id,p.purpose_id,'posture_mixture.v1'::text policy_code,p.starts_on,
  p.production_closed_on,p.ends_on,p.status,p.created_at,p.updated_at
from economics_v2.group_posture_financial_periods p
union all
select 'native_financial_period'::text,n.id,'native_financial_period:'||n.id::text,
  n.granja_id,n.group_id,n.purpose_id,'explicit_group_period.v1'::text,n.starts_on,n.production_closed_on,
  n.production_closed_on+1,case when n.production_closed_on is null then 'open'::text else 'production_closed'::text end,
  n.created_at,n.updated_at from economics_v2.group_financial_periods n;
alter view economics_v2.group_financial_period_identities owner to postgres;
revoke all on table economics_v2.group_financial_period_identities from public,anon,authenticated,service_role;
comment on view economics_v2.group_financial_period_identities is
  'Read-only UNION ALL identities keyed by (source_kind,period_id), never an FK target or occupancy/financial-coverage claim.';

create function economics_v2.guard_group_financial_period()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid; v_type uuid; v_code text; v_active boolean; v_live jsonb; v_now timestamptz;
begin
  if tg_table_schema<>'economics_v2' or tg_table_name<>'group_financial_periods'
    or tg_op not in ('INSERT','UPDATE','DELETE','TRUNCATE') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  if tg_op='TRUNCATE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',null);
  elsif tg_op='DELETE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',old.id);
  end if;
  if tg_op='UPDATE' and (row(new.id,new.granja_id,new.group_id,new.purpose_id,new.starts_on,new.created_at,new.created_by)
    is distinct from row(old.id,old.granja_id,old.group_id,old.purpose_id,old.starts_on,old.created_at,old.created_by)
    or old.production_closed_on is not null or new.production_closed_on is null) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',old.id);
  end if;
  if tg_when='AFTER' then
    select pg_catalog.to_jsonb(n) into v_live from economics_v2.group_financial_periods n where n.id=new.id;
    if v_live is distinct from pg_catalog.to_jsonb(new) or new.updated_by is distinct from auth.uid()
      or (tg_op='INSERT' and (new.created_by is distinct from auth.uid() or new.created_at is distinct from new.updated_at))
      or (tg_op='UPDATE' and new.updated_at<=old.updated_at) or new.updated_at>pg_catalog.clock_timestamp() then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',new.id);
    end if;
    if not exists(select 1 from public.grupos g join public.tipo_animal t on t.id=g.tipo_animal_id and t.granja_id=g.granja_id
      join public.cat_proposito_animal c on c.id=new.purpose_id and c.granja_id=g.granja_id and c.codigo_calculo='ornamental'
      where g.id=new.group_id and g.granja_id=new.granja_id and (tg_op<>'INSERT' or c.activo)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',new.id);
    end if;
    return new;
  end if;
  if (tg_op='INSERT' and (new.id is not null or new.created_at is not null or new.updated_at is not null
    or new.created_by is not null or new.updated_by is not null or new.production_closed_on is not null))
    or (tg_op='UPDATE' and row(new.updated_at,new.updated_by) is distinct from row(old.updated_at,old.updated_by)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',new.id);
  end if;
  if new.granja_id is null or new.group_id is null or new.purpose_id is null or new.starts_on is null
    or not pg_catalog.isfinite(new.starts_on) or new.starts_on>current_date
    or (new.production_closed_on is not null and (not pg_catalog.isfinite(new.production_closed_on)
      or new.production_closed_on<new.starts_on or new.production_closed_on>current_date
      or new.production_closed_on>='5874897-12-31'::date)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',new.id);
  end if;
  v_actor:=economics_v2.assert_group_writer_actor(new.granja_id);
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',new.id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||new.granja_id::text,0));
  perform f.id from public.granjas f where f.id=new.granja_id for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',new.granja_id);
  end if;
  select g.tipo_animal_id into v_type from public.grupos g where g.granja_id=new.granja_id and g.id=new.group_id for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',new.group_id);
  end if;
  perform t.id from public.tipo_animal t where t.id=v_type and t.granja_id=new.granja_id for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',new.group_id);
  end if;
  select c.codigo_calculo,c.activo into v_code,v_active from public.cat_proposito_animal c
    where c.id=new.purpose_id and c.granja_id=new.granja_id for share;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',new.purpose_id);
  end if;
  if v_code is distinct from 'ornamental' or (tg_op='INSERT' and v_active is distinct from true) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',new.purpose_id);
  end if;
  v_actor:=economics_v2.assert_group_writer_actor(new.granja_id);
  v_now:=pg_catalog.clock_timestamp();
  if tg_op='INSERT' then
    new.id:=pg_catalog.gen_random_uuid();
    new.created_by:=v_actor;
    new.created_at:=v_now;
  elsif v_now<=old.updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',old.id);
  end if;
  new.updated_by:=v_actor;
  new.updated_at:=v_now;
  return new;
end; $$;

create function economics_v2.guard_group_financial_metadata()
returns trigger language plpgsql volatile security definer set search_path='' set timezone='UTC' as $$
declare v_old jsonb; v_new jsonb; v_keys text[]; v_field text; v_farm uuid; v_bound boolean;
begin
  if tg_table_schema<>'public' or tg_table_name not in ('granjas','tipo_animal','grupos','cat_proposito_animal')
    or tg_op not in ('UPDATE','DELETE','TRUNCATE') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  -- Invariant-only private lookup, never a source editing permission or an actor replacement.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',null);
  end if;
  v_field:=(case tg_table_name when 'granjas' then 'granja_id' when 'tipo_animal' then 'type_id' when 'grupos' then 'group_id' else 'purpose_id' end);
  if tg_op='TRUNCATE' then
    if exists(select 1 from economics_v2.group_financial_periods) then
      perform economics_v2.raise_group_writer_error('23514','binding_conflict',v_field,null);
    end if;
    return null;
  end if;
  v_old:=pg_catalog.to_jsonb(old); v_new:=(case when tg_op='DELETE' then null else pg_catalog.to_jsonb(new) end);
  for v_farm in select distinct f from pg_catalog.unnest(array[
    (v_old->>(case when tg_table_name='granjas' then 'id' else 'granja_id' end))::uuid,
    (v_new->>(case when tg_table_name='granjas' then 'id' else 'granja_id' end))::uuid]) f where f is not null order by f loop
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||v_farm::text,0));
  end loop;
  v_keys:=(case tg_table_name when 'granjas' then array['id'] when 'tipo_animal' then array['id','granja_id']
    when 'grupos' then array['id','granja_id','tipo_animal_id'] else array['id','granja_id','codigo_calculo'] end);
  if tg_op='UPDATE' and not exists(select 1 from pg_catalog.unnest(v_keys) k where (v_old->k) is distinct from (v_new->k)) then return new; end if;
  select exists(select 1 from economics_v2.group_financial_periods n where (case tg_table_name
    when 'granjas' then n.granja_id=(v_old->>'id')::uuid when 'grupos' then n.group_id=(v_old->>'id')::uuid
    when 'cat_proposito_animal' then n.purpose_id=(v_old->>'id')::uuid else exists(select 1 from public.grupos g
      where g.id=n.group_id and g.granja_id=n.granja_id and g.tipo_animal_id=(v_old->>'id')::uuid) end)) into v_bound;
  if v_bound then perform economics_v2.raise_group_writer_error('23514','binding_conflict',v_field,(v_old->>'id')::uuid); end if;
  if tg_op='DELETE' then return old; end if;
  return new;
end; $$;

create function economics_v2.open_group_financial_period(
  p_granja_id uuid,p_group_id uuid,p_purpose_id uuid,p_starts_on date
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_period economics_v2.group_financial_periods%rowtype; v_live jsonb; v_result jsonb;
  v_started timestamptz:=pg_catalog.clock_timestamp(); v_count bigint;
begin
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  if p_group_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','group_id',null);
  end if;
  if p_purpose_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',null);
  end if;
  if p_starts_on is null or not pg_catalog.isfinite(p_starts_on) or p_starts_on>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','starts_on',null);
  end if;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',p_granja_id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select pg_catalog.count(*) into v_count from economics_v2.group_financial_periods n where n.granja_id=p_granja_id;
  -- BEFORE guard certifies live farm/Group/type/purpose and derives UUID/actors/clocks.
  insert into economics_v2.group_financial_periods(granja_id,group_id,purpose_id,starts_on)
    values(p_granja_id,p_group_id,p_purpose_id,p_starts_on) returning * into v_period;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',null);
  end if;
  select pg_catalog.to_jsonb(n) into v_live from economics_v2.group_financial_periods n where n.id=v_period.id;
  if v_live is distinct from pg_catalog.to_jsonb(v_period) or v_period.id is null
    or (select pg_catalog.count(*) from economics_v2.group_financial_periods n where n.granja_id=p_granja_id)<>v_count+1
    or row(v_period.granja_id,v_period.group_id,v_period.purpose_id,v_period.starts_on) is distinct from row(p_granja_id,p_group_id,p_purpose_id,p_starts_on)
    or v_period.production_closed_on is not null or v_period.created_by is distinct from auth.uid()
    or v_period.updated_by is distinct from auth.uid() or v_period.created_at is distinct from v_period.updated_at
    or v_period.created_at<v_started or v_period.updated_at>pg_catalog.clock_timestamp() then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',v_period.id);
  end if;
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select pg_catalog.to_jsonb(v) into v_result from economics_v2.group_financial_period_identities v
    where v.source_kind='native_financial_period' and v.period_id=v_period.id and v.granja_id=p_granja_id;
  if v_result is null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',v_period.id);
  end if;
  return v_result;
end; $$;

create function economics_v2.close_group_financial_period(
  p_granja_id uuid,p_period_id uuid,p_expected_updated_at timestamptz,p_production_closed_on date
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_old economics_v2.group_financial_periods%rowtype; v_new economics_v2.group_financial_periods%rowtype;
  v_type uuid; v_live jsonb; v_result jsonb; v_count bigint;
begin
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  if p_period_id is null then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null);
  end if;
  if p_expected_updated_at is null or not pg_catalog.isfinite(p_expected_updated_at) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_updated_at',p_period_id);
  end if;
  if p_production_closed_on is null or not pg_catalog.isfinite(p_production_closed_on)
    or p_production_closed_on>current_date or p_production_closed_on>='5874897-12-31'::date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','production_closed_on',p_period_id);
  end if;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select n.* into v_old from economics_v2.group_financial_periods n where n.id=p_period_id and n.granja_id=p_granja_id;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  perform f.id from public.granjas f where f.id=p_granja_id for share;
  select g.tipo_animal_id into v_type from public.grupos g where g.id=v_old.group_id and g.granja_id=p_granja_id for share;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  perform t.id from public.tipo_animal t where t.id=v_type and t.granja_id=p_granja_id for share;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  perform c.id from public.cat_proposito_animal c where c.id=v_old.purpose_id and c.granja_id=p_granja_id and c.codigo_calculo='ornamental' for share;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  select n.* into v_old from economics_v2.group_financial_periods n where n.id=p_period_id and n.granja_id=p_granja_id for update;
  if not found then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id);
  end if;
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  if v_old.updated_at is distinct from p_expected_updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  if v_old.production_closed_on is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',p_period_id);
  end if;
  if p_production_closed_on<v_old.starts_on then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','production_closed_on',p_period_id);
  end if;
  select pg_catalog.count(*) into v_count from economics_v2.group_financial_periods n where n.granja_id=p_granja_id;
  -- Token authority is this predicate; raw owner row DML cannot claim a client token check.
  update economics_v2.group_financial_periods set production_closed_on=p_production_closed_on
    where id=p_period_id and granja_id=p_granja_id and updated_at=p_expected_updated_at returning * into v_new;
  if not found then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  select pg_catalog.to_jsonb(n) into v_live from economics_v2.group_financial_periods n where n.id=p_period_id;
  if v_live is distinct from pg_catalog.to_jsonb(v_new)
    or (select pg_catalog.count(*) from economics_v2.group_financial_periods n where n.granja_id=p_granja_id)<>v_count
    or (pg_catalog.to_jsonb(v_new)-'production_closed_on'-'updated_at'-'updated_by')
      is distinct from (pg_catalog.to_jsonb(v_old)-'production_closed_on'-'updated_at'-'updated_by')
    or v_new.production_closed_on is distinct from p_production_closed_on or v_new.updated_by is distinct from auth.uid()
    or v_new.updated_at<=v_old.updated_at or v_new.updated_at>pg_catalog.clock_timestamp() then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select pg_catalog.to_jsonb(v) into v_result from economics_v2.group_financial_period_identities v
    where v.source_kind='native_financial_period' and v.period_id=p_period_id and v.granja_id=p_granja_id;
  if v_result is null then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  return v_result;
end; $$;

create function economics_v2.read_group_financial_period_identity(p_granja_id uuid,p_source_kind text,p_period_id uuid)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid:=auth.uid(); v_result jsonb;
begin
  if v_actor is null then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_granja_id); end if;
  if p_granja_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','granja_id',null); end if;
  if not exists(select 1 from public.granjas f join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
    where f.id=p_granja_id and (f.owner_id=v_actor or exists(select 1 from public.miembros_granja m
      where m.granja_id=f.id and m.user_id=v_actor and m.rol::text in ('owner','editor','viewer')))) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_granja_id);
  end if;
  if p_source_kind is null or p_source_kind not in ('native_financial_period','posture_financial_period') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','source_kind',null);
  end if;
  if p_period_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null); end if;
  select pg_catalog.to_jsonb(v) into v_result from economics_v2.group_financial_period_identities v
    where v.granja_id=p_granja_id and v.source_kind=p_source_kind and v.period_id=p_period_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  return v_result;
end; $$;

create function economics_v2.list_group_financial_period_identities(
  p_granja_id uuid,p_limit integer,p_cursor_starts_on date,p_cursor_source_kind text,p_cursor_period_id uuid
) returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid:=auth.uid(); v_items jsonb; v_more boolean; v_cursor jsonb; v_last jsonb; v_parts integer;
begin
  if v_actor is null then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_granja_id); end if;
  if p_granja_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','granja_id',null); end if;
  if not exists(select 1 from public.granjas f join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
    where f.id=p_granja_id and (f.owner_id=v_actor or exists(select 1 from public.miembros_granja m
      where m.granja_id=f.id and m.user_id=v_actor and m.rol::text in ('owner','editor','viewer')))) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',p_granja_id);
  end if;
  if p_limit is null or p_limit<1 or p_limit>100 then perform economics_v2.raise_group_writer_error('22023','invalid_request','limit',null); end if;
  v_parts:=(p_cursor_starts_on is not null)::integer+(p_cursor_source_kind is not null)::integer+(p_cursor_period_id is not null)::integer;
  if v_parts not in (0,3) or (v_parts=3 and (not pg_catalog.isfinite(p_cursor_starts_on)
    or p_cursor_source_kind not in ('native_financial_period','posture_financial_period'))) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','cursor',null);
  end if;
  if v_parts=3 and not exists(select 1 from economics_v2.group_financial_period_identities v
    where v.granja_id=p_granja_id and v.source_kind=p_cursor_source_kind and v.period_id=p_cursor_period_id and v.starts_on=p_cursor_starts_on) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_cursor_period_id);
  end if;
  select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(q) order by q.starts_on desc,q.source_kind collate "C",q.period_id desc),'[]'::jsonb)
    into v_items from (select v.* from economics_v2.group_financial_period_identities v where v.granja_id=p_granja_id
      and (v_parts=0 or v.starts_on<p_cursor_starts_on or (v.starts_on=p_cursor_starts_on and
        (v.source_kind collate "C">p_cursor_source_kind collate "C" or (v.source_kind=p_cursor_source_kind and v.period_id<p_cursor_period_id))))
      order by v.starts_on desc,v.source_kind collate "C",v.period_id desc limit p_limit+1) q;
  v_more:=pg_catalog.jsonb_array_length(v_items)>p_limit;
  if v_more then
    v_items:=v_items-p_limit; v_last:=v_items->(p_limit-1);
    v_cursor:=pg_catalog.jsonb_build_object('starts_on',v_last->'starts_on','source_kind',v_last->'source_kind','period_id',v_last->'period_id');
  end if;
  return pg_catalog.jsonb_build_object('items',v_items,'has_more',v_more,'next_cursor',v_cursor);
end; $$;

-- No default-privilege/global ACL resets; only these new objects are closed and owned.
do $bindings$
declare v_function text; v_table text;
begin
  foreach v_function in array array['guard_group_financial_period()','guard_group_financial_metadata()',
    'open_group_financial_period(uuid,uuid,uuid,date)','close_group_financial_period(uuid,uuid,timestamptz,date)',
    'read_group_financial_period_identity(uuid,text,uuid)','list_group_financial_period_identities(uuid,integer,date,text,uuid)'] loop
    execute 'alter function economics_v2.'||v_function||' owner to postgres';
    execute 'revoke all on function economics_v2.'||v_function||' from public,anon,authenticated,service_role';
  end loop;
  foreach v_table in array array['granjas','tipo_animal','grupos','cat_proposito_animal'] loop
    execute pg_catalog.format('create trigger %I before update or delete on public.%I for each row execute function economics_v2.guard_group_financial_metadata()',
      'group_financial_'||v_table||'_identity',v_table);
    execute pg_catalog.format('create trigger %I before truncate on public.%I for each statement execute function economics_v2.guard_group_financial_metadata()',
      'group_financial_'||v_table||'_truncate',v_table);
  end loop;
end; $bindings$;
create trigger group_financial_period_integrity before insert or update or delete on economics_v2.group_financial_periods
  for each row execute function economics_v2.guard_group_financial_period();
create trigger zzzz_group_financial_period_verified after insert or update or delete on economics_v2.group_financial_periods
  for each row execute function economics_v2.guard_group_financial_period();
create trigger group_financial_period_truncate before truncate on economics_v2.group_financial_periods
  for each statement execute function economics_v2.guard_group_financial_period();
-- Existing aa_gppt_* statement barriers remain the metadata lock prefix, including zero bindings.
-- Native producers reauthorize after waits; trigger definer never grants public editing rights.
-- Planned Cycle UI parity, feed/expense/provenance/results/readiness/settlement are separate units.
-- Human reruns the whole shared fixture then qualified posture identity/feed/population/
-- projection/scenario/result/expense fixtures. Sequential evidence is not concurrency proof.
commit;
