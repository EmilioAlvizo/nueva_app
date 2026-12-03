-- Private native ornamental expense CRUD/common READ; frozen integrated fixture941.
-- Human RED and separate consent reported by parent. Author does not install/execute SQL.
-- Scoped MAX2000: fixture941 + runtime<=859 + coupled review40 + reused45 + contingency115.
-- Target runtime800; all seven full bodies, preflight, schema, bindings and ACL count here.
-- Reused45: 20261002203000 error2-9(8), canonical30-46(17); shared identity430-449(20).
-- Parent compares FULL installed qualified sources before/after, all new bodies to this file.
-- No old body replacement, source DML, parent index, backfill, public gateway or new DEFINER.
-- skill_resolution: .agents/skills/supabase/SKILL.md;
-- .agents/skills/supabase-postgres-best-practices/SKILL.md (exact injected paths).
begin;
set local search_path='';
set local timezone='UTC';
do $preflight$
declare q record; r record; name text; role_name text; parent_key smallint[];
begin
  if current_user<>'postgres' or current_setting('server_version_num')::integer<150000
    or not exists(select 1 from pg_roles where rolname='postgres' and (rolsuper or rolbypassrls)) then
    raise exception 'Private postgres PG15+ FORCE-RLS bypass installation required';
  end if;
  foreach role_name in array array['anon','authenticated','service_role'] loop
    if to_regrole(role_name) is null then raise exception 'Required role missing: %',role_name; end if;
  end loop;
  foreach name in array array['group_financial_expenses','group_financial_expenses_pkey',
    'group_financial_expenses_period_idx','group_financial_expenses_actor_idx'] loop
    if to_regclass('economics_v2.'||name) is not null or to_regtype('economics_v2.'||name) is not null then
      raise exception 'New relation/type name occupied: %',name;
    end if;
  end loop;
  if exists(select 1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname in (
    'create_group_financial_expense','update_group_financial_expense','delete_group_financial_expense',
    'read_group_financial_expenses','read_group_financial_expense_scope','lock_group_financial_expense_scope','guard_group_financial_expense'))
    or exists(select 1 from pg_trigger where tgname in ('group_financial_expense_before','group_financial_expense_after','group_financial_expense_truncate'))
    or exists(select 1 from pg_constraint where connamespace='economics_v2'::regnamespace and conname in (
      'group_financial_expenses_pkey','group_financial_expenses_period_fk','group_financial_expenses_created_by_fkey',
      'group_financial_expense_amount_check','group_financial_expense_date_check','group_financial_expense_text_check','group_financial_expense_clock_check')) then
    raise exception 'New function/trigger/constraint names must all be absent';
  end if;
  if not exists(select 1 from pg_proc where oid=to_regprocedure('auth.uid()') and prorettype='uuid'::regtype
    and provolatile='s' and not prosecdef and pronargs=0 and pronargdefaults=0 and not proretset) then
    raise exception 'Qualified stable invoker UUID auth.uid required';
  end if;
  for q in select * from (values
    ('raise_group_writer_error(text,text,text,uuid)','void','v',false,false,array['p_state','p_code','p_field','p_entity']),
    ('canonical_group_request(jsonb)','jsonb','i',false,false,array['p_value']),
    ('open_group_financial_period(uuid,uuid,uuid,date)','jsonb','v',false,true,array['p_granja_id','p_group_id','p_purpose_id','p_starts_on']),
    ('close_group_financial_period(uuid,uuid,timestamptz,date)','jsonb','v',false,true,array['p_granja_id','p_period_id','p_expected_updated_at','p_production_closed_on']),
    ('read_group_financial_period_identity(uuid,text,uuid)','jsonb','s',false,true,array['p_granja_id','p_source_kind','p_period_id']),
    ('list_group_financial_period_identities(uuid,integer,date,text,uuid)','jsonb','s',false,true,array['p_granja_id','p_limit','p_cursor_starts_on','p_cursor_source_kind','p_cursor_period_id']),
    ('guard_group_financial_period()','trigger','v',false,true,NULL::text[]),
    ('guard_group_financial_metadata()','trigger','v',true,true,NULL::text[]),
    ('link_group_financial_period_feed(uuid,uuid,uuid,date,date)','jsonb','v',false,true,array['p_granja_id','p_period_id','p_mixture_id','p_starts_on','p_ends_on']),
    ('read_group_financial_period_feed_source(uuid,text,uuid)','jsonb','s',false,true,array['p_granja_id','p_source_kind','p_period_id']),
    ('guard_group_financial_period_feed()','trigger','v',false,true,NULL::text[]),
    ('create_group_posture_financial_expense(uuid,uuid,date,numeric,text,text)','uuid','v',false,true,array['p_granja_id','p_period_id','p_occurred_on','p_amount','p_category','p_note']),
    ('read_group_posture_financial_expenses(uuid,uuid)','jsonb','s',false,true,array['p_granja_id','p_period_id']),
    ('update_group_posture_financial_expense(uuid,uuid,uuid,timestamptz,date,numeric,text,text)','jsonb','v',false,true,array['p_granja_id','p_expense_id','p_period_id','p_expected_updated_at','p_occurred_on','p_amount','p_category','p_note']),
    ('delete_group_posture_financial_expense(uuid,uuid,uuid,timestamptz)','jsonb','v',false,true,array['p_granja_id','p_expense_id','p_period_id','p_expected_updated_at']),
    ('guard_group_posture_financial_expense()','trigger','v',false,true,NULL::text[])) x(signature,result,volatility,definer,utc,args) loop
    select * into r from pg_proc where oid=to_regprocedure('economics_v2.'||q.signature);
    if not found or r.proowner<>'postgres'::regrole or r.prosecdef<>q.definer or r.provolatile<>q.volatility::"char"
      or r.prorettype<>q.result::regtype or r.proargnames is distinct from q.args or r.pronargs<>coalesce(cardinality(q.args),0)
      or r.pronargdefaults<>0 or r.proargmodes is not null or r.prokind<>'f' or r.proretset or r.proisstrict or r.proleakproof
      or r.prolang<>(select oid from pg_language where lanname='plpgsql') or length(r.prosrc)=0
      or (r.proconfig @> array['search_path=""']) is not true or cardinality(r.proconfig)<>(case when q.utc then 2 else 1 end)
      or (q.utc and (r.proconfig @> array['TimeZone=UTC']) is not true)
      or (select count(*) from pg_proc where pronamespace=r.pronamespace and proname=r.proname)<>1
      or exists(select 1 from aclexplode(coalesce(r.proacl,acldefault('f',r.proowner))) a where a.grantee=0)
      or has_function_privilege('anon',r.oid,'EXECUTE') or has_function_privilege('authenticated',r.oid,'EXECUTE')
      or (q.utc and has_function_privilege('service_role',r.oid,'EXECUTE')) then raise exception 'Incompatible qualified function: %',q.signature; end if;
    -- These are version sentinels, NOT a substitute for the parent's full source comparison.
    if q.signature='read_group_posture_financial_expenses(uuid,uuid)' and position('v_expense.updated_at<v_expense.created_at' in r.prosrc)=0 then
      raise exception 'Current qualified posture READ required';
    end if;
    if q.signature='guard_group_posture_financial_expense()' and (position('return old;' in r.prosrc)=0
      or position('if tg_op=''DELETE'' then v_entity:=old.id; exit validate_expense; end if;' in r.prosrc)>0) then
      raise exception 'Current qualified OLD-based posture DELETE guard required';
    end if;
  end loop;
  for q in select s.relation,c.col,c.kind from (values
    ('public.granjas',array['id','owner_id'],array['uuid','uuid']),
    ('public.miembros_granja',array['granja_id','user_id','rol'],array['uuid','uuid','public.rol_miembro']),
    ('economics_v2.feature_flags',array['granja_id','economics_v2_enabled'],array['uuid','boolean']),
    ('public.grupos',array['id','granja_id','tipo_animal_id'],array['uuid','uuid','uuid']),
    ('public.tipo_animal',array['id','granja_id'],array['uuid','uuid']),
    ('public.cat_proposito_animal',array['id','granja_id','codigo_calculo','activo'],array['uuid','uuid','text','boolean']),
    ('auth.users',array['id'],array['uuid'])) s(relation,cols,kinds) cross join lateral unnest(s.cols,s.kinds) c(col,kind) loop
    if not exists(select 1 from pg_attribute a join pg_class c on c.oid=a.attrelid where c.oid=to_regclass(q.relation)
      and c.relkind in ('r','p') and a.attname=q.col and a.attnum>0 and not a.attisdropped and a.atttypid=q.kind::regtype) then
      raise exception 'Incompatible actual source column: %.%',q.relation,q.col;
    end if;
  end loop;
  for q in select * from (values
    ('economics_v2.group_financial_periods',array['id','granja_id','group_id','purpose_id','starts_on','production_closed_on','created_at','updated_at','created_by','updated_by']),
    ('economics_v2.group_financial_period_feeds',array['id','granja_id','group_id','period_id','mixture_id','starts_on','ends_on','created_at','updated_at','created_by','updated_by']),
    ('economics_v2.group_posture_financial_periods',array['id','granja_id','group_id','purpose_id','mixture_id','starts_on','status','ends_on','production_closed_on','created_at','updated_at']),
    ('economics_v2.group_posture_financial_expenses',array['id','granja_id','period_id','occurred_on','amount','category','note','created_by','created_at','updated_at'])) s(relation,cols) loop
    if (select array_agg(attname::text order by attnum) from pg_attribute where attrelid=q.relation::regclass
      and attnum>0 and not attisdropped) is distinct from q.cols
      or not exists(select 1 from pg_class where oid=q.relation::regclass and relkind='r' and not relispartition
        and relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity)
      or exists(select 1 from pg_policy where polrelid=q.relation::regclass) then raise exception 'Qualified private rowtype required: %',q.relation; end if;
    if exists(select 1 from pg_attribute where attrelid=q.relation::regclass and attnum>0 and not attisdropped
      and atttypid<>(case when attname in ('starts_on','ends_on','production_closed_on','occurred_on') then 'date'::regtype
        when attname in ('created_at','updated_at') then 'timestamptz'::regtype when attname in ('status','category','note') then 'text'::regtype
        when attname='amount' then 'numeric'::regtype else 'uuid'::regtype end)) then raise exception 'Qualified physical column types required'; end if;
    if exists(select 1 from pg_attribute where attrelid=q.relation::regclass and attnum>0 and not attisdropped
      and (atttypmod<>-1 or attnotnull<>(not (attname=any(case q.relation
        when 'economics_v2.group_financial_periods' then array['production_closed_on']
        when 'economics_v2.group_financial_period_feeds' then array['ends_on']
        when 'economics_v2.group_posture_financial_periods' then array['ends_on','production_closed_on']
        else array['category','note'] end))))) then
      raise exception 'Qualified exact source nullability and unconstrained precision required: %',q.relation;
    end if;
    if exists(select 1 from pg_class c cross join lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
      where c.oid=q.relation::regclass and a.grantee=0)
      or exists(select 1 from pg_attribute where attrelid=q.relation::regclass and attacl is not null) then
      raise exception 'Qualified closed relation/column ACL required: %',q.relation;
    end if;
    foreach role_name in array array['anon','authenticated','service_role'] loop
      if has_table_privilege(role_name,q.relation::regclass,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
        or has_any_column_privilege(role_name,q.relation::regclass,'SELECT,INSERT,UPDATE,REFERENCES') then
        raise exception 'Qualified private relation rights required: %',q.relation;
      end if;
    end loop;
  end loop;
  if not exists(select 1 from pg_class where oid='economics_v2.group_financial_period_identities'::regclass and relkind='v'
    and relowner='postgres'::regrole and reloptions @> array['security_invoker=true'])
    or (select array_agg(attname::text order by attnum) from pg_attribute where attrelid='economics_v2.group_financial_period_identities'::regclass
      and attnum>0 and not attisdropped) is distinct from array['source_kind','period_id','stable_key','granja_id','group_id','purpose_id',
        'policy_code','starts_on','production_closed_on','ends_on','status','created_at','updated_at'] then raise exception 'Qualified common13 invoker identity required'; end if;
  select array_agg(attnum order by array_position(array['granja_id','group_id','id'],attname::text)) into parent_key
    from pg_attribute where attrelid='economics_v2.group_financial_periods'::regclass and attname=any(array['granja_id','group_id','id']);
  if not exists(select 1 from pg_index i where i.indexrelid=to_regclass('economics_v2.group_financial_periods_feed_scope_key')
    and i.indrelid='economics_v2.group_financial_periods'::regclass and i.indisunique and i.indisvalid and i.indisready and i.indimmediate
    and i.indpred is null and i.indexprs is null and i.indnkeyatts=3 and i.indnatts=3
    and (select array_agg(a order by n) from unnest(i.indkey) with ordinality k(a,n))=parent_key)
    or not exists(select 1 from pg_index i where i.indrelid='auth.users'::regclass and i.indisunique and i.indisvalid
      and i.indisready and i.indimmediate and i.indpred is null and i.indexprs is null and i.indnkeyatts=1
      and i.indkey[0]=(select attnum from pg_attribute where attrelid='auth.users'::regclass and attname='id')) then
    raise exception 'Existing exact immediate parent support keys required; no new parent index authorized';
  end if;
  if not exists(select 1 from pg_constraint c where c.conrelid='economics_v2.group_financial_period_feeds'::regclass
    and c.contype='f' and c.confrelid='economics_v2.group_financial_periods'::regclass and c.confkey=parent_key
    and c.convalidated and not c.condeferrable and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')
    and (select array_agg(a.attname::text order by k.n) from unnest(c.conkey) with ordinality k(att,n)
      join pg_attribute a on a.attrelid=c.conrelid and a.attnum=k.att)=array['granja_id','group_id','period_id']) then
    raise exception 'Qualified incoming native feed triple FK required';
  end if;
  if exists(select 1 from pg_constraint where contype='f' and confrelid='economics_v2.group_financial_periods'::regclass
    and conrelid<>'economics_v2.group_financial_period_feeds'::regclass) then
    raise exception 'Unexpected native parent consumer requires separate qualification';
  end if;
  for q in select * from (values('group_id','public.grupos'),('purpose_id','public.cat_proposito_animal')) s(col,parent) loop
    if not exists(select 1 from pg_constraint c where c.conrelid='economics_v2.group_financial_periods'::regclass
      and c.contype='f' and c.confrelid=q.parent::regclass and c.convalidated and not c.condeferrable
      and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')
      and (select array_agg(a.attname::text order by k.n) from unnest(c.conkey) with ordinality k(att,n)
        join pg_attribute a on a.attrelid=c.conrelid and a.attnum=k.att)=array['granja_id',q.col]
      and (select array_agg(a.attname::text order by k.n) from unnest(c.confkey) with ordinality k(att,n)
        join pg_attribute a on a.attrelid=c.confrelid and a.attnum=k.att)=array['granja_id','id']) then
      raise exception 'Qualified noncascade native parent scope FK required: %',q.col;
    end if;
  end loop;
  for q in select * from (values('granja_id','public.granjas'),('created_by','auth.users'),('updated_by','auth.users')) s(col,parent) loop
    if not exists(select 1 from pg_constraint c where c.conrelid='economics_v2.group_financial_periods'::regclass
      and c.contype='f' and c.confrelid=q.parent::regclass and c.convalidated and not c.condeferrable
      and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')
      and c.conkey=array[(select attnum from pg_attribute where attrelid=c.conrelid and attname=q.col)]::smallint[]
      and c.confkey=array[(select attnum from pg_attribute where attrelid=c.confrelid and attname='id')]::smallint[]) then
      raise exception 'Qualified native farm/actor FK required: %',q.col;
    end if;
  end loop;
  for q in select * from (values
    ('economics_v2.group_financial_periods','group_financial_period_integrity',31,'guard_group_financial_period()'),
    ('economics_v2.group_financial_periods','zzzz_group_financial_period_verified',29,'guard_group_financial_period()'),
    ('economics_v2.group_financial_periods','group_financial_period_truncate',34,'guard_group_financial_period()'),
    ('economics_v2.group_posture_financial_expenses','group_posture_expense_before',31,'guard_group_posture_financial_expense()'),
    ('economics_v2.group_posture_financial_expenses','group_posture_expense_after',5,'guard_group_posture_financial_expense()'),
    ('economics_v2.group_posture_financial_expenses','group_posture_expense_after_update',17,'guard_group_posture_financial_expense()'),
    ('economics_v2.group_posture_financial_expenses','group_posture_expense_after_delete',9,'guard_group_posture_financial_expense()'),
    ('economics_v2.group_posture_financial_expenses','group_posture_expense_truncate',34,'guard_group_posture_financial_expense()')) s(relation,name,kind,signature) loop
    if not exists(select 1 from pg_trigger where tgrelid=q.relation::regclass and tgname=q.name and tgtype=q.kind and tgenabled='O'
      and not tgisinternal and tgnargs=0 and tgqual is null and tgattr::text='' and not tgdeferrable and tgconstraint=0
      and tgfoid=('economics_v2.'||q.signature)::regprocedure) then raise exception 'Qualified guard binding required: %',q.name; end if;
  end loop;
  foreach name in array array['granjas','grupos','tipo_animal','cat_proposito_animal'] loop
    if not exists(select 1 from pg_trigger where tgrelid=('public.'||name)::regclass and tgname='aa_gppt_'||name||'_barrier'
      and tgtype=62 and tgenabled='O' and not tgisinternal and tgqual is null and tgattr::text=''
      and tgfoid='economics_v2.guard_group_posture_population_metadata()'::regprocedure) then raise exception 'Qualified global metadata barrier required'; end if;
    for q in select * from (values('group_financial_'||name||'_identity',27),('group_financial_'||name||'_truncate',34)) s(trigger_name,kind) loop
      if not exists(select 1 from pg_trigger where tgrelid=('public.'||name)::regclass and tgname=q.trigger_name
        and tgtype=q.kind and tgenabled='O' and not tgisinternal and tgnargs=0 and tgqual is null and tgattr::text=''
        and tgfoid='economics_v2.guard_group_financial_metadata()'::regprocedure) then
        raise exception 'Qualified pinned native metadata guard required: %',q.trigger_name;
      end if;
    end loop;
  end loop;
end; $preflight$;

create table economics_v2.group_financial_expenses (
  id uuid primary key,
  granja_id uuid not null,
  group_id uuid not null,
  period_id uuid not null,
  occurred_on date not null,
  amount numeric not null,
  category text,
  note text,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  constraint group_financial_expenses_period_fk foreign key(granja_id,group_id,period_id)
    references economics_v2.group_financial_periods(granja_id,group_id,id),
  constraint group_financial_expense_amount_check check(amount>0 and amount not in ('NaN','Infinity','-Infinity')),
  constraint group_financial_expense_date_check check(isfinite(occurred_on) and occurred_on<=timezone('UTC',current_timestamp)::date),
  constraint group_financial_expense_text_check check((category is null or category=btrim(category) and category<>'')
    and (note is null or note=btrim(note) and note<>'')),
  constraint group_financial_expense_clock_check check(isfinite(created_at) and isfinite(updated_at) and updated_at>=created_at)
);
alter table economics_v2.group_financial_expenses owner to postgres;
alter table economics_v2.group_financial_expenses enable row level security;
alter table economics_v2.group_financial_expenses force row level security;
revoke all on table economics_v2.group_financial_expenses from public,anon,authenticated,service_role;
create index group_financial_expenses_period_idx on economics_v2.group_financial_expenses(granja_id,group_id,period_id,occurred_on,id);
create index group_financial_expenses_actor_idx on economics_v2.group_financial_expenses(created_by);
comment on table economics_v2.group_financial_expenses is
  'Private observed native ornamental expenses only; not complete history, occupancy, settlement or a production cutoff.';

create function economics_v2.read_group_financial_expense_scope(p_granja_id uuid,p_period_id uuid,p_write boolean)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid:=auth.uid(); p economics_v2.group_financial_periods; g public.grupos; c public.cat_proposito_animal;
  identity_row jsonb; v_state text:='42501'; v_code text:='forbidden'; v_field text:='granja_id'; v_entity uuid;
begin
  <<scope>>
  begin
    if v_actor is not null and p_granja_id is null then
      v_state:='22023'; v_code:='invalid_request'; exit scope;
    end if;
    if v_actor is null or not exists(select 1 from public.granjas f join economics_v2.feature_flags flag
      on flag.granja_id=f.id and flag.economics_v2_enabled where f.id=p_granja_id and (f.owner_id=v_actor or exists(
        select 1 from public.miembros_granja m where m.granja_id=f.id and m.user_id=v_actor
        and (m.rol::text in ('owner','editor') or p_write=false and m.rol::text='viewer')))) then exit scope; end if;
    v_field:='period_id'; v_entity:=p_period_id;
    if p_period_id is null then
      v_state:='22023'; v_code:='invalid_request'; exit scope;
    end if;
    select n.* into p from economics_v2.group_financial_periods n where n.id=p_period_id and n.granja_id=p_granja_id;
    if not found then exit scope; end if;
    v_field:='group_id'; v_entity:=p.group_id;
    select x.* into g from public.grupos x where x.id=p.group_id and x.granja_id=p_granja_id;
    if not found or not exists(select 1 from public.tipo_animal t where t.id=g.tipo_animal_id and t.granja_id=p_granja_id) then exit scope; end if;
    v_field:='purpose_id'; v_entity:=p.purpose_id;
    select x.* into c from public.cat_proposito_animal x where x.id=p.purpose_id and x.granja_id=p_granja_id;
    if not found then exit scope; end if;
    if c.codigo_calculo is distinct from 'ornamental' then
      v_state:='22023'; v_code:='invalid_request'; exit scope;
    end if;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='period_id'; v_entity:=p_period_id;
    if p.starts_on is null or not isfinite(p.starts_on) or p.starts_on>current_date
      or p.created_at is null or p.updated_at is null or not isfinite(p.created_at) or not isfinite(p.updated_at)
      or p.updated_at<p.created_at or p.updated_at>clock_timestamp() or p.created_by is null or p.updated_by is null
      or not exists(select 1 from auth.users where id=p.created_by) or not exists(select 1 from auth.users where id=p.updated_by)
      or (p.production_closed_on is not null and (not isfinite(p.production_closed_on) or p.production_closed_on<p.starts_on
        or p.production_closed_on>current_date or p.production_closed_on>='5874897-12-31'::date)) then exit scope; end if;
    identity_row:=economics_v2.read_group_financial_period_identity(p_granja_id,'native_financial_period',p_period_id);
    if identity_row is distinct from jsonb_build_object('source_kind','native_financial_period','period_id',p.id,
      'stable_key','native_financial_period:'||p.id::text,'granja_id',p.granja_id,'group_id',p.group_id,'purpose_id',p.purpose_id,
      'policy_code','explicit_group_period.v1','starts_on',p.starts_on,'production_closed_on',p.production_closed_on,
      'ends_on',p.production_closed_on+1,'status',(case when p.production_closed_on is null then 'open' else 'production_closed' end),
      'created_at',p.created_at,'updated_at',p.updated_at) then exit scope; end if;
    return jsonb_build_object('actor_id',v_actor,'period',to_jsonb(p),'group',to_jsonb(g),'purpose',to_jsonb(c),'identity',identity_row);
  end scope;
  raise exception using errcode=v_state,message=(case when p_write then 'Invalid Group writer request' else 'Invalid Group economics read' end),
    detail=jsonb_build_object('contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end; $$;

create function economics_v2.lock_group_financial_expense_scope(p_granja_id uuid,p_period_id uuid)
returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare s jsonb; v_actor uuid:=auth.uid(); v_group uuid; v_type uuid; v_purpose uuid;
begin
  s:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  if current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id);
  end if;
  perform pg_advisory_xact_lock(hashtextextended('group-posture-population-barrier',0));
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||p_granja_id::text,0));
  perform f.id from public.granjas f where f.id=p_granja_id for share;
  s:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  v_group:=(s#>>'{period,group_id}')::uuid;
  v_type:=(s#>>'{group,tipo_animal_id}')::uuid;
  v_purpose:=(s#>>'{period,purpose_id}')::uuid;
  perform g.id from public.grupos g where g.id=v_group and g.granja_id=p_granja_id for share;
  perform t.id from public.tipo_animal t where t.id=v_type and t.granja_id=p_granja_id for share;
  perform c.id from public.cat_proposito_animal c where c.id=v_purpose and c.granja_id=p_granja_id for share;
  perform n.id from economics_v2.group_financial_periods n where n.id=p_period_id and n.granja_id=p_granja_id for update;
  s:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  if auth.uid() is distinct from v_actor then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',null); end if;
  return s;
end; $$;

create function economics_v2.guard_group_financial_expense()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare r economics_v2.group_financial_expenses; stored economics_v2.group_financial_expenses; s jsonb;
  v_actor uuid; v_group uuid; v_start date; minimum_clock timestamptz; v_now timestamptz; v_bad boolean;
begin
  if tg_table_schema<>'economics_v2' or tg_table_name<>'group_financial_expenses' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  if tg_op='TRUNCATE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',null);
  end if;
  if tg_level<>'ROW' or tg_when not in ('BEFORE','AFTER') or tg_op not in ('INSERT','UPDATE','DELETE') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  -- Refuse an attempted immutable scope move against OLD before looking up forged scope.
  if tg_op='UPDATE' then
    if row(new.id,new.granja_id,new.group_id,new.period_id,new.created_by,new.created_at)
      is distinct from row(old.id,old.granja_id,old.group_id,old.period_id,old.created_by,old.created_at)
      or (tg_when='BEFORE' and new.updated_at is distinct from old.updated_at) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',old.id);
    end if;
  end if;
  -- DELETE has its own OLD assignment; no NEW field is evaluated on that path.
  if tg_op='DELETE' then r:=old; else r:=new; end if;
  if tg_when='BEFORE' then
    s:=economics_v2.lock_group_financial_expense_scope(r.granja_id,r.period_id);
  else
    s:=economics_v2.read_group_financial_expense_scope(r.granja_id,r.period_id,true);
  end if;
  if current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',r.period_id);
  end if;
  v_actor:=(s->>'actor_id')::uuid;
  v_group:=(s#>>'{period,group_id}')::uuid;
  v_start:=(s#>>'{period,starts_on}')::date;
  if tg_op='UPDATE' then
    begin
      minimum_clock:=old.updated_at+interval '1 microsecond';
    exception when datetime_field_overflow then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',old.id);
    end;
    if minimum_clock is null or not isfinite(minimum_clock) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',old.id);
    end if;
  elsif tg_op='INSERT' and tg_when='BEFORE' then
    if new.id is not null or new.group_id is not null or new.created_by is not null or new.created_at is not null or new.updated_at is not null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',new.id);
    end if;
  end if;
  if r.occurred_on is null or not isfinite(r.occurred_on) or r.occurred_on<v_start or r.occurred_on>current_date then
    if tg_when='BEFORE' and tg_op<>'DELETE' then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','occurred_on',r.period_id);
    else perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',r.id); end if;
  end if;
  if r.amount is null or r.amount<=0 or r.amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
    if tg_when='BEFORE' and tg_op<>'DELETE' then perform economics_v2.raise_group_writer_error('22023','invalid_request','amount',r.period_id);
    else perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',r.id); end if;
  end if;
  if tg_when='BEFORE' and tg_op<>'DELETE' then
    if tg_op='INSERT' then
      v_now:=clock_timestamp();
      new.id:=gen_random_uuid(); new.group_id:=v_group;
      new.created_by:=v_actor; new.created_at:=v_now; new.updated_at:=v_now;
    else
      new.updated_at:=greatest(clock_timestamp(),minimum_clock);
    end if;
    new.category:=nullif(btrim(new.category),'');
    new.note:=nullif(btrim(new.note),'');
    r:=new;
  end if;
  v_bad:=r.id is null or r.group_id is distinct from v_group or r.created_by is null
    or not exists(select 1 from auth.users where id=r.created_by) or r.created_at is null or r.updated_at is null
    or not isfinite(r.created_at) or not isfinite(r.updated_at) or r.updated_at<r.created_at or r.created_at>clock_timestamp()
    or r.category is distinct from nullif(btrim(r.category),'') or r.note is distinct from nullif(btrim(r.note),'');
  if tg_op='INSERT' then
    v_bad:=v_bad or r.created_by is distinct from v_actor or r.created_at is distinct from r.updated_at or r.created_at<statement_timestamp();
  elsif tg_op='UPDATE' then
    v_bad:=v_bad or r.updated_at<minimum_clock or r.updated_at>greatest(clock_timestamp(),minimum_clock);
  end if;
  if v_bad then perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',r.id); end if;
  if tg_when='AFTER' or tg_op='DELETE' then
    select x.* into stored from economics_v2.group_financial_expenses x where x.id=r.id;
    if tg_op='DELETE' and tg_when='AFTER' then
      if found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',r.id); end if;
    elsif not found or stored is distinct from r then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',r.id);
    end if;
  end if;
  perform economics_v2.read_group_financial_expense_scope(r.granja_id,r.period_id,true);
  if auth.uid() is distinct from v_actor then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',null); end if;
  if tg_op='DELETE' then return old; end if;
  return new;
end; $$;

create function economics_v2.read_group_financial_expenses(p_granja_id uuid,p_source_kind text,p_period_id uuid)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid:=auth.uid(); s jsonb; original jsonb; identity_row jsonb; period_row jsonb; group_row jsonb; purpose_row jsonb;
  rows jsonb:='[]'; items jsonb; snapshot jsonb; observed bigint:=0; total numeric:=0; r economics_v2.group_financial_expenses;
  v_state text:='42501'; v_code text:='forbidden'; v_field text:='granja_id'; v_entity uuid;
begin
  <<ledger>>
  begin
    if p_source_kind='posture_financial_period' then
      original:=economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id);
      identity_row:=economics_v2.read_group_financial_period_identity(p_granja_id,p_source_kind,p_period_id);
      period_row:=original->'period'; rows:=original->'expenses';
      observed:=(original->>'observed_count')::bigint; total:=(original->>'ledger_total')::numeric;
      select to_jsonb(g) into group_row from public.grupos g where g.id=(period_row->>'group_id')::uuid and g.granja_id=p_granja_id;
      select to_jsonb(c) into purpose_row from public.cat_proposito_animal c where c.id=(period_row->>'purpose_id')::uuid and c.granja_id=p_granja_id;
    else
      if v_actor is not null and p_granja_id is null then v_state:='22023'; v_code:='invalid_request'; exit ledger; end if;
      if v_actor is null or not exists(select 1 from public.granjas f join economics_v2.feature_flags flag
        on flag.granja_id=f.id and flag.economics_v2_enabled where f.id=p_granja_id and (f.owner_id=v_actor or exists(
          select 1 from public.miembros_granja m where m.granja_id=f.id and m.user_id=v_actor and m.rol::text in ('owner','editor','viewer')))) then exit ledger; end if;
      if p_source_kind is distinct from 'native_financial_period' then
        v_state:='22023'; v_code:='invalid_request'; v_field:='source_kind'; exit ledger;
      end if;
      s:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,false);
      identity_row:=s->'identity'; period_row:=s->'period'; group_row:=s->'group'; purpose_row:=s->'purpose';
      v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id';
      for r in select e.* from economics_v2.group_financial_expenses e where e.period_id=p_period_id order by e.occurred_on,e.id loop
        v_entity:=r.id;
        if r.id is null or r.granja_id is distinct from p_granja_id or r.group_id is distinct from (period_row->>'group_id')::uuid
          or r.period_id is distinct from p_period_id or r.occurred_on is null or not isfinite(r.occurred_on)
          or r.occurred_on<(period_row->>'starts_on')::date or r.occurred_on>current_date
          or r.amount is null or r.amount<=0 or r.amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
          or r.category is distinct from nullif(btrim(r.category),'') or r.note is distinct from nullif(btrim(r.note),'')
          or r.created_by is null or not exists(select 1 from auth.users where id=r.created_by)
          or r.created_at is null or r.updated_at is null or not isfinite(r.created_at) or not isfinite(r.updated_at)
          or r.updated_at<r.created_at or r.created_at>clock_timestamp() then exit ledger; end if;
      end loop;
      begin
        select coalesce(jsonb_agg(to_jsonb(e) order by e.occurred_on,e.id),'[]'),count(*),coalesce(sum(e.amount),0)
          into rows,observed,total from economics_v2.group_financial_expenses e where e.period_id=p_period_id;
      exception when numeric_value_out_of_range then exit ledger; end;
    end if;
    select coalesce(jsonb_agg(jsonb_build_object('source_kind',p_source_kind,'expense_id',x.r->'id',
      'stable_key',p_source_kind||':'||(x.r->>'id')) order by x.n),'[]') into items from jsonb_array_elements(rows) with ordinality x(r,n);
    snapshot:=economics_v2.canonical_group_request(jsonb_build_object('source_version','group-financial-expense-source.v1',
      'period',period_row,'group',group_row,'purpose',purpose_row,'expenses',rows,'qualified_context',original));
    return jsonb_build_object('context_version','group-financial-expense-context.v1','actor_id',v_actor,'granja_id',p_granja_id,
      'source_kind',p_source_kind,'period_id',p_period_id,'ledger_scope','observed_only','historical_costs_complete',false,
      'observed_count',observed,'ledger_total',total,'items',items,'source_context',identity_row,'source_snapshot',snapshot,
      'source_digest',encode(sha256(convert_to(snapshot::text,'UTF8')),'hex'));
  end ledger;
  raise exception using errcode=v_state,message='Invalid Group economics read',detail=jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end; $$;

create function economics_v2.create_group_financial_expense(
  p_granja_id uuid,p_period_id uuid,p_occurred_on date,p_amount numeric,p_category text,p_note text
) returns uuid language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare s jsonb; after_scope jsonb; before_rows jsonb; after_rows jsonb; written economics_v2.group_financial_expenses;
  v_actor uuid:=auth.uid(); started timestamptz:=clock_timestamp(); v_state text; v_detail text;
begin
  s:=economics_v2.lock_group_financial_expense_scope(p_granja_id,p_period_id);
  perform economics_v2.read_group_financial_expenses(p_granja_id,'native_financial_period',p_period_id);
  select coalesce(jsonb_object_agg(e.id::text,to_jsonb(e)),'{}') into before_rows from economics_v2.group_financial_expenses e;
  insert into economics_v2.group_financial_expenses(granja_id,period_id,occurred_on,amount,category,note)
    values(p_granja_id,p_period_id,p_occurred_on,p_amount,p_category,p_note) returning * into written;
  if not found or written.id is null then perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',null); end if;
  if auth.uid() is distinct from v_actor then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',null); end if;
  after_scope:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  if after_scope is distinct from s then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  select coalesce(jsonb_object_agg(e.id::text,to_jsonb(e)),'{}') into after_rows from economics_v2.group_financial_expenses e;
  if before_rows ? written.id::text or after_rows is distinct from (before_rows||jsonb_build_object(written.id::text,to_jsonb(written)))
    or row(written.granja_id,written.group_id,written.period_id,written.occurred_on,written.amount,written.category,written.note,written.created_by)
      is distinct from row(p_granja_id,(s#>>'{period,group_id}')::uuid,p_period_id,p_occurred_on,p_amount,nullif(btrim(p_category),''),nullif(btrim(p_note),''),v_actor)
    or written.created_at is null or not isfinite(written.created_at) or written.updated_at is distinct from written.created_at
    or written.created_at<started or written.created_at>clock_timestamp() then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',written.id);
  end if;
  perform economics_v2.read_group_financial_expenses(p_granja_id,'native_financial_period',p_period_id);
  if economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true) is distinct from s then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  return written.id;
exception when invalid_parameter_value or check_violation or insufficient_privilege then
  get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
  raise exception using errcode=v_state,message='Invalid Group writer request',detail=v_detail;
end; $$;

create function economics_v2.update_group_financial_expense(
  p_granja_id uuid,p_expense_id uuid,p_period_id uuid,p_expected_updated_at timestamptz,
  p_occurred_on date,p_amount numeric,p_category text,p_note text
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid:=auth.uid(); old_row economics_v2.group_financial_expenses; wanted economics_v2.group_financial_expenses;
  written economics_v2.group_financial_expenses; s jsonb; after_scope jsonb; before_rows jsonb; after_rows jsonb;
  v_state text; v_detail text;
begin
  for pass in 1..2 loop
    if v_actor is not null and p_granja_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','granja_id',null); end if;
    if auth.uid() is distinct from v_actor or v_actor is null or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled where f.id=p_granja_id
      and (f.owner_id=v_actor or exists(select 1 from public.miembros_granja m where m.granja_id=f.id
        and m.user_id=v_actor and m.rol::text in ('owner','editor')))) then
      perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',null);
    end if;
    if p_expense_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','expense_id',null); end if;
    if p_period_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null); end if;
    select e.* into old_row from economics_v2.group_financial_expenses e where e.id=p_expense_id and e.granja_id=p_granja_id
      and e.period_id=p_period_id and exists(select 1 from economics_v2.group_financial_periods n
        where n.id=e.period_id and n.granja_id=e.granja_id);
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','expense_id',p_expense_id); end if;
    if p_expected_updated_at is null or not isfinite(p_expected_updated_at) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_updated_at',p_expense_id);
    end if;
    if pass=2 then exit; end if;
    perform economics_v2.lock_group_financial_expense_scope(p_granja_id,p_period_id);
    perform e.id from economics_v2.group_financial_expenses e where e.id=p_expense_id and e.granja_id=p_granja_id
      and e.group_id=old_row.group_id and e.period_id=p_period_id for update;
  end loop;
  s:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  if old_row.updated_at is distinct from p_expected_updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','expected_updated_at',p_expense_id);
  end if;
  perform economics_v2.read_group_financial_expenses(p_granja_id,'native_financial_period',p_period_id);
  select coalesce(jsonb_object_agg(e.id::text,to_jsonb(e)),'{}') into before_rows from economics_v2.group_financial_expenses e;
  wanted:=old_row;
  wanted.occurred_on:=p_occurred_on; wanted.amount:=p_amount;
  wanted.category:=nullif(btrim(p_category),'');
  wanted.note:=nullif(btrim(p_note),'');
  update economics_v2.group_financial_expenses e set occurred_on=p_occurred_on,amount=p_amount,category=p_category,note=p_note
    where e.id=p_expense_id and e.granja_id=p_granja_id and e.group_id=old_row.group_id and e.period_id=p_period_id
      and e.updated_at=p_expected_updated_at returning e.* into written;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id); end if;
  if auth.uid() is distinct from v_actor then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',null); end if;
  after_scope:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  if after_scope is distinct from s then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  wanted.updated_at:=written.updated_at;
  select coalesce(jsonb_object_agg(e.id::text,to_jsonb(e)),'{}') into after_rows from economics_v2.group_financial_expenses e;
  if written is distinct from wanted or written.updated_at is null or not isfinite(written.updated_at) or written.updated_at<=old_row.updated_at
    or written.updated_at>greatest(clock_timestamp(),old_row.updated_at+interval '1 microsecond')
    or before_rows->p_expense_id::text is distinct from to_jsonb(old_row)
    or after_rows is distinct from jsonb_set(before_rows,array[p_expense_id::text],to_jsonb(wanted),false) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  perform economics_v2.read_group_financial_expenses(p_granja_id,'native_financial_period',p_period_id);
  if economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true) is distinct from s then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  return jsonb_build_object('expense_id',written.id,'updated_at',written.updated_at);
