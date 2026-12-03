-- Private DELETE only; author does not install or execute SQL. Parent-controlled Sandbox.
-- Human RED and separate producer/install consent reported by parent; frozen DELETE fixture400.
-- MAX1000 WHOLE: runtime target445 INCLUDING full guard/body/preflight/DDL/ACL/comments,
-- BOTH old regression review delta54, contingency50; runtime376 =>880/1000 with fixture400.
-- Parent MUST byte-compare installed CREATE to20261021200000, READ/UPDATE/guard to20261021210000
-- before installation; compare this entire new source afterwards and prove other bodies unchanged.
-- Qualified READ/CREATE/UPDATE remain unchanged; no table/constraint/index/source DML changes.
begin;
set local search_path='';
set local timezone='UTC';
lock table economics_v2.group_posture_financial_expenses in access exclusive mode;
do $preflight$
declare p record; q record; v_table oid:=pg_catalog.to_regclass('economics_v2.group_posture_financial_expenses');
  v_type oid; v_guard oid:=pg_catalog.to_regprocedure('economics_v2.guard_group_posture_financial_expense()');
begin
  if current_user<>'postgres' or v_table is null or v_guard is null
    or exists(select 1 from pg_catalog.pg_proc where pronamespace='economics_v2'::regnamespace
      and proname='delete_group_posture_financial_expense')
    or exists(select 1 from pg_catalog.pg_trigger where tgrelid=v_table and tgname='group_posture_expense_after_delete') then
    raise exception 'Qualified current expense storage and absent DELETE targets required';
  end if;
  select reltype into v_type from pg_catalog.pg_class where oid=v_table and relkind='r'
    and relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity and not relispartition;
  if not found or exists(select 1 from pg_catalog.pg_policy where polrelid=v_table)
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
    ('update_group_posture_financial_expense','uuid,uuid,uuid,timestamptz,date,numeric,text,text','jsonb','v',array['p_granja_id','p_expense_id','p_period_id','p_expected_updated_at','p_occurred_on','p_amount','p_category','p_note']),
    ('guard_group_posture_financial_expense','','trigger','v','{}'::text[])) x(name,args,result,volatility,argnames) loop
    select * into p from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure(format('economics_v2.%s(%s)',q.name,q.args));
    if not found or p.proowner<>'postgres'::regrole or p.prosecdef or p.provolatile::text<>q.volatility
      or p.prorettype<>q.result::regtype or p.pronargdefaults<>0 or p.proretset or p.proargmodes is not null
      or p.prolang<>(select oid from pg_catalog.pg_language where lanname='plpgsql')
      or coalesce(p.proargnames,'{}')<>q.argnames or (p.proconfig @> array['search_path=""','TimeZone=UTC']) is not true
      or (select count(*) from pg_catalog.pg_proc where pronamespace='economics_v2'::regnamespace and proname=q.name)<>1
      or exists(select 1 from pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a
        where a.grantee=0 and a.privilege_type='EXECUTE')
      or pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE') then
      raise exception 'Qualified private function contract required: %',q.name;
    end if;
    if q.name='guard_group_posture_financial_expense' and position(
      'if tg_op=''DELETE'' then v_entity:=old.id; exit validate_expense; end if;' in p.prosrc)=0 then
      raise exception 'Qualified pre-DELETE guard required; parent full-source comparison is mandatory';
    end if;
  end loop;
  for q in select * from (values ('group_posture_expense_before',31),('group_posture_expense_after',5),
    ('group_posture_expense_after_update',17),('group_posture_expense_truncate',34)) x(name,kind) loop
    if not exists(select 1 from pg_catalog.pg_trigger where tgrelid=v_table and tgname=q.name and tgtype=q.kind
      and tgenabled='O' and not tgisinternal and tgnargs=0 and tgqual is null and tgattr=''::int2vector
      and tgconstraint=0 and not tgdeferrable and not tginitdeferred and tgfoid=v_guard) then
      raise exception 'Qualified integrity trigger required: %',q.name;
    end if;
  end loop;
  -- All schemas participate: even a noncascading incoming FK is an unqualified dependency.
  if exists(select 1 from pg_catalog.pg_constraint where contype='f' and confrelid=v_table)
    or exists(select 1 from pg_catalog.pg_inherits where inhparent=v_table or inhrelid=v_table)
    or exists(select 1 from pg_catalog.pg_rewrite where ev_class=v_table)
    or (select count(*) from pg_catalog.pg_trigger where tgrelid=v_table and not tgisinternal)<>4
    or exists(select 1 from pg_catalog.pg_trigger t where t.tgrelid=v_table and t.tgisinternal
      and (not exists(select 1 from pg_catalog.pg_constraint c where c.oid=t.tgconstraint and c.conrelid=v_table and c.contype='f')
        or t.tgfoid not in (select oid from pg_catalog.pg_proc where pronamespace='pg_catalog'::regnamespace
          and proname in ('RI_FKey_check_ins','RI_FKey_check_upd')))) then
    raise exception 'Unexpected incoming FK, inheritance, rule or trigger; no cascade authorization';
  end if;
  if exists(select 1 from pg_catalog.pg_depend d where d.refclassid='pg_catalog.pg_class'::regclass and d.refobjid=v_table
    and not ((d.classid='pg_catalog.pg_type'::regclass and d.objid=v_type and d.deptype='i')
      or (d.classid='pg_catalog.pg_class'::regclass and d.deptype='i' and d.objid=(select reltoastrelid from pg_catalog.pg_class where oid=v_table))
      or (d.classid='pg_catalog.pg_class'::regclass and exists(select 1 from pg_catalog.pg_index i where i.indexrelid=d.objid and i.indrelid=v_table))
      or (d.classid='pg_catalog.pg_constraint'::regclass and exists(select 1 from pg_catalog.pg_constraint c where c.oid=d.objid and c.conrelid=v_table))
      or (d.classid='pg_catalog.pg_trigger'::regclass and exists(select 1 from pg_catalog.pg_trigger t where t.oid=d.objid and t.tgrelid=v_table))))
    or exists(select 1 from pg_catalog.pg_depend d where d.refclassid='pg_catalog.pg_type'::regclass and d.refobjid=v_type
      and not (d.classid='pg_catalog.pg_type'::regclass and d.deptype='i'
        and exists(select 1 from pg_catalog.pg_type t where t.oid=d.objid and t.typelem=v_type)))
    or exists(select 1 from pg_catalog.pg_depend d where d.refclassid='pg_catalog.pg_proc'::regclass and d.refobjid=v_guard
      and not (d.classid='pg_catalog.pg_trigger'::regclass
        and exists(select 1 from pg_catalog.pg_trigger t where t.oid=d.objid and t.tgrelid=v_table and not t.tgisinternal))) then
    raise exception 'Unexpected expense relation/type/guard dependency; parent review required';
  end if;
  if (select array_agg(attname::text order by attnum) from pg_catalog.pg_attribute
    where attrelid=v_table and attnum>0 and not attisdropped)
      is distinct from array['id','granja_id','period_id','occurred_on','amount','category','note','created_by','created_at','updated_at']
    or (select array_agg(conname::text order by conname collate "C") from pg_catalog.pg_constraint where conrelid=v_table)
      is distinct from array['group_posture_expense_amount_check','group_posture_expense_clock_check',
        'group_posture_expense_date_check','group_posture_expense_text_check','group_posture_financial_expenses_created_by_fkey',
        'group_posture_financial_expenses_granja_id_fkey','group_posture_financial_expenses_period_id_fkey','group_posture_financial_expenses_pkey']
    or exists(select 1 from pg_catalog.pg_constraint where conrelid=v_table
      and (not convalidated or condeferrable or (contype='c' and connoinherit))) then
    raise exception 'Qualified exact expense columns and immediate validated constraints required';
  end if;
  for q in select * from (values ('id','uuid'),('granja_id','uuid'),('period_id','uuid'),('occurred_on','date'),('amount','numeric'),
    ('category','text'),('note','text'),('created_by','uuid'),('created_at','timestamptz'),('updated_at','timestamptz')) x(col,kind) loop
    if not exists(select 1 from pg_catalog.pg_attribute where attrelid=v_table and attname=q.col and not attisdropped
      and atttypid=q.kind::regtype and atttypmod=-1 and attnotnull=(q.col not in ('category','note')) and not atthasdef) then
      raise exception 'Qualified physical expense column required: %',q.col;
    end if;
  end loop;
  for q in select * from (values ('group_posture_expense_amount_check','c',array['amount']),
    ('group_posture_expense_date_check','c',array['occurred_on']),('group_posture_expense_text_check','c',array['category','note']),
    ('group_posture_expense_clock_check','c',array['created_at','updated_at']),
    ('group_posture_financial_expenses_pkey','p',array['id'])) x(name,kind,cols) loop
    if not exists(select 1 from pg_catalog.pg_constraint c where c.conrelid=v_table and c.conname=q.name and c.contype::text=q.kind
      and (select array_agg(a.attname::text order by a.attnum) from unnest(c.conkey) k(att)
        join pg_catalog.pg_attribute a on a.attrelid=v_table and a.attnum=k.att)=q.cols) then
      raise exception 'Qualified structured expense key/CHECK required: %',q.name;
    end if;
  end loop;
  for q in select * from (values ('granja_id','public.granjas'),('period_id','economics_v2.group_posture_financial_periods'),
    ('created_by','auth.users')) x(col,parent) loop
    if not exists(select 1 from pg_catalog.pg_constraint c where c.conrelid=v_table and c.contype='f'
      and c.confrelid=q.parent::regclass and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')
      and c.conkey=array[(select attnum from pg_catalog.pg_attribute where attrelid=v_table and attname=q.col)]::smallint[]
      and c.confkey=array[(select attnum from pg_catalog.pg_attribute where attrelid=q.parent::regclass and attname='id')]::smallint[]) then
      raise exception 'Qualified noncascading outgoing FK required: %',q.col;
    end if;
  end loop;
  if (select count(*) from pg_catalog.pg_index where indrelid=v_table)<>3 then raise exception 'Qualified three indexes required'; end if;
  for q in select * from (values ('group_posture_financial_expenses_pkey',array['id']),
    ('group_posture_expenses_period_idx',array['granja_id','period_id','occurred_on','id']),
    ('group_posture_expenses_actor_idx',array['created_by'])) x(name,cols) loop
    if not exists(select 1 from pg_catalog.pg_index i join pg_catalog.pg_class c on c.oid=i.indexrelid
      where i.indrelid=v_table and c.relname=q.name and i.indisvalid and i.indisready and i.indpred is null
      and i.indexprs is null and (select array_agg(a.attname::text order by k.n)
        from unnest(i.indkey::smallint[]) with ordinality k(att,n)
        join pg_catalog.pg_attribute a on a.attrelid=v_table and a.attnum=k.att)=q.cols) then
      raise exception 'Qualified ordered expense index required: %',q.name;
    end if;
  end loop;
