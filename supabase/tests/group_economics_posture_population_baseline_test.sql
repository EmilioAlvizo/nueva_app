begin;

-- AUTHOR ONLY: human reviews/runs this WHOLE file in an isolated Sandbox as postgres.
-- No execution, installation, RED/GREEN, independent review or production consent claimed.
-- HARD800 forecast: fixture<=460 + COMPLETE future implementation340; no prior exception.
-- Reserve340: table/constraints/indexes/RLS/table ACL65; admission70; complete derivation/
-- immutable guard110; shared live-actor helper35; canonical dependency17; error dependency8;
-- function owners/ACL/triggers/comments20; slack15. All bodies/declarations are charged.
-- Dependencies charged, NOT installed: 20261002203000:2-9 error8, :30-46 canonical17.
-- Existing writer actor :11-27 requires membership; do NOT reuse it for actual-owner OR
-- owner/editor authorization. New assert_group_posture_population_actor(uuid) RETURNS uuid:
-- postgres VOLATILE INVOKER, empty path; auth.uid + live farm.owner_id OR owner/editor
-- membership AND enabled flag. No JWT metadata authorization. Recheck after lock waits.
-- EXACT NEW SIGNATURE: economics_v2.admit_group_posture_population_baseline(
-- p_granja_id uuid,p_group_id uuid,p_purpose_id uuid,p_operation_id uuid) RETURNS jsonb.
-- postgres VOLATILE SECURITY INVOKER, search_path='', TimeZone='UTC'; no defaults/overloads.
-- No caller dates/counts/roster, Cycle, mixture, financial-period or occupancy input/lookup.
-- Return EXACT11 = complete stored row of economics_v2.group_posture_population_baselines:
-- id uuid PK; operation_id uuid globally UNIQUE; granja_id/group_id/purpose_id uuid;
-- actor_id uuid; observed_on date; observed_at timestamptz; bird_count integer;
-- source_snapshot jsonb; source_digest text. ALL NOT NULL; UNIQUE(granja_id,group_id,purpose_id).
-- Farm FK; composite (granja_id,group_id)/(granja_id,purpose_id) same-farm FKs; actor FK
-- auth.users(id), all NO ACTION/RESTRICT (never cascade). Index purpose pair and actor;
-- scope unique covers Group/farm. Server UUID, clocks, count, provenance, never sequences.
-- FORCE RLS, postgres owner, zero policies; no PUBLIC/anon/authenticated/service_role ACL.
-- Guard guard_group_posture_population_baseline() RETURNS trigger: postgres VOLATILE
-- INVOKER, empty path, UTC. BEFORE INSERT row derives ALL non-input fields from sources;
-- reject any supplied derived field23514/invariant_violation/baseline_id/input id (or null).
-- BEFORE UPDATE/DELETE row and BEFORE TRUNCATE statement always refuse same typed error
-- (TRUNCATE entity null). No GUC/depth bypass. Privileged DDL can remove guards: NOT
-- superuser-proof. Authorized direct postgres INSERT of four input fields has identical
-- server derivation, not a second unvalidated import path. No source-table triggers needed.
-- New admission: READ COMMITTED only; otherwise40001/stale_write/granja_id/input.
-- Serialize operation and scope (deterministic operation lock then farm lock), reauthorize;
-- one statement snapshot builds COMPLETE current Group/purpose and ordered actual birds.
-- Group and its animal type must be same-farm; purpose must be current same-farm postura.
-- Candidates: a.grupo_id=Group AND a.proposito_id=purpose AND a.activo IS TRUE.
-- Do NOT farm-filter candidates silently: selected foreign farm/type mismatch refuses
-- 42501/forbidden/animal_id/animal UUID. Holdings/inactive/other purposes are excluded.
-- No acquisition-date filter or entry inference: acquisition is provenance, NOT joined_on.
-- Snapshot EXACT4: source_version='group-posture-population-baseline.v1',group,purpose,
-- animals. Named rows COMPLETE to_jsonb rows; animals ordered by UUID, empty = [].
-- Recursive numeric trim_scale via existing canonical dependency; timestamptz UTC +00:00,
-- same convention as 20261021140000. source_digest=lower hex SHA256(UTF8(snapshot::text)).
-- Guard derives id=server UUID, actor_id=authorized auth.uid(), observed_on=current_date
-- in UTC, observed_at=finite server clock_timestamp(), bird_count=array length >=0.
-- CHECKs: finite date/clock, nonnegative count, object snapshot/array animals, count match,
-- version and lowercase 64-hex digest; guard establishes full source/digest consistency.
-- Replay: live farm authorization FIRST; same operation+exact three scope IDs returns
-- ORIGINAL full stored row with ZERO DML, even another authorized actor/current metadata
-- or roster change. No revalidation/recomputation of historical source on stored replay.
-- Authorized reused operation/different scope23514/operation_conflict/operation_id/input.
-- Different operation/same scope23514/baseline_conflict/group_id/input. No second origin.
-- Otherwise null arguments22023/invalid_request/argument/null (actor check first);
-- missing/foreign Group/purpose42501/forbidden/reference/input; nonpostura22023/
-- invalid_request/purpose_id/input. Null actor/unauthorized/disabled42501/forbidden/
-- granja_id/input; authorized null farm22023/invalid_request/granja_id/null.
-- All business errors use existing writer message and exact4 DETAIL keys: contract_version
-- group-economics.forward.v3,code,field,entity_id. Native client ACL errors only SQLSTATE.
-- This is an observation at T ONLY, NOT continuous tracking, joined-on history, interval
-- coverage, financial-close clipping or public activation. Future journal needs canonical
-- mutations captured/refused; uncovered past remains typed unavailable, never zero/shortened.
-- Existing data retained, never imported/backfilled/deleted. No coverage endpoint here.
-- Research: initial animal schema 20260716185716:182-207; legacy bird-days
-- 20260923160000:204-222; finance 20261021130000; source digest 20261021140000:156-165.
-- First new call below is uncaught and named/typed; HUMAN expected first RED is42883.
-- No proposed-table regclass/schema inspection precedes that call.