exception when invalid_parameter_value or check_violation or insufficient_privilege then
  get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
  raise exception using errcode=v_state,message='Invalid Group writer request',detail=v_detail;
end; $$;

create function economics_v2.delete_group_financial_expense(
  p_granja_id uuid,p_expense_id uuid,p_period_id uuid,p_expected_updated_at timestamptz
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid:=auth.uid(); old_row economics_v2.group_financial_expenses; removed economics_v2.group_financial_expenses;
  s jsonb; after_scope jsonb; before_rows jsonb; after_rows jsonb; v_state text; v_detail text;
begin
  for pass in 1..2 loop
    if v_actor is not null and p_granja_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','granja_id',null); end if;
    if auth.uid() is distinct from v_actor or v_actor is null or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled where f.id=p_granja_id
      and (f.owner_id=v_actor or exists(select 1 from public.miembros_granja m where m.granja_id=f.id
        and m.user_id=v_actor and m.rol::text in ('owner','editor')))) then
      perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',null);
    end if;
    if p_expense_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','expense_id',null); end if;
    if p_period_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null); end if;
    select e.* into old_row from economics_v2.group_financial_expenses e where e.id=p_expense_id and e.granja_id=p_granja_id
      and e.period_id=p_period_id and exists(select 1 from economics_v2.group_financial_periods n
        where n.id=e.period_id and n.granja_id=e.granja_id);
    if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','expense_id',p_expense_id); end if;
    if p_expected_updated_at is null or not isfinite(p_expected_updated_at) then
      perform economics_v2.raise_group_writer_error('22023','invalid_request','expected_updated_at',p_expense_id);
    end if;
    if pass=2 then exit; end if;
    perform economics_v2.lock_group_financial_expense_scope(p_granja_id,p_period_id);
    perform e.id from economics_v2.group_financial_expenses e where e.id=p_expense_id and e.granja_id=p_granja_id
      and e.group_id=old_row.group_id and e.period_id=p_period_id for update;
  end loop;
  s:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  if old_row.updated_at is distinct from p_expected_updated_at then
    perform economics_v2.raise_group_writer_error('40001','stale_write','expected_updated_at',p_expense_id);
  end if;
  perform economics_v2.read_group_financial_expenses(p_granja_id,'native_financial_period',p_period_id);
  select coalesce(jsonb_object_agg(e.id::text,to_jsonb(e)),'{}') into before_rows from economics_v2.group_financial_expenses e;
  delete from economics_v2.group_financial_expenses e where e.id=p_expense_id and e.granja_id=p_granja_id
    and e.group_id=old_row.group_id and e.period_id=p_period_id and e.updated_at=p_expected_updated_at returning e.* into removed;
  if not found or removed is distinct from old_row then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  if auth.uid() is distinct from v_actor then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',null); end if;
  after_scope:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true);
  if after_scope is distinct from s then perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id); end if;
  select coalesce(jsonb_object_agg(e.id::text,to_jsonb(e)),'{}') into after_rows from economics_v2.group_financial_expenses e;
  if before_rows->p_expense_id::text is distinct from to_jsonb(old_row) or after_rows is distinct from (before_rows-p_expense_id::text)
    or exists(select 1 from economics_v2.group_financial_expenses where id=p_expense_id) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','expense_id',p_expense_id);
  end if;
  perform economics_v2.read_group_financial_expenses(p_granja_id,'native_financial_period',p_period_id);
  if economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true) is distinct from s then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  return to_jsonb(removed);
