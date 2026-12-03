begin;
set transaction isolation level read committed;
set local timezone='UTC';
-- AUTHOR ONLY: human isolated Sandbox, execute the WHOLE transaction, never fragments.
-- First run: capture the uncaught 42883 at FIRST NEW CALL, then issue ROLLBACK explicitly
-- in that same connection, even if the SQL editor stops before this file's final ROLLBACK.
-- No producer/migration/install/runtime/UI authorization is implied. No GREEN claim.
-- Whole-unit HARD MAX2200 physical lines: runtime/schema/preflight/guards/FK/ACL/readers750,
-- fixture750, coupled regression adaptation100, reused dependencies400, contingency200.
-- Runtime750 forecast: preflight80, keys/table/indexes/RLS/ACL100, binding guard130,
-- writer/locks/postconditions240, reader200. Forecast is NOT proof of implemented fit.
-- Reused400: inspected canonical sale39 + actor/error26 + canonical JSON17 + identity20 +
-- common feed source127 + common expense source/scope101 =330, reserve70 for dependency drift.
-- Existing OPEN/CLOSE/Cycle setup APIs are qualified dependencies, not copied bodies.
-- Future author must inventory actual touched/reused bodies and stay <=2200, not waive cases.
-- skill_resolution: paths-injected, read before work:
-- .agents/skills/supabase/SKILL.md
-- .agents/skills/supabase-postgres-best-practices/SKILL.md
-- Source grounding: 20260817011421:150-186/505-509 canonical sale; 20260724200310:46-164
-- baja consistency; 20260923160000:576-711 MEAT-only sale,737-925 ORN distinct actuals;
-- 20260826213627:757-858 independent old membership,1162-1380 close != settlement;
-- 20261022000000:140-176 inclusive native close; qualified native feed/expense fixtures.
-- FROZEN proposed APIs: required arguments, no defaults/overloads, postgres-owned private
-- economics_v2.record_group_financial_ornamental_sale(p_granja_id uuid,p_period_id uuid,
--   p_animal_id uuid,p_sold_on date,p_total_amount numeric,p_weight numeric,p_notes text)
-- RETURNS jsonb VOLATILE SECURITY INVOKER SET search_path='' SET TimeZone='UTC'.
-- economics_v2.read_group_financial_ornamental_result(p_granja_id uuid,p_period_id uuid)
-- RETURNS jsonb STABLE SECURITY INVOKER with identical config. No new DEFINER.
-- Only additional runtime function: guard_group_financial_ornamental_sale() RETURNS trigger,
-- VOLATILE INVOKER same owner/config/closed ACL, before/after IUD + before TRUNCATE.
-- Binding economics_v2.group_financial_ornamental_sales EXACT12 ordered NOT NULL columns:
-- sale_id,granja_id,group_id,period_id,animal_id,type_id,purpose_id UUID; record_kind TEXT;
-- quantity INTEGER; created_by UUID; created_at TIMESTAMPTZ; admission_source JSONB.
-- PK(sale_id), UNIQUE(animal_id); no financial membership, no update clocks/defaults.
-- admission_source EXACT3 animal(full PRE-sale row),period(full native admission row),
-- canonical_producer='economics_v2.record_animal_sale_impl'. Proof-at-save, NOT past location.
-- Producer supplies its full pre-sale proof; INSERT guard validates proof/canonical effects
-- and derives audit. No backend capability/GUC claims exclusive function provenance.
-- Proof is privileged audit evidence, not unforgeable function provenance for a SQL owner.
-- Named group_financial_ornamental_sales_row_check: record_kind='individual',quantity=1,
-- finite clock,object admission_source. All FKs
-- immediate/validated/noncascade: period(farm,group,period)->native(farm,group,id), actor->
-- auth.users(id), purpose(farm,purpose)->cat_proposito_animal(farm,id), animal(farm,animal)->
-- animales(farm,id), source(sale,farm,group,animal,type,kind,quantity)->venta_animal
-- (id,granja_id,grupo_id,animal_id,tipo_animal_id,record_kind,quantity).
-- NEW source composite UNIQUE support key IS required/budgeted; no assumed existing key.
-- Reuse existing native triple and animal pair keys. Child FK-prefix indexes required except
-- source lookup already uniquely covered by sale_id PK. No redundant seven-column child index.
-- Source identity correction/deletion becomes RESTRICTED for bound rows, including farm
-- cascades; disclosed intentional identity protection. Unbound legacy writes stay unchanged.
-- FORCE RLS, zero policies; zero PUBLIC/anon/authenticated/service_role table/column/EXECUTE.
-- Writer: actual membership owner/editor+enabled flag, canonical actor unchanged. Actual
-- farm owner WITHOUT membership remains refused; no impersonation or membership repair.
-- Global population barrier -> farm advisory -> farm/Group/type/purpose -> native period ->
-- animal -> canonical affected Cycle rows; fresh authorization/source after waits/callbacks.
-- Active/unbaja animal must match physical Group/farm/type and actual ORN purpose ID/code.
-- No independent preassignment, automatic ambiguous-period choice, occupancy/tracking gate.
-- Sold date finite <=UTC today and >=finite acquisition; amount finite >0; weight NULL or
-- actual finite >0. No invented weight, multiplication by weight, or acquisition charge.
-- Explicit matching closed period and out-of-window dates ARE admitted, identified by READ.
-- Call canonical exactly once with ARRAY[actual animal], actual amount/date/weight/notes;
-- set grupo_id ONLY on newly returned sale, preserve ALL canonical baja/deactivation/Cycle
-- effects; verify exact storage after callbacks and append binding, or roll back EVERYTHING.
-- Binding triggers named nos_binding_before/nos_binding_after/nos_binding_truncate; these
-- names are proposed runtime objects, distinct from fixture-only nos_observe/fault triggers.
-- No input sale ID, adoption/backfill/import, generic capture, public gateway or UI parity.
-- WRITE exact3 context_version='group-financial-ornamental-sale.v1',sale_id,binding(full12).
-- READ exact18 context_version='group-financial-ornamental-result.v1',actor_id,granja_id,
-- period_id,source_kind='native_financial_period',kind='live_actual',purpose_code='ornamental',
-- production_basis='specimens',ledger_scope='observed_only',historical_costs_complete=false,
-- settled=false,window(EXACT2 starts_on,ends_on),binding_count,excluded_sale_ids,sales,metrics,
-- feed_context(full qualified common12),expense_context(full qualified common13).
-- sales ordered source fecha_venta,id; EXACT3 binding(full12),sale(full source),in_financial_window.
-- Include ALL bound rows, including excluded; excluded_sale_ids ordered date,id. Window
-- [native.starts_on,coalesce(production_closed_on+1,UTC tomorrow)); no egg-C unbounded rule.
-- metrics EXACT12 sold_units,revenue,feed_cost,direct_cost,acquisition_cost=0,total_cost,profit,
-- margin=profit,margin_percentage,unit_cost,realized_unit_price,break_even; unrounded numeric.
-- Revenue/units from DISTINCT bound canonical IDs IN window, never joins to current Group or
-- Cycle membership. Price/date corrections LIVE; validate all bound identities/source domains.
-- Reader accepts finite nonnegative corrected amount; producer admission remains positive.
-- Feed actual total_cost and expense ledger_total counted ONCE, unchanged qualified scopes,
-- even costs after production close as qualified expense reader permits. No completeness claim.
-- margin%=profit*100/positive revenue; unit_cost=cost/positive units; realized=positive
-- revenue/positive units; break_even=cost/positive realized; undefined denominators JSON null.
-- One statement MVCC read; no writes, locks, sequences or writer authorization in read path.
-- New refusals use existing four-field forward.v3 DETAIL; producer message 'Invalid Group
-- writer request', reader 'Invalid Group economics read'. Auth/flag42501 forbidden/granja_id;
-- required NULL22023 invalid_request/argument; absent/foreign period or animal42501 respective
-- ID; mismatched animal Group/type/purpose, inactive/baja22023 invalid_request/animal_id;
-- invalid amount/weight/date22023 invalid_request/total_amount|weight|sold_on/animalID.
-- Immutable binding23514; source identity FK23503 (actual named FK, not translated).
-- Canonical faults propagate; post-storage mismatch23514; all failures atomic. Sequential
-- evidence is NOT concurrency proof, settlement, immutable result or full Cycle replacement.
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() outsider,gen_random_uuid() farm_a,gen_random_uuid() farm_b,
  gen_random_uuid() type_a,gen_random_uuid() type_b,gen_random_uuid() ornamental,
  gen_random_uuid() ornamental_b,gen_random_uuid() posture,gen_random_uuid() native_group,
  gen_random_uuid() other_group,gen_random_uuid() foreign_group,gen_random_uuid() reason,
  gen_random_uuid() mixture,gen_random_uuid() food,gen_random_uuid() category,gen_random_uuid() component;