set local timezone='UTC';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() posture,gen_random_uuid() posture2,
  gen_random_uuid() meat,gen_random_uuid() posture_b,gen_random_uuid() operation;
create temp table scopes as select label,gen_random_uuid() group_id,gen_random_uuid() operation_id
from unnest(array['populated','empty','editor','foreign','fault','dirty']) label;
create temp table birds as select label,gen_random_uuid() animal_id from
unnest(array['active1','active2','inactive','wrongpurpose','holding','foreign','editor','dirty']) label;
create temp table assertions(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void
language plpgsql set search_path='' as $$
begin
  if p_ok is distinct from true then raise exception '%',p_label; end if;
  insert into pg_temp.assertions values(p_label);
end; $$;
create function pg_temp.actor(p_actor uuid) returns void language plpgsql set search_path='' as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'role','authenticated')::text,true);
end; $$;
-- Full physical JSON and sequences, plus metadata; equality is sequential/isolation-only.
create function pg_temp.state(p_skip_baselines boolean default false) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; v_rows jsonb; v_result jsonb:='{}';
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity')
      or (n.nspname='auth' and c.relname='users')) and c.relkind in ('r','p','S')
      and (not p_skip_baselines or c.relname<>'group_posture_population_baselines')
    order by n.nspname,c.relname loop
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into v_rows;
    else
      execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]''::jsonb) from %I.%I r',t.nspname,t.relname) into v_rows;
    end if;
    v_result:=v_result||jsonb_build_object(t.nspname||'.'||t.relname,v_rows);
  end loop;
  -- Exclude temporary fixture objects: CREATE TEMP AS must not falsify business equality.
  for t in select * from (values
    ('pg_namespace','r.nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')'),
    ('pg_class','r.relnamespace in (select oid from pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth''))'),
    ('pg_proc','r.pronamespace in (select oid from pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth''))'),
    ('pg_attribute','r.attrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')))'),
    ('pg_constraint','r.connamespace in (select oid from pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth''))'),
    ('pg_trigger','r.tgrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')))'),
    ('pg_policy','true'),('pg_index','r.indrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')))'),
    ('pg_description','r.objoid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')))')) x(catalog,predicate) loop
    execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]''::jsonb) from pg_catalog.%I r where %s',t.catalog,t.predicate) into v_rows;
    v_result:=v_result||jsonb_build_object('catalog.'||t.catalog,v_rows);
  end loop;
  return v_result;
