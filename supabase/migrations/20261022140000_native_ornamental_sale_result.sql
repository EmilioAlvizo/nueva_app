-- Private explicit physical-Group ornamental sale attribution and LIVE observed result.
-- Human RED at fixture233 observed before authoring; installation remains parent-controlled.
-- Frozen fixture656; whole-unit ceiling2200 includes this entire file, reused bodies,
-- regression allowance100 and contingency200. No public gateway, backfill or new DEFINER.
-- Direct reused bodies353: canonical39 + actor/error26 + canonical JSON17 + identity20 +
-- feed127 + expense reader54/scope47 + qualified lock23. Conservatively charge another170
-- for the full directly fired canonical hooks: animal baja61, population56, sale guard53.
-- Reused total523; no copied/replaced old helpers or newly charged full prior migrations.
-- Exact injected skills: .agents/skills/supabase/SKILL.md and
-- .agents/skills/supabase-postgres-best-practices/SKILL.md, read before authoring.
begin;
set local search_path='';
set local timezone='UTC';
set local lock_timeout='5s';
-- Full original bytes/metadata, not hashes; transient installation baselines only.
create temporary table nos_install_functions on commit drop as
select p.oid,to_jsonb(p) metadata,convert_to(p.prosrc,'UTF8') source_bytes
from pg_proc p join pg_namespace n on n.oid=p.pronamespace
where n.nspname in ('public','economics_v2','group_feed_integrity') or p.oid='auth.uid()'::regprocedure;
create temporary table nos_install_triggers on commit drop as
select t.oid,to_jsonb(t) metadata from pg_trigger t join pg_class c on c.oid=t.tgrelid
join pg_namespace n on n.oid=c.relnamespace where n.nspname in ('public','economics_v2','group_feed_integrity');
do $preflight$
declare q record; r record; name text; parent regclass; columns smallint[];
begin
  if current_user<>'postgres' or not exists(select 1 from pg_roles where rolname='postgres' and (rolsuper or rolbypassrls)) then
    raise exception 'Private postgres installation with FORCE-RLS bypass required';
  end if;
  if current_setting('server_version_num')::integer<150000 then raise exception 'PostgreSQL15+ required'; end if;
  foreach name in array array['anon','authenticated','service_role'] loop
    if to_regrole(name) is null then raise exception 'Missing role: %',name; end if;
  end loop;
  foreach name in array array['group_financial_ornamental_sales','group_financial_ornamental_sales_pkey',
    'group_financial_ornamental_sales_animal_id_key','group_financial_ornamental_sales_period_idx',
    'group_financial_ornamental_sales_actor_idx','group_financial_ornamental_sales_purpose_idx',
    'group_financial_ornamental_sales_animal_idx','group_financial_ornamental_sales_read_idx'] loop
    if to_regclass('economics_v2.'||name) is not null or to_regtype('economics_v2.'||name) is not null then
      raise exception 'New relation/type name occupied: %',name;
    end if;
  end loop;
  if to_regclass('public.venta_animal_native_ornamental_source_key') is not null then raise exception 'New source key name occupied'; end if;
  foreach name in array array['record_group_financial_ornamental_sale','read_group_financial_ornamental_result','guard_group_financial_ornamental_sale'] loop
    if exists(select 1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname=name) then
      raise exception 'New function name occupied: %',name;
    end if;
  end loop;
  if exists(select 1 from pg_trigger where tgname in ('nos_binding_before','nos_binding_after','nos_binding_truncate')) then
    raise exception 'New binding trigger name occupied';
  end if;
  for q in select * from (values
    ('public.animales',array['id','granja_id','tipo_animal_id','grupo_id','alta_id','baja_id','brazalete','proposito_id','tipo_adquisicion_id','fecha_adquisicion','costo_adquisicion','activo','notas','created_by','created_at']),
    ('public.venta_animal',array['id','granja_id','grupo_id','tipo_animal_id','animal_id','fecha_venta','precio','peso','created_by','created_at','baja_id','record_kind','quantity','total_amount']),
    ('public.bajas_animales',array['id','granja_id','tipo_animal_id','razon_baja_id','fecha_baja','cantidad_animales','importe_total','notas','created_by','created_at']),
    ('economics_v2.cycle_animals',array['cycle_id','animal_id','joined_on','left_on','sold_by_sale_id','group_name_snapshot','acquisition_cost_snapshot']),
    ('economics_v2.group_financial_periods',array['id','granja_id','group_id','purpose_id','starts_on','production_closed_on','created_at','updated_at','created_by','updated_by'])) x(relation,cols) loop
    parent:=to_regclass(q.relation);
    if parent is null or (select array_agg(attname::text order by attnum) from pg_attribute
      where attrelid=parent and attnum>0 and not attisdropped) is distinct from q.cols then
      raise exception 'Qualified rowtype mismatch: %',q.relation;
    end if;
    if exists(select 1 from pg_attribute where attrelid=parent and attnum>0 and not attisdropped
      and (atttypmod<>-1 or atttypid<>(case
        when attname in ('fecha_adquisicion','fecha_venta','fecha_baja','joined_on','left_on','starts_on','production_closed_on') then 'date'::regtype
        when attname in ('created_at','updated_at') then 'timestamptz'::regtype
        when attname in ('precio','peso','total_amount','importe_total','costo_adquisicion','acquisition_cost_snapshot') then 'numeric'::regtype
        when attname in ('quantity','cantidad_animales') then 'integer'::regtype when attname='brazalete' then 'smallint'::regtype
        when attname='activo' then 'boolean'::regtype when attname in ('notas','record_kind','group_name_snapshot') then 'text'::regtype
        else 'uuid'::regtype end))) then raise exception 'Qualified column type mismatch: %',q.relation; end if;
  end loop;
  for q in select * from (values
    ('economics_v2.feature_flags','granja_id','uuid'),('economics_v2.feature_flags','economics_v2_enabled','boolean'),
    ('public.miembros_granja','granja_id','uuid'),('public.miembros_granja','user_id','uuid'),('public.miembros_granja','rol','public.rol_miembro'),
    ('public.granjas','id','uuid'),('public.granjas','owner_id','uuid'),('public.grupos','id','uuid'),('public.grupos','granja_id','uuid'),
    ('public.grupos','tipo_animal_id','uuid'),('public.tipo_animal','id','uuid'),('public.tipo_animal','granja_id','uuid'),
    ('public.cat_proposito_animal','id','uuid'),('public.cat_proposito_animal','granja_id','uuid'),
    ('public.cat_proposito_animal','codigo_calculo','text'),('public.cat_proposito_animal','activo','boolean'),
    ('public.cat_razon_baja','id','uuid'),('public.cat_razon_baja','granja_id','uuid'),
    ('public.cat_razon_baja','activo','boolean'),('public.cat_razon_baja','genera_ingreso','boolean')) x(relation,col,kind) loop
    if not exists(select 1 from pg_attribute where attrelid=to_regclass(q.relation) and attname=q.col
      and attnum>0 and not attisdropped and atttypid=to_regtype(q.kind) and atttypmod=-1) then
      raise exception 'Incompatible qualified authorization/source column: %.%',q.relation,q.col;
    end if;
  end loop;
  for q in select * from (values
    ('public.animales',array['granja_id','id']),('public.cat_proposito_animal',array['granja_id','id']),
    ('economics_v2.group_financial_periods',array['granja_id','group_id','id']),('auth.users',array['id'])) x(relation,cols) loop
    parent:=to_regclass(q.relation);
    select array_agg(a.attnum order by k.n) into columns from unnest(q.cols) with ordinality k(name,n)
      join pg_attribute a on a.attrelid=parent and a.attname=k.name and not a.attisdropped;
    if cardinality(columns) is distinct from cardinality(q.cols) or not exists(select 1 from pg_index i
      where i.indrelid=parent and i.indisunique and i.indisvalid and i.indisready and i.indimmediate
      and i.indpred is null and i.indexprs is null and i.indnkeyatts=cardinality(columns)
      and (select array_agg(k.num order by k.n) from unnest(i.indkey) with ordinality k(num,n) where k.n<=i.indnkeyatts)=columns) then
      raise exception 'Missing qualified parent unique key: %',q.relation;
    end if;
  end loop;
  for q in select * from (values
    ('raise_group_writer_error(text,text,text,uuid)','v','void',1,false),
    ('assert_group_writer_actor(uuid)','v','uuid',1,false),('canonical_group_request(jsonb)','i','jsonb',1,false),
    ('read_group_financial_period_identity(uuid,text,uuid)','s','jsonb',2,false),
    ('read_group_financial_expense_scope(uuid,uuid,boolean)','s','jsonb',2,false),
    ('lock_group_financial_expense_scope(uuid,uuid)','v','jsonb',2,false),
    ('read_group_financial_expenses(uuid,text,uuid)','s','jsonb',2,false),
    ('read_group_financial_period_feed_source(uuid,text,uuid)','s','jsonb',2,false),
    ('record_animal_sale_impl(uuid,uuid[],date,numeric,numeric,text)','v','uuid',1,true)) x(signature,volatility,result_type,config_count,definer) loop
    select * into r from pg_proc where oid=to_regprocedure('economics_v2.'||q.signature);
    if not found or r.proowner<>'postgres'::regrole or r.prosecdef<>q.definer or r.provolatile::text<>q.volatility
      or r.prorettype<>q.result_type::regtype or r.prokind<>'f' or r.proretset or r.proisstrict or r.proleakproof
      or r.pronargdefaults<>0 or r.proargmodes is not null or r.prolang<>(select oid from pg_language where lanname='plpgsql')
      or (r.proconfig @> array['search_path=""']) is not true or cardinality(r.proconfig)<>q.config_count
      or (q.config_count=2 and (r.proconfig @> array['TimeZone=UTC']) is not true)
      or (select count(*) from pg_proc where pronamespace=r.pronamespace and proname=r.proname)<>1
      or exists(select 1 from aclexplode(coalesce(r.proacl,acldefault('f',r.proowner))) a where a.grantee=0)
      or has_function_privilege('anon',r.oid,'EXECUTE') or has_function_privilege('service_role',r.oid,'EXECUTE')
      or (not q.definer and has_function_privilege('authenticated',r.oid,'EXECUTE')) then
      raise exception 'Incompatible qualified routine: %',q.signature;
    end if;
  end loop;
  if not exists(select 1 from pg_proc where oid='auth.uid()'::regprocedure and prorettype='uuid'::regtype and provolatile='s' and not prosecdef) then
    raise exception 'Qualified stable invoker auth.uid required';
  end if;
  if not exists(select 1 from pg_class where oid='economics_v2.group_financial_periods'::regclass
    and relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity)
    or exists(select 1 from pg_policy where polrelid='economics_v2.group_financial_periods'::regclass) then
    raise exception 'Qualified private native period security required';
  end if;
  for q in select * from (values
    ('public.animales','aa_gppt_animal_barrier',62,'economics_v2.capture_group_posture_population_animal()'),
    ('public.animales','aa_gppt_animal_identity',31,'economics_v2.capture_group_posture_population_animal()'),
    ('public.animales','zz_gppt_animal_capture',29,'economics_v2.capture_group_posture_population_animal()'),
    ('public.animales','animales_validar_consistencia_baja',23,'public.validar_consistencia_baja_animal()'),
    ('public.bajas_animales','bajas_animales_validar_animales_vinculados',19,'public.validar_consistencia_animales_de_baja()'),
    ('public.venta_animal','venta_animal_group_writer_guard',31,'economics_v2.guard_direct_group_sale()'),
    ('economics_v2.group_financial_periods','group_financial_period_integrity',31,'economics_v2.guard_group_financial_period()'),
    ('economics_v2.group_financial_periods','zzzz_group_financial_period_verified',29,'economics_v2.guard_group_financial_period()'),
    ('economics_v2.group_financial_periods','group_financial_period_truncate',34,'economics_v2.guard_group_financial_period()')) x(relation,name,kind,routine) loop
    if not exists(select 1 from pg_trigger where tgrelid=q.relation::regclass and tgname=q.name and tgtype=q.kind
      and tgfoid=to_regprocedure(q.routine) and tgenabled='O' and not tgisinternal and tgqual is null and tgnargs=0) then
      raise exception 'Qualified source hook missing: %',q.name;
    end if;
  end loop;
  foreach name in array array['granjas','grupos','tipo_animal','cat_proposito_animal'] loop
    for q in select * from (values('aa_gppt_'||name||'_barrier',62,'guard_group_posture_population_metadata()'),
      ('group_financial_'||name||'_identity',27,'guard_group_financial_metadata()'),
      ('group_financial_'||name||'_truncate',34,'guard_group_financial_metadata()')) x(name,kind,routine) loop
      if not exists(select 1 from pg_trigger where tgrelid=('public.'||name)::regclass and tgname=q.name and tgtype=q.kind
        and tgfoid=to_regprocedure('economics_v2.'||q.routine) and tgenabled='O' and not tgisinternal and tgqual is null and tgattr::text='') then
        raise exception 'Qualified metadata hook missing: %',q.name;
      end if;
    end loop;
  end loop;
  for q in select * from (values('public.venta_animal'),('public.bajas_animales')) x(relation) loop
    if not exists(select 1 from pg_attribute a join pg_attrdef d on d.adrelid=a.attrelid and d.adnum=a.attnum
      where a.attrelid=q.relation::regclass and a.attname='created_at' and a.attnotnull
      and pg_get_expr(d.adbin,d.adrelid)='now()') then raise exception 'Canonical transaction clock default changed: %',q.relation; end if;
  end loop;
  -- No lingering fixture observers or unqualified canonical callbacks at installation time.
  if exists(select 1 from pg_trigger where not tgisinternal
    and tgrelid in ('public.animales'::regclass,'public.bajas_animales'::regclass,'public.venta_animal'::regclass,'economics_v2.cycle_animals'::regclass)
    and tgname not in ('aa_gppt_animal_barrier','aa_gppt_animal_identity','zz_gppt_animal_capture',
      'animales_validar_consistencia_baja','bajas_animales_validar_animales_vinculados','venta_animal_group_writer_guard')) then
    raise exception 'Unqualified canonical source hook requires separate qualification';
  end if;