create temp table animals as select label,gen_random_uuid() id from unnest(array[
  'first','second','closed','outside','before_start','external','fault','inactive','baja',
  'wrong_group','wrong_type','wrong_purpose','foreign','empty_peer','main_peer']) label;
create temp table periods(label text primary key,id uuid not null);
create temp table assertions(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void language plpgsql set search_path='' as $$
begin
  if p_ok is distinct from true then raise exception '%',p_label; end if;
  insert into pg_temp.assertions values(p_label);
end; $$;
create function pg_temp.actor(p_actor uuid) returns void language plpgsql set search_path='' as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'role','authenticated')::text,true);
end; $$;
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture','native-ornamental','marker',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a,outsider]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Native ornamental A',owner_a from ids
union all select farm_b,owner_b,'Native ornamental B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Ornamental type',owner_a from ids
union all select type_b,farm_b,'Foreign type',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select ornamental,farm_a,'Ornamental','ornamental',owner_a from ids
union all select posture,farm_a,'Egg purpose','postura',owner_a from ids
union all select ornamental_b,farm_b,'Foreign ornamental','ornamental',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select g,farm_a,type_a,'Ornamental Group '||g::text,owner_a from ids
cross join lateral unnest(array[native_group,other_group]) g
union all select foreign_group,farm_b,type_b,'Foreign Group',owner_b from ids;
insert into public.cat_razon_baja(id,granja_id,nombre,genera_ingreso,activo,created_by)
select reason,farm_a,'Ornamental sale',true,true,owner_a from ids;
select pg_temp.actor(owner_a) from ids;
-- Deliberately no occupancy/tracking/financial membership is installed for these animals.
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,activo,created_by)
select a.id,case when label='foreign' then farm_b else farm_a end,
  case when label in ('foreign','wrong_type') then type_b else type_a end,
  case when label='foreign' then foreign_group when label='wrong_group' then other_group else native_group end,
  case when label='foreign' then ornamental_b when label='wrong_purpose' then posture else ornamental end,
  current_date-20,label<>'inactive',case when label='foreign' then owner_b else owner_a end
from ids cross join animals a;
create temp table pre_animals as select a.label,to_jsonb(x) value from animals a join public.animales x on x.id=a.id;
do $existing_setup$ declare f record; p jsonb; name text; begin
  select * into f from pg_temp.ids;
  foreach name in array array['main','choice','closed','empty'] loop
    p:=economics_v2.open_group_financial_period(f.farm_a,f.native_group,f.ornamental,current_date-10);
    if name='closed' then p:=economics_v2.close_group_financial_period(f.farm_a,(p->>'period_id')::uuid,
      (p->>'updated_at')::timestamptz,current_date-3); end if;
    insert into pg_temp.periods values(name,(p->>'period_id')::uuid);
  end loop;
  perform pg_temp.actor(f.owner_b);
  p:=economics_v2.open_group_financial_period(f.farm_b,f.foreign_group,f.ornamental_b,current_date-10);
  insert into pg_temp.periods values('foreign',(p->>'period_id')::uuid);
  perform pg_temp.actor(f.owner_a);
end; $existing_setup$;
create temp table legacy_cycle as select public.crear_ciclo_v2_con_fechas(farm_a,ornamental,current_date-20,NULL::date) id from ids;
select public.asignar_animal_ciclo_v2(farm_a,c.id,a.id,current_date-15)
from ids cross join legacy_cycle c cross join animals a where label in ('first','fault');
create temp table pre_members as select to_jsonb(m) value from economics_v2.cycle_animals m join legacy_cycle c on c.id=m.cycle_id;
-- Set up the inactive-with-baja candidate using the REAL canonical producer, not invented linkage.
create temp table existing_baja_sale as select public.registrar_venta_animal_v2(farm_a,array[a.id],current_date-2,3,NULL::numeric,NULL::text) id
from ids cross join animals a where label='baja';
set constraints all immediate;
-- Full per-object count+sorted SHA multiset. No serial row queries, giant raw-row JSON cache
-- or omitted auth/profile fingerprints. Sequences literal; auth.schema_migrations excluded
-- from BUSINESS observers only, never from the snapshot. Snapshot hashes are not printed.
-- Filter fixture temp catalog objects consistently, including dependencies of temp rowtypes.
create function pg_temp.temp_objects() returns table(class_id oid,object_id oid)
language sql stable set search_path='' as $$
  select 'pg_namespace'::regclass,n.oid from pg_namespace n where n.nspname ~ '^pg_(toast_)?temp_'
  union all select 'pg_class'::regclass,c.oid from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname ~ '^pg_(toast_)?temp_'
  union all select 'pg_proc'::regclass,p.oid from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname ~ '^pg_(toast_)?temp_'
  union all select 'pg_type'::regclass,t.oid from pg_type t join pg_namespace n on n.oid=t.typnamespace where n.nspname ~ '^pg_(toast_)?temp_'
  union all select 'pg_constraint'::regclass,c.oid from pg_constraint c join pg_namespace n on n.oid=c.connamespace where n.nspname ~ '^pg_(toast_)?temp_'
  union all select 'pg_rewrite'::regclass,r.oid from pg_rewrite r join pg_class c on c.oid=r.ev_class join pg_namespace n on n.oid=c.relnamespace where n.nspname ~ '^pg_(toast_)?temp_'
  union all select 'pg_attrdef'::regclass,d.oid from pg_attrdef d join pg_class c on c.oid=d.adrelid join pg_namespace n on n.oid=c.relnamespace where n.nspname ~ '^pg_(toast_)?temp_'
  union all select 'pg_trigger'::regclass,t.oid from pg_trigger t join pg_class c on c.oid=t.tgrelid join pg_namespace n on n.oid=c.relnamespace where n.nspname ~ '^pg_(toast_)?temp_';