end; $$;
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture','posture-population-baseline','marker',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Population baseline A',owner_a from ids
union all select farm_b,owner_b,'Population baseline B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Population type A',owner_a from ids
union all select type_b,farm_b,'Population type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select p,farm_a,'Population purpose '||p::text,case when p=meat then 'carne' else 'postura' end,owner_a
from ids cross join lateral unnest(array[posture,posture2,meat]) p
union all select posture_b,farm_b,'Foreign posture','postura',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select group_id,case when label='foreign' then farm_b else farm_a end,
  case when label='foreign' then type_b else type_a end,'Population '||label,
  case when label='foreign' then owner_b else owner_a end from ids cross join scopes;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,
  fecha_adquisicion,costo_adquisicion,activo,created_by,notas)
select b.animal_id,case when b.label='foreign' then f.farm_b else f.farm_a end,
  case when b.label='foreign' then f.type_b else f.type_a end,
  case when b.label='holding' then null else s.group_id end,
  case when b.label='wrongpurpose' then f.meat when b.label='foreign' then f.posture_b else f.posture end,
  current_date-30,12.500,b.label<>'inactive',case when b.label='foreign' then f.owner_b else f.owner_a end,b.label
from ids f cross join birds b join scopes s on s.label=case
  when b.label in ('foreign','editor','dirty') then b.label else 'populated' end
order by b.animal_id desc;
select pg_temp.ok(current_user='postgres','human owner-controlled private admission role');
select pg_temp.actor(owner_a) from ids;
set constraints all immediate;
create temp table before_first as select pg_temp.state(true) value,pg_temp.state() full_value,clock_timestamp() started;
create temp table first_admission as
select economics_v2.admit_group_posture_population_baseline(p_granja_id=>f.farm_a::uuid,
  p_group_id=>s.group_id::uuid,p_purpose_id=>f.posture::uuid,p_operation_id=>f.operation::uuid) result
from ids f cross join scopes s where s.label='populated';
select pg_temp.ok(pg_temp.state(true)=b.value,'first admission only adds baseline; all business/auth/metadata/sequences preserved') from before_first b;
select pg_temp.ok((select coalesce(jsonb_agg(to_jsonb(x) order by to_jsonb(x)::text),'[]'::jsonb)
  from economics_v2.group_posture_population_baselines x where x.id<>(a.result->>'id')::uuid)=
  b.full_value->'economics_v2.group_posture_population_baselines','first admission adds exactly its row, preserves existing baselines')
from first_admission a cross join before_first b;

-- Proposed schema references and metadata inspection start ONLY after first named call.
create function pg_temp.call_sql(p_farm uuid,p_group uuid,p_purpose uuid,p_op uuid) returns text
language sql set search_path='' as $$
  select format('select economics_v2.admit_group_posture_population_baseline(p_granja_id=>%L::uuid,p_group_id=>%L::uuid,p_purpose_id=>%L::uuid,p_operation_id=>%L::uuid)',p_farm,p_group,p_purpose,p_op);
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_code text default null,
  p_field text default null,p_entity uuid default null,p_no_dml boolean default true,
  p_role text default null) returns jsonb language plpgsql set search_path='' as $$
