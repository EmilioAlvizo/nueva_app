begin;
-- HUMAN isolated Sandbox, WHOLE BEGIN/ROLLBACK; AUTHOR ONLY, NOT executed or installed.
-- Proposed contract, not migration consent. First new call must produce uncaught 42883 RED.
-- MAX1200 WHOLE unit: fixture cap514 + complete runtime550 + coupled regressions70
-- + contingency40 + reused error/writer dependency26 =1200. No uncharged helpers/DDL.
-- Runtime550 allocation: table/view75, storage guard95, metadata guard85,
-- open/close120, read/list95, triggers/owners/RLS/ACL/comments80. Forecast, not actual.
-- Existing raise_group_writer_error/assert_group_writer_actor cost26; no copied stack.
-- PROPOSED table economics_v2.group_financial_periods EXACT10 columns:
-- id,granja_id,group_id,purpose_id uuid; starts_on date; production_closed_on date NULL;
-- created_at,updated_at timestamptz; created_by,updated_by uuid. Other columns NOT NULL.
-- Server UUID/actor/UTC clocks derived by guard; insert accepts only farm/Group/purpose/start.
-- PK id; farm FK; composite (granja_id,group_id)/(granja_id,purpose_id) noncascade FKs.
-- Actor FKs auth.users; finite nonfuture start; finite start<=close<=UTC today;
-- close+1 finite and representable (reject overflow22023 before arithmetic). No overlap ban.
-- Status/end/policy NOT authoritative columns: derived from the single nullable close.
-- New private VIEW economics_v2.group_financial_period_identities, UNION ALL, PG>=15
-- security_invoker=true; no security_barrier required: closed ACL, no client predicate API.
-- Existing group_posture_financial_periods remains sole posture identity/rowtype/FK authority.
-- No copies/backfill/shadow posture rows; occupancy NOT a financial source; view NOT FK target.
-- EXACT13 common fields: source_kind,period_id,stable_key,granja_id,group_id,purpose_id,
-- policy_code,starts_on,production_closed_on,ends_on,status,created_at,updated_at.
-- source_kind posture_financial_period/native_financial_period; stable_key=source_kind||':'||id::text.
-- posture policy posture_mixture.v1 projects original11 except mixture_id and id->period_id;
-- native policy explicit_group_period.v1, status open|production_closed, ends_on=close+1 exclusive.
-- Keys ALWAYS (source_kind,period_id); UUID collisions across stores are legal, not forged here.
-- All four functions below RETURNS jsonb, economics_v2 private postgres SECURITY INVOKER,
-- search_path='', timezone='UTC', required arguments, no defaults/overloads/client EXECUTE:
-- open_group_financial_period(p_granja_id uuid,p_group_id uuid,p_purpose_id uuid,p_starts_on date)
-- close_group_financial_period(p_granja_id uuid,p_period_id uuid,
--   p_expected_updated_at timestamptz,p_production_closed_on date)
-- read_group_financial_period_identity(p_granja_id uuid,p_source_kind text,p_period_id uuid)
-- list_group_financial_period_identities(p_granja_id uuid,p_limit integer,
--   p_cursor_starts_on date,p_cursor_source_kind text,p_cursor_period_id uuid).
-- Open/close VOLATILE return EXACT13 persisted common row after full physical readback;
-- read/list STABLE, live owner/editor/viewer + flag. Writes live owner/editor + flag.
-- Repeat open creates NEW identity (no operation ID/dedup claim); explicit overlap allowed.
-- Close token checked in UPDATE WHERE, mismatch40001/stale_write/period_id; correct-token
-- repeat close23514/closed_period_immutable/period_id. First closure immutable; no reopen/retime.
-- Raw owner close guard validates row invariants, NOT a caller token it cannot observe.
-- List EXACT3 items(array full13),has_more(boolean),next_cursor(NULL or exact3 cursor fields).
-- Order starts_on DESC,source_kind COLLATE "C" ASC,period_id DESC; limit1..100 inclusive.
-- Cursor all NULL or complete owned exact tuple; no snapshot across pages promised.
-- Unknown kind/partial cursor/invalid limit/null required/date22023 invalid_request/argument;
-- missing/foreign source IDs42501 forbidden/period_id; farm authorization42501/granja_id.
-- Missing/foreign Group/purpose42501 respective field; wrong/inactive policy22023/purpose_id.
-- Error DETAIL exact4 contract_version=group-economics.forward.v3,code,field,entity_id.
-- Native raw tamper/delete/TRUNCATE23514 invariant_violation/period_id. Parent pinned
-- identity/type/farm/purpose-code edit/delete23514 binding_conflict/{group_id,type_id,
-- granja_id,purpose_id}; harmless names remain editable under EXISTING SQL rights/RLS.
-- Storage helper guard_group_financial_period() INVOKER BEFORE/AFTER INSERT/UPDATE/DELETE,
-- plus BEFORE TRUNCATE; derives/checks immutable ID/scope/actors/clocks, verifies full stored
-- row AFTER callbacks; producer independently checks physical existence/count/full readback.
-- ONLY guard_group_financial_metadata() DEFINER, necessary to inspect private native store
-- on public granjas/tipo_animal/grupos/cat_proposito_animal UPDATE/DELETE and TRUNCATE.
-- Trigger-only invariants, never editing permission; preserve actual client caller in old guards.
-- Both helpers postgres VOLATILE UTC empty path, closed EXECUTE; no GUC/depth/role bypass.
-- Native table FORCE RLS/no policies; table+column/view ACL closed to PUBLIC/anon/
-- authenticated/service_role. No blanket reset of existing ACLs/functions/source policies.
-- Lock protocol: read committed only; global group-posture-population-barrier BEFORE
-- farm group-economics:<uuid>, then farm/Group/type/purpose row locks, deterministic UUID
-- order within each class, then native period. Metadata joins same barrier even absent native
-- scope; identity certification cannot vacuously skip locks. Fresh write auth after waits.
-- Contention/stale abort fail closed; no concurrency/performance guarantee in this fixture.
-- Source evidence: 20261021130000 (316), posture fixture (466), 20261021160000:324-354;
-- 20260923160000:420-504/737-964 (ornamental code; sales require cycle membership);
-- 20260826213627:1162-1233/1383-1448; client economics_v2_supabase_repository:191-232/399.
-- Nonfuture start/active ornamental purpose preserved; empty Group allowed, no occupancy gate.
-- Planned end/name/current Cycle client parity NOT implemented; full Cycle-tab replacement
-- pending. Close is persistent production boundary only, NOT public business-close readiness.
-- No native feed/expenses/provenance/results/settlement/public gateway or Group-sale aggregate.