$$;
create function pg_temp.state(a uuid default NULL,s uuid default NULL,b uuid default NULL) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; branches text[]:='{}'; predicate text; result jsonb;
  template text:=$q$select %L::text key,(with hashes as materialized (
    select encode(sha256(convert_to(to_jsonb(r)::text,'UTF8')),'hex') h from %I.%I r%s)
    select jsonb_build_object('row_count',count(*),'sha256',encode(sha256(convert_to(
      coalesce(string_agg(h,'' order by h collate "C"),''),'UTF8')),'hex')) from hashes) value$q$;
begin
  for t in select n.nspname,c.relname,c.relkind from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in ('r','p','S') and n.nspname in ('public','economics_v2','group_feed_integrity','auth') loop
    predicate:=case when t.nspname='public' and t.relname='animales' then ' where r.id is distinct from $1'
      when t.nspname='public' and t.relname='venta_animal' then ' where r.id is distinct from $2'
      when t.nspname='public' and t.relname='bajas_animales' then ' where r.id is distinct from $3'
      when t.nspname='economics_v2' and t.relname='cycle_animals' then ' where r.animal_id is distinct from $1'
      when t.nspname='economics_v2' and t.relname='group_financial_ornamental_sales' then ' where r.sale_id is distinct from $2' else '' end;
    if t.relkind='S' then branches:=array_append(branches,format(
      'select %L::text key,jsonb_build_object(''last_value'',last_value,''is_called'',is_called) value from %I.%I',t.nspname||'.'||t.relname,t.nspname,t.relname));
    else branches:=array_append(branches,format(template,t.nspname||'.'||t.relname,t.nspname,t.relname,predicate)); end if;
  end loop;
  for t in select c.relname from pg_class c where c.relnamespace='pg_catalog'::regnamespace and c.relname=any(array[
    'pg_namespace','pg_class','pg_proc','pg_attribute','pg_constraint','pg_index','pg_trigger','pg_rewrite','pg_policy',
    'pg_description','pg_default_acl','pg_auth_members','pg_roles','pg_type','pg_depend','pg_shdepend','pg_attrdef',
    'pg_enum','pg_language','pg_extension']) loop
    predicate:=case t.relname when 'pg_namespace' then ' where r.nspname !~ ''^pg_(toast_)?temp_'''
      when 'pg_class' then ' where r.relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'
      when 'pg_proc' then ' where r.pronamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'
      when 'pg_attribute' then ' where r.attrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'
      when 'pg_depend' then ' where not exists(select 1 from pg_temp.temp_objects() t where (t.class_id=r.classid and t.object_id=r.objid) or (t.class_id=r.refclassid and t.object_id=r.refobjid))'
      when 'pg_shdepend' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=r.classid and t.object_id=r.objid)'
      when 'pg_description' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=r.classoid and t.object_id=r.objoid)'
      when 'pg_index' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=''pg_class''::regclass and t.object_id=r.indexrelid)'
      when 'pg_constraint' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=''pg_constraint''::regclass and t.object_id=r.oid)'
      when 'pg_trigger' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=''pg_trigger''::regclass and t.object_id=r.oid)'
      when 'pg_rewrite' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=''pg_rewrite''::regclass and t.object_id=r.oid)'
      when 'pg_type' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=''pg_type''::regclass and t.object_id=r.oid)'
      when 'pg_attrdef' then ' where not exists(select 1 from pg_temp.temp_objects() t where t.class_id=''pg_attrdef''::regclass and t.object_id=r.oid)'
      else '' end;
    branches:=array_append(branches,format(template,'catalog.'||t.relname,'pg_catalog',t.relname,predicate));
  end loop;
  execute 'select jsonb_object_agg(key,value) from ('||array_to_string(branches,' union all ')||') objects' into result using a,s,b;
  return result;
end; $$;
select pg_temp.ok(current_user='postgres','human private postgres fixture; real JWT owner membership retained');
create temp table first_before as select pg_temp.state(a.id) value from animals a where label='first';
create temp table first_clock as select clock_timestamp() started;
-- FIRST NEW CALL: valid complete existing dependencies, exact named typed arguments.
-- EXPECTED FIRST HUMAN RED42883 IS UNCAUGHT. No new-store read/signature preflight before it.
create temp table first_sale as select economics_v2.record_group_financial_ornamental_sale(
  p_granja_id=>f.farm_a::uuid,p_period_id=>p.id::uuid,p_animal_id=>a.id::uuid,
  p_sold_on=>(current_date-1)::date,p_total_amount=>25.125::numeric,p_weight=>NULL::numeric,
  p_notes=>'  First ornamental sale  '::text) value
from ids f cross join periods p cross join animals a where p.label='main' and a.label='first';
-- EVERYTHING referencing new objects or their catalogs follows the valid missing call.
create temp table accepted(label text primary key,sale_id uuid not null,animal_id uuid not null,period_id uuid not null);
create function pg_temp.sale_sql(f uuid,p uuid,a uuid,d date default current_date,v numeric default 1,
  w numeric default NULL,n text default NULL) returns text language sql set search_path='' as $$
  select format('select economics_v2.record_group_financial_ornamental_sale(p_granja_id=>%L::uuid,p_period_id=>%L::uuid,p_animal_id=>%L::uuid,p_sold_on=>%L::date,p_total_amount=>%L::numeric,p_weight=>%L::numeric,p_notes=>%L::text)',f,p,a,d,v,w,n);
$$;
create function pg_temp.read_sql(f uuid,p uuid) returns text language sql set search_path='' as $$
  select format('select economics_v2.read_group_financial_ornamental_result(p_granja_id=>%L::uuid,p_period_id=>%L::uuid)',f,p);
