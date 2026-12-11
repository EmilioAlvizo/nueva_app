begin;
-- HUMAN-ONLY isolated Sandbox fixture. Execute the WHOLE transaction, never fragments.
-- STAGE 1: authored contract, not installed implementation or demonstrated GREEN.
-- No source business call below has been executed by the authoring agent.
-- First positive public mutation must fail uncaught 42883 until separately approved DDL.
-- Missing-function detection is NOT a passing test. No public target is stubbed here.
set local timezone='UTC';
set local transaction isolation level read committed;

-- CLOSED PUBLIC CONTRACT: group-posture-operational.v1. All functions return jsonb,
-- postgres-owned, empty search_path, public SECURITY INVOKER, authenticated EXECUTE
-- only (not PUBLIC/anon/service_role). No overloads or default arguments.
-- obtener_contexto_postura_grupo_v1(p_granja_id uuid,p_grupo_id uuid)
-- crear_comida_postura_grupo_v1(p_granja_id uuid,p_operation_id uuid,p_request jsonb)
-- actualizar_comida_postura_grupo_v1(p_granja_id uuid,p_operation_id uuid,p_request jsonb)
-- listar_resultados_postura_grupo_v1(p_granja_id uuid,p_grupo_id uuid,p_limit integer,p_cursor text)
-- obtener_resultado_postura_grupo_v1(p_granja_id uuid,p_grupo_id uuid,p_period_id uuid)
-- listar_gastos_postura_grupo_v1(p_granja_id uuid,p_grupo_id uuid,p_period_id uuid,p_limit integer,p_cursor text)
-- crear_gasto_postura_grupo_v1(p_granja_id uuid,p_operation_id uuid,p_request jsonb)
-- actualizar_gasto_postura_grupo_v1(p_granja_id uuid,p_operation_id uuid,p_request jsonb)
-- eliminar_gasto_postura_grupo_v1(p_granja_id uuid,p_operation_id uuid,p_request jsonb)
-- Narrow internal privileged bridges authorize before lookup and after lock waits;
-- existing private INVOKER cores and private ledgers remain postgres-only.
-- Each bridge is economics_v2.<exact_public_name>_impl with the SAME signature,
-- jsonb result, SECURITY DEFINER, postgres owner, empty search_path; authenticated
-- EXECUTE only. Direct bridge invocation repeats identical authorization/validation.
-- No service keys, caller-controlled authorization GUC, occupancy or Cycle activation.
-- READS owner/editor/viewer of exact farm; writes owner/editor plus enabled flag.
-- Outsider/missing/foreign reference: 42501 forbidden (HTTP 403 at the API boundary).
-- Mutation errors retain EXACT4 DETAIL: contract_version=group-economics.forward.v3,
-- code,field,entity_id. Invalid grammar/unsupported/empty/inactive:22023 invalid_request;
-- ambiguous current purposes:22023 ambiguous_purpose,field=purpose_id;
-- changed op payload/actor/action:22023 operation_payload_conflict,field=operation_id;
-- stale expected version:40001 stale_write; immutable binding:23514 binding_conflict.
-- No absent/read error is converted to a zero-cost or fake-period response.
-- Context EXACT5: contract_version,granja_id,group_id,eligibility,purpose_id.
-- eligibility enum: eligible|empty|unsupported|inactive|ambiguous|invalid_evidence.
-- Only eligible has nonnull purpose_id. Eligibility comes from ALL current active
-- animals in exact authorized Group/type/farm, actual catalog IDs/code/activo, not
-- names. One distinct purpose, same-farm OR global postura, must be preserved EXACTLY.
-- Empty has no active animals; mixed/null/foreign evidence fails closed. Not a new
-- database invariant that Groups can only have one purpose. No destination selector.
-- Food CREATE request EXACT5: group_id,purpose_id,mixture_id,starts_on,ingredients.
-- Food UPDATE request EXACT7: group_id,purpose_id,period_id,mixture_id,
-- expected_source_version,ends_on,ingredients. Start/Group/purpose/period immutable.
-- ingredients: nonempty array EXACT3 per item categoria_id UUID,cantidad_kg decimal
-- string>0,costo_total decimal string>=0; unique same-farm category; finite NUMERIC.
-- mixture_id IS the ordinary Comida recipe/header ID, not a new parallel recipe.
-- CREATE atomically persists ordinary mezcla/comida/mezcla_comida + native admission
-- + receipt in ONE server RPC transaction, never legacy RPC then separate admission.
-- Private admission generates period UUID; durable response is the sole source of it.
-- UPDATE atomically corrects ordinary components/end and returns same period identity.
-- First qualifying source end>start closes production; later corrections stay LIVE.
-- Same-day close remains open. New ordinary mixture closes previous active source.
-- Food receipt EXACT10: contract_version,operation_id,action,granja_id,group_id,
-- purpose_id,mixture_id,period_id,source_version,expense (JSON null).
-- action=food_create|food_update. source_version is opaque nonempty string, not money.
-- Expense CREATE EXACT6: group_id,period_id,occurred_on,amount,category,note.
-- Expense UPDATE adds expense_id,expected_expense_version to those six fields.
-- Expense DELETE EXACT4: group_id,period_id,expense_id,expected_expense_version.
-- amount finite exact decimal string>0; category/note string|null, trim empty=>null.
-- Expense receipt same EXACT10 keys: action=expense_create|expense_update|expense_delete,
-- purpose_id/mixture_id actual period binding, source_version JSON null;
-- expense EXACT8: id,period_id,occurred_on,amount,category,note,version,deleted.
-- DELETE returns durable tombstone with predelete values and deleted=true; no soft
-- delete/extra business ledger. Existing independent legacy expenses are untouched.
-- Canonical receipt identity UNIQUE(granja_id,operation_id), binds actor+action+full
-- request; recursive exact-decimal canonicalization, object order irrelevant, array
-- order retained. Freeze op/request BEFORE retry; do not rederive purpose on retry.
-- Auth BEFORE receipt, then replay BEFORE mutable eligibility/source/version checks.
-- Replay returns EXACT stored response (no replayed flag), attempts ZERO business DML.
-- Serialize farm via hashtextextended('group-economics:'||farm,0), then current auth,
-- Group/type, purpose/evidence, source, period/expense ordered UUID locks. Shared global
-- metadata guards lock ALL referencing farms in deterministic order. Recheck auth
-- after waits. READ COMMITTED required. Single-session fixture cannot prove races.
-- New protected receipt relation: economics_v2.group_posture_operational_operations;
-- RLS+FORCE, postgres owner, no client table/column rights or policies. No PUBLIC,
-- anon/service_role bridge EXECUTE. Bridges are narrow, never arbitrary SQL dispatch.
-- Detail EXACT15: contract_version,granja_id,group_id,purpose_id,mixture_id,period_id,
-- starts_on,ends_on,production_closed_on,status,source_version,as_of,source_counts,
-- result,coverage. UUID/date strings; nullable bounds; source_counts EXACT4 integer
-- mixtures,components,collections,sales. result EXACT20 is the existing qualified
-- actual result keys; all its NUMERIC values exposed as exact decimal strings|null.
-- No arithmetic in client, no actor/JWT/source_snapshot/source_digest/private rows.
-- coverage EXACT8 copied unchanged from qualified reader: direct_group_date,
-- membership_witness_required=false,purpose_unproven=true,window_overlap_possible=true,
-- sales_upper_bound=null,ledger_scope=observed_only,historical_costs_complete=false,
-- result_mode=live. Production uses physical Group [start,min(end,today+1)); sales
-- same Group from start with NO upper bound, including future/postclose. Null Group
-- excluded. Overlap may count a sale/collection in several periods; NO farm grand total.
-- Result list EXACT5: contract_version,granja_id,group_id,items,next_cursor;
-- items full detail objects, ordered starts_on DESC,period_id DESC, keyset pagination.
-- Expense list EXACT7: contract_version,granja_id,group_id,period_id,items,next_cursor,
-- observed_total; items EXACT8 above deleted=false; order occurred_on DESC,id DESC.
-- observed_total exact decimal string over ALL period expenses, not just page.
-- limit 1..100; cursor null first, otherwise opaque scope-bound versioned token,
-- wrong farm/Group/period/list kind/malformed:22023 invalid_request field=cursor.
-- No snapshot/settlement guarantee across pages. Readers perform ZERO business DML.