set local timezone='UTC';
create temp table ids as select gen_random_uuid() owner_a,gen_random_uuid() owner_b,
  gen_random_uuid() editor_a,gen_random_uuid() viewer_a,gen_random_uuid() farm_a,
  gen_random_uuid() farm_b,gen_random_uuid() empty_farm,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() ornamental,gen_random_uuid() posture,
  gen_random_uuid() purpose_b,gen_random_uuid() unbound_purpose,gen_random_uuid() native_group,
  gen_random_uuid() foreign_group,gen_random_uuid() unbound_group;
create temp table sources as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id
  from unnest(array['posture_one','posture_two']) label;
create temp table assertions(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void
language plpgsql security invoker set search_path='' as $$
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
select u,'authenticated','authenticated','{"fixture":"shared-financial-identity"}'::jsonb
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Shared identity A',owner_a from ids
union all select farm_b,owner_b,'Shared identity B',owner_b from ids
union all select empty_farm,owner_a,'Authorized empty identity scope',owner_a from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select f,true from ids cross join lateral unnest(array[farm_a,farm_b,empty_farm]) f;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Shared type A',owner_a from ids
union all select type_b,farm_b,'Shared type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select p,farm_a,'Shared purpose '||p::text,case when p=posture then 'postura' else 'ornamental' end,owner_a
from ids cross join lateral unnest(array[ornamental,posture,unbound_purpose]) p
union all select purpose_b,farm_b,'Foreign ornamental','ornamental',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select g,farm_a,type_a,'Shared Group '||g::text,owner_a from ids
cross join lateral unnest(array[native_group,unbound_group]) g
union all select foreign_group,farm_b,type_b,'Foreign Group',owner_b from ids
union all select s.group_id,farm_a,type_a,s.label,owner_a from ids cross join sources s;
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,created_by)
select s.mixture_id,farm_a,s.group_id,current_date-8,owner_a from ids cross join sources s;
select pg_temp.actor(owner_a) from ids;
set constraints all immediate;
select pg_temp.ok(current_user='postgres','human private owner-controlled fixture role');
create temp table posture_before as
select s.label,economics_v2.admit_group_posture_financial_period(f.farm_a,s.group_id,f.posture,s.mixture_id) value
from ids f cross join sources s;
create temp table old_source_before as
select s.mixture_id,to_jsonb(m) value from sources s join public.mezcla m on m.id=s.mixture_id;
create temp table open_clock as select clock_timestamp() started_at;
-- FIRST proposed call: no new-store/view/catalog/read/close lookup precedes it.
create temp table first_open as
select economics_v2.open_group_financial_period(p_granja_id=>f.farm_a::uuid,
  p_group_id=>f.native_group::uuid,p_purpose_id=>f.ornamental::uuid,p_starts_on=>(current_date-8)::date) value
from ids f;
do $temp_acl$ begin
  execute format('grant usage on schema %I to authenticated',pg_my_temp_schema()::regnamespace::text);
end; $temp_acl$;
grant insert on pg_temp.assertions to authenticated;