end; $preflight$;

create unique index venta_animal_native_ornamental_source_key
  on public.venta_animal(id,granja_id,grupo_id,animal_id,tipo_animal_id,record_kind,quantity);
create table economics_v2.group_financial_ornamental_sales (
  sale_id uuid primary key,
  granja_id uuid not null,
  group_id uuid not null,
  period_id uuid not null,
  animal_id uuid not null unique,
  type_id uuid not null,
  purpose_id uuid not null,
  record_kind text not null,
  quantity integer not null,
  created_by uuid not null,
  created_at timestamptz not null,
  admission_source jsonb not null,
  constraint group_financial_ornamental_sales_row_check check (
    record_kind='individual' and quantity=1 and isfinite(created_at) and jsonb_typeof(admission_source)='object'),
  constraint group_financial_ornamental_sales_source_fk foreign key(sale_id,granja_id,group_id,animal_id,type_id,record_kind,quantity)
    references public.venta_animal(id,granja_id,grupo_id,animal_id,tipo_animal_id,record_kind,quantity),
  constraint group_financial_ornamental_sales_period_fk foreign key(granja_id,group_id,period_id)
    references economics_v2.group_financial_periods(granja_id,group_id,id),
  constraint group_financial_ornamental_sales_actor_fk foreign key(created_by) references auth.users(id),
  constraint group_financial_ornamental_sales_purpose_fk foreign key(granja_id,purpose_id) references public.cat_proposito_animal(granja_id,id),
  constraint group_financial_ornamental_sales_animal_fk foreign key(granja_id,animal_id) references public.animales(granja_id,id)
);
alter table economics_v2.group_financial_ornamental_sales owner to postgres;
alter table economics_v2.group_financial_ornamental_sales enable row level security;
alter table economics_v2.group_financial_ornamental_sales force row level security;
revoke all on table economics_v2.group_financial_ornamental_sales from public,anon,authenticated,service_role;
create index group_financial_ornamental_sales_period_idx on economics_v2.group_financial_ornamental_sales(granja_id,group_id,period_id);
create index group_financial_ornamental_sales_actor_idx on economics_v2.group_financial_ornamental_sales(created_by);
create index group_financial_ornamental_sales_purpose_idx on economics_v2.group_financial_ornamental_sales(granja_id,purpose_id);
create index group_financial_ornamental_sales_animal_idx on economics_v2.group_financial_ornamental_sales(granja_id,animal_id);
create index group_financial_ornamental_sales_read_idx on economics_v2.group_financial_ornamental_sales(period_id,sale_id);
comment on table economics_v2.group_financial_ornamental_sales is
  'Immutable explicit save-time physical Group attribution, not membership, historical location, settlement or exclusive SQL-owner provenance. Bound source deletion/identity changes are restricted.';