create temp table ids as select gen_random_uuid() owner_a,gen_random_uuid() owner_b,
  gen_random_uuid() editor_a,gen_random_uuid() viewer_a,gen_random_uuid() outsider,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() global_posture,gen_random_uuid() local_posture,
  gen_random_uuid() foreign_posture,gen_random_uuid() meat,gen_random_uuid() ornamental,
  gen_random_uuid() inactive_posture,gen_random_uuid() global_meat,
  gen_random_uuid() category_a,gen_random_uuid() category_b;
create temp table subjects as select label,gen_random_uuid() group_id,
  gen_random_uuid() animal_id,gen_random_uuid() mixture_id,gen_random_uuid() operation_id
from unnest(array['global','local','farm_b','empty','mixed','inactive','meat','ornamental','invalid']) label;
create temp table receipts(label text primary key,value jsonb not null);
create temp table checks(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void language plpgsql
security invoker set search_path='' as $$
begin
  if p_ok is distinct from true then raise exception 'GPO assertion: %',p_label; end if;
  insert into pg_temp.checks values(p_label);
end; $$;
create function pg_temp.actor(p_actor uuid) returns void language plpgsql
security invoker set search_path='' as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'role','authenticated')::text,true);
end; $$;
-- Inspection ONLY: no delegated business call, no identity/role switching in DEFINER.
create function pg_temp.state() returns jsonb language plpgsql security definer
set search_path='' set timezone='UTC' as $$
declare t record; v_rows jsonb; v_result jsonb:='{}';
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    where n.nspname in ('public','economics_v2','group_feed_integrity')
      and c.relkind in ('r','p','S') order by n.nspname,c.relname loop
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',
        t.nspname,t.relname) into v_rows;
    else
      execute format($q$select jsonb_build_object('count',count(*),'hash',
        md5(coalesce(string_agg(md5(to_jsonb(r)::text),'' order by md5(to_jsonb(r)::text)),'')))
        from %I.%I r$q$,t.nspname,t.relname) into v_rows;
    end if;
    v_result:=v_result||jsonb_build_object(t.nspname||'.'||t.relname,v_rows);
  end loop;
  return v_result;
end; $$;
create function pg_temp.keys(p_value jsonb,p_keys text[]) returns boolean
language sql security invoker set search_path='' as $$
  select jsonb_typeof(p_value)='object' and p_value ?& p_keys
    and (select count(*) from jsonb_object_keys(p_value))=cardinality(p_keys);
$$;
create function pg_temp.rpc(p_name text,p_args jsonb) returns text
language plpgsql security invoker set search_path='' as $$
declare a record; v_args text:=''; v_type text;
begin
  -- Fixture SQL builder: constant allowlisted names and argument types, never backend code.
  if p_name<>all(array['obtener_contexto_postura_grupo_v1','crear_comida_postura_grupo_v1',
    'actualizar_comida_postura_grupo_v1','listar_resultados_postura_grupo_v1',
    'obtener_resultado_postura_grupo_v1','listar_gastos_postura_grupo_v1',
    'crear_gasto_postura_grupo_v1','actualizar_gasto_postura_grupo_v1','eliminar_gasto_postura_grupo_v1']) then
    raise exception 'Nonallowlisted fixture RPC';
  end if;
  for a in select key,value from jsonb_each(p_args) order by key loop
    v_type:=case a.key when 'p_request' then 'jsonb' when 'p_cursor' then 'text'
      when 'p_limit' then 'integer' else 'uuid' end;
    v_args:=v_args||case when v_args='' then '' else ',' end||format('%I=>%L::%s',
      a.key,case when a.key='p_request' then a.value::text else a.value#>>'{}' end,v_type);
  end loop;
  return format('select public.%I(%s)',p_name,v_args);
end; $$;
create function pg_temp.checked(p_sql text,p_state text default null,p_code text default null,
  p_field text default null,p_no_dml boolean default true) returns jsonb language plpgsql
security invoker set search_path='' as $$
declare v_before jsonb:=pg_temp.state(); v_result jsonb; v_state text; v_detail text;
begin
  perform pg_temp.ok(current_user in ('authenticated','anon','service_role'),'actual SQL client role');
  perform set_config('gpo.block_dml',case when p_no_dml then 'on' else 'off' end,true);
  begin
    execute p_sql into v_result;
  exception when others then
    if p_state is null then raise; end if;
    get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
  end;
  perform set_config('gpo.block_dml','off',true);
  if p_state is not null or p_no_dml then
    perform pg_temp.ok(pg_temp.state()=v_before,'refusal/replay/read unchanged physical state');
  end if;
  if p_state is not null then
    perform pg_temp.ok(v_state=p_state,'expected SQLSTATE '||p_state);
    if p_code is not null then
      perform pg_temp.ok(pg_temp.keys(v_detail::jsonb,array['contract_version','code','field','entity_id'])
        and v_detail::jsonb @> jsonb_build_object('contract_version','group-economics.forward.v3',
          'code',p_code,'field',p_field),'exact typed error detail');
    end if;
  end if;
  return v_result;
end; $$;
create function pg_temp.ingredients(p_category uuid,p_cost text default '12.000') returns jsonb
language sql security invoker set search_path='' as $$
  select jsonb_build_array(jsonb_build_object('categoria_id',p_category,
    'cantidad_kg','2.500','costo_total',p_cost));
$$;
create function pg_temp.create_request(p_label text) returns jsonb language sql
security invoker set search_path='' as $$
  select jsonb_build_object('group_id',s.group_id,'purpose_id',case s.label
    when 'local' then f.local_posture when 'farm_b' then f.global_posture
    when 'inactive' then f.inactive_posture when 'meat' then f.meat
    when 'ornamental' then f.ornamental else f.global_posture end,
    'mixture_id',s.mixture_id,'starts_on',current_date-8,
    'ingredients',pg_temp.ingredients(case when s.label='farm_b' then f.category_b else f.category_a end))
  from pg_temp.ids f cross join pg_temp.subjects s where s.label=p_label;
$$;

select pg_temp.ok(current_user='postgres','human fixture setup requires postgres');
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated','{"fixture":"group-posture-operational-v1"}'::jsonb
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a,outsider]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Operational posture A',owner_a from ids
union all select farm_b,owner_b,'Operational posture B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Operational type A',owner_a from ids
union all select type_b,farm_b,'Operational type B',owner_b from ids;
-- Explicit NULL::uuid prevents UNION unknown/text inference before the intended RED.
-- Names deliberately disagree with codes: eligibility MUST NOT infer by display name.
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,activo,created_by)
select global_posture,null::uuid,'Global catalog fixture','postura',true,null::uuid from ids
union all select global_meat,null::uuid,'Postura','carne',true,null::uuid from ids
union all select local_posture,farm_a,'Local catalog fixture','postura',true,owner_a from ids
union all select foreign_posture,farm_b,'Foreign catalog fixture','postura',true,owner_b from ids
union all select meat,farm_a,'Postura','carne',true,owner_a from ids
union all select ornamental,farm_a,'Postura ornamental decoy','ornamental',true,owner_a from ids
union all select inactive_posture,farm_a,'Inactive posture','postura',false,owner_a from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select s.group_id,case when s.label='farm_b' then f.farm_b else f.farm_a end,
  case when s.label='farm_b' then f.type_b else f.type_a end,'Operational '||s.label,
  case when s.label='farm_b' then f.owner_b else f.owner_a end from ids f cross join subjects s;