-- All subsequent full-state oracles hash every column/row and sequence, never print contents.
create function pg_temp.state(p_exclude uuid default null) returns jsonb
language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare t record; v jsonb; result jsonb:='{}'; filter_sql text;
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace where c.relkind in ('r','p','S')
    and (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users'))
    order by n.nspname,c.relname loop
    filter_sql:=case when t.nspname='economics_v2' and t.relname='group_financial_periods'
      then ' where r.id is distinct from $1' else '' end;
    if t.relkind='S' then
      execute format('select jsonb_build_array(last_value,is_called) from %I.%I',t.nspname,t.relname) into v;
    else
      execute format('select jsonb_build_array(count(*),encode(sha256(convert_to(coalesce(string_agg(h,'''' order by h),''''),''UTF8'')),''hex'')) '
        ||'from (select encode(sha256(convert_to(to_jsonb(r)::text,''UTF8'')),''hex'') h from %I.%I r%s) q',
        t.nspname,t.relname,filter_sql) into v using p_exclude;
    end if;
    result:=result||jsonb_build_object(t.nspname||'.'||t.relname,v);
  end loop;
  return result;
end; $$;
create function pg_temp.checked(p_sql text,p_expected text default null,p_code text default null,
  p_field text default null) returns jsonb language plpgsql security invoker set search_path='' as $$
declare before_state jsonb:=pg_temp.state(); result jsonb; actual text; detail_text text;
begin
  begin execute p_sql into result;
  exception when others then
    if p_expected is null then raise; end if;
    get stacked diagnostics actual=returned_sqlstate,detail_text=pg_exception_detail;
  end;
  perform pg_temp.ok(actual is not distinct from p_expected,'expected SQLSTATE; SQL intentionally redacted');
  perform pg_temp.ok(pg_temp.state()=before_state,'all-row all-column and sequence state unchanged');
  if p_code is not null then
    perform pg_temp.ok(detail_text::jsonb @> jsonb_build_object('contract_version','group-economics.forward.v3',
      'code',p_code,'field',p_field) and detail_text::jsonb ? 'entity_id'
      and (select count(*)=4 from jsonb_object_keys(detail_text::jsonb)),'exact4 structured refusal');
    if p_field='period_id' and p_sql like 'truncate %' then
      perform pg_temp.ok(detail_text::jsonb->'entity_id'='null'::jsonb,'TRUNCATE refusal retains typed NULL period identity');
    end if;
  end if;
  return result;
end; $$;
create function pg_temp.open_sql(f uuid,g uuid,p uuid,d date) returns text language sql set search_path='' as $$
  select format('select economics_v2.open_group_financial_period(p_granja_id=>%L::uuid,p_group_id=>%L::uuid,p_purpose_id=>%L::uuid,p_starts_on=>%L::date)',f,g,p,d);
$$;
create function pg_temp.close_sql(f uuid,p uuid,t timestamptz,d date) returns text
language sql set search_path='' set timezone='UTC' as $$
  select format('select economics_v2.close_group_financial_period(p_granja_id=>%L::uuid,p_period_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_production_closed_on=>%L::date)',f,p,t,d);
$$;
create function pg_temp.read_sql(f uuid,k text,p uuid) returns text language sql set search_path='' as $$
  select format('select economics_v2.read_group_financial_period_identity(p_granja_id=>%L::uuid,p_source_kind=>%L::text,p_period_id=>%L::uuid)',f,k,p);
$$;
create function pg_temp.list_sql(f uuid,l integer,d date,k text,p uuid) returns text language sql set search_path='' as $$
  select format('select economics_v2.list_group_financial_period_identities(p_granja_id=>%L::uuid,p_limit=>%L::integer,p_cursor_starts_on=>%L::date,p_cursor_source_kind=>%L::text,p_cursor_period_id=>%L::uuid)',f,l,d,k,p);
$$;
create function pg_temp.common(p jsonb) returns jsonb language sql set search_path='' as $$
  select (p-'id'-'mixture_id')||jsonb_build_object('source_kind','posture_financial_period',
    'period_id',p->'id','stable_key','posture_financial_period:'||(p->>'id'),'policy_code','posture_mixture.v1');
$$;
create temp table native_rows(value jsonb not null);
insert into native_rows select value from first_open;
do $native$
declare f record; q record; a jsonb; b jsonb; before_state jsonb; physical jsonb; token timestamptz; p uuid;
begin
  select * into f from pg_temp.ids; select value into a from pg_temp.first_open; p:=(a->>'period_id')::uuid;
  select to_jsonb(n) into physical from economics_v2.group_financial_periods n where id=p;
  perform pg_temp.ok(a=(select to_jsonb(v) from economics_v2.group_financial_period_identities v
    where source_kind='native_financial_period' and period_id=p) and (select count(*)=13 from jsonb_object_keys(a))
    and a @> jsonb_build_object('granja_id',f.farm_a,'group_id',f.native_group,'purpose_id',f.ornamental,
      'starts_on',current_date-8,'production_closed_on',null,'ends_on',null,'status','open',
      'policy_code','explicit_group_period.v1','stable_key','native_financial_period:'||p::text)
    and physical->>'created_by'=f.owner_a::text and physical->>'updated_by'=f.owner_a::text
    and (physical->>'created_at')::timestamptz=(physical->>'updated_at')::timestamptz
    and (physical->>'created_at')::timestamptz between (select started_at from pg_temp.open_clock) and clock_timestamp(),'first exact common13 and server audit');
  perform pg_temp.ok(not exists(select 1 from public.animales where grupo_id=f.native_group),'empty native Group admitted without population gate');
  perform pg_temp.ok(not exists(select 1 from pg_temp.posture_before b left join economics_v2.group_posture_financial_periods s
    on s.id=(b.value->>'id')::uuid where b.value is distinct from to_jsonb(s))
    and not exists(select 1 from pg_temp.old_source_before b left join public.mezcla m on m.id=b.mixture_id
      where b.value is distinct from to_jsonb(m)),'first open preserves every original posture/source cell');
  before_state:=pg_temp.state(); perform pg_temp.actor(f.editor_a);
  execute pg_temp.open_sql(f.farm_a,f.native_group,f.ornamental,current_date-8) into b;
  perform pg_temp.ok((b->>'period_id')::uuid<>p and pg_temp.state((b->>'period_id')::uuid)=before_state,
    'repeat overlapping editor open creates only one new identity, no dedup claim');
  insert into pg_temp.native_rows values(b);
  perform pg_temp.ok((select count(*)=2 from economics_v2.group_financial_periods where granja_id=f.farm_a)
    and not exists(select 1 from economics_v2.group_financial_periods where purpose_id=f.posture),'two physical native rows, no posture copies');
  perform pg_temp.actor(f.owner_a);
  for q in select * from (values
    (f.farm_a,null::uuid,f.ornamental,current_date,'22023','group_id'),
    (f.farm_a,f.native_group,null::uuid,current_date,'22023','purpose_id'),
    (f.farm_a,f.native_group,f.ornamental,null::date,'22023','starts_on'),
    (f.farm_a,f.native_group,f.ornamental,current_date+1,'22023','starts_on'),
    (f.farm_a,f.native_group,f.ornamental,'infinity'::date,'22023','starts_on'),
    (f.farm_a,f.native_group,f.posture,current_date,'22023','purpose_id'),
    (f.farm_a,f.foreign_group,f.ornamental,current_date,'42501','group_id'),
    (f.farm_a,f.native_group,f.purpose_b,current_date,'42501','purpose_id')) x(farm,g,purpose,d,state,field) loop
    perform pg_temp.checked(pg_temp.open_sql(q.farm,q.g,q.purpose,q.d),q.state,
      case when q.state='42501' then 'forbidden' else 'invalid_request' end,q.field);
  end loop;
  before_state:=pg_temp.state();
  begin
    update public.cat_proposito_animal set activo=false where id=f.unbound_purpose;
    perform pg_temp.checked(pg_temp.open_sql(f.farm_a,f.unbound_group,f.unbound_purpose,current_date),'22023','invalid_request','purpose_id');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=before_state,'inactive-purpose probe restores every row');
  token:=(a->>'updated_at')::timestamptz;
  perform pg_temp.checked(pg_temp.close_sql(f.farm_a,p,token-interval '1 microsecond',current_date),'40001','stale_write','period_id');
  for q in select d from (values(null::date),(current_date-9),(current_date+1),('infinity'::date),('5874897-12-31'::date)) x(d) loop
    perform pg_temp.checked(pg_temp.close_sql(f.farm_a,p,token,q.d),'22023','invalid_request','production_closed_on');
  end loop;
  perform pg_temp.checked(pg_temp.close_sql(f.farm_a,p,null,current_date),'22023','invalid_request','expected_updated_at');
  before_state:=pg_temp.state(p); perform pg_temp.actor(f.editor_a);
  execute pg_temp.close_sql(f.farm_a,p,token,current_date) into b;
  perform pg_temp.ok(pg_temp.state(p)=before_state and b=(a||jsonb_build_object('status','production_closed',
    'production_closed_on',current_date,'ends_on',current_date+1,'updated_at',b->'updated_at'))
    and (b->>'updated_at')::timestamptz>token and (b->>'updated_at')::timestamptz<=clock_timestamp()
    and (select updated_by=f.editor_a and created_by=f.owner_a from economics_v2.group_financial_periods where id=p)
    and b=(select to_jsonb(v) from economics_v2.group_financial_period_identities v where source_kind='native_financial_period' and period_id=p),
    'explicit today inclusive close, tomorrow exclusive; exact row and isolated physical update');
  update pg_temp.native_rows set value=b where (value->>'period_id')::uuid=p;
  perform pg_temp.checked(pg_temp.close_sql(f.farm_a,p,token,current_date),'40001','stale_write','period_id');
  perform pg_temp.checked(pg_temp.close_sql(f.farm_a,p,(b->>'updated_at')::timestamptz,current_date),'23514','closed_period_immutable','period_id');
  perform pg_temp.actor(f.owner_a);