end; $preflight$;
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
    if tg_op='DELETE' then
      v_entity:=old.id;
      if tg_level<>'ROW' or tg_when not in ('BEFORE','AFTER') then exit validate_expense; end if;
      for v_pass in 1..2 loop
        v_actor:=auth.uid(); v_state:='42501'; v_code:='forbidden'; v_field:='granja_id'; v_entity:=null;
        if v_actor is null or not exists(select 1 from public.granjas f
          join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
          left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
          where f.id=old.granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit validate_expense; end if;
        v_field:='period_id'; v_entity:=old.period_id;
        if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
          v_state:='40001'; v_code:='stale_write'; exit validate_expense;
        end if;
        v_scope:=economics_v2.read_group_posture_financial_expenses(old.granja_id,old.period_id);
        if tg_when='AFTER' or v_pass=2 then exit; end if;
        perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||old.granja_id::text,0));
        perform economics_v2.read_group_posture_financial_expenses(old.granja_id,old.period_id);
        select p.* into v_period from economics_v2.group_posture_financial_periods p
        where p.id=old.period_id and p.granja_id=old.granja_id;
        perform g.id from public.grupos g where g.id=v_period.group_id and g.granja_id=old.granja_id for share;
        perform t.id from public.tipo_animal t join public.grupos g on g.tipo_animal_id=t.id
        where g.id=v_period.group_id and g.granja_id=old.granja_id and t.granja_id=old.granja_id for share of t;
        perform c.id from public.cat_proposito_animal c where c.id=v_period.purpose_id and c.granja_id=old.granja_id for share;
        perform m.id from public.mezcla m where m.id=v_period.mixture_id and m.granja_id=old.granja_id for update;
        perform p.id from economics_v2.group_posture_financial_periods p
        where p.id=old.period_id and p.granja_id=old.granja_id for update;
      end loop;
      v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id'; v_entity:=old.id;
      select e.* into v_stored from economics_v2.group_posture_financial_expenses e where e.id=old.id;
      if tg_when='AFTER' then
        if found then exit validate_expense; end if;
      elsif not found or v_stored is distinct from old then exit validate_expense;
      end if;
      return old;
    end if;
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
create function economics_v2.delete_group_posture_financial_expense(
  p_granja_id uuid,p_expense_id uuid,p_period_id uuid,p_expected_updated_at timestamptz
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare
  v_actor uuid := auth.uid();
  v_old economics_v2.group_posture_financial_expenses%rowtype;
  v_deleted economics_v2.group_posture_financial_expenses%rowtype;
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_before jsonb;
  v_expected jsonb;
  v_rows jsonb;
  v_state text := '42501';
  v_code text := 'forbidden';
  v_field text := 'granja_id';
  v_entity uuid;
begin
  <<delete_expense>>
  begin
    for v_pass in 1..2 loop
      v_state:='42501'; v_code:='forbidden'; v_field:='granja_id'; v_entity:=null;
      if v_actor is not null and p_granja_id is null then
        v_state:='22023'; v_code:='invalid_request'; exit delete_expense;
      end if;
      if auth.uid() is distinct from v_actor or v_actor is null or not exists(select 1 from public.granjas f
        join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
        left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
        where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit delete_expense; end if;
      v_field:='expense_id'; v_entity:=p_expense_id;
      if p_expense_id is null then v_state:='22023'; v_code:='invalid_request'; exit delete_expense; end if;
      if p_period_id is null then
        v_state:='22023'; v_code:='invalid_request'; v_field:='period_id'; v_entity:=null; exit delete_expense;
      end if;
      select e.* into v_old from economics_v2.group_posture_financial_expenses e
      where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id;
      if not found or not exists(select 1 from economics_v2.group_posture_financial_periods p
        where p.id=p_period_id and p.granja_id=p_granja_id) then exit delete_expense; end if;
      v_state:='22023'; v_code:='invalid_request'; v_field:='expected_updated_at';
      if p_expected_updated_at is null or not pg_catalog.isfinite(p_expected_updated_at) then exit delete_expense; end if;
      v_state:='40001'; v_code:='stale_write'; v_field:='period_id'; v_entity:=p_period_id;
      if pg_catalog.current_setting('transaction_isolation')<>'read committed' then exit delete_expense; end if;
      v_before:=economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id);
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
    if v_old.updated_at is distinct from p_expected_updated_at then exit delete_expense; end if;
    v_state:='23514'; v_code:='invariant_violation'; v_field:='expense_id';
    if (select count(*) from pg_catalog.jsonb_array_elements(v_before->'expenses') x(r)
      where x.r=pg_catalog.to_jsonb(v_old))<>1 then exit delete_expense; end if;
    select coalesce(pg_catalog.jsonb_agg(x.r order by x.n),'[]'::jsonb) into v_rows
    from pg_catalog.jsonb_array_elements(v_before->'expenses') with ordinality x(r,n)
    where (x.r->>'id')::uuid<>p_expense_id;
    v_expected:=v_before||pg_catalog.jsonb_build_object('expenses',v_rows,
      'observed_count',(v_before->>'observed_count')::integer-1,'ledger_total',(v_before->>'ledger_total')::numeric-v_old.amount);
    delete from economics_v2.group_posture_financial_expenses e
    where e.id=p_expense_id and e.granja_id=p_granja_id and e.period_id=p_period_id
      and e.updated_at=p_expected_updated_at returning e.* into v_deleted;
    if not found or v_deleted is distinct from v_old then exit delete_expense; end if;
    if exists(select 1 from economics_v2.group_posture_financial_expenses e where e.id=p_expense_id) then exit delete_expense; end if;
    -- Statement-level AFTER triggers have completed: compare every surviving fact, not just valid SUM.
    if economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id) is distinct from v_expected then exit delete_expense; end if;
    v_state:='42501'; v_code:='forbidden'; v_field:='granja_id'; v_entity:=null;
    if auth.uid() is distinct from v_actor or not exists(select 1 from public.granjas f
      join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
      left join public.miembros_granja m on m.granja_id=f.id and m.user_id=v_actor
      where f.id=p_granja_id and (f.owner_id=v_actor or m.rol::text in ('owner','editor'))) then exit delete_expense; end if;
    return pg_catalog.to_jsonb(v_deleted);
  end delete_expense;
  raise exception using errcode=v_state,message='Invalid posture expense delete',detail=pg_catalog.jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;
alter function economics_v2.delete_group_posture_financial_expense(uuid,uuid,uuid,timestamptz) owner to postgres;
alter function economics_v2.guard_group_posture_financial_expense() owner to postgres;
revoke all on function economics_v2.delete_group_posture_financial_expense(uuid,uuid,uuid,timestamptz),
  economics_v2.guard_group_posture_financial_expense() from public,anon,authenticated,service_role;
create trigger group_posture_expense_after_delete after delete on economics_v2.group_posture_financial_expenses
for each row execute function economics_v2.guard_group_posture_financial_expense();
-- Raw owner SQL is guarded, NOT client-token protected; no role/GUC/depth bypass or history promise.
-- No occupancy, settlement, production-close upper cutoff, public API or concurrent-session proof.
commit;