insert into public.cat_comida(id,granja_id,nombre,created_by)
select category_a,farm_a,'Operational ingredient A',owner_a from ids
union all select category_b,farm_b,'Operational ingredient B',owner_b from ids;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,activo,created_by)
select s.animal_id,case when s.label='farm_b' then f.farm_b else f.farm_a end,
  case when s.label='farm_b' then f.type_b else f.type_a end,s.group_id,
  case s.label when 'local' then f.local_posture when 'inactive' then f.inactive_posture
    when 'meat' then f.meat when 'ornamental' then f.ornamental
    when 'invalid' then null::uuid else f.global_posture end,current_date-10,true,
  case when s.label='farm_b' then f.owner_b else f.owner_a end
from ids f cross join subjects s where s.label<>'empty';
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,activo,created_by)
select gen_random_uuid(),f.farm_a,f.type_a,s.group_id,f.local_posture,current_date-10,true,f.owner_a
from ids f cross join subjects s where s.label='mixed';
-- Inactive animals do not contaminate current eligibility.
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,activo,created_by)
select gen_random_uuid(),f.farm_a,f.type_a,s.group_id,f.meat,current_date-10,false,f.owner_a
from ids f cross join subjects s where s.label='global';
set constraints all immediate;
select pg_temp.ok((select count(*)=9 from subjects),'all isolated subjects prepared');
-- Real independent legacy expense on an unbound ordinary recipe, no new gateway.
select pg_temp.actor(owner_a) from ids;
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,created_by)
select s.mixture_id,f.farm_a,s.group_id,current_date-9,f.owner_a
from ids f cross join subjects s where s.label='empty';
insert into public.legacy_mixture_expenses(id,mixture_id,granja_id,occurred_on,amount,category,created_by)
select gen_random_uuid(),s.mixture_id,f.farm_a,current_date-9,333,'Independent legacy expense',f.owner_a
from ids f cross join subjects s where s.label='empty';
set constraints all immediate;
create temp table protected_before as
select coalesce(jsonb_object_agg(key,value),'{}'::jsonb) value from jsonb_each(pg_temp.state())
where key not in ('public.mezcla','public.comida','public.mezcla_comida',
  'public.recoleccion_huevo','public.venta_huevo','group_feed_integrity.fences',
  'economics_v2.group_posture_financial_periods','economics_v2.group_posture_financial_expenses',
  'economics_v2.group_posture_operational_operations');
do $temp_acl$ begin
  execute format('grant usage on schema %I to authenticated,anon,service_role',pg_my_temp_schema()::regnamespace::text);
end; $temp_acl$;
grant select on ids,subjects to authenticated,anon,service_role;
grant select,insert,update,delete on receipts,checks to authenticated,anon,service_role;
-- Temp helper EXECUTE is fixture-only and rolls back; no application ACL is changed.
grant execute on function pg_temp.ok(boolean,text),pg_temp.actor(uuid),pg_temp.state(),
  pg_temp.keys(jsonb,text[]),pg_temp.rpc(text,jsonb),pg_temp.checked(text,text,text,text,boolean),
  pg_temp.ingredients(uuid,text),pg_temp.create_request(text) to authenticated,anon,service_role;
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
do $first_native_create$
declare f record; s record; v_result jsonb;
begin
  select * into f from pg_temp.ids;
  select * into s from pg_temp.subjects where label='global';
  perform pg_temp.ok(current_user='authenticated','first gateway executes as authenticated, NOT postgres');
  raise notice 'GROUP_POSTURE_OPERATIONAL_API_EXPECT_NATIVE_CREATE';
  -- Dynamic positive operation: uncaught 42883 must name this exact public facade.
  execute 'select public.crear_comida_postura_grupo_v1(p_granja_id=>$1::uuid,p_operation_id=>$2::uuid,p_request=>$3::jsonb)'
    into v_result using f.farm_a,s.operation_id,pg_temp.create_request('global');
  insert into pg_temp.receipts values('global_create',v_result);
end; $first_native_create$;
reset role;