end; $native$;

do $read_list$
declare f record; q record; p jsonb; result jsonb; page jsonb; seen jsonb:='[]'; cursor_row jsonb; i integer;
begin
  select * into f from pg_temp.ids;
  for q in select owner_a actor from pg_temp.ids union all select editor_a from pg_temp.ids union all select viewer_a from pg_temp.ids loop
    perform pg_temp.actor(q.actor);
    for p in select value from pg_temp.native_rows union all select pg_temp.common(value) from pg_temp.posture_before loop
      perform pg_temp.ok(pg_temp.checked(pg_temp.read_sql(f.farm_a,p->>'source_kind',(p->>'period_id')::uuid))=p,
        'owner/editor/viewer reads exact source-separated common identity without DML');
    end loop;
  end loop;
  perform pg_temp.actor(f.owner_a);
  execute pg_temp.list_sql(f.farm_a,100,null,null,null) into result;
  perform pg_temp.ok(result=jsonb_build_object('items',(select jsonb_agg(to_jsonb(v) order by starts_on desc,source_kind collate "C",period_id desc)
    from economics_v2.group_financial_period_identities v where granja_id=f.farm_a),'has_more',false,'next_cursor',null)
    and jsonb_array_length(result->'items')=4,'full page exact13 identities, total cross-source order');
  for i in 1..4 loop
    page:=pg_temp.checked(pg_temp.list_sql(f.farm_a,1,(cursor_row->>'starts_on')::date,
      cursor_row->>'source_kind',(cursor_row->>'period_id')::uuid));
    perform pg_temp.ok(jsonb_array_length(page->'items')=1 and (select count(*)=3 from jsonb_object_keys(page))
      and (page->>'has_more')::boolean=(i<4),'keyset page cardinality and final boundary');
    seen:=seen||(page->'items'); cursor_row:=page->'next_cursor';
    perform pg_temp.ok(case when i=4 then cursor_row='null'::jsonb else
      cursor_row=jsonb_build_object('starts_on',page#>'{items,0,starts_on}','source_kind',page#>'{items,0,source_kind}',
        'period_id',page#>'{items,0,period_id}') end,'exact cursor tuple');
  end loop;
  perform pg_temp.ok(seen=result->'items','pagination neither skips nor duplicates equal-date identities');
  perform pg_temp.ok(seen=(select jsonb_agg(v order by (v->>'starts_on')::date desc,(v->>'source_kind') collate "C",(v->>'period_id')::uuid desc)
    from (select value v from pg_temp.native_rows union all select pg_temp.common(value) from pg_temp.posture_before) expected),
    'view/list projection independently matches both original sources and prefixed stable keys');
  p:=seen->3;
  perform pg_temp.ok(pg_temp.checked(pg_temp.list_sql(f.farm_a,1,(p->>'starts_on')::date,p->>'source_kind',(p->>'period_id')::uuid))
    =jsonb_build_object('items','[]'::jsonb,'has_more',false,'next_cursor',null),'after-last cursor empty');
  perform pg_temp.ok(pg_temp.checked(pg_temp.list_sql(f.empty_farm,100,null,null,null))
    =jsonb_build_object('items','[]'::jsonb,'has_more',false,'next_cursor',null),'authorized empty farm is not forbidden');
  for q in select l from (values(null::integer),(0),(101),(-1)) x(l) loop
    perform pg_temp.checked(pg_temp.list_sql(f.farm_a,q.l,null,null,null),'22023','invalid_request','limit');
  end loop;
  for q in select * from (values(current_date,null::text,null::uuid),
    (null::date,p->>'source_kind',(p->>'period_id')::uuid),
    (current_date,'unknown',gen_random_uuid())) x(d,k,id) loop
    perform pg_temp.checked(pg_temp.list_sql(f.farm_a,1,q.d,q.k,q.id),'22023','invalid_request','cursor');
  end loop;
  perform pg_temp.checked(pg_temp.list_sql(f.farm_a,1,current_date,p->>'source_kind',(p->>'period_id')::uuid),'42501','forbidden','period_id');
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'unknown',(p->>'period_id')::uuid),'22023','invalid_request','source_kind');
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',null),'22023','invalid_request','period_id');
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',gen_random_uuid()),'42501','forbidden','period_id');
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',(select (value->>'id')::uuid from pg_temp.posture_before limit 1)),
    '42501','forbidden','period_id');