$$;
create function pg_temp.checked(q text,wanted text default NULL,reading boolean default false,
  client text default NULL,code text default NULL,field text default NULL,entity uuid default NULL,
  fk text default NULL) returns jsonb language plpgsql set search_path='' as $$
declare before_state jsonb:=pg_temp.state(); result jsonb; actual text; detail_text text; constraint_text text;
  message_text_value text; caller text:=current_user; tz text:=current_setting('TimeZone');
  claims text:=current_setting('request.jwt.claims',true); sub text:=current_setting('request.jwt.claim.sub',true);
begin
  perform set_config('nos.readonly',case when reading then 'on' else 'off' end,true);
  begin
    if client is not null then execute format('set local role %I',client); end if;
    execute q into result;
  exception when others then get stacked diagnostics actual=returned_sqlstate,detail_text=pg_exception_detail,
    constraint_text=constraint_name,message_text_value=message_text; end;
  reset role;
  perform set_config('nos.readonly','off',true);
  if actual is distinct from wanted then raise exception using message='Unexpected SQLSTATE (SQL redacted)',
    detail=jsonb_build_object('expected',wanted,'actual',actual,'constraint',constraint_text)::text; end if;
  if code is not null then perform pg_temp.ok(detail_text::jsonb=jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',code,'field',field,'entity_id',entity)
    and message_text_value=case when reading then 'Invalid Group economics read' else 'Invalid Group writer request' end,'exact refusal envelope'); end if;
  if fk is not null then perform pg_temp.ok(constraint_text=fk,'actual source composite FK refusal'); end if;
  perform pg_temp.ok(before_state=pg_temp.state(),'all full rows/auth/profiles/catalogs/sequences unchanged');
  perform pg_temp.ok(current_user=caller and current_setting('TimeZone')=tz
    and current_setting('request.jwt.claims',true) is not distinct from claims
    and current_setting('request.jwt.claim.sub',true) is not distinct from sub,'caller role/timezone/actual claims unchanged');
  return result;
end; $$;
create function pg_temp.accept(label_value text,p uuid,d date,v numeric,w numeric,n text,
  result jsonb,started timestamptz,before_state jsonb) returns void
language plpgsql set search_path='' set timezone='UTC' as $$
declare f record; a uuid; s public.venta_animal; b public.bajas_animales; binding jsonb; old_animal jsonb; old_member jsonb;
begin
  select * into f from pg_temp.ids; select id into strict a from pg_temp.animals where label=label_value;
  select value into strict old_animal from pg_temp.pre_animals where label=label_value;
  select * into strict s from public.venta_animal where id=(result->>'sale_id')::uuid;
  select * into strict b from public.bajas_animales where id=s.baja_id;
  select to_jsonb(x) into strict binding from economics_v2.group_financial_ornamental_sales x where sale_id=s.id;
  perform pg_temp.ok(result=jsonb_build_object('context_version','group-financial-ornamental-sale.v1','sale_id',s.id,'binding',binding),
    'exact writer3 and full stored binding');
  perform pg_temp.ok(binding=jsonb_build_object('sale_id',s.id,'granja_id',f.farm_a,'group_id',f.native_group,
    'period_id',p,'animal_id',a,'type_id',f.type_a,'purpose_id',f.ornamental,'record_kind','individual','quantity',1,
    'created_by',auth.uid(),'created_at',binding->'created_at','admission_source',jsonb_build_object('animal',old_animal,
    'period',(select to_jsonb(x) from economics_v2.group_financial_periods x where id=p),
    'canonical_producer','economics_v2.record_animal_sale_impl')) and isfinite((binding->>'created_at')::timestamptz)
    and (binding->>'created_at')::timestamptz between started and clock_timestamp(),'exact scope/physical proof/real actor/bounded audit');
  perform pg_temp.ok(row(s.granja_id,s.grupo_id,s.tipo_animal_id,s.animal_id,s.fecha_venta,s.precio,s.peso,s.created_by,s.record_kind,s.quantity,s.total_amount)
    is not distinct from row(f.farm_a,f.native_group,f.type_a,a,d,NULL::numeric,w,auth.uid(),'individual'::text,1,v)
    and s.created_at between transaction_timestamp() and clock_timestamp(),'canonical actual amount, NULL price, actual optional weight, new Group only');
  perform pg_temp.ok(row(b.granja_id,b.tipo_animal_id,b.fecha_baja,b.cantidad_animales,b.importe_total,b.notas,b.created_by)
    is not distinct from row(f.farm_a,f.type_a,d,1,v,nullif(btrim(n),''),auth.uid())
    and exists(select 1 from public.cat_razon_baja r where r.id=b.razon_baja_id and r.activo and r.genera_ingreso
      and (r.granja_id is null or r.granja_id=f.farm_a)),'real canonical baja fields and eligible reason');
  perform pg_temp.ok((select to_jsonb(x) from public.animales x where id=a)=old_animal||jsonb_build_object('activo',false,'baja_id',b.id),
    'only canonical deactivation and baja link change animal');
  for old_member in select value from pg_temp.pre_members where (value->>'animal_id')::uuid=a loop
    perform pg_temp.ok((select to_jsonb(x) from economics_v2.cycle_animals x
      where cycle_id=(old_member->>'cycle_id')::uuid and animal_id=a)=old_member||jsonb_build_object('left_on',d,'sold_by_sale_id',s.id),
      'canonical existing Cycle member preserves all other original fields');
  end loop;
  perform pg_temp.ok((select count(*) from economics_v2.cycle_animals where animal_id=a)=
    (select count(*) from pg_temp.pre_members where (value->>'animal_id')::uuid=a),'no new or removed financial memberships');
  perform pg_temp.ok(before_state=pg_temp.state(a,s.id,b.id),'exact allowed sale/baja/animal/Cycle/binding delta; every other object unchanged');
  insert into pg_temp.accepted values(label_value,s.id,a,p);
end; $$;
select pg_temp.accept('first',p.id,current_date-1,25.125,NULL,'  First ornamental sale  ',r.value,c.started,b.value)
from periods p cross join first_sale r cross join first_clock c cross join first_before b where p.label='main';
create function pg_temp.sell(label_value text,period_label text,d date,v numeric,w numeric default NULL) returns void
language plpgsql set search_path='' as $$
declare a uuid; p uuid; f uuid; before_state jsonb; result jsonb; started timestamptz:=clock_timestamp();
begin
  select id into strict a from pg_temp.animals where label=label_value;
  select id into strict p from pg_temp.periods where label=period_label; select farm_a into f from pg_temp.ids;
  before_state:=pg_temp.state(a);
  execute pg_temp.sale_sql(f,p,a,d,v,w,NULL) into result;
  perform pg_temp.accept(label_value,p,d,v,w,NULL,result,started,before_state);