-- Everything below is future-GREEN coverage, reached ONLY after real positive create.
-- New receipt relation / new function metadata is deliberately inspected after RED.
create function pg_temp.observe_dml() returns trigger language plpgsql security invoker
set search_path='' as $$
begin
  if current_setting('gpo.block_dml',true)='on' then
    raise exception using errcode='ZD001',message='Unexpected business DML attempt';
  end if;
  if tg_when='AFTER' and current_setting('gpo.fault',true)=tg_table_schema||'.'||tg_table_name then
    raise exception using errcode='ZF001',message='Injected late operational persistence fault';
  end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname in ('public','economics_v2','group_feed_integrity') and c.relkind in ('r','p') loop
    execute format('create trigger gpo_observe before insert or update or delete or truncate on %I.%I
      for each statement execute function pg_temp.observe_dml()',t.nspname,t.relname);
  end loop;
end; $observers$;
create trigger gpo_late_period after insert or update on economics_v2.group_posture_financial_periods
for each statement execute function pg_temp.observe_dml();
create trigger gpo_late_receipt after insert or update on economics_v2.group_posture_operational_operations
for each statement execute function pg_temp.observe_dml();
create function pg_temp.assert_receipt(p_value jsonb,p_action text,p_operation uuid,p_group uuid,p_purpose uuid)
returns void language plpgsql security invoker set search_path='' as $$
begin
  perform pg_temp.ok(pg_temp.keys(p_value,array['contract_version','operation_id','action','granja_id',
    'group_id','purpose_id','mixture_id','period_id','source_version','expense'])
    and p_value @> jsonb_build_object('contract_version','group-posture-operational.v1',
      'operation_id',p_operation,'action',p_action,'group_id',p_group,'purpose_id',p_purpose)
    and (p_value->>'period_id')::uuid is not null and (p_value->>'mixture_id')::uuid is not null,
    'exact allowlisted receipt identity');
end; $$;
create function pg_temp.assert_detail(p_value jsonb) returns void language plpgsql
security invoker set search_path='' as $$
declare k text;
begin
  perform pg_temp.ok(pg_temp.keys(p_value,array['contract_version','granja_id','group_id','purpose_id',
    'mixture_id','period_id','starts_on','ends_on','production_closed_on','status','source_version',
    'as_of','source_counts','result','coverage']) and p_value->>'contract_version'='group-posture-operational.v1',
    'exact public detail no private provenance or actor');
  perform pg_temp.ok(p_value->'coverage'=jsonb_build_object('production_attribution','direct_group_date',
    'membership_witness_required',false,'purpose_unproven',true,'window_overlap_possible',true,
    'sales_upper_bound',null,'ledger_scope','observed_only','historical_costs_complete',false,
    'result_mode','live'),'qualified coverage unchanged, never final settlement');
  perform pg_temp.ok(pg_temp.keys(p_value->'source_counts',array['mixtures','components','collections','sales'])
    and p_value#>>'{source_counts,mixtures}'='1','exact physical source counts');
  perform pg_temp.ok(pg_temp.keys(p_value->'result',array['kind','purpose_code','production_basis',
    'calculation_version','good_eggs','broken_eggs','production_units','sold_units','revenue',
    'feed_cost','direct_cost','acquisition_cost','total_cost','profit','margin','margin_percentage',
    'unit_cost','realized_unit_price','break_even','average_sale_price'])
    and p_value#>>'{result,kind}'='actual' and p_value#>>'{result,purpose_code}'='postura'
    and p_value#>>'{result,production_basis}'='good_eggs'
    and p_value#>>'{result,calculation_version}'='group-posture-financial-actual.v1','exact qualified actual keys');
  for k in select jsonb_object_keys(p_value->'result') except select unnest(array[
    'kind','purpose_code','production_basis','calculation_version']) loop
    perform pg_temp.ok(p_value->'result'->k='null'::jsonb or
      (jsonb_typeof(p_value->'result'->k)='string' and
       (p_value->'result'->>k)~'^-?[0-9]+(\.[0-9]+)?$'),'exact decimal string or nullable derived ratio: '||k);
  end loop;
end; $$;
grant execute on function pg_temp.assert_receipt(jsonb,text,uuid,uuid,uuid),pg_temp.assert_detail(jsonb)
  to authenticated;
do $acl$
declare p record; t oid; r text; n text; q record;
begin
  t:=to_regclass('economics_v2.group_posture_operational_operations');
  perform pg_temp.ok(t is not null,'dedicated durable operational receipt store');
  perform pg_temp.ok(exists(select 1 from pg_class where oid=t and relowner='postgres'::regrole
    and relrowsecurity and relforcerowsecurity),'protected receipt owner and forced RLS');
  perform pg_temp.ok(not exists(select 1 from pg_policy where polrelid=t),'no receipt client policies');
  for r in select unnest(array['anon','authenticated','service_role']) loop
    perform pg_temp.ok(not has_table_privilege(r,t,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not has_any_column_privilege(r,t,'SELECT,INSERT,UPDATE,REFERENCES'),'receipt inaccessible to '||r);
  end loop;
  perform pg_temp.ok(not exists(select 1 from pg_class c,
    lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
    where c.oid=t and a.grantee=0),'no PUBLIC receipt ACL');
  for q in select * from (values
    ('obtener_contexto_postura_grupo_v1','uuid,uuid',array['p_granja_id','p_grupo_id']),
    ('crear_comida_postura_grupo_v1','uuid,uuid,jsonb',array['p_granja_id','p_operation_id','p_request']),
    ('actualizar_comida_postura_grupo_v1','uuid,uuid,jsonb',array['p_granja_id','p_operation_id','p_request']),
    ('listar_resultados_postura_grupo_v1','uuid,uuid,integer,text',array['p_granja_id','p_grupo_id','p_limit','p_cursor']),
    ('obtener_resultado_postura_grupo_v1','uuid,uuid,uuid',array['p_granja_id','p_grupo_id','p_period_id']),
    ('listar_gastos_postura_grupo_v1','uuid,uuid,uuid,integer,text',array['p_granja_id','p_grupo_id','p_period_id','p_limit','p_cursor']),
    ('crear_gasto_postura_grupo_v1','uuid,uuid,jsonb',array['p_granja_id','p_operation_id','p_request']),
    ('actualizar_gasto_postura_grupo_v1','uuid,uuid,jsonb',array['p_granja_id','p_operation_id','p_request']),
    ('eliminar_gasto_postura_grupo_v1','uuid,uuid,jsonb',array['p_granja_id','p_operation_id','p_request'])) x(name,args,names) loop
    perform pg_temp.ok(exists(select 1 from pg_proc where oid=to_regprocedure('public.'||q.name||'('||q.args||')')
      and proargnames=q.names),'exact public signature and named parameters '||q.name);
  end loop;
  for n in select unnest(array['obtener_contexto_postura_grupo_v1','crear_comida_postura_grupo_v1',
    'actualizar_comida_postura_grupo_v1','listar_resultados_postura_grupo_v1',
    'obtener_resultado_postura_grupo_v1','listar_gastos_postura_grupo_v1',
    'crear_gasto_postura_grupo_v1','actualizar_gasto_postura_grupo_v1','eliminar_gasto_postura_grupo_v1']) loop
    perform pg_temp.ok((select count(*)=1 from pg_proc where pronamespace='public'::regnamespace
      and proname=n),'single nonoverloaded facade '||n);
    select * into strict p from pg_proc where pronamespace='public'::regnamespace and proname=n;
    perform pg_temp.ok(not p.prosecdef and p.proowner='postgres'::regrole and p.prorettype='jsonb'::regtype
      and not p.proretset and p.pronargdefaults=0 and p.proconfig @> array['search_path=""']
      and has_function_privilege('authenticated',p.oid,'EXECUTE')
      and not has_function_privilege('anon',p.oid,'EXECUTE')
      and not has_function_privilege('service_role',p.oid,'EXECUTE')
      and not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a
        where a.grantee=0),'thin invoker facade ACL '||n);
    perform pg_temp.ok(exists(select 1 from pg_proc b where b.pronamespace='economics_v2'::regnamespace
      and b.proname=n||'_impl' and b.proargtypes=p.proargtypes and b.proargnames=p.proargnames
      and b.prosecdef and b.proowner='postgres'::regrole and b.prorettype='jsonb'::regtype
      and b.pronargdefaults=0 and b.proconfig @> array['search_path=""']
      and has_function_privilege('authenticated',b.oid,'EXECUTE')
      and not has_function_privilege('anon',b.oid,'EXECUTE')
      and not has_function_privilege('service_role',b.oid,'EXECUTE')
      and not exists(select 1 from aclexplode(coalesce(b.proacl,acldefault('f',b.proowner))) a
        where a.grantee=0)),'narrow explicitly authorized bridge '||n);
  end loop;
  for p in select p.* from pg_proc p where p.pronamespace='economics_v2'::regnamespace
    and p.proname in ('admit_group_posture_financial_period','read_group_posture_feed_source',
      'read_group_posture_financial_expenses','read_group_posture_financial_result',
      'create_group_posture_financial_expense','update_group_posture_financial_expense',
      'delete_group_posture_financial_expense') loop
    perform pg_temp.ok(not p.prosecdef and p.proowner='postgres'::regrole
      and not has_function_privilege('authenticated',p.oid,'EXECUTE')
      and not has_function_privilege('anon',p.oid,'EXECUTE')
      and not has_function_privilege('service_role',p.oid,'EXECUTE'),'private invoker core remains closed');
  end loop;
end; $acl$;

set local role authenticated;
do $food_and_context$
declare f record; s record; q record; v jsonb; a jsonb; b jsonb; req jsonb; op uuid; sql text;
begin
  select * into f from pg_temp.ids;
  select * into s from pg_temp.subjects where label='global';
  select value into v from pg_temp.receipts where label='global_create';
  perform pg_temp.assert_receipt(v,'food_create',s.operation_id,s.group_id,f.global_posture);
  perform pg_temp.ok(v->>'mixture_id'=s.mixture_id::text and v->'expense'='null'::jsonb
    and length(v->>'source_version')>0,'client recipe ID preserved and source version supplied');
  sql:=pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object('p_granja_id',f.farm_a,
    'p_operation_id',s.operation_id,'p_request',pg_temp.create_request('global')));
  perform pg_temp.ok(pg_temp.checked(sql)=v,'durable create replay exact and no attempted DML');
  req:=pg_temp.create_request('global')||jsonb_build_object('ingredients',
    jsonb_build_array(jsonb_build_object('categoria_id',f.category_a,'cantidad_kg','2.5','costo_total','12.0')));
  perform pg_temp.ok(pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',s.operation_id,'p_request',req)))=v,
    'equivalent exact decimal spelling canonicalized before receipt comparison');
  req:=pg_temp.create_request('global')||jsonb_build_object('purpose_id',f.local_posture);
  perform pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',s.operation_id,'p_request',req)),
    '22023','operation_payload_conflict','operation_id');
  for q in select * from (values ('global','eligible'),('local','eligible'),('farm_b','eligible'),
    ('empty','empty'),('mixed','ambiguous'),('inactive','inactive'),('meat','unsupported'),
    ('ornamental','unsupported'),('invalid','invalid_evidence')) x(label,eligibility) loop
    select * into s from pg_temp.subjects where label=q.label;
    perform pg_temp.actor(case when q.label='farm_b' then f.owner_b else f.owner_a end);
    a:=pg_temp.checked(pg_temp.rpc('obtener_contexto_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',case when q.label='farm_b' then f.farm_b else f.farm_a end,'p_grupo_id',s.group_id)));
    perform pg_temp.ok(pg_temp.keys(a,array['contract_version','granja_id','group_id','eligibility','purpose_id'])
      and a->>'eligibility'=q.eligibility and a->>'contract_version'='group-posture-operational.v1',
      'typed current eligibility '||q.label);
    perform pg_temp.ok(case when q.eligibility='eligible' then a->>'purpose_id'=
      case when q.label='local' then f.local_posture::text else f.global_posture::text end
      else a->'purpose_id'='null'::jsonb end,'exact catalog identity or typed noneligible');
    if q.label in ('local','farm_b') then
      a:=pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
        'p_granja_id',case when q.label='farm_b' then f.farm_b else f.farm_a end,
        'p_operation_id',s.operation_id,'p_request',pg_temp.create_request(q.label))),null,null,null,false);
      perform pg_temp.assert_receipt(a,'food_create',s.operation_id,s.group_id,
        case when q.label='local' then f.local_posture else f.global_posture end);
      insert into pg_temp.receipts values(q.label||'_create',a);
    elsif q.eligibility<>'eligible' then
      perform pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
        'p_granja_id',f.farm_a,'p_operation_id',s.operation_id,'p_request',pg_temp.create_request(q.label))),
        '22023',case when q.label='mixed' then 'ambiguous_purpose' else 'invalid_request' end,'purpose_id');
    end if;
  end loop;
  perform pg_temp.actor(f.owner_a);
  select * into s from pg_temp.subjects where label='global';
  for q in select * from (values(f.global_meat,'22023'),(f.foreign_posture,'42501'),
    (f.local_posture,'22023'),(f.inactive_posture,'22023')) x(purpose,state) loop
    req:=pg_temp.create_request('global')||jsonb_build_object('mixture_id',gen_random_uuid(),'purpose_id',q.purpose);
    perform pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
      q.state,case when q.state='42501' then 'forbidden' else 'invalid_request' end,'purpose_id');
  end loop;
  req:=jsonb_build_object('group_id',s.group_id,'purpose_id',f.global_posture,'period_id',v->'period_id',
    'mixture_id',s.mixture_id,'expected_source_version',v->'source_version','ends_on',current_date-3,
    'ingredients',pg_temp.ingredients(f.category_a,'15.000000000000000001'));
  op:=gen_random_uuid();
  perform pg_temp.actor(f.editor_a);
  a:=pg_temp.checked(pg_temp.rpc('actualizar_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',op,'p_request',req)),null,null,null,false);
  perform pg_temp.assert_receipt(a,'food_update',op,s.group_id,f.global_posture);
  perform pg_temp.ok(a->'period_id'=v->'period_id' and a->>'mixture_id'=s.mixture_id::text
    and a->'source_version'<>v->'source_version','edit preserves period and changes source version');
  perform pg_temp.ok(pg_temp.checked(pg_temp.rpc('actualizar_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',op,'p_request',req)))=a,'editor update replay exact');
  perform pg_temp.checked(pg_temp.rpc('actualizar_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
    '40001','stale_write','source_version');
  insert into pg_temp.receipts values('global_update',a);
  -- Original CREATE replay AFTER correction returns its original receipt, not current row.
  perform pg_temp.actor(f.owner_a);
  perform pg_temp.ok(pg_temp.checked(sql)=v,'historical receipt survives mutable source correction');
end; $food_and_context$;
reset role;

-- Inspection of actual rows, NOT a second privileged producer pretending to be gateway.
do $physical_atomicity$ declare f record; s record; v jsonb; begin
  select * into f from pg_temp.ids;
  for s in select * from pg_temp.subjects where label in ('global','local','farm_b') loop
    select value into v from pg_temp.receipts where label=s.label||'_create';
    perform pg_temp.ok((select count(*)=1 from economics_v2.group_posture_financial_periods
      where mixture_id=s.mixture_id and id=(v->>'period_id')::uuid
        and purpose_id=(v->>'purpose_id')::uuid),'one actual native period per real mixture');
    perform pg_temp.ok(exists(select 1 from public.mezcla m join public.mezcla_comida mc on mc.mezcla_id=m.id
      join public.comida c on c.id=mc.comida_id where m.id=s.mixture_id and m.grupo_id=s.group_id
      and mc.granja_id=m.granja_id and c.granja_id=m.granja_id and c.cantidad>0),
      'ordinary Comida sources, not a fake posture ledger');
  end loop;
end; $physical_atomicity$;

-- Ordinary egg facts are existing physical-Group tables, admin fixture setup ONLY.
-- These inserts/updates/deletes are NOT new posture API calls or new egg ledgers.
create temp table egg_ids as select label,gen_random_uuid() id from unnest(array[
  'before_collection','start_collection','last_collection','end_collection','future_collection',
  'before_sale','start_sale','postclose_sale','future_sale','unattributed_sale']) label;
insert into public.recoleccion_huevo(id,granja_id,grupo_id,fecha_recoleccion,buenos,rotos,created_by)
select e.id,f.farm_a,s.group_id,case e.label when 'before_collection' then current_date-9
  when 'start_collection' then current_date-8 when 'last_collection' then current_date-4
  when 'end_collection' then current_date-3 else current_date+1 end,
  case e.label when 'start_collection' then 8 when 'last_collection' then 12 else 64 end,1,f.owner_a
from egg_ids e cross join ids f cross join subjects s where s.label='global' and e.label like '%collection';
insert into public.venta_huevo(id,granja_id,grupo_id,fecha_venta,cantidad,precio,created_by)
select e.id,f.farm_a,case when e.label='unattributed_sale' then null::uuid else s.group_id end,
  case e.label when 'before_sale' then current_date-9 when 'start_sale' then current_date-8
    when 'postclose_sale' then current_date-2 else current_date+1 end,
  case when e.label='unattributed_sale' then 64 else 2 end,10.000,f.owner_a
from egg_ids e cross join ids f cross join subjects s where s.label='global' and e.label like '%sale';
set local role authenticated;
do $actual_result$
declare f record; s record; v jsonb; a jsonb;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.subjects where label='global';
  select value into v from pg_temp.receipts where label='global_update';
  perform pg_temp.actor(f.viewer_a);
  a:=pg_temp.checked(pg_temp.rpc('obtener_resultado_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',v->'period_id')));
  perform pg_temp.assert_detail(a);
  perform pg_temp.ok(a->>'status'='production_closed' and a->>'ends_on'=(current_date-3)::text
    and a->>'production_closed_on'=(current_date-4)::text,'first qualifying production closure');
  perform pg_temp.ok((a#>>'{result,good_eggs}')::numeric=20 and (a#>>'{result,broken_eggs}')::numeric=2
    and (a#>>'{result,sold_units}')::numeric=6 and (a#>>'{result,revenue}')::numeric=60
    and (a#>>'{result,feed_cost}')::numeric=15.000000000000000001
    and a#>>'{source_counts,collections}'='2' and a#>>'{source_counts,sales}'='3',
    'qualified production window and lower-bound-only future/postclose sales, null Group excluded');
  insert into pg_temp.receipts values('observed_result',a);
end; $actual_result$;
reset role;

-- Correct existing ordinary egg facts after production closes: reader remains LIVE.
update public.recoleccion_huevo set buenos=9 where id=(select id from egg_ids where label='start_collection');
update public.venta_huevo set precio=11.000 where id=(select id from egg_ids where label='future_sale');
delete from public.venta_huevo where id=(select id from egg_ids where label='postclose_sale');
set local role authenticated;
do $live_and_new_recipe$
declare f record; s record; v jsonb; a jsonb; b jsonb; req jsonb;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.subjects where label='global';
  select value into v from pg_temp.receipts where label='global_update';
  perform pg_temp.actor(f.owner_a);
  a:=pg_temp.checked(pg_temp.rpc('obtener_resultado_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',v->'period_id')));
  perform pg_temp.ok((a#>>'{result,good_eggs}')::numeric=21 and (a#>>'{result,revenue}')::numeric=42,
    'ordinary collection/sale CRUD changes live closed-production result');
  -- Later valid source correction does NOT reopen/retime financial closure.
  req:=jsonb_build_object('group_id',s.group_id,'purpose_id',f.global_posture,'period_id',v->'period_id',
    'mixture_id',s.mixture_id,'expected_source_version',v->'source_version','ends_on',current_date-2,
    'ingredients',pg_temp.ingredients(f.category_a,'16.000'));
  b:=pg_temp.checked(pg_temp.rpc('actualizar_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),null,null,null,false);
  a:=pg_temp.checked(pg_temp.rpc('obtener_resultado_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',v->'period_id')));
  perform pg_temp.ok(a->>'ends_on'=(current_date-3)::text and (a#>>'{result,feed_cost}')::numeric=16,
    'first close retained; corrected source costs live');
  insert into pg_temp.receipts values('corrected_source',b);
  req:=pg_temp.create_request('global')||jsonb_build_object('mixture_id',gen_random_uuid(),'starts_on',current_date-6);
  b:=pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),null,null,null,false);
  perform pg_temp.ok(b->'period_id'<>v->'period_id','new real recipe gets independent native period');
  insert into pg_temp.receipts values('overlap_create',b);
  a:=pg_temp.checked(pg_temp.rpc('obtener_resultado_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',b->'period_id')));
  perform pg_temp.ok((a#>>'{result,revenue}')::numeric=22
    and a#>>'{coverage,window_overlap_possible}'='true','overlap explicit, shared future sale not farm-total safe');
  -- A second ordinary recipe on local Group closes previous still-open source natively.
  select * into s from pg_temp.subjects where label='local';
  select value into v from pg_temp.receipts where label='local_create';
  req:=pg_temp.create_request('local')||jsonb_build_object('mixture_id',gen_random_uuid(),'starts_on',current_date-2);
  perform pg_temp.actor(f.editor_a);
  b:=pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),null,null,null,false);
  a:=pg_temp.checked(pg_temp.rpc('obtener_resultado_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',v->'period_id')));
  perform pg_temp.ok(a->>'ends_on'=(current_date-2)::text and a->>'status'='production_closed',
    'ordinary create closes prior source and its first production period atomically');
end; $live_and_new_recipe$;

do $expenses$
declare f record; s record; v jsonb; req jsonb; a jsonb; b jsonb; op uuid; q text;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.subjects where label='global';
  select value into v from pg_temp.receipts where label='global_create';
  perform pg_temp.actor(f.owner_a); op:=gen_random_uuid();
  req:=jsonb_build_object('group_id',s.group_id,'period_id',v->'period_id','occurred_on',current_date,
    'amount','8.000000000000000001','category',' Health ','note',' ');
  q:=pg_temp.rpc('crear_gasto_postura_grupo_v1',jsonb_build_object('p_granja_id',f.farm_a,
    'p_operation_id',op,'p_request',req));
  a:=pg_temp.checked(q,null,null,null,false);
  perform pg_temp.assert_receipt(a,'expense_create',op,s.group_id,f.global_posture);
  perform pg_temp.ok(pg_temp.keys(a->'expense',array['id','period_id','occurred_on','amount',
    'category','note','version','deleted']) and jsonb_typeof(a#>'{expense,amount}')='string'
    and (a#>>'{expense,amount}')::numeric=8.000000000000000001
    and a#>>'{expense,category}'='Health' and a#>'{expense,note}'='null'::jsonb
    and a#>'{expense,deleted}'='false'::jsonb,'exact expense wire with lossless money and normalization');
  perform pg_temp.ok(pg_temp.checked(q)=a,'expense create replay no duplicate or DML');
  perform pg_temp.checked(pg_temp.rpc('crear_gasto_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',op,'p_request',req||'{"amount":"9"}'::jsonb)),
    '22023','operation_payload_conflict','operation_id');
  insert into pg_temp.receipts values('expense_create',a);
  req:=req||jsonb_build_object('expense_id',a#>'{expense,id}',
    'expected_expense_version',a#>'{expense,version}','amount','9.000000000000000001');
  perform pg_temp.actor(f.editor_a); op:=gen_random_uuid();
  q:=pg_temp.rpc('actualizar_gasto_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',op,'p_request',req));
  b:=pg_temp.checked(q,null,null,null,false);
  perform pg_temp.assert_receipt(b,'expense_update',op,s.group_id,f.global_posture);
  perform pg_temp.ok(b#>'{expense,id}'=a#>'{expense,id}' and b#>'{expense,version}'<>a#>'{expense,version}'
    and (b#>>'{expense,amount}')::numeric=9.000000000000000001,'update same expense exact amount and version');
  perform pg_temp.ok(pg_temp.checked(q)=b,'expense update durable replay');
  perform pg_temp.checked(pg_temp.rpc('actualizar_gasto_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
    '40001','stale_write','expense_version');
  insert into pg_temp.receipts values('expense_update',b);
  -- Add another same-date expense so page limit=1 actually has a next page.
  perform pg_temp.checked(pg_temp.rpc('crear_gasto_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',
    req-array['expense_id','expected_expense_version']||'{"amount":"2"}'::jsonb)),null,null,null,false);
  a:=pg_temp.checked(pg_temp.rpc('listar_gastos_postura_grupo_v1',jsonb_build_object('p_granja_id',f.farm_a,
    'p_grupo_id',s.group_id,'p_period_id',v->'period_id','p_limit',1,'p_cursor',null)));
  perform pg_temp.ok(pg_temp.keys(a,array['contract_version','granja_id','group_id','period_id','items',
    'next_cursor','observed_total']) and jsonb_array_length(a->'items')=1
    and a->>'next_cursor' is not null and (a->>'observed_total')::numeric=11.000000000000000001,
    'expense page exact schema, whole-period lossless total');
  insert into pg_temp.receipts values('expense_page',a);
  a:=pg_temp.checked(pg_temp.rpc('listar_gastos_postura_grupo_v1',jsonb_build_object('p_granja_id',f.farm_a,
    'p_grupo_id',s.group_id,'p_period_id',v->'period_id','p_limit',1,'p_cursor',a->'next_cursor')));
  perform pg_temp.ok(jsonb_array_length(a->'items')=1 and a->'next_cursor'='null'::jsonb
    and a#>'{items,0,id}'<>(select value#>'{items,0,id}' from pg_temp.receipts where label='expense_page'),
    'expense keyset second page no duplicate');
  req:=jsonb_build_object('group_id',s.group_id,'period_id',v->'period_id',
    'expense_id',b#>'{expense,id}','expected_expense_version',b#>'{expense,version}');
  op:=gen_random_uuid();
  q:=pg_temp.rpc('eliminar_gasto_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',op,'p_request',req));
  a:=pg_temp.checked(q,null,null,null,false);
  perform pg_temp.assert_receipt(a,'expense_delete',op,s.group_id,f.global_posture);
  perform pg_temp.ok(a#>'{expense,deleted}'='true'::jsonb and a#>'{expense,id}'=b#>'{expense,id}'
    and a#>'{expense,amount}'=b#>'{expense,amount}','durable deletion tombstone exact predelete money');
  perform pg_temp.ok(pg_temp.checked(q)=a,'delete replay after physical deletion no DML');
  insert into pg_temp.receipts values('expense_delete',a);
end; $expenses$;

do $pagination_and_auth$
declare f record; s record; v jsonb; a jsonb; b jsonb; q record; req jsonb; sql text;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.subjects where label='global';
  select value into v from pg_temp.receipts where label='global_create';
  perform pg_temp.actor(f.viewer_a);
  a:=pg_temp.checked(pg_temp.rpc('listar_resultados_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_limit',1,'p_cursor',null)));
  perform pg_temp.ok(pg_temp.keys(a,array['contract_version','granja_id','group_id','items','next_cursor'])
    and jsonb_array_length(a->'items')=1 and a->>'next_cursor' is not null,'viewer paginated result page');
  perform pg_temp.assert_detail(a#>'{items,0}');
  b:=pg_temp.checked(pg_temp.rpc('listar_resultados_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_limit',1,'p_cursor',a->'next_cursor')));
  perform pg_temp.ok(jsonb_array_length(b->'items')=1 and b->'next_cursor'='null'::jsonb
    and b#>'{items,0,period_id}'<>a#>'{items,0,period_id}'
    and (a#>>'{items,0,starts_on}')::date>(b#>>'{items,0,starts_on}')::date,'ordered stable keyset identity');
  insert into pg_temp.receipts values('result_page',a);
  for q in select * from (values ('local',a->>'next_cursor'),('global','malformed')) x(label,cursor) loop
    perform pg_temp.checked(pg_temp.rpc('listar_resultados_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',f.farm_a,'p_grupo_id',(select group_id from pg_temp.subjects where label=q.label),
      'p_limit',1,'p_cursor',q.cursor)),'22023','invalid_request','cursor');
  end loop;
  perform pg_temp.checked(pg_temp.rpc('listar_resultados_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_limit',101,'p_cursor',null)),
    '22023','invalid_request','limit');
  perform pg_temp.checked(pg_temp.rpc('listar_gastos_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',v->'period_id','p_limit',1,
    'p_cursor',a->'next_cursor')),'22023','invalid_request','cursor');
  sql:=pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object('p_granja_id',f.farm_a,
    'p_operation_id',(select operation_id from pg_temp.subjects where label='global'),
    'p_request',pg_temp.create_request('global')));
  for q in select * from (values(f.viewer_a),(f.outsider),(f.owner_b),(null::uuid)) x(actor) loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.checked(sql,'42501','forbidden','granja_id');
    if q.actor is distinct from f.viewer_a then
      perform pg_temp.checked(pg_temp.rpc('obtener_resultado_postura_grupo_v1',jsonb_build_object(
        'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',v->'period_id')),
        '42501','forbidden','granja_id');
    end if;
  end loop;
  perform pg_temp.actor(f.owner_a);
  perform pg_temp.checked(pg_temp.rpc('obtener_contexto_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',(select group_id from pg_temp.subjects where label='farm_b'))),
    '42501','forbidden','group_id');
  perform pg_temp.checked(pg_temp.rpc('obtener_resultado_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',
    (select value->'period_id' from pg_temp.receipts where label='farm_b_create'))),
    '42501','forbidden','period_id');
  -- A valid token copied to a DIFFERENT authorized farm must still fail scope checks.
  perform pg_temp.actor(f.owner_b);
  perform pg_temp.checked(pg_temp.rpc('listar_resultados_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_b,'p_grupo_id',(select group_id from pg_temp.subjects where label='farm_b'),
    'p_limit',1,'p_cursor',a->'next_cursor')),'22023','invalid_request','cursor');
  perform pg_temp.actor(f.owner_a);
  perform pg_temp.checked('select economics_v2.read_group_posture_financial_result(null::uuid,null::uuid)','42501');
  perform pg_temp.checked('select economics_v2.admit_group_posture_financial_period(null::uuid,null::uuid,null::uuid,null::uuid)','42501');
  perform pg_temp.checked('select * from economics_v2.group_posture_operational_operations','42501');