end; $read_list$;

do $authorization$
declare f record; q record; p jsonb; before_state jsonb; mode text;
begin
  select * into f from pg_temp.ids; select value into p from pg_temp.native_rows where value->>'status'='open';
  for mode in select unnest(array['viewer','foreign','anonymous','disabled','revoked']) loop
    before_state:=pg_temp.state();
    begin
      if mode='disabled' then update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a; end if;
      if mode='revoked' then delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.editor_a; end if;
      perform pg_temp.actor(case mode when 'viewer' then f.viewer_a when 'foreign' then f.owner_b when 'anonymous' then null
        when 'revoked' then f.editor_a else f.owner_a end);
      perform pg_temp.checked(pg_temp.open_sql(f.farm_a,f.native_group,f.ornamental,current_date),'42501','forbidden','granja_id');
      perform pg_temp.checked(pg_temp.close_sql(f.farm_a,(p->>'period_id')::uuid,(p->>'updated_at')::timestamptz,current_date),'42501','forbidden','granja_id');
      if mode<>'viewer' then
        perform pg_temp.checked(pg_temp.read_sql(f.farm_a,p->>'source_kind',(p->>'period_id')::uuid),'42501','forbidden','granja_id');
        perform pg_temp.checked(pg_temp.list_sql(f.farm_a,1,null,null,null),'42501','forbidden','granja_id');
      end if;
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.ok(pg_temp.state()=before_state,'authorization mutation probe completely restored');
  end loop;
  perform pg_temp.actor(f.owner_b);
  perform pg_temp.checked(pg_temp.read_sql(f.farm_b,p->>'source_kind',(p->>'period_id')::uuid),'42501','forbidden','period_id');
  perform pg_temp.checked(pg_temp.list_sql(f.farm_b,1,(p->>'starts_on')::date,p->>'source_kind',(p->>'period_id')::uuid),'42501','forbidden','period_id');
  perform pg_temp.actor(f.owner_a);