end; $$;
-- Read observer targets actual business tables only, NEVER managed auth/schema_migrations.
create function pg_temp.observe() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('nos.readonly',true)='on' then raise exception using errcode='ZD001',message='Unexpected reader DML'; end if;
  return NULL;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in ('r','p') and n.nspname in ('public','economics_v2','group_feed_integrity') loop
    execute format('create trigger nos_observe after insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe()',t.nspname,t.relname);
  end loop;
end; $observers$;
create function pg_temp.result(period_label text,units numeric,revenue numeric,feed numeric,cost numeric) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare f uuid; p economics_v2.group_financial_periods; result jsonb; fc jsonb; ec jsonb; sales jsonb; excluded jsonb; expected jsonb;
  last_day date; realized numeric:=case when units>0 and revenue>0 then revenue/units else NULL end;
begin
  select farm_a into f from pg_temp.ids;
  select x.* into strict p from economics_v2.group_financial_periods x join pg_temp.periods y on y.id=x.id where y.label=period_label;
  last_day:=coalesce(p.production_closed_on+1,(current_timestamp at time zone 'UTC')::date+1);
  fc:=pg_temp.checked(format('select economics_v2.read_group_financial_period_feed_source(%L::uuid,''native_financial_period'',%L::uuid)',f,p.id),reading=>true);
  ec:=pg_temp.checked(format('select economics_v2.read_group_financial_expenses(%L::uuid,''native_financial_period'',%L::uuid)',f,p.id),reading=>true);
  select coalesce(jsonb_agg(jsonb_build_object('binding',to_jsonb(b),'sale',to_jsonb(s),
    'in_financial_window',s.fecha_venta>=p.starts_on and s.fecha_venta<last_day) order by s.fecha_venta,s.id),'[]'),
    coalesce(jsonb_agg(to_jsonb(s.id) order by s.fecha_venta,s.id) filter(where s.fecha_venta<p.starts_on or s.fecha_venta>=last_day),'[]')
    into sales,excluded from economics_v2.group_financial_ornamental_sales b join public.venta_animal s on s.id=b.sale_id where b.period_id=p.id;
  expected:=jsonb_build_object('context_version','group-financial-ornamental-result.v1','actor_id',auth.uid(),'granja_id',f,'period_id',p.id,
    'source_kind','native_financial_period','kind','live_actual','purpose_code','ornamental','production_basis','specimens',
    'ledger_scope','observed_only','historical_costs_complete',false,'settled',false,'window',jsonb_build_object('starts_on',p.starts_on,'ends_on',last_day),
    'binding_count',jsonb_array_length(sales),'excluded_sale_ids',excluded,'sales',sales,'feed_context',fc,'expense_context',ec,
    'metrics',jsonb_build_object('sold_units',units,'revenue',revenue,'feed_cost',feed,'direct_cost',cost,'acquisition_cost',0,
      'total_cost',feed+cost,'profit',revenue-feed-cost,'margin',revenue-feed-cost,
      'margin_percentage',case when revenue>0 then (revenue-feed-cost)*100/revenue else NULL end,
      'unit_cost',case when units>0 then (feed+cost)/units else NULL end,'realized_unit_price',realized,
      'break_even',case when realized>0 then (feed+cost)/realized else NULL end));
  result:=pg_temp.checked(pg_temp.read_sql(f,p.id),reading=>true);
  perform pg_temp.ok(result=expected,'exact live result18/full provenance/independent literal metrics12 and undefined denominators');
  perform pg_temp.ok((fc->>'total_cost')::numeric=feed and (ec->>'ledger_total')::numeric=cost,'actual qualified costs composed once, no Cycle addition');
  return result;
end; $$;
select pg_temp.result('main',1,25.125,0,0);
select pg_temp.result('empty',0,0,0,0);
do $distinct_sales$ declare b jsonb:=pg_temp.state(); begin
  begin
    perform pg_temp.sell('main_peer','main',current_date-1,7);
    perform pg_temp.result('main',2,32.125,0,0);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(b=pg_temp.state(),'multiple distinct sales summed once; rollback restores live source');
end; $distinct_sales$;
select pg_temp.actor(editor_a) from ids;
select pg_temp.sell('second','choice',current_date-2,10.005,1.250);
select pg_temp.actor(owner_a) from ids;
select pg_temp.sell('closed','closed',current_date-3,8);
select pg_temp.sell('outside','closed',current_date-2,90);
select pg_temp.sell('before_start','closed',current_date-11,80);
select pg_temp.result('closed',1,8,0,0);
select pg_temp.result('choice',1,10.005,0,0);
select pg_temp.result('main',1,25.125,0,0);
-- New real costs use only the installed qualified producers, no artificial reader substitutes.
insert into public.cat_comida(id,granja_id,nombre,created_by) select category,farm_a,'Ornamental feed',owner_a from ids;
insert into public.comida(id,granja_id,cat_comida_id,cantidad,precio) select food,farm_a,category,123,4.125 from ids;
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
select mixture,farm_a,native_group,current_date-8,current_date-7,owner_a from ids;
insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad) select component,farm_a,mixture,food,2.5 from ids;
select economics_v2.link_group_financial_period_feed(farm_a,p.id,mixture,current_date-8,current_date-7)
from ids cross join periods p where p.label='main';
select economics_v2.create_group_financial_expense(farm_a,p.id,current_date,2.005,'Actual cost',NULL)
from ids cross join periods p where p.label in ('main','closed');
select pg_temp.result('main',1,25.125,4.125,2.005);
select pg_temp.result('closed',1,8,0,2.005);
-- Unbound general canonical sale is real, remains unbound, and contributes to no new result.
create temp table external_sale as select public.registrar_venta_animal_v2(farm_a,array[a.id],current_date,999,NULL::numeric,NULL::text) id
from ids cross join animals a where label='external';
select pg_temp.ok(not exists(select 1 from economics_v2.group_financial_ornamental_sales b join external_sale e on e.id=b.sale_id),
  'other canonical producer is not silently captured');