end; $pagination_and_auth$;

do $write_authority_and_scopes$
declare f record; s record; v jsonb; e jsonb; a jsonb; req jsonb; q record; actor uuid;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.subjects where label='global';
  select value into v from pg_temp.receipts where label='corrected_source';
  select value into e from pg_temp.receipts where label='expense_update';
  for actor in select unnest(array[f.viewer_a,f.outsider,f.owner_b]) loop
    perform pg_temp.actor(actor);
    req:=jsonb_build_object('group_id',s.group_id,'purpose_id',f.global_posture,'period_id',v->'period_id',
      'mixture_id',s.mixture_id,'expected_source_version',v->'source_version','ends_on',current_date-2,
      'ingredients',pg_temp.ingredients(f.category_a));
    perform pg_temp.checked(pg_temp.rpc('actualizar_comida_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
      '42501','forbidden','granja_id');
    req:=jsonb_build_object('group_id',s.group_id,'period_id',v->'period_id','occurred_on',current_date,
      'amount','3','category',null,'note',null);
    perform pg_temp.checked(pg_temp.rpc('crear_gasto_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
      '42501','forbidden','granja_id');
    req:=req||jsonb_build_object('expense_id',e#>'{expense,id}','expected_expense_version',e#>'{expense,version}');
    perform pg_temp.checked(pg_temp.rpc('actualizar_gasto_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
      '42501','forbidden','granja_id');
    req:=req-array['occurred_on','amount','category','note'];
    perform pg_temp.checked(pg_temp.rpc('eliminar_gasto_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
      '42501','forbidden','granja_id');
  end loop;
  -- Different AUTHORIZED actor must not recover someone else's receipt.
  perform pg_temp.actor(f.editor_a);
  perform pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',s.operation_id,'p_request',pg_temp.create_request('global'))),
    '22023','operation_payload_conflict','operation_id');
  perform pg_temp.actor(f.owner_a);
  req:=pg_temp.create_request('global')||jsonb_build_object('mixture_id',gen_random_uuid(),
    'ingredients',pg_temp.ingredients(f.category_b));
  perform pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
    '42501','forbidden','ingredientes');
  req:=pg_temp.create_request('global')||jsonb_build_object('mixture_id',gen_random_uuid(),'extra',true);
  perform pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
    '22023','invalid_request','request');
  req:=jsonb_build_object('group_id',s.group_id,'period_id',
    (select value->'period_id' from pg_temp.receipts where label='farm_b_create'),
    'occurred_on',current_date,'amount','3','category',null,'note',null);
  perform pg_temp.checked(pg_temp.rpc('crear_gasto_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),
    '42501','forbidden','period_id');
  -- Cursor must bind expense period, not merely Group and farm.
  perform pg_temp.checked(pg_temp.rpc('listar_gastos_postura_grupo_v1',jsonb_build_object(
    'p_granja_id',f.farm_a,'p_grupo_id',s.group_id,'p_period_id',
    (select value->'period_id' from pg_temp.receipts where label='overlap_create'),
    'p_limit',1,'p_cursor',(select value->'next_cursor' from pg_temp.receipts where label='expense_page'))),
    '22023','invalid_request','cursor');
  -- Private bridge is callable only as a narrow, freshly authorized entry point.
  perform pg_temp.actor(f.viewer_a);
  a:=pg_temp.checked('select economics_v2.obtener_contexto_postura_grupo_v1_impl('||
    quote_literal(f.farm_a)||'::uuid,'||quote_literal(s.group_id)||'::uuid)');
  perform pg_temp.ok(a->>'eligibility'='eligible','authorized narrow bridge matches public context');
  perform pg_temp.actor(f.outsider);
  perform pg_temp.checked('select economics_v2.obtener_contexto_postura_grupo_v1_impl('||
    quote_literal(f.farm_a)||'::uuid,'||quote_literal(s.group_id)||'::uuid)',
    '42501','forbidden','granja_id');
end; $write_authority_and_scopes$;
reset role;
set local role anon;
select pg_temp.checked(pg_temp.rpc('obtener_contexto_postura_grupo_v1',jsonb_build_object(
  'p_granja_id',f.farm_a,'p_grupo_id',s.group_id)),'42501') from ids f cross join subjects s where s.label='global';
reset role;
set local role service_role;
select pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
  'p_granja_id',f.farm_a,'p_operation_id',s.operation_id,'p_request',pg_temp.create_request('global'))),
  '42501') from ids f cross join subjects s where s.label='global';