end; $authorization$;

-- Instrumentation flags inject faults ONLY, never authorize runtime behavior.
create function pg_temp.fault() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('gfi.fault',true)=tg_when||':'||tg_op then
    raise exception using errcode='ZF001',message='Injected native persistence fault';
  end if;
  if current_setting('gfi.fault',true)='AFTER:ID' and tg_when='AFTER' then
    update economics_v2.group_financial_periods set id=gen_random_uuid() where id=new.id;
  end if;
  if current_setting('gfi.fault',true)='BEFORE:SKIP' and tg_when='BEFORE' then return null; end if;
  return new;
end; $$;
create trigger aaa_gfi_fault before insert or update on economics_v2.group_financial_periods for each row execute function pg_temp.fault();
create trigger zzz_gfi_fault after insert or update on economics_v2.group_financial_periods for each row execute function pg_temp.fault();
do $faults_and_storage$
declare f record; p jsonb; q record; mode text; sql_text text;
begin
  select * into f from pg_temp.ids; select value into p from pg_temp.native_rows where value->>'status'='open';
  for mode in select unnest(array['BEFORE:INSERT','AFTER:INSERT','BEFORE:UPDATE','AFTER:UPDATE','AFTER:ID','BEFORE:SKIP']) loop
    perform set_config('gfi.fault',mode,true);
    sql_text:=case when mode like '%UPDATE' then pg_temp.close_sql(f.farm_a,(p->>'period_id')::uuid,(p->>'updated_at')::timestamptz,current_date)
      else pg_temp.open_sql(f.farm_a,f.native_group,f.ornamental,current_date) end;
    perform pg_temp.checked(sql_text,case when mode in ('AFTER:ID','BEFORE:SKIP') then '23514' else 'ZF001' end);
    perform set_config('gfi.fault','',true);
  end loop;
  for q in select unnest(array['id=gen_random_uuid()','granja_id='||quote_literal(f.farm_b),
    'group_id='||quote_literal(f.unbound_group),'purpose_id='||quote_literal(f.unbound_purpose),
    'starts_on=starts_on-1','created_at=created_at+interval ''1 second''','created_by='||quote_literal(f.editor_a),
    'updated_at=updated_at+interval ''1 second''','updated_by='||quote_literal(f.editor_a)]) assignment loop
    perform pg_temp.checked(format('update economics_v2.group_financial_periods set %s where id=%L',q.assignment,p->>'period_id'),
      '23514','invariant_violation','period_id');
  end loop;
  for q in select value from pg_temp.native_rows where value->>'status'='production_closed' loop
    perform pg_temp.checked(format('update economics_v2.group_financial_periods set production_closed_on=null where id=%L',q.value->>'period_id'),'23514','invariant_violation','period_id');
    perform pg_temp.checked(format('update economics_v2.group_financial_periods set production_closed_on=production_closed_on-1 where id=%L',q.value->>'period_id'),'23514','invariant_violation','period_id');
  end loop;
  perform pg_temp.checked(format('delete from economics_v2.group_financial_periods where id=%L',p->>'period_id'),'23514','invariant_violation','period_id');
  -- Sync marker: ORNAMENTAL-SALES-FK-V2. Incoming feed/expense/sale FKs precede the parent's BEFORE TRUNCATE guard.
  perform pg_temp.checked('truncate economics_v2.group_financial_periods','0A000');
  -- Explicit parent first plus ALL children preserves the original typed guard proof; never CASCADE.
  perform pg_temp.checked('truncate economics_v2.group_financial_periods,economics_v2.group_financial_period_feeds,economics_v2.group_financial_expenses,economics_v2.group_financial_ornamental_sales','23514','invariant_violation','period_id');
end; $faults_and_storage$;