select pg_temp.result('main',1,25.125,4.125,2.005);
do $live_sources$ declare f record; s uuid; b jsonb; begin
  select * into f from pg_temp.ids; select sale_id into s from pg_temp.accepted where label='first';
  update public.venta_animal set total_amount=30.005,precio=99999 where id=s;
  perform pg_temp.result('main',1,30.005,4.125,2.005);
  update public.comida set precio=5.005 where id=f.food;
  perform pg_temp.result('main',1,30.005,5.005,2.005);
  update public.venta_animal set fecha_venta=current_date-11 where id=s;
  perform pg_temp.result('main',0,0,5.005,2.005);
  update public.venta_animal set fecha_venta=current_date-10,total_amount=0 where id=s;
  perform pg_temp.result('main',1,0,5.005,2.005);
  update public.venta_animal set total_amount=30.005 where id=s;
  -- Current physical location changes after sale do not rewrite the admission proof or revenue.
  select to_jsonb(x) into b from economics_v2.group_financial_ornamental_sales x where sale_id=s;
  update public.animales set grupo_id=f.other_group where id=(select animal_id from pg_temp.accepted where label='first');
  perform pg_temp.result('main',1,30.005,5.005,2.005);
  perform pg_temp.ok(b=(select to_jsonb(x) from economics_v2.group_financial_ornamental_sales x where sale_id=s),'admission proof not current Group inference');
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.result('main',1,30.005,5.005,2.005);
  perform pg_temp.ok(current_setting('TimeZone')='Pacific/Auckland','caller Auckland preserved by UTC financial reader');
  perform pg_temp.sell('empty_peer','empty',(current_timestamp at time zone 'UTC')::date,1);
  perform set_config('TimeZone','UTC',true);
end; $live_sources$;
do $corrupt_source_reads$ declare s uuid; f uuid; p uuid; b jsonb:=pg_temp.state(); begin
  select sale_id into s from pg_temp.accepted where label='first'; select farm_a into f from pg_temp.ids;
  select id into p from pg_temp.periods where label='main';
  begin
    update public.venta_animal set total_amount='NaN'::numeric where id=s;
    perform pg_temp.checked(pg_temp.read_sql(f,p),'23514',reading=>true);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  begin
    update public.venta_animal set fecha_venta='infinity'::date where id=s;
    perform pg_temp.checked(pg_temp.read_sql(f,p),'23514',reading=>true);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(b=pg_temp.state(),'invalid LIVE source refuses without filtering away corrupt bound sales');
end; $corrupt_source_reads$;
do $refusals$ declare f record; p uuid; a uuid; q record; v numeric; d date; actor uuid; begin
  select * into f from pg_temp.ids; select id into p from pg_temp.periods where label='main'; select id into a from pg_temp.animals where label='fault';
  foreach actor in array array[NULL::uuid,f.viewer_a,f.outsider,f.owner_b] loop
    perform pg_temp.actor(actor);
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a),'42501',code=>'forbidden',field=>'granja_id',entity=>f.farm_a);
  end loop;
  perform pg_temp.actor(f.owner_a);
  foreach v in array array[NULL::numeric,0,-1,'NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric] loop
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a,current_date,v),'22023',code=>'invalid_request',field=>'total_amount',entity=>a);
  end loop;
  foreach v in array array[0::numeric,-1,'NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric] loop
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a,current_date,1,v),'22023',code=>'invalid_request',field=>'weight',entity=>a);
  end loop;
  foreach d in array array[NULL::date,current_date+1,current_date-21,'infinity'::date,'-infinity'::date] loop
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a,d),'22023',code=>'invalid_request',field=>'sold_on',entity=>a);
  end loop;
  for q in select * from pg_temp.animals where label in ('inactive','baja','wrong_group','wrong_type','wrong_purpose','foreign','first') loop
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,q.id),case when q.label='foreign' then '42501' else '22023' end,
      code=>case when q.label='foreign' then 'forbidden' else 'invalid_request' end,field=>'animal_id',entity=>q.id);
  end loop;
  perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,NULL),'22023',code=>'invalid_request',field=>'animal_id');
  perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,gen_random_uuid()),'42501');
  perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,NULL,a),'22023',code=>'invalid_request',field=>'period_id');
  perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,gen_random_uuid(),a),'42501');
  perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,(select id from pg_temp.periods where label='foreign'),a),'42501');
  perform pg_temp.checked(pg_temp.sale_sql(NULL,p,a),'22023');
  perform pg_temp.checked(pg_temp.sale_sql(f.farm_b,p,a),'42501');
  -- Mutations belong to outer savepoint, so checked() compares the real modified source.
  begin
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.owner_a;
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a),'42501');
    perform pg_temp.result('main',1,30.005,5.005,2.005);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  begin
    update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a;
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a),'42501');
    perform pg_temp.checked(pg_temp.read_sql(f.farm_a,p),'42501',reading=>true);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  begin
    update public.animales set fecha_adquisicion='infinity'::date where id=a;
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a),'22023',code=>'invalid_request',field=>'sold_on',entity=>a);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  begin
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.editor_a;
    perform pg_temp.actor(f.editor_a);
    perform pg_temp.checked(pg_temp.sale_sql(f.farm_a,p,a),'42501');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.actor(f.viewer_a); perform pg_temp.result('main',1,30.005,5.005,2.005);
  perform pg_temp.actor(f.outsider); perform pg_temp.checked(pg_temp.read_sql(f.farm_a,p),'42501',reading=>true);
  perform pg_temp.actor(f.owner_a); perform pg_temp.checked(pg_temp.read_sql(f.farm_a,NULL),'22023',reading=>true);
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,(select id from pg_temp.periods where label='foreign')),'42501',reading=>true);
end; $refusals$;
-- Fixture-only failpoints AFTER first RED. Exact real dependency and fixture animal scope;
-- no production callback/capture privilege API, disabled constraint, definer or runtime GUC.
create function pg_temp.canonical_fault() returns trigger language plpgsql set search_path='' as $$
begin
  if new.animal_id=(select id from pg_temp.animals where label='fault') then
    raise exception using errcode='ZC001',message='Fixture canonical Cycle update failure';
  end if;
  return new;
end; $$;
create function pg_temp.storage_fault() returns trigger language plpgsql set search_path='' as $$
begin
  if new.animal_id=(select id from pg_temp.animals where label='fault') then
    update public.venta_animal set total_amount=total_amount+1 where id=new.sale_id;
  end if;
  return new;
end; $$;
do $atomic_faults$ declare f uuid; p uuid; a uuid; b jsonb; begin
  select farm_a into f from pg_temp.ids; select id into p from pg_temp.periods where label='main'; select id into a from pg_temp.animals where label='fault';
  b:=pg_temp.state();
  begin
    create trigger nos_canonical_fault before update on economics_v2.cycle_animals for each row execute function pg_temp.canonical_fault();
    perform pg_temp.checked(pg_temp.sale_sql(f,p,a),'ZC001');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(b=pg_temp.state(),'canonical failure removes sale/baja/deactivation/Cycle changes and transient trigger');
  begin
    create trigger zzzzzz_nos_storage_fault after insert on economics_v2.group_financial_ornamental_sales for each row execute function pg_temp.storage_fault();
    perform pg_temp.checked(pg_temp.sale_sql(f,p,a),'23514');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(b=pg_temp.state(),'post-storage mismatch rolls back entire canonical work/binding and transient trigger');