reset role;

-- Savepoint evidence is emitted BEFORE rollback. Check rows in rolled-back probes
-- do NOT contribute to the terminal retained-assertion count.
savepoint replay_after_evidence_change;
update public.animales set activo=false where grupo_id=(select group_id from subjects where label='global');
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.ok(pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
  'p_granja_id',f.farm_a,'p_operation_id',s.operation_id,'p_request',pg_temp.create_request('global'))))=
  (select value from receipts where label='global_create'),'frozen replay before mutable empty eligibility')
from ids f cross join subjects s where s.label='global';
do $$ begin raise notice 'GPO_PROBE_REPLAY_AFTER_EVIDENCE_CHANGE_VERIFIED_BEFORE_ROLLBACK'; end; $$;
reset role;
rollback to savepoint replay_after_evidence_change;
release savepoint replay_after_evidence_change;

savepoint revoked_membership;
delete from public.miembros_granja where granja_id=(select farm_a from ids) and user_id=(select editor_a from ids);
select pg_temp.actor(editor_a) from ids;
set local role authenticated;
select pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object('p_granja_id',f.farm_a,
  'p_operation_id',gen_random_uuid(),'p_request',pg_temp.create_request('global'))),
  '42501','forbidden','granja_id') from ids f;
do $$ begin raise notice 'GPO_PROBE_REVOKED_EDITOR_VERIFIED_BEFORE_ROLLBACK'; end; $$;
reset role;
rollback to savepoint revoked_membership;
release savepoint revoked_membership;