do $metadata$
declare f record; q record; before_state jsonb;
begin
  select * into f from pg_temp.ids;
  for q in select * from (values('grupos',f.native_group,'group_id','tipo_animal_id='||quote_literal(f.type_b)),
    ('grupos',f.native_group,'group_id','id=gen_random_uuid()'),('grupos',f.native_group,'group_id','granja_id='||quote_literal(f.farm_b)),
    ('cat_proposito_animal',f.ornamental,'purpose_id','codigo_calculo=''carne'''),
    ('tipo_animal',f.type_a,'type_id','granja_id='||quote_literal(f.farm_b)),
    ('granjas',f.farm_a,'granja_id','id=gen_random_uuid()')) x(t,id,field,assignment) loop
    perform pg_temp.checked(format('update public.%I set %s where id=%L',q.t,q.assignment,q.id),'23514','binding_conflict',q.field);
    perform pg_temp.checked(format('delete from public.%I where id=%L',q.t,q.id),'23514','binding_conflict',q.field);
  end loop;
  before_state:=pg_temp.state();
  begin
    set local role authenticated;
    update public.grupos set nombre=nombre||' renamed' where id=f.native_group;
    perform pg_temp.ok(found,'existing client RLS still permits harmless bound Group rename');
    update public.cat_proposito_animal set nombre=nombre||' renamed' where id=f.ornamental;
    perform pg_temp.ok(found,'existing client RLS still permits harmless purpose rename');
    update public.cat_proposito_animal set codigo_calculo='carne' where id=f.unbound_purpose;
    perform pg_temp.ok(found,'unbound client purpose remains editable');
    reset role;
    perform pg_temp.ok((pg_temp.state()->'economics_v2.group_financial_periods')=(before_state->'economics_v2.group_financial_periods'),
      'metadata names do not retime or rewrite native identities');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=before_state,'metadata success probes rolled back exactly');
end; $metadata$;

do $posture_source_smoke$
declare f record; s record; old_period jsonb; new_period jsonb; before_state jsonb;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='posture_one';
  select value into old_period from pg_temp.posture_before where label=s.label;
  before_state:=pg_temp.state();
  begin
    set local role authenticated;
    update public.mezcla set fecha_termino=current_date-2 where id=s.mixture_id;
    perform pg_temp.ok(found,'real authenticated posture source writer still works without private EXECUTE');
    reset role;
    new_period:=economics_v2.admit_group_posture_financial_period(f.farm_a,s.group_id,f.posture,s.mixture_id);
    perform pg_temp.ok((new_period-'updated_at')=((old_period-'updated_at')||jsonb_build_object(
      'status','production_closed','ends_on',current_date-2,'production_closed_on',current_date-3))
      and pg_temp.checked(pg_temp.read_sql(f.farm_a,'posture_financial_period',(new_period->>'id')::uuid))=pg_temp.common(new_period),
      'original admission/source-sync semantics and exact common projection coexist');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=before_state,'source smoke restores all source/posture/native rows and sequences');
end; $posture_source_smoke$;