end; $atomic_faults$;
do $immutability$ declare s uuid; f record; q text; begin
  select * into f from pg_temp.ids; select sale_id into s from pg_temp.accepted where label='first';
  perform pg_temp.checked(format('update economics_v2.group_financial_ornamental_sales set quantity=quantity where sale_id=%L',s),'23514');
  perform pg_temp.checked(format('delete from economics_v2.group_financial_ornamental_sales where sale_id=%L',s),'23514');
  perform pg_temp.checked('truncate economics_v2.group_financial_ornamental_sales','23514');
  perform pg_temp.checked(format('delete from public.venta_animal where id=%L',s),'23503',fk=>'group_financial_ornamental_sales_source_fk');
  foreach q in array array[
    format('update public.venta_animal set grupo_id=%L where id=%L',f.other_group,s),
    format('update public.venta_animal set animal_id=%L where id=%L',(select id from pg_temp.animals where label='fault'),s),
    format('update public.venta_animal set quantity=2 where id=%L',s),
    format('update public.venta_animal set granja_id=%L where id=%L',f.farm_b,s),
    format('update public.venta_animal set tipo_animal_id=%L where id=%L',f.type_b,s),
    format('update public.venta_animal set record_kind=''legacy_batch'',animal_id=NULL where id=%L',s)] loop
    perform pg_temp.checked(q,'23503',fk=>'group_financial_ornamental_sales_source_fk');
  end loop;
  -- Real unbound source keeps its old permissive individual branch: no hidden global tightening.
  begin
    update public.venta_animal set quantity=2,total_amount=0,peso=NULL where id=(select id from pg_temp.external_sale);
    delete from public.venta_animal where id=(select id from pg_temp.external_sale);
    perform pg_temp.result('main',1,30.005,5.005,2.005);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
end; $immutability$;
do $catalog_contract$ declare target regclass:='economics_v2.group_financial_ornamental_sales'::regclass;
  q record; r record; role_name text; expression text; valid boolean; f uuid; p uuid; a uuid;