savepoint disabled_feature;
update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm_a from ids);
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object('p_granja_id',f.farm_a,
  'p_operation_id',s.operation_id,'p_request',pg_temp.create_request('global'))),
  '42501','forbidden','granja_id') from ids f cross join subjects s where s.label='global';
do $$ begin raise notice 'GPO_PROBE_DISABLED_FLAG_BEFORE_RECEIPT_VERIFIED_BEFORE_ROLLBACK'; end; $$;
reset role;
rollback to savepoint disabled_feature;
release savepoint disabled_feature;

-- Inject failure at admission and at LAST receipt persistence. Both must undo ALL
-- food/header/component/prior-source-close/native-period/receipt changes together.
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
do $late_faults$
declare f record; target text; req jsonb; before_state jsonb;
begin
  select * into f from pg_temp.ids;
  for target in select unnest(array['economics_v2.group_posture_financial_periods',
    'economics_v2.group_posture_operational_operations']) loop
    req:=pg_temp.create_request('global')||jsonb_build_object('mixture_id',gen_random_uuid(),'starts_on',current_date-1);
    before_state:=pg_temp.state(); perform set_config('gpo.fault',target,true);
    perform pg_temp.checked(pg_temp.rpc('crear_comida_postura_grupo_v1',jsonb_build_object(
      'p_granja_id',f.farm_a,'p_operation_id',gen_random_uuid(),'p_request',req)),'ZF001',null,null,false);
    perform set_config('gpo.fault','',true);
    perform pg_temp.ok(pg_temp.state()=before_state,'late fault full transaction rollback including previous active source');
  end loop;