exception when invalid_parameter_value or check_violation or insufficient_privilege then
  get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
  raise exception using errcode=v_state,message='Invalid Group writer request',detail=v_detail;
end; $$;

do $acl$
declare signature text;
begin
  foreach signature in array array['read_group_financial_expense_scope(uuid,uuid,boolean)',
    'lock_group_financial_expense_scope(uuid,uuid)','guard_group_financial_expense()',
    'read_group_financial_expenses(uuid,text,uuid)','create_group_financial_expense(uuid,uuid,date,numeric,text,text)',
    'update_group_financial_expense(uuid,uuid,uuid,timestamptz,date,numeric,text,text)',
    'delete_group_financial_expense(uuid,uuid,uuid,timestamptz)'] loop
    execute 'alter function economics_v2.'||signature||' owner to postgres';
    execute 'revoke all on function economics_v2.'||signature||' from public,anon,authenticated,service_role';
  end loop;
end; $acl$;
create trigger group_financial_expense_before before insert or update or delete on economics_v2.group_financial_expenses
  for each row execute function economics_v2.guard_group_financial_expense();
create trigger group_financial_expense_after after insert or update or delete on economics_v2.group_financial_expenses
  for each row execute function economics_v2.guard_group_financial_expense();
create trigger group_financial_expense_truncate before truncate on economics_v2.group_financial_expenses
  for each statement execute function economics_v2.guard_group_financial_expense();
-- Full native-ledger transient comparisons are linear private-write overhead, not stored history.
-- Raw SQL acquires its target before row triggers and may contend/abort; no universal fence/SLO.
-- Raw owner I/U/D is guarded, not client-token protected. No role/depth/GUC/internal marker bypass.
-- Posture bodies/stores remain untouched. No HTTP dedup, complete history, settlement or Cycle parity.
-- Human: integrated941 first, then adapted shared identity and unchanged native-feed594; review pending.
commit;