create function economics_v2.guard_group_financial_ornamental_sale()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare scope jsonb; actor uuid; animal public.animales; sale public.venta_animal; baja public.bajas_animales;
  proof public.animales; stored jsonb; invalid boolean;
begin
  if tg_table_schema<>'economics_v2' or tg_table_name<>'group_financial_ornamental_sales' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  if tg_op='TRUNCATE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',null);
  elsif tg_op='UPDATE' or tg_op='DELETE' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',old.sale_id);
  elsif tg_op<>'INSERT' or tg_level<>'ROW' or tg_when not in ('BEFORE','AFTER') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  actor:=economics_v2.assert_group_writer_actor(new.granja_id);
  scope:=economics_v2.lock_group_financial_expense_scope(new.granja_id,new.period_id);
  select * into animal from public.animales where id=new.animal_id and granja_id=new.granja_id for update;
  select * into sale from public.venta_animal where id=new.sale_id for share;
  select * into baja from public.bajas_animales where id=sale.baja_id for share;
  if jsonb_typeof(new.admission_source) is distinct from 'object'
    or jsonb_typeof(new.admission_source->'animal') is distinct from 'object'
    or jsonb_typeof(new.admission_source->'period') is distinct from 'object' then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',new.sale_id);
  end if;
  begin
    proof:=jsonb_populate_record(null::public.animales,new.admission_source->'animal');
  exception when invalid_text_representation or datetime_field_overflow or invalid_datetime_format or numeric_value_out_of_range then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',new.sale_id);
  end;
  invalid:=new.sale_id is null or new.animal_id is null or new.group_id is distinct from (scope#>>'{period,group_id}')::uuid
    or new.type_id is distinct from (scope#>>'{group,tipo_animal_id}')::uuid
    or new.purpose_id is distinct from (scope#>>'{period,purpose_id}')::uuid
    or new.record_kind is distinct from 'individual' or new.quantity is distinct from 1
    or new.admission_source is distinct from jsonb_build_object('animal',to_jsonb(proof),'period',scope->'period',
      'canonical_producer','economics_v2.record_animal_sale_impl')
    or proof.id is distinct from new.animal_id or proof.granja_id is distinct from new.granja_id
    or proof.grupo_id is distinct from new.group_id or proof.tipo_animal_id is distinct from new.type_id
    or proof.proposito_id is distinct from new.purpose_id or proof.activo is distinct from true or proof.baja_id is not null
    or proof.fecha_adquisicion is null or not isfinite(proof.fecha_adquisicion)
    or proof.created_at is null or not isfinite(proof.created_at) or proof.created_at>clock_timestamp()
    or sale.id is null or row(sale.granja_id,sale.grupo_id,sale.animal_id,sale.tipo_animal_id,sale.record_kind,sale.quantity)
      is distinct from row(new.granja_id,new.group_id,new.animal_id,new.type_id,'individual'::text,1)
    or sale.created_by is distinct from actor or sale.precio is not null or sale.created_at is distinct from transaction_timestamp()
    or sale.fecha_venta is null or not isfinite(sale.fecha_venta) or sale.fecha_venta>current_date or sale.fecha_venta<proof.fecha_adquisicion
    or sale.total_amount is null or sale.total_amount<=0 or sale.total_amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
    or (sale.peso is not null and (sale.peso<=0 or sale.peso in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)))
    or baja.id is null or row(baja.granja_id,baja.tipo_animal_id,baja.fecha_baja,baja.cantidad_animales,baja.importe_total,baja.created_by)
      is distinct from row(new.granja_id,new.type_id,sale.fecha_venta,1,sale.total_amount,actor)
    or baja.created_at is distinct from transaction_timestamp() or baja.notas is distinct from nullif(btrim(baja.notas),'')
    or not exists(select 1 from public.cat_razon_baja r where r.id=baja.razon_baja_id and r.activo and r.genera_ingreso
      and (r.granja_id is null or r.granja_id=new.granja_id))
    or to_jsonb(animal) is distinct from (to_jsonb(proof)||jsonb_build_object('activo',false,'baja_id',baja.id));
  if invalid is distinct from false then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',new.sale_id);
  end if;
  if tg_when='BEFORE' then
    if new.created_by is not null or new.created_at is not null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',new.sale_id);
    end if;
    new.created_by:=actor;
    new.created_at:=clock_timestamp();
  else
    select to_jsonb(b) into stored from economics_v2.group_financial_ornamental_sales b where sale_id=new.sale_id;
    if stored is distinct from to_jsonb(new) or new.created_by is distinct from actor or new.created_at is null
      or not isfinite(new.created_at) or new.created_at<statement_timestamp() or new.created_at>clock_timestamp() then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',new.sale_id);
    end if;
  end if;
  if economics_v2.assert_group_writer_actor(new.granja_id) is distinct from actor
    or economics_v2.read_group_financial_expense_scope(new.granja_id,new.period_id,true) is distinct from scope then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',new.period_id);
  end if;
  return new;
end; $$;

create function economics_v2.record_group_financial_ornamental_sale(
  p_granja_id uuid,p_period_id uuid,p_animal_id uuid,p_sold_on date,p_total_amount numeric,p_weight numeric,p_notes text
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare actor uuid; scope jsonb; animal public.animales; sale public.venta_animal; baja public.bajas_animales;
  binding economics_v2.group_financial_ornamental_sales; v_sale_id uuid;
  previous_sale_ids uuid[]; previous_baja_ids uuid[]; cycle_ids uuid[];
  before_members jsonb; before_cycles jsonb; expected_members jsonb; after_members jsonb; after_cycles jsonb;
  stored_animal jsonb; stored_sale jsonb; stored_baja jsonb; stored_binding jsonb;
  farm jsonb; kind jsonb; authority jsonb; member record; member_expected jsonb; notes text:=nullif(btrim(p_notes),'');
  started timestamptz:=clock_timestamp(); claims text:=current_setting('request.jwt.claims',true);
  sub text:=current_setting('request.jwt.claim.sub',true);
begin
  actor:=economics_v2.assert_group_writer_actor(p_granja_id);
  if p_period_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null); end if;
  if p_animal_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_id',null); end if;
  scope:=economics_v2.lock_group_financial_expense_scope(p_granja_id,p_period_id);
  select * into animal from public.animales a where a.id=p_animal_id and a.granja_id=p_granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',p_animal_id); end if;
  if animal.activo is distinct from true or animal.baja_id is not null
    or animal.grupo_id is distinct from (scope#>>'{period,group_id}')::uuid
    or animal.tipo_animal_id is distinct from (scope#>>'{group,tipo_animal_id}')::uuid
    or animal.proposito_id is distinct from (scope#>>'{period,purpose_id}')::uuid then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','animal_id',p_animal_id);
  end if;
  if p_total_amount is null or p_total_amount<=0 or p_total_amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','total_amount',p_animal_id);
  end if;
  if p_weight is not null and (p_weight<=0 or p_weight in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','weight',p_animal_id);
  end if;
  if p_sold_on is null or not isfinite(p_sold_on) or p_sold_on>current_date
    or animal.fecha_adquisicion is null or not isfinite(animal.fecha_adquisicion) or animal.fecha_adquisicion>p_sold_on then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_animal_id);
  end if;
  if animal.created_at is null or not isfinite(animal.created_at) or animal.created_at>clock_timestamp() then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',p_animal_id);
  end if;
  -- Lock every canonical affected membership, not a newly invented financial assignment.
  perform c.id from economics_v2.cycles c where exists(select 1 from economics_v2.cycle_animals m
    where m.cycle_id=c.id and m.animal_id=p_animal_id) order by c.id for share;
  perform c.cycle_id from economics_v2.cycle_animals c where c.animal_id=p_animal_id order by c.cycle_id,c.animal_id for update;
  if exists(select 1 from economics_v2.cycle_animals c where c.animal_id=p_animal_id and c.left_on is null
    and (not isfinite(c.joined_on) or c.joined_on>p_sold_on)) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','sold_on',p_animal_id);
  end if;
  select to_jsonb(f) into farm from public.granjas f where f.id=p_granja_id;
  select to_jsonb(t) into kind from public.tipo_animal t where t.id=animal.tipo_animal_id;
  select jsonb_build_object('membership',to_jsonb(m),'flag',to_jsonb(f)) into authority
    from public.miembros_granja m join economics_v2.feature_flags f on f.granja_id=m.granja_id
    where m.granja_id=p_granja_id and m.user_id=actor;
  if economics_v2.assert_group_writer_actor(p_granja_id) is distinct from actor
    or economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true) is distinct from scope then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','period_id',p_period_id);
  end if;
  -- Only this animal's prior source identities and canonical membership write-set are retained.
  -- The preserved qualified canonical inserts fresh source rows; no existing sale-ID inlet.
  select coalesce(array_agg(s.id),'{}'::uuid[]),
    coalesce(array_agg(s.baja_id) filter(where s.baja_id is not null),'{}'::uuid[])
    into previous_sale_ids,previous_baja_ids from public.venta_animal s where s.animal_id=p_animal_id;
  select coalesce(array_agg(c.cycle_id order by c.cycle_id),'{}'::uuid[]),
    coalesce(jsonb_object_agg(c.cycle_id::text,to_jsonb(c)),'{}') into cycle_ids,before_members
    from economics_v2.cycle_animals c where c.animal_id=p_animal_id;
  select coalesce(jsonb_object_agg(c.id::text,to_jsonb(c)),'{}') into before_cycles
    from economics_v2.cycles c where c.id=any(cycle_ids);
  v_sale_id:=economics_v2.record_animal_sale_impl(p_granja_id,array[p_animal_id],p_sold_on,p_total_amount,p_weight,notes);
  select x.* into sale from public.venta_animal x where x.id=v_sale_id;
  select x.* into baja from public.bajas_animales x where x.id=sale.baja_id;
  if v_sale_id is null or v_sale_id=any(previous_sale_ids) or sale.id is null or baja.id is null
    or baja.id=any(previous_baja_ids)
    or to_jsonb(sale) is distinct from jsonb_build_object('id',v_sale_id,'granja_id',p_granja_id,'grupo_id',null,
      'tipo_animal_id',animal.tipo_animal_id,'animal_id',p_animal_id,'fecha_venta',p_sold_on,'precio',null,'peso',p_weight,
      'created_by',actor,'created_at',transaction_timestamp(),'baja_id',baja.id,'record_kind','individual','quantity',1,'total_amount',p_total_amount)
    or to_jsonb(baja) is distinct from jsonb_build_object('id',baja.id,'granja_id',p_granja_id,'tipo_animal_id',animal.tipo_animal_id,
      'razon_baja_id',baja.razon_baja_id,'fecha_baja',p_sold_on,'cantidad_animales',1,'importe_total',p_total_amount,
      'notas',notes,'created_by',actor,'created_at',transaction_timestamp())
    or not exists(select 1 from public.cat_razon_baja r where r.id=baja.razon_baja_id and r.activo and r.genera_ingreso
      and (r.granja_id is null or r.granja_id=p_granja_id)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',v_sale_id);
  end if;
  -- Never modify a preexisting source sale; canonical returns a newly observed identity only.
  update public.venta_animal x set grupo_id=animal.grupo_id
    where x.id=v_sale_id and x.granja_id=p_granja_id and x.animal_id=p_animal_id
      and x.tipo_animal_id=animal.tipo_animal_id and x.record_kind='individual' and x.quantity=1
      and x.created_by=actor and x.created_at=transaction_timestamp() and x.grupo_id is null
      and not (x.id=any(previous_sale_ids));
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',v_sale_id); end if;
  sale.grupo_id:=animal.grupo_id;
  insert into economics_v2.group_financial_ornamental_sales(sale_id,granja_id,group_id,period_id,animal_id,type_id,purpose_id,record_kind,quantity,admission_source)
  values(v_sale_id,p_granja_id,animal.grupo_id,p_period_id,p_animal_id,animal.tipo_animal_id,animal.proposito_id,'individual',1,
    jsonb_build_object('animal',to_jsonb(animal),'period',scope->'period','canonical_producer','economics_v2.record_animal_sale_impl')) returning * into binding;
  if not found or binding.sale_id is distinct from v_sale_id or binding.created_by is distinct from actor
    or binding.created_at is null or not isfinite(binding.created_at) or binding.created_at<started or binding.created_at>clock_timestamp()
    or (to_jsonb(binding)-'created_by'-'created_at') is distinct from jsonb_build_object('sale_id',v_sale_id,'granja_id',p_granja_id,
      'group_id',animal.grupo_id,'period_id',p_period_id,'animal_id',p_animal_id,'type_id',animal.tipo_animal_id,
      'purpose_id',animal.proposito_id,'record_kind','individual','quantity',1,'admission_source',jsonb_build_object(
        'animal',to_jsonb(animal),'period',scope->'period','canonical_producer','economics_v2.record_animal_sale_impl')) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',v_sale_id);
  end if;
  expected_members:=before_members;
  for member in select key,value from jsonb_each(before_members) loop
    if member.value->'left_on'='null'::jsonb then
      member_expected:=member.value||jsonb_build_object('left_on',p_sold_on,'sold_by_sale_id',v_sale_id);
      expected_members:=jsonb_set(expected_members,array[member.key],member_expected);
    end if;
  end loop;
  -- Fresh exact-row reads after ALL callbacks, not RETURNING alone. Work scales with this
  -- animal's history/write-set, never total tenant/farm ledgers. No concurrency proof is claimed.
  select to_jsonb(a) into stored_animal from public.animales a where a.id=p_animal_id;
  select to_jsonb(s) into stored_sale from public.venta_animal s where s.id=v_sale_id;
  select to_jsonb(b) into stored_baja from public.bajas_animales b where b.id=baja.id;
  select to_jsonb(b) into stored_binding from economics_v2.group_financial_ornamental_sales b where b.sale_id=v_sale_id;
  select coalesce(jsonb_object_agg(c.cycle_id::text,to_jsonb(c)),'{}') into after_members
    from economics_v2.cycle_animals c where c.animal_id=p_animal_id;
  select coalesce(jsonb_object_agg(c.id::text,to_jsonb(c)),'{}') into after_cycles
    from economics_v2.cycles c where c.id=any(cycle_ids);
  if stored_animal is distinct from (to_jsonb(animal)||jsonb_build_object('activo',false,'baja_id',baja.id))
    or stored_sale is distinct from to_jsonb(sale) or stored_baja is distinct from to_jsonb(baja)
    or stored_binding is distinct from to_jsonb(binding) or after_members is distinct from expected_members
    or after_cycles is distinct from before_cycles
    or economics_v2.assert_group_writer_actor(p_granja_id) is distinct from actor
    or economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,true) is distinct from scope
    or (select to_jsonb(f) from public.granjas f where f.id=p_granja_id) is distinct from farm
    or (select to_jsonb(t) from public.tipo_animal t where t.id=animal.tipo_animal_id) is distinct from kind
    or (select jsonb_build_object('membership',to_jsonb(m),'flag',to_jsonb(f))
      from public.miembros_granja m join economics_v2.feature_flags f on f.granja_id=m.granja_id
      where m.granja_id=p_granja_id and m.user_id=actor) is distinct from authority
    or current_setting('request.jwt.claims',true) is distinct from claims or current_setting('request.jwt.claim.sub',true) is distinct from sub then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','sale_id',v_sale_id);
  end if;
  return jsonb_build_object('context_version','group-financial-ornamental-sale.v1','sale_id',v_sale_id,'binding',to_jsonb(binding));
end; $$;

create function economics_v2.read_group_financial_ornamental_result(p_granja_id uuid,p_period_id uuid)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare scope jsonb; feed jsonb; expenses jsonb; period economics_v2.group_financial_periods;
  binding economics_v2.group_financial_ornamental_sales; sale public.venta_animal; baja public.bajas_animales;
  proof public.animales; proof_period economics_v2.group_financial_periods; live_animal public.animales;
  sales jsonb:='[]'; excluded jsonb:='[]'; contributes boolean; last_day date; units numeric:=0; revenue numeric:=0;
  feed_cost numeric; direct_cost numeric; total_cost numeric; profit numeric; realized numeric;
  invalid boolean; entity uuid; bad_source boolean:=false; source record;
begin
  scope:=economics_v2.read_group_financial_expense_scope(p_granja_id,p_period_id,false);
  period:=jsonb_populate_record(null::economics_v2.group_financial_periods,scope->'period');
  last_day:=coalesce(period.production_closed_on+1,current_date+1);
  -- Exactly one call to each qualified cost source; no cloned feed/expense implementation.
  feed:=economics_v2.read_group_financial_period_feed_source(p_granja_id,'native_financial_period',p_period_id);
  expenses:=economics_v2.read_group_financial_expenses(p_granja_id,'native_financial_period',p_period_id);
  <<sources>>
  begin
    for source in select b binding,s sale,bj baja,a live_animal
      from economics_v2.group_financial_ornamental_sales b
      left join public.venta_animal s on s.id=b.sale_id
      left join public.bajas_animales bj on bj.id=s.baja_id
      left join public.animales a on a.id=b.animal_id
      where b.period_id=p_period_id order by s.fecha_venta,b.sale_id loop
      binding:=source.binding;
      sale:=source.sale;
      baja:=source.baja;
      live_animal:=source.live_animal;
      entity:=binding.sale_id;
      if jsonb_typeof(binding.admission_source) is distinct from 'object'
        or jsonb_typeof(binding.admission_source->'animal') is distinct from 'object'
        or jsonb_typeof(binding.admission_source->'period') is distinct from 'object' then
        bad_source:=true;
        exit sources;
      end if;
      proof:=jsonb_populate_record(null::public.animales,binding.admission_source->'animal');
      proof_period:=jsonb_populate_record(null::economics_v2.group_financial_periods,binding.admission_source->'period');
      invalid:=binding.granja_id is distinct from p_granja_id or binding.group_id is distinct from period.group_id
        or binding.purpose_id is distinct from period.purpose_id or binding.type_id is distinct from (scope#>>'{group,tipo_animal_id}')::uuid
        or binding.record_kind is distinct from 'individual' or binding.quantity is distinct from 1
        or binding.created_by is null or not exists(select 1 from auth.users where id=binding.created_by)
        or binding.created_at is null or not isfinite(binding.created_at) or binding.created_at>clock_timestamp()
        or binding.admission_source is distinct from jsonb_build_object('animal',to_jsonb(proof),'period',to_jsonb(proof_period),
          'canonical_producer','economics_v2.record_animal_sale_impl')
        or row(proof.id,proof.granja_id,proof.grupo_id,proof.tipo_animal_id,proof.proposito_id,proof.activo)
          is distinct from row(binding.animal_id,p_granja_id,binding.group_id,binding.type_id,binding.purpose_id,true)
        or proof.baja_id is not null or proof.fecha_adquisicion is null or not isfinite(proof.fecha_adquisicion)
        or proof.created_at is null or not isfinite(proof.created_at) or proof.created_at>binding.created_at
        or (to_jsonb(proof_period)-'production_closed_on'-'updated_at'-'updated_by')
          is distinct from (to_jsonb(period)-'production_closed_on'-'updated_at'-'updated_by')
        or proof_period.updated_at is null or not isfinite(proof_period.updated_at)
        or proof_period.updated_at<proof_period.created_at or proof_period.updated_at>binding.created_at
        or sale.id is null or row(sale.granja_id,sale.grupo_id,sale.animal_id,sale.tipo_animal_id,sale.record_kind,sale.quantity,sale.created_by)
          is distinct from row(p_granja_id,binding.group_id,binding.animal_id,binding.type_id,'individual'::text,1,binding.created_by)
        or sale.created_at is null or not isfinite(sale.created_at) or sale.created_at>binding.created_at
        or sale.fecha_venta is null or not isfinite(sale.fecha_venta) or sale.fecha_venta>current_date or sale.fecha_venta<proof.fecha_adquisicion
        or sale.total_amount is null or sale.total_amount<0 or sale.total_amount in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
        or (sale.peso is not null and (sale.peso<=0 or sale.peso in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)))
        or baja.id is null or row(baja.granja_id,baja.tipo_animal_id,baja.cantidad_animales,baja.created_by)
          is distinct from row(p_granja_id,binding.type_id,1,binding.created_by)
        or baja.fecha_baja is null or not isfinite(baja.fecha_baja) or baja.fecha_baja>current_date or baja.fecha_baja<proof.fecha_adquisicion
        or baja.created_at is null or not isfinite(baja.created_at) or baja.created_at>binding.created_at
        or baja.importe_total is null or baja.importe_total<0 or baja.importe_total in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
        or live_animal.id is null or live_animal.granja_id is distinct from p_granja_id or live_animal.baja_id is distinct from sale.baja_id;
      if invalid is distinct from false then bad_source:=true; exit sources; end if;
      -- Price/date corrections deliberately do not require matching the original baja amount/date.
      -- Current physical Group/type/purpose is not an admission-history inference.
      contributes:=sale.fecha_venta>=period.starts_on and sale.fecha_venta<last_day;
      sales:=sales||jsonb_build_array(jsonb_build_object('binding',to_jsonb(binding),'sale',to_jsonb(sale),'in_financial_window',contributes));
      if contributes then units:=units+sale.quantity; revenue:=revenue+sale.total_amount;
      else excluded:=excluded||jsonb_build_array(sale.id); end if;
    end loop;
  exception when invalid_text_representation or datetime_field_overflow or invalid_datetime_format or numeric_value_out_of_range then
    bad_source:=true;
  end sources;
  if bad_source then
    raise exception using errcode='23514',message='Invalid Group economics read',detail=jsonb_build_object(
      'contract_version','group-economics.forward.v3','code','invariant_violation','field','sale_id','entity_id',entity)::text;
  end if;
  begin
    feed_cost:=(feed->>'total_cost')::numeric;
    direct_cost:=(expenses->>'ledger_total')::numeric;
    total_cost:=feed_cost+direct_cost;
    profit:=revenue-total_cost;
    realized:=case when revenue>0 and units>0 then revenue/units else null end;
    return jsonb_build_object('context_version','group-financial-ornamental-result.v1','actor_id',auth.uid(),
    'granja_id',p_granja_id,'period_id',p_period_id,'source_kind','native_financial_period','kind','live_actual',
    'purpose_code','ornamental','production_basis','specimens','ledger_scope','observed_only','historical_costs_complete',false,
    'settled',false,'window',jsonb_build_object('starts_on',period.starts_on,'ends_on',last_day),'binding_count',jsonb_array_length(sales),
    'excluded_sale_ids',excluded,'sales',sales,'feed_context',feed,'expense_context',expenses,
    'metrics',jsonb_build_object('sold_units',units,'revenue',revenue,'feed_cost',feed_cost,'direct_cost',direct_cost,
      'acquisition_cost',0,'total_cost',total_cost,'profit',profit,'margin',profit,
      'margin_percentage',case when revenue>0 then profit*100/revenue else null end,
      'unit_cost',case when units>0 then total_cost/units else null end,'realized_unit_price',realized,
      'break_even',case when realized>0 then total_cost/realized else null end));
  exception when numeric_value_out_of_range then
    raise exception using errcode='23514',message='Invalid Group economics read',detail=jsonb_build_object(
      'contract_version','group-economics.forward.v3','code','invariant_violation','field','period_id','entity_id',p_period_id)::text;
  end;
end; $$;

do $acl$ declare signature text; begin
  foreach signature in array array['guard_group_financial_ornamental_sale()',
    'record_group_financial_ornamental_sale(uuid,uuid,uuid,date,numeric,numeric,text)',
    'read_group_financial_ornamental_result(uuid,uuid)'] loop
    execute 'alter function economics_v2.'||signature||' owner to postgres';
    execute 'revoke all on function economics_v2.'||signature||' from public,anon,authenticated,service_role';
  end loop;
end; $acl$;
create trigger nos_binding_before before insert or update or delete on economics_v2.group_financial_ornamental_sales
  for each row execute function economics_v2.guard_group_financial_ornamental_sale();
create trigger nos_binding_after after insert or update or delete on economics_v2.group_financial_ornamental_sales
  for each row execute function economics_v2.guard_group_financial_ornamental_sale();
create trigger nos_binding_truncate before truncate on economics_v2.group_financial_ornamental_sales
  for each statement execute function economics_v2.guard_group_financial_ornamental_sale();
do $preserved$ begin
  if exists(select 1 from pg_temp.nos_install_functions b left join pg_proc p on p.oid=b.oid
    where p.oid is null or to_jsonb(p) is distinct from b.metadata or convert_to(p.prosrc,'UTF8') is distinct from b.source_bytes)
    or exists(select 1 from pg_temp.nos_install_triggers b left join pg_trigger t on t.oid=b.oid
      where t.oid is null or to_jsonb(t) is distinct from b.metadata) then
    raise exception 'Qualified existing function bytes/catalog or trigger metadata changed';
  end if;
end; $preserved$;
-- No prior migration changes. Shared regression includes this child in its explicit
-- parent+ALL-children TRUNCATE list; parent-only remains0A000, never use CASCADE.
-- Existing qualified source hooks retain real auth identity; no role/GUC/depth/stack bypass.
-- LIVE current observations only. Sequential fixture evidence does not prove concurrency,
-- immutable settlement, complete costs, uncertain-request dedup or full Cycle-tab replacement.
commit;