declare v_before jsonb; v_result jsonb; v_state text; v_detail text; v_message text;
begin
  v_before:=pg_temp.state();
  perform set_config('gppb.block_dml',p_no_dml::text,true);
  if p_role is not null then execute format('set local role %I',p_role); end if;
  begin execute p_sql into v_result;
  exception when others then
    get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail,v_message=message_text;
    if p_state is null then raise; end if;
  end;
  reset role;
  perform set_config('gppb.block_dml','false',true);
  perform pg_temp.ok(v_state is not distinct from p_state,format('SQLSTATE expected=%s actual=%s; SQL=%s; message=%s; detail=%s',coalesce(p_state,'success'),coalesce(v_state,'success'),p_sql,v_message,v_detail));
  if p_state is not null or p_no_dml then
    perform pg_temp.ok(pg_temp.state()=v_before,'exact full state/sequences/metadata unchanged or restored');
  end if;
  if p_code is not null then
    perform pg_temp.ok(v_message='Invalid Group writer request' and v_detail::jsonb=
      jsonb_build_object('contract_version','group-economics.forward.v3','code',p_code,
        'field',p_field,'entity_id',p_entity),'exact typed refusal envelope');
  end if;
  return v_result;
end; $$;
create function pg_temp.instrument() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('gppb.block_dml',true)='true' then
    raise exception using errcode='ZD001',message='Unexpected persistent DML attempt';
  end if;
  if tg_table_name='group_posture_population_baselines' and tg_op='INSERT'
    and current_setting('gppb.fault',true)=tg_when then
    raise exception using errcode='ZF001',message='Injected baseline persistence fault';
  end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname in ('public','economics_v2','group_feed_integrity') and c.relkind in ('r','p') loop
    execute format('create trigger gppb_no_dml before insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.instrument()',t.nspname,t.relname);
  end loop;