do $catalog_and_acl$
declare q record; r record; role_name text; oid_table oid:='economics_v2.group_financial_periods'::regclass;
begin
  perform pg_temp.ok(current_setting('server_version_num')::integer>=150000,'PG15+ security-invoker view preflight');
  perform pg_temp.ok((select relkind='v' and relowner='postgres'::regrole and reloptions @> array['security_invoker=true']
    from pg_class where oid='economics_v2.group_financial_period_identities'::regclass),'actual private invoker view');
  perform pg_temp.ok((select relrowsecurity and relforcerowsecurity and relowner='postgres'::regrole from pg_class where oid=oid_table)
    and not exists(select 1 from pg_policy where polrelid=oid_table),'postgres native FORCE RLS, no policies');
  perform pg_temp.ok((select count(*)=10 from pg_attribute where attrelid=oid_table and attnum>0 and not attisdropped)
    and (select count(*)=13 from pg_attribute where attrelid='economics_v2.group_financial_period_identities'::regclass and attnum>0 and not attisdropped),
    'exact physical10 / common13 columns');
  for q in select attname,atttypid,attnotnull from pg_attribute where attrelid=oid_table and attnum>0 and not attisdropped loop
    perform pg_temp.ok(q.atttypid=(case when q.attname in ('starts_on','production_closed_on') then 'date'::regtype
      when q.attname in ('created_at','updated_at') then 'timestamptz'::regtype else 'uuid'::regtype end)
      and q.attnotnull=(q.attname<>'production_closed_on'),'physical column types and sole nullable boundary');
  end loop;
  perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=oid_table and c.contype='p'
    and c.conkey=array[(select attnum from pg_attribute where attrelid=oid_table and attname='id')]::smallint[]), 'structural UUID primary key');
  for q in select * from (values('group_id','public.grupos'),('purpose_id','public.cat_proposito_animal')) x(field,parent) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=oid_table and c.contype='f' and c.confrelid=q.parent::regclass
      and c.confdeltype in ('a','r') and c.conkey=array[(select attnum from pg_attribute where attrelid=oid_table and attname='granja_id'),
        (select attnum from pg_attribute where attrelid=oid_table and attname=q.field)]::smallint[]
      and c.confkey=array[(select attnum from pg_attribute where attrelid=q.parent::regclass and attname='granja_id'),
        (select attnum from pg_attribute where attrelid=q.parent::regclass and attname='id')]::smallint[]),'structural same-farm noncascade FK');
  end loop;
  for q in select * from (values('guard_group_financial_period()','economics_v2.group_financial_periods',31),
    ('guard_group_financial_period()','economics_v2.group_financial_periods',29),
    ('guard_group_financial_period()','economics_v2.group_financial_periods',34),
    ('guard_group_financial_metadata()','public.granjas',27),('guard_group_financial_metadata()','public.tipo_animal',27),
    ('guard_group_financial_metadata()','public.grupos',27),('guard_group_financial_metadata()','public.cat_proposito_animal',27),
    ('guard_group_financial_metadata()','public.granjas',34),('guard_group_financial_metadata()','public.tipo_animal',34),
    ('guard_group_financial_metadata()','public.grupos',34),('guard_group_financial_metadata()','public.cat_proposito_animal',34)) x(signature,relation,kind) loop
    perform pg_temp.ok((select count(*)=1 from pg_trigger where tgrelid=q.relation::regclass and tgfoid=('economics_v2.'||q.signature)::regprocedure
      and tgtype=q.kind and tgenabled='O' and not tgisinternal and tgqual is null and tgattr::text=''),'complete enabled invariant trigger binding');
  end loop;
  for q in select * from (values('open_group_financial_period(uuid,uuid,uuid,date)','v',false),
    ('close_group_financial_period(uuid,uuid,timestamptz,date)','v',false),
    ('read_group_financial_period_identity(uuid,text,uuid)','s',false),
    ('list_group_financial_period_identities(uuid,integer,date,text,uuid)','s',false),
    ('guard_group_financial_period()','v',false),('guard_group_financial_metadata()','v',true)) x(signature,volatility,definer) loop
    select * into r from pg_proc where oid=('economics_v2.'||q.signature)::regprocedure;
    perform pg_temp.ok(r.proowner='postgres'::regrole and r.provolatile=q.volatility::"char" and r.prosecdef=q.definer
      and r.prorettype=(case when q.signature like 'guard_%' then 'trigger'::regtype else 'jsonb'::regtype end)
      and r.pronargdefaults=0 and r.proconfig @> array['search_path=""','TimeZone=UTC']
      and (select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname=r.proname)
      and not exists(select 1 from aclexplode(coalesce(r.proacl,acldefault('f',r.proowner))) a where a.grantee=0),
      'exact private function owner/security/volatility/UTC/path/defaults/overloads/PUBLIC ACL');
    foreach role_name in array array['anon','authenticated','service_role'] loop
      perform pg_temp.ok(not has_function_privilege(role_name,r.oid,'EXECUTE'),'no client helper/API execution');
    end loop;
  end loop;
  for q in select oid,relowner,relacl from pg_class where oid in (oid_table,'economics_v2.group_financial_period_identities'::regclass) loop
    perform pg_temp.ok(not exists(select 1 from aclexplode(coalesce(q.relacl,acldefault('r',q.relowner))) a where a.grantee=0)
      and not exists(select 1 from pg_attribute where attrelid=q.oid and attacl is not null),'no PUBLIC or column ACL leak');
    foreach role_name in array array['anon','authenticated','service_role'] loop
      perform pg_temp.ok(not has_table_privilege(role_name,q.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
        and not has_any_column_privilege(role_name,q.oid,'SELECT,INSERT,UPDATE,REFERENCES'),'no effective private relation/column grants');
    end loop;
  end loop;
  perform pg_temp.ok(not exists(select 1 from pg_temp.posture_before b left join economics_v2.group_posture_financial_periods p
    on p.id=(b.value->>'id')::uuid where b.value is distinct from to_jsonb(p)),'bounded posture original11 cells unchanged at end');
  perform pg_temp.ok(not exists(select 1 from pg_temp.old_source_before b left join public.mezcla m on m.id=b.mixture_id
    where b.value is distinct from to_jsonb(m)),'all original source cells restored at end');
  set constraints all immediate;
end; $catalog_and_acl$;
select jsonb_build_object('result','fixture_reached_end','assertion_count',(select count(*) from assertions),
  'ids',(select to_jsonb(f) from ids f),
  'posture_sources',(select jsonb_agg(to_jsonb(s) order by label) from sources s),
  'proof_scope','private_shared_financial_identity_only','native_ornamental_boundary_proven',true,
  'posture_facades_unchanged',true,'posture_facades_proof','bounded_original11_source_rows_only',
  'native_ids',(select jsonb_agg(value->'period_id') from native_rows),
  'posture_ids',(select jsonb_agg(value->'id') from posture_before),'linked_feed_proven',false,
  'native_expenses_proven',false,'ornamental_sale_provenance',false,'business_close_readiness',false,
  'settlement_snapshot',false,'http_tested',false,'production_gateway_integrated',false,
  'concurrency_proven',false,'independent_review','pending','full_cycle_tab_replacement','pending',
  'posture_regressions_pending',true) evidence;
-- HUMAN after separate implementation/install consent: rerun existing posture_financial_period,
-- posture_feed_source, posture_population_{baseline,tracking,source}, posture_projection_{kernel,
-- composition}, posture_scenario_persistence, posture_financial_result and posture_financial_expense_
-- {create_read,update,delete} fixtures (all group_economics_*_test.sql). Never rewrite to appease counts.
rollback;