begin
  select farm_a into f from pg_temp.ids; select id into p from pg_temp.periods where label='main'; select id into a from pg_temp.animals where label='fault';
  perform pg_temp.ok((select relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity from pg_class where oid=target)
    and not exists(select 1 from pg_policy where polrelid=target),'postgres FORCE RLS with zero policies');
  perform pg_temp.ok((select array_agg(attname::text order by attnum) from pg_attribute where attrelid=target and attnum>0 and not attisdropped)=
    array['sale_id','granja_id','group_id','period_id','animal_id','type_id','purpose_id','record_kind','quantity','created_by','created_at','admission_source'],
    'exact ordered binding12, no membership or mutable financial assignment');
  perform pg_temp.ok(not exists(select 1 from pg_attribute where attrelid=target and attnum>0 and not attisdropped and
    (not attnotnull or atthasdef or attidentity<>'' or attgenerated<>'' or atttypmod<>-1 or atttypid<>
      case attname when 'record_kind' then 'text'::regtype when 'quantity' then 'integer'::regtype when 'created_at' then 'timestamptz'::regtype
      when 'admission_source' then 'jsonb'::regtype else 'uuid'::regtype end)),'exact types/NOT NULL/no invented defaults');
  for q in select * from (values
    ('group_financial_ornamental_sales_source_fk','public.venta_animal',array['sale_id','granja_id','group_id','animal_id','type_id','record_kind','quantity'],array['id','granja_id','grupo_id','animal_id','tipo_animal_id','record_kind','quantity']),
    ('group_financial_ornamental_sales_period_fk','economics_v2.group_financial_periods',array['granja_id','group_id','period_id'],array['granja_id','group_id','id']),
    ('group_financial_ornamental_sales_actor_fk','auth.users',array['created_by'],array['id']),
    ('group_financial_ornamental_sales_purpose_fk','public.cat_proposito_animal',array['granja_id','purpose_id'],array['granja_id','id']),
    ('group_financial_ornamental_sales_animal_fk','public.animales',array['granja_id','animal_id'],array['granja_id','id'])) x(name,parent,child_cols,parent_cols) loop
    select * into strict r from pg_constraint where conrelid=target and conname=q.name;
    perform pg_temp.ok(r.contype='f' and r.confrelid=q.parent::regclass and r.convalidated and not r.condeferrable
      and r.confdeltype in ('a','r') and r.confupdtype in ('a','r')
      and (select array_agg(x.attname::text order by k.n) from unnest(r.conkey) with ordinality k(num,n) join pg_attribute x on x.attrelid=target and x.attnum=k.num)=q.child_cols
      and (select array_agg(x.attname::text order by k.n) from unnest(r.confkey) with ordinality k(num,n) join pg_attribute x on x.attrelid=r.confrelid and x.attnum=k.num)=q.parent_cols,
      'exact validated immediate noncascade FK, source identity cannot drift');
    perform pg_temp.ok(exists(select 1 from pg_index i where i.indexrelid=r.conindid and i.indrelid=r.confrelid
      and i.indisunique and i.indisvalid and i.indisready and i.indimmediate and i.indpred is null and i.indexprs is null),
      'actual parent unique support index exists, including newly required source composite');
    perform pg_temp.ok(q.name='group_financial_ornamental_sales_source_fk' or exists(select 1 from pg_index i where i.indrelid=target and i.indisvalid and i.indisready and i.indpred is null and i.indexprs is null
      and (select array_agg(x.attname::text order by k.n) from unnest(i.indkey) with ordinality k(num,n) join pg_attribute x on x.attrelid=target and x.attnum=k.num
        where k.n<=cardinality(q.child_cols))=q.child_cols),'binding FK prefix indexes, source uniquely covered by verified sale PK');
  end loop;
  perform pg_temp.ok(not exists(select 1 from pg_constraint where conrelid=target and (not convalidated or condeferrable or connoinherit and contype='c')),
    'validated immediate constraints; noinherit examined ONLY for CHECKs');
  for q in select * from (values('p',array['sale_id']),('u',array['animal_id'])) x(kind,cols) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint c where conrelid=target and contype::text=q.kind
      and (select array_agg(x.attname::text order by k.n) from unnest(c.conkey) with ordinality k(num,n) join pg_attribute x on x.attrelid=target and x.attnum=k.num)=q.cols),
      'distinct bound sale and unique animal cardinality');
  end loop;
  select pg_get_expr(conbin,conrelid) into strict expression from pg_constraint where conrelid=target
    and conname='group_financial_ornamental_sales_row_check' and contype='c';
  for q in select * from (values
    ('individual',1,'2020-01-01T00:00:00Z','{}',true),('individual',2,'2020-01-01T00:00:00Z','{}',false),
    ('legacy_batch',1,'2020-01-01T00:00:00Z','{}',false),('individual',1,'infinity','{}',false),
    ('individual',1,'-infinity','{}',false),('individual',1,'2020-01-01T00:00:00Z','[]',false)) x(kind,quantity,clock,proof,accepted) loop
    execute format('select (%s) from (select $1::text record_kind,$2::integer quantity,$3::timestamptz created_at,$4::jsonb admission_source) x',expression)
      into valid using q.kind,q.quantity,q.clock,q.proof;
    perform pg_temp.ok(valid is not distinct from q.accepted,'actual domain CHECK finite/type/cardinality truth table');
  end loop;
  for q in select * from (values
    ('record_group_financial_ornamental_sale(uuid,uuid,uuid,date,numeric,numeric,text)','v',array['p_granja_id','p_period_id','p_animal_id','p_sold_on','p_total_amount','p_weight','p_notes'],'jsonb'),
    ('read_group_financial_ornamental_result(uuid,uuid)','s',array['p_granja_id','p_period_id'],'jsonb'),
    ('guard_group_financial_ornamental_sale()','v',NULL::text[],'trigger')) x(signature,volatility,args,result_type) loop
    select * into strict r from pg_proc where oid=('economics_v2.'||q.signature)::regprocedure;
    perform pg_temp.ok(r.proowner='postgres'::regrole and not r.prosecdef and r.provolatile::text=q.volatility
      and r.prorettype=q.result_type::regtype and r.proargnames is not distinct from q.args and r.pronargdefaults=0
      and not r.proisstrict and not r.proretset and not r.proleakproof and r.proargmodes is null and r.prokind='f'
      and r.proconfig @> array['search_path=""','TimeZone=UTC'] and cardinality(r.proconfig)=2
      and (select count(*)=1 from pg_proc where pronamespace=r.pronamespace and proname=r.proname)
      and not exists(select 1 from aclexplode(coalesce(r.proacl,acldefault('f',r.proowner))) x where grantee=0),'exact private invoker signature/config/owner/no overload');
    perform pg_temp.ok(lower(r.prosrc) !~ '\m(pg_trigger_depth|current_user|session_user|pg_context)\M'
      and position('nos.' in lower(r.prosrc))=0,'no fixture GUC/depth/call-stack/SQL-role authorization bypass');
    foreach role_name in array array['anon','authenticated','service_role'] loop
      perform pg_temp.ok(not has_function_privilege(role_name,r.oid,'EXECUTE'),'no effective client EXECUTE');
    end loop;
    if q.volatility='s' then
      perform pg_temp.ok(lower(r.prosrc) !~ '\m(insert|update|delete|truncate|nextval|setval|pg_advisory_xact_lock|assert_group_writer_actor)\M'
        and lower(r.prosrc) !~ '\mfor\s+(share|update)\M','reader has no direct writer/lock path; not a transitive proof');
      perform pg_temp.ok((select count(*)=1 from regexp_matches(lower(r.prosrc),'economics_v2\.read_group_financial_period_feed_source\s*\(','g'))
        and (select count(*)=1 from regexp_matches(lower(r.prosrc),'economics_v2\.read_group_financial_expenses\s*\(','g')),'one call site per qualified cost source');
    end if;
  end loop;
  for q in select * from (values('nos_binding_before',31),('nos_binding_after',29),('nos_binding_truncate',34)) x(name,kind) loop
    perform pg_temp.ok(exists(select 1 from pg_trigger where tgrelid=target and tgname=q.name and tgtype=q.kind and tgenabled='O' and not tgisinternal
      and tgfoid='economics_v2.guard_group_financial_ornamental_sale()'::regprocedure and tgqual is null and tgattr::text='' and not tgdeferrable),
      'enabled binding BEFORE/AFTER IUD and TRUNCATE guards');
  end loop;
  perform pg_temp.ok(not exists(select 1 from pg_class c cross join lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) x where c.oid=target and x.grantee=0)
    and not exists(select 1 from pg_attribute where attrelid=target and attacl is not null),'no PUBLIC table or column grants');
  foreach role_name in array array['anon','authenticated','service_role'] loop
    perform pg_temp.ok(not has_table_privilege(role_name,target,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not has_any_column_privilege(role_name,target,'SELECT,INSERT,UPDATE,REFERENCES'),'no effective client table/column privileges');
    perform pg_temp.checked(pg_temp.sale_sql(f,p,a),'42501',client=>role_name);
    perform pg_temp.checked(pg_temp.read_sql(f,p),'42501',reading=>true,client=>role_name);
    perform pg_temp.checked('select to_jsonb(x) from economics_v2.group_financial_ornamental_sales x','42501',client=>role_name);
    perform pg_temp.checked('insert into economics_v2.group_financial_ornamental_sales default values','42501',client=>role_name);
    perform pg_temp.checked('update economics_v2.group_financial_ornamental_sales set quantity=quantity','42501',client=>role_name);
    perform pg_temp.checked('delete from economics_v2.group_financial_ornamental_sales','42501',client=>role_name);
    perform pg_temp.checked('truncate economics_v2.group_financial_ornamental_sales','42501',client=>role_name);
  end loop;
end; $catalog_contract$;
set constraints all immediate;
select jsonb_build_object('result','fixture_reached_end','marker',f.marker,'ids',to_jsonb(f),
  'animals',(select jsonb_agg(to_jsonb(a) order by label) from animals a),
  'periods',(select jsonb_agg(to_jsonb(p) order by label) from periods p),
  'accepted',(select jsonb_agg(to_jsonb(a) order by label) from accepted a),
  'external_sale',(select id from external_sale),'setup_baja_sale',(select id from existing_baja_sale),
  'legacy_cycle',(select id from legacy_cycle),'assertion_count',(select count(*) from assertions),
  'proof_scope','private_native_ornamental_sale_live_result_only','concurrency_proven',false,
  'historical_costs_complete',false,'settlement_implemented',false,'public_gateway_integrated',false,
  'full_cycle_tab_replacement',false,'independent_review','pending','runtime_installation','separate_consent_required',
  'required_regressions',jsonb_build_object('shared_identity','pending','native_feed','pending','native_expenses','pending'),
  'cleanup','ROLLBACK in same connection; retain marker/UUID evidence and verify scoped absence read-only') evidence from ids f;
-- Human after ROLLBACK: confirm no idle transaction in the execution connection; check captured
-- farm/user/animal/period/sale/Cycle UUIDs and marker absent from their scoped business/auth/profile
-- rows, no nos_observe/nos_canonical_fault/zzzzzz_nos_storage_fault persistent triggers. Temporary
-- objects/functions created in this transaction disappear. Never clean up with DELETE/TRUNCATE.
-- A RED can stop the editor before reaching this line: explicitly ROLLBACK before anything else.
rollback;