end; $observers$;
create trigger gppb_fault_after after insert on economics_v2.group_posture_population_baselines
for each statement execute function pg_temp.instrument();
-- GUCs instrument faults/attempts ONLY. They never authorize production admission.
create function pg_temp.canonical(p_value jsonb) returns jsonb
language plpgsql immutable set search_path='' as $$
declare v_result jsonb;
begin
  case jsonb_typeof(p_value)
    when 'number' then return to_jsonb(trim_scale((p_value #>> '{}')::numeric));
    when 'object' then select coalesce(jsonb_object_agg(key,pg_temp.canonical(value)),'{}'::jsonb) into v_result from jsonb_each(p_value);
    when 'array' then select coalesce(jsonb_agg(pg_temp.canonical(value) order by n),'[]'::jsonb)
      into v_result from jsonb_array_elements(p_value) with ordinality a(value,n);
    else return p_value;
  end case;
  return v_result;
end; $$;
create function pg_temp.assert_row(p_result jsonb,p_farm uuid,p_group uuid,p_purpose uuid,
  p_op uuid,p_actor uuid,p_count integer) returns void language plpgsql set search_path='' set timezone='UTC' as $$
declare v_snapshot jsonb; v_expected jsonb;
begin
  select pg_temp.canonical(jsonb_build_object('source_version','group-posture-population-baseline.v1',
    'group',to_jsonb(g),'purpose',to_jsonb(p),'animals',(select coalesce(jsonb_agg(to_jsonb(a) order by a.id),'[]'::jsonb)
      from public.animales a where a.grupo_id=g.id and a.proposito_id=p.id and a.activo)))
  into v_snapshot from public.grupos g cross join public.cat_proposito_animal p where g.id=p_group and p.id=p_purpose;
  v_expected:=jsonb_build_object('id',p_result->'id','operation_id',p_op,'granja_id',p_farm,
    'group_id',p_group,'purpose_id',p_purpose,'actor_id',p_actor,'observed_on',current_date,
    'observed_at',p_result->'observed_at','bird_count',p_count,'source_snapshot',v_snapshot,
    'source_digest',encode(sha256(convert_to(v_snapshot::text,'UTF8')),'hex'));
  perform pg_temp.ok(p_result=v_expected and (p_result->>'id')::uuid is not null
    and (p_result->'source_snapshot')::text=v_snapshot::text,'exact11 server identity, full ordered canonical source and independent digest');
  perform pg_temp.ok(exists(select 1 from economics_v2.group_posture_population_baselines b
    where b.id=(p_result->>'id')::uuid and to_jsonb(b)=p_result),'return equals complete persisted row');
  perform pg_temp.ok(isfinite((p_result->>'observed_at')::timestamptz)
    and (p_result->>'observed_at')::timestamptz between (select started from pg_temp.before_first) and clock_timestamp(),
    'bounded finite server observation clock; acquisition never becomes origin');
end; $$;
select pg_temp.assert_row(a.result,f.farm_a,s.group_id,f.posture,f.operation,f.owner_a,2)
from first_admission a cross join ids f cross join scopes s where s.label='populated';

do $admissions$ declare f record; s record; q record; v_result jsonb; v_before jsonb; v_first jsonb; v_sql text; v_rows jsonb;
begin
  select * into f from pg_temp.ids; select result into v_first from pg_temp.first_admission;
  select * into s from pg_temp.scopes where label='populated';
  v_sql:=pg_temp.call_sql(f.farm_a,s.group_id,f.posture,f.operation);
  perform pg_temp.ok(pg_temp.checked(v_sql)=v_first,'owner stored replay zero DML');
  perform pg_temp.actor(f.editor_a);
  perform pg_temp.ok(pg_temp.checked(v_sql)=v_first,'authorized editor replay retains original actor and clocks');
  perform pg_temp.actor(f.owner_a);
  for q in select * from (values
    (null::uuid,s.group_id,f.posture,f.operation,'22023','invalid_request','granja_id',null::uuid),
    (f.farm_a,null::uuid,f.posture,f.operation,'22023','invalid_request','group_id',null::uuid),
    (f.farm_a,s.group_id,null::uuid,f.operation,'22023','invalid_request','purpose_id',null::uuid),
    (f.farm_a,s.group_id,f.posture,null::uuid,'22023','invalid_request','operation_id',null::uuid),
    (f.farm_a,s.group_id,f.posture,gen_random_uuid(),'23514','baseline_conflict','group_id',s.group_id),
    (f.farm_a,s.group_id,f.posture2,f.operation,'23514','operation_conflict','operation_id',f.operation),
    (f.farm_a,(select group_id from pg_temp.scopes where label='empty'),f.posture,f.operation,'23514','operation_conflict','operation_id',f.operation),
    (f.farm_b,s.group_id,f.posture,f.operation,'42501','forbidden','granja_id',f.farm_b)) x(farm,g,p,op,state,code,field,entity) loop
    perform pg_temp.checked(pg_temp.call_sql(q.farm,q.g,q.p,q.op),q.state,q.code,q.field,q.entity);
  end loop;
  for s in select * from pg_temp.scopes where label in ('empty','editor','foreign') order by label loop
    perform pg_temp.actor(case when s.label='foreign' then f.owner_b when s.label='editor' then f.editor_a else f.owner_a end);
    v_before:=pg_temp.state(true);
    select coalesce(jsonb_agg(to_jsonb(x) order by to_jsonb(x)::text),'[]'::jsonb) into v_rows from economics_v2.group_posture_population_baselines x;
    v_result:=pg_temp.checked(pg_temp.call_sql(case when s.label='foreign' then f.farm_b else f.farm_a end,
      s.group_id,case when s.label='foreign' then f.posture_b else f.posture end,s.operation_id),null,null,null,null,false);
    perform pg_temp.ok(pg_temp.state(true)=v_before,'only one baseline added; business metadata sequences preserved');
    perform pg_temp.ok((select coalesce(jsonb_agg(to_jsonb(x) order by to_jsonb(x)::text),'[]'::jsonb)
      from economics_v2.group_posture_population_baselines x where x.id<>(v_result->>'id')::uuid)=v_rows,'all other baselines exactly preserved');
    perform pg_temp.assert_row(v_result,case when s.label='foreign' then f.farm_b else f.farm_a end,s.group_id,
      case when s.label='foreign' then f.posture_b else f.posture end,s.operation_id,
      case when s.label='foreign' then f.owner_b when s.label='editor' then f.editor_a else f.owner_a end,
      case when s.label='empty' then 0 else 1 end);
  end loop;
  -- Authorized cross-farm operation reuse must conflict, never replay another farm's row.
  select * into s from pg_temp.scopes where label='foreign'; perform pg_temp.actor(f.owner_b);
  perform pg_temp.checked(pg_temp.call_sql(f.farm_b,s.group_id,f.posture_b,f.operation),'23514','operation_conflict','operation_id',f.operation);
  for q in select * from (values(f.viewer_a),(f.owner_b),(null::uuid)) x(actor) loop
    perform pg_temp.actor(q.actor); perform pg_temp.checked(v_sql,'42501','forbidden','granja_id',f.farm_a);
  end loop;
  perform pg_temp.actor(f.owner_a);
  select * into s from pg_temp.scopes where label='populated';
  v_result:=pg_temp.checked(pg_temp.call_sql(f.farm_a,s.group_id,f.posture2,s.operation_id),null,null,null,null,false);
  perform pg_temp.assert_row(v_result,f.farm_a,s.group_id,f.posture2,s.operation_id,f.owner_a,0);
  perform pg_temp.ok(v_result->>'id'<>v_first->>'id','another pinned posture purpose has its own empty origin');
  v_before:=pg_temp.state();
  begin
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.owner_a;
    perform pg_temp.ok(pg_temp.checked(v_sql)=v_first,'actual farm owner requires no duplicate membership');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  for q in select unnest(array['flag','revoked_editor','source_change']) mode loop
    begin
      if q.mode='flag' then update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a;
      elsif q.mode='revoked_editor' then
        delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.editor_a;
        perform pg_temp.actor(f.editor_a);
      else
        update public.animales set activo=false,fecha_adquisicion=current_date-5,notas='Changed after observation'
          where id=(select animal_id from pg_temp.birds where label='active1');
        update public.animales set grupo_id=(select group_id from pg_temp.scopes where label='empty'),proposito_id=f.posture2
          where id=(select animal_id from pg_temp.birds where label='active2');
        update public.grupos set nombre='Renamed after observation' where id=(v_first->>'group_id')::uuid;
        update public.cat_proposito_animal set nombre='Renamed purpose' where id=f.posture;
      end if;
      if q.mode='source_change' then
        perform set_config('TimeZone','Pacific/Auckland',true);
        perform pg_temp.ok(pg_temp.checked(v_sql)=v_first,'stored provenance survives actual edits and caller timezone; NOT journal proof');
        perform set_config('TimeZone','UTC',true);
      else perform pg_temp.checked(v_sql,'42501','forbidden','granja_id',f.farm_a); end if;
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.ok(pg_temp.state()=v_before,'authorization/source probe restored');
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $admissions$;

-- Source validation runs in BEFORE INSERT ROW: allow attempts, still require exact rollback on every refusal.
do $validation_and_atomicity$ declare f record; s record; q record; v_before jsonb; v_sql text; v_bad uuid;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.scopes where label='fault';
  for q in select * from (values
    (gen_random_uuid(),f.posture,'42501','forbidden','group_id'),
    ((select group_id from pg_temp.scopes where label='foreign'),f.posture,'42501','forbidden','group_id'),
    (s.group_id,gen_random_uuid(),'42501','forbidden','purpose_id'),
    (s.group_id,f.posture_b,'42501','forbidden','purpose_id'),
    (s.group_id,f.meat,'22023','invalid_request','purpose_id')) x(g,p,state,code,field) loop
    perform pg_temp.checked(pg_temp.call_sql(f.farm_a,q.g,q.p,s.operation_id),q.state,q.code,q.field,
      case when q.field='group_id' then q.g else q.p end,false);
  end loop;
  v_sql:=pg_temp.call_sql(f.farm_a,s.group_id,f.posture,s.operation_id); v_before:=pg_temp.state();
  for q in select unnest(array['BEFORE','AFTER']) phase loop
    perform set_config('gppb.fault',q.phase,true);
    perform pg_temp.checked(v_sql,'ZF001',null,null,null,false);
    perform set_config('gppb.fault','',true);
    perform pg_temp.ok(pg_temp.state()=v_before,'fault leaves no partial header/provenance/sequence effects: '||q.phase);
  end loop;
  select * into s from pg_temp.scopes where label='dirty';
  select animal_id into v_bad from pg_temp.birds where label='dirty';
  for q in select unnest(array['animal_farm','animal_type','group_type']) mode loop
    begin
      if q.mode='animal_farm' then update public.animales set granja_id=f.farm_b where id=v_bad;
      elsif q.mode='animal_type' then update public.animales set tipo_animal_id=f.type_b where id=v_bad;
      else update public.grupos set tipo_animal_id=f.type_b where id=s.group_id; end if;
      perform pg_temp.checked(pg_temp.call_sql(f.farm_a,s.group_id,f.posture,s.operation_id),'42501','forbidden',
        case when q.mode='group_type' then 'group_id' else 'animal_id' end,
        case when q.mode='group_type' then s.group_id else v_bad end,false);
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.ok(pg_temp.state()=v_before,'real schema-permitted foreign candidate cannot disappear silently');
  end loop;
end; $validation_and_atomicity$;

do $schema_and_privacy$ declare f record; b record; q record; p record; v_oid oid; v_sql text;
begin
  select * into f from pg_temp.ids; select * into b from economics_v2.group_posture_population_baselines where operation_id=f.operation;
  v_oid:='economics_v2.group_posture_population_baselines'::regclass;
  perform pg_temp.ok((select count(*)=11 from pg_attribute where attrelid=v_oid and attnum>0 and not attisdropped),'exact11 stored columns');
  for q in select * from (values('id','uuid'),('operation_id','uuid'),('granja_id','uuid'),('group_id','uuid'),
    ('purpose_id','uuid'),('actor_id','uuid'),('observed_on','date'),('observed_at','timestamp with time zone'),
    ('bird_count','integer'),('source_snapshot','jsonb'),('source_digest','text')) x(field,kind) loop
    perform pg_temp.ok(exists(select 1 from pg_attribute where attrelid=v_oid and attname=q.field and attnotnull
      and format_type(atttypid,atttypmod)=q.kind),'exact nonnullable type: '||q.field);
    perform pg_temp.checked(format('update economics_v2.group_posture_population_baselines set %I=%I where id=%L',q.field,q.field,b.id),
      '23514','invariant_violation','baseline_id',b.id,false);
  end loop;
  perform pg_temp.checked(format('delete from economics_v2.group_posture_population_baselines where id=%L',b.id),'23514','invariant_violation','baseline_id',b.id,false);
  perform pg_temp.checked('truncate economics_v2.group_posture_population_baselines','23514','invariant_violation','baseline_id',null,false);
  perform pg_temp.checked(format('insert into economics_v2.group_posture_population_baselines select * from economics_v2.group_posture_population_baselines where id=%L',b.id),
    '23514','invariant_violation','baseline_id',b.id,false);
  perform pg_temp.checked(format('insert into economics_v2.group_posture_population_baselines(granja_id,group_id,purpose_id,operation_id,observed_on) values(%L,%L,%L,%L,current_date-1)',
    f.farm_a,(select group_id from pg_temp.scopes where label='fault'),f.posture,gen_random_uuid()),'23514','invariant_violation','baseline_id',null,false);
  perform pg_temp.ok((select relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity from pg_class where oid=v_oid)
    and not exists(select 1 from pg_policy where polrelid=v_oid),'postgres private FORCE RLS without policies');
  for q in select * from (values('p','PRIMARY KEY (id)'),('u','UNIQUE (operation_id)'),('u','UNIQUE (granja_id, group_id, purpose_id)')) x(kind,definition) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint where conrelid=v_oid and contype::text=q.kind
      and pg_get_constraintdef(oid)=q.definition),'required identity uniqueness: '||q.definition);
  end loop;
  for q in select * from (values('granja_id','public.granjas','id'),('granja_id, group_id','public.grupos','granja_id, id'),
    ('granja_id, purpose_id','public.cat_proposito_animal','granja_id, id'),('actor_id','auth.users','id')) x(fields,parent,refs) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint where conrelid=v_oid and contype='f' and confrelid=q.parent::regclass
      and confdeltype in ('a','r') and confupdtype in ('a','r') and pg_get_constraintdef(oid) like
      'FOREIGN KEY ('||q.fields||') REFERENCES %('||q.refs||')%'),'noncascading actual identity FK: '||q.fields);
  end loop;
  for q in select * from (values('admit_group_posture_population_baseline(uuid,uuid,uuid,uuid)','jsonb'),
    ('assert_group_posture_population_actor(uuid)','uuid'),('guard_group_posture_population_baseline()','trigger')) x(signature,result_type) loop
    select * into strict p from pg_proc where oid=('economics_v2.'||q.signature)::regprocedure;
    perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile='v' and not p.proretset
      and p.prorettype=q.result_type::regtype and p.proconfig @> array['search_path=""'] and p.pronargdefaults=0
      and not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a where a.grantee=0),'private invoker metadata/PUBLIC ACL: '||q.signature);
    if q.result_type='jsonb' then
      perform pg_temp.ok(p.proargnames=array['p_granja_id','p_group_id','p_purpose_id','p_operation_id']::text[]
        and p.proconfig @> array['TimeZone=UTC'],'exact admission names and UTC');
    end if;
    if q.result_type='trigger' then perform pg_temp.ok(p.proconfig @> array['TimeZone=UTC'],'guard canonical UTC'); end if;
    perform pg_temp.ok((select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace
      and proname=p.proname),'no alternate overload: '||p.proname);
    for v_sql in select unnest(array['anon','authenticated','service_role']) loop
      perform pg_temp.ok(not has_function_privilege(v_sql,p.oid,'EXECUTE') and not has_table_privilege(v_sql,v_oid,
        'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'),'all client function/table access denied: '||v_sql);
    end loop;
  end loop;
  perform pg_temp.ok(not exists(select 1 from pg_class c,lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
    where c.oid=v_oid and a.grantee=0),'no PUBLIC table ACL');
  for q in select * from (values(31),(34)) x(kind) loop
    perform pg_temp.ok((select count(*)=1 from pg_trigger where tgrelid=v_oid and not tgisinternal and tgenabled='O'
      and tgtype=q.kind and tgqual is null and tgattr::text='' and tgfoid='economics_v2.guard_group_posture_population_baseline()'::regprocedure),
      'complete immutable row/statement guard binding: '||q.kind);
  end loop;
  for v_sql in select unnest(array['anon','authenticated','service_role']) loop
    perform pg_temp.checked(pg_temp.call_sql(f.farm_a,b.group_id,f.posture,f.operation),'42501',null,null,null,true,v_sql);
    for q in select unnest(array['select to_jsonb(b) from economics_v2.group_posture_population_baselines b',
      'insert into economics_v2.group_posture_population_baselines default values',
      'update economics_v2.group_posture_population_baselines set bird_count=0',
      'delete from economics_v2.group_posture_population_baselines','truncate economics_v2.group_posture_population_baselines']) sql loop
      perform pg_temp.checked(q.sql,'42501',null,null,null,true,v_sql);
    end loop;
  end loop;
  set constraints all immediate;
end; $schema_and_privacy$;
select jsonb_build_object('result','fixture_reached_end','fixture','posture-population-baseline',
  'marker',f.marker,'ids',to_jsonb(f),'scopes',(select jsonb_agg(to_jsonb(s) order by label) from scopes s),
  'birds',(select jsonb_agg(to_jsonb(b) order by label) from birds b),'assertion_count',(select count(*) from assertions),
  'proof_scope','private_posture_population_baseline_only','cleanup','ROLLBACK; IDs for read-only absence checks, never cleanup DELETEs',
  'continuous_tracking_proven',false,'full_projection_proven',false,'history_imported',false,
  'public_activation_proven',false,'http_tested',false,'production_integrated',false,
  'concurrency_proven',false,'locking_evidence','sequential_only','independent_review','pending') evidence from ids f;
rollback;