end; $late_faults$;
reset role;

-- No new financial destination/population activation: observe unrelated ledger rows.
-- Each admin mutation refusal uses a subtransaction and does not invoke business APIs
-- under postgres. Global purpose is now referenced from BOTH farms.
do $immutability$
declare f record; s record; q record; before_state jsonb; seen text;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.subjects where label='global';
  for q in select * from (values
    (format('update public.cat_proposito_animal set codigo_calculo=''carne'' where id=%L::uuid',f.global_posture)),
    (format('update public.cat_proposito_animal set granja_id=%L::uuid where id=%L::uuid',f.farm_a,f.global_posture)),
    (format('delete from public.cat_proposito_animal where id=%L::uuid',f.global_posture)),
    (format('update public.mezcla set fecha_inicio=current_date-9 where id=%L::uuid',s.mixture_id)),
    (format('delete from public.mezcla where id=%L::uuid',s.mixture_id)),
    (format('update economics_v2.group_posture_financial_periods set purpose_id=%L::uuid where mixture_id=%L::uuid',f.local_posture,s.mixture_id))) x(sql) loop
    before_state:=pg_temp.state(); seen:=null;
    begin execute q.sql;
    exception when others then get stacked diagnostics seen=returned_sqlstate; end;
    perform pg_temp.ok(seen='23514' and pg_temp.state()=before_state,'immutable source/period/global metadata binding');
  end loop;
end; $immutability$;

do $terminal$
declare n bigint; protected_after jsonb;
begin
  select coalesce(jsonb_object_agg(key,value),'{}'::jsonb) into protected_after
  from jsonb_each(pg_temp.state()) where key not in ('public.mezcla','public.comida','public.mezcla_comida',
    'public.recoleccion_huevo','public.venta_huevo','group_feed_integrity.fences',
    'economics_v2.group_posture_financial_periods','economics_v2.group_posture_financial_expenses',
    'economics_v2.group_posture_operational_operations');
  perform pg_temp.ok(protected_after=(select value from pg_temp.protected_before),
    'all other rows/sequences unchanged: legacy expenses, MEAT, Ornamental, Cycles, population, scenarios');
  select count(*) into n from pg_temp.checks;
  raise notice 'GROUP_POSTURE_OPERATIONAL_API_ALL_RETAINED_ASSERTIONS_REACHED count=%; savepoint probes have separate markers; rollback follows',n;
  -- A reached marker is human execution evidence only. It does NOT prove concurrency,
  -- HTTP/PostgREST behavior, Flutter UI, or independent review. Never reuse MEAT footer.
end; $terminal$;
rollback;
