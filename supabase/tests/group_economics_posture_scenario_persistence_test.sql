begin;
-- AUTHOR ONLY: human isolated Sandbox postgres READ COMMITTED execution, WHOLE BEGIN/ROLLBACK.
-- First uncaught42883 must be the real named SAVE below; producer/install need SEPARATE consent.
-- HARD MAX950 THIS new unit ONLY. Final fixture444 + ALL implementation430
-- + reused canonical17/error8/posture-actor22=47 =>921, margin29; cap473=>950, not runtime proof.
-- Implementation430 includes preflight40, table/checks/FKs/index/RLS/ACL60, guard145, SAVE100, READ85.
-- ALL helpers, DDL, comments, ACLs, triggers and refactors count; no hidden or transferred allowance.
-- Existing independently qualified dependencies outside this NEW-code count: composer175
-- (20261021180000; fixture364, human GREEN287 reported), feed178, population+fold307, kernel141.
-- Setup financial316/tracking396; canonical/error from20261002203000:30-46/2-9,
-- posture actor from20261021150000:66-87. Never copy/replace/reinstall qualified dependency bodies.
-- FROZEN: economics_v2.save_group_posture_scenario(p_granja_id uuid,p_period_id uuid,
-- p_assumptions jsonb,p_note text) RETURNS jsonb, VOLATILE SECURITY INVOKER;
-- economics_v2.read_latest_group_posture_scenario(p_granja_id uuid,p_period_id uuid)
-- RETURNS jsonb, STABLE SECURITY INVOKER; guard_group_posture_scenario() RETURNS trigger VOLATILE.
-- All3 PLPGSQL INVOKER, postgres owner, search_path='', TimeZone=UTC, called on null input,
-- required named args, no defaults/overloads, NO PUBLIC/anon/authenticated/service_role EXECUTE.
-- ONE private table economics_v2.group_posture_scenarios EXACT9 fields: id uuid,granja_id uuid,
-- period_id uuid,calculation_version text,assumptions jsonb,saved_projection jsonb,note text,
-- created_by uuid,created_at timestamptz; all NOT NULL except note, NO derived column defaults.
-- PK(id), FK farm->granjas(id), FK period_id->financial_periods(id); guard also binds period farm.
-- No alteration of financial_periods to invent a composite FK. No per-period/version uniqueness.
-- Nonunique B-tree(granja_id,period_id,calculation_version,created_at DESC,id DESC), retention allowed.
-- ENABLE+FORCE RLS, zero policies, owner-only table ACL, no client DML/TRUNCATE/SELECT.
-- Guard EXACT3 enabled bindings: BEFORE ROW INSERT/UPDATE/DELETE, BEFORE STATEMENT TRUNCATE,
-- AFTER ROW INSERT/UPDATE. No definer/public trigger, bypass GUC/depth/SQL-role shortcut.
-- Binding names: group_posture_scenario_integrity, group_posture_scenario_truncate,
-- group_posture_scenario_verify, respectively. Trigger ordering is structural, not concurrency proof.
-- INSERT accepts ONLY raw farm/period/assumptions/note; any supplied nonnull derived field rejected.
-- UPDATE accepts ONLY assumptions/note; id/farm/period/version/saved_projection/creator/time unchanged
-- on entry, then server replaces projection AND created_by/created_at. DELETE/TRUNCATE refused23514.
-- Save authorization = LIVE owner/editor plus enabled flag, rechecked after lock waits, including
-- direct DML. READ permits LIVE owner/editor/viewer plus flag and checks actual period farm EVEN EMPTY.
-- Save order: actor -> null/owned period -> READ COMMITTED -> GLOBAL population barrier -> farm
-- advisory -> actual mixture FOR UPDATE -> period FOR UPDATE -> latest compatible scenario FOR UPDATE;
-- reauthorize after waits. Guard follows same prefix for direct DML; no source mutation or ledger.
-- Existing privileged feed paths are NOT a universal farm fence; no concurrency/performance claim.
-- Compatible = calculation_version='group-posture-scenario.v1' AND feed_rate_kg_per_bird_day key;
-- newest created_at DESC,id DESC. Selected supported corruption FAILS; never fall back to older row.
-- Legacy verified20260923160000:283-417: update SAME compatible ID, reset created_by AND created_at,
-- trim note->NULL; no original-created/updated audit redesign. Server transaction_timestamp() is
-- legacy now(); equal timestamps within this fixture transaction are legitimate, no sleeps/tie forgery.
-- Object EXACT4 keys expected_unit_price,production_per_day,feed_rate_kg_per_bird_day,other_costs;
-- legacy numeric casts (including numeric strings/nonfinite), no null/default/extra key/finite policy.
-- After authorization/owned-period checks: object/keys/null/casts =>22023; object message
-- 'Projection assumptions must be an object'; keys/null/casts 'Projection assumptions must be numeric'.
-- Then actual composer ONCE with4 stored numeric values; source readers precede kernel ranges.
-- Kernel range22023/native0A000/22003 and source55000 errors propagate UNCHANGED, not empty/cache.
-- BEFORE derives projection exactly once; AFTER rereads COMPLETE stored row and compares NEW;
-- producer post-DML rereads COMPLETE row and compares RETURNING, catching suppression/late tampering.
-- No caller hash/projection trusted, no second composition to verify. Read validates saved identity,
-- version/assumptions/full13 projection/context/hash coherence before composing CURRENT result ONCE.
-- Save EXACT11 = stored row minus id + scenario_id + result_origin='saved_source' + result=saved_projection.
-- Read returns [] or ONE element with same EXACT11, result_origin='recomputed_source', result=CURRENT
-- full13 composer output; saved_projection remains explicit SAVED provenance, never current metrics.
-- Envelope retains original saving actor; current result actor is reader. Digests MAY differ by actor.
-- Local refusals use existing writer helper: message 'Invalid Group writer request', DETAIL EXACT4
-- contract_version='group-economics.forward.v3', code/field/entity_id; period auth42501 forbidden/period_id;
-- invalid assumptions22023 messages above; guard23514 invariant_violation/scenario_id (TRUNCATE null).
-- INSERT derived-field refusal entity_id=NULL: no trusted server scenario identity exists yet.
-- READ inline auth errors retain 'Invalid Group economics read'/DETAIL4; supported corrupt row23514
-- invariant_violation/scenario_id. No settled ban: production_closed allowed IF genuine coverage exists.
-- Same-day real fixture cannot prove covered closed/multiday history; closed preactivation55000 honest.
-- Equivalent repeated SAVE updates same ID; no request/HTTP idempotence, sequence or Cycle import.
-- Scope ONLY private posture persistence/recomputation: no public gateway, Flutter, production/review proof.
set local timezone='UTC';
set local datestyle='ISO, YMD';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor,gen_random_uuid() viewer,gen_random_uuid() farm,
  gen_random_uuid() other_farm,gen_random_uuid() kind,gen_random_uuid() purpose;
create temp table scopes as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  gen_random_uuid() operation from unnest(array['covered','empty','missing','closed']) label;
create temp table birds as select gen_random_uuid() id from generate_series(1,2);
create temp table ingredients as select label,n,gen_random_uuid() category_id,gen_random_uuid() food_id,
  gen_random_uuid() component_id,kg,cost from scopes cross join
  (values(1,2.5::numeric,10.25::numeric),(2,3.5,null::numeric),(3,null::numeric,0),(4,1,4.75)) x(n,kg,cost);
create temp table assumptions as select '{"expected_unit_price":3,"production_per_day":4,"feed_rate_kg_per_bird_day":0.5,"other_costs":5}'::jsonb value;
create temp table metrics as select '{"purpose_code":"postura","production_basis":"good_eggs","available_feed_kg":7,
  "historical_bird_days":0,"consumed_kg":0,"remaining_kg":7,"current_active_birds":2,"remaining_days":7,
  "projected_horizon_days":7,"weighted_average_birds":2,"expected_units":28,"projected_revenue":84,
  "projected_total_cost":20,"projected_balance":64,"projected_margin":64}'::jsonb
  ||jsonb_build_object('as_of',current_date,'expected_end_exclusive',current_date+7) value;
create temp table assertions(label text not null);
create function pg_temp.ok(v boolean,label text) returns void language plpgsql as $$
begin if v is distinct from true then raise exception '%',label; end if;
  insert into pg_temp.assertions values(label); end; $$;
create function pg_temp.actor(v uuid) returns void language plpgsql as $$ begin
  perform set_config('request.jwt.claim.sub',coalesce(v::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',v,'role','authenticated')::text,true); end; $$;
create function pg_temp.utc(v anyelement) returns jsonb language plpgsql stable set timezone='UTC' as $$
begin return to_jsonb(v); end; $$;
create function pg_temp.canon(v jsonb) returns jsonb language plpgsql immutable as $$
declare r jsonb; begin case jsonb_typeof(v)
  when 'number' then return to_jsonb(trim_scale((v#>>'{}')::numeric));
  when 'object' then select jsonb_object_agg(key,pg_temp.canon(value)) into r from jsonb_each(v);
  when 'array' then select coalesce(jsonb_agg(pg_temp.canon(value) order by n),'[]') into r from jsonb_array_elements(v) with ordinality a(value,n);
  else return v; end case; return coalesce(r,'{}'); end; $$;
create function pg_temp.digest(v jsonb) returns text language sql as $$ select encode(sha256(convert_to(v::text,'UTF8')),'hex'); $$;
-- Full independent rows/sequences/catalog oracle; scenario table is NEVER blanket-excluded.
create function pg_temp.state() returns jsonb language plpgsql set timezone='UTC' as $$
declare t record; r jsonb; result jsonb:='{}'; begin
  for t in select n.nspname,c.relname,c.relkind from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or n.nspname='auth' and c.relname='users')
      and c.relkind in ('r','p','S') order by 1,2 loop
    if t.relkind='S' then execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into r;
    else execute format('select coalesce(jsonb_agg(to_jsonb(x) order by to_jsonb(x)::text),''[]'') from %I.%I x',t.nspname,t.relname) into r; end if;
    result:=result||jsonb_build_object(t.nspname||'.'||t.relname,r); end loop;
  for t in select * from (values ('pg_namespace','r.nspname'),('pg_class','(select nspname from pg_namespace where oid=r.relnamespace)'),
    ('pg_proc','(select nspname from pg_namespace where oid=r.pronamespace)'),('pg_constraint','(select nspname from pg_namespace where oid=r.connamespace)'),
    ('pg_attribute','(select relnamespace::regnamespace::text from pg_class where oid=r.attrelid)'),
    ('pg_trigger','(select relnamespace::regnamespace::text from pg_class where oid=r.tgrelid)'),
    ('pg_policy','(select relnamespace::regnamespace::text from pg_class where oid=r.polrelid)'),
    ('pg_index','(select relnamespace::regnamespace::text from pg_class where oid=r.indrelid)')) x(tab,ns) loop
    execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]'') from pg_catalog.%I r where %s in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')',t.tab,t.ns) into r;
    result:=result||jsonb_build_object('catalog.'||t.tab,r); end loop;
  select coalesce(jsonb_agg(to_jsonb(d) order by to_jsonb(d)::text),'[]') into r from pg_description d;
  return result||jsonb_build_object('catalog.pg_description',r); end; $$;
insert into auth.users(id,aud,role,raw_user_meta_data)
  select u,'authenticated','authenticated',jsonb_build_object('fixture',marker) from ids cross join lateral unnest(array[owner_a,owner_b,editor,viewer]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
  select farm,owner_a,'Scenario persistence',owner_a from ids union all select other_farm,owner_b,'Foreign scenarios',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
  select farm,editor,'editor'::public.rol_miembro from ids union all select farm,viewer,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled) select farm,true from ids union all select other_farm,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by) select kind,farm,'Scenario type',owner_a from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by) select purpose,farm,'Scenario posture','postura',owner_a from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
  select group_id,farm,kind,'Scenario '||label,owner_a from ids cross join scopes;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,activo,fecha_adquisicion,created_by)
  select b.id,farm,kind,group_id,purpose,true,current_date-100,owner_a from ids cross join birds b cross join scopes where label='covered';
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
  select mixture_id,farm,group_id,case when label='closed' then current_date-3 else current_date end,
    case when label='closed' then current_date-1 end,owner_a from ids cross join scopes;
insert into public.cat_comida(id,granja_id,nombre,created_by)
  select category_id,farm,'Scenario ingredient '||food_id,owner_a from ids cross join ingredients;
insert into public.comida(id,granja_id,cat_comida_id,cantidad,precio)
  select food_id,farm,category_id,123,cost from ids cross join ingredients;
insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
  select component_id,farm,mixture_id,food_id,kg from ids cross join ingredients join scopes using(label);
select pg_temp.ok(current_user='postgres' and current_setting('transaction_isolation')='read committed','human postgres READ COMMITTED required');
select pg_temp.actor(owner_a) from ids;
create temp table periods as select label,economics_v2.admit_group_posture_financial_period(farm,group_id,purpose,mixture_id) value from ids cross join scopes;
create temp table activations as select label,economics_v2.activate_group_posture_population_tracking(farm,group_id,purpose,operation) value
  from ids cross join scopes where label in ('covered','empty','closed');
set constraints all immediate;
select pg_temp.ok(current_date=(clock_timestamp() at time zone 'UTC')::date,'real UTC today; rerun after midnight, never retime capture');
create temp table before_first as select pg_temp.state() value;
-- FIRST NEW REFERENCE: no new table/read/guard metadata or reflective lookup precedes this real SAVE.
create temp table first_save as select economics_v2.save_group_posture_scenario(
  p_granja_id=>f.farm::uuid,p_period_id=>(p.value->>'id')::uuid,
  p_assumptions=>a.value::jsonb,p_note=>'  Initial scenario  '::text) value
  from ids f cross join periods p cross join assumptions a where p.label='covered';
-- Missing producer must stop ABOVE with uncaught42883; everything below is future GREEN evidence only.
create function pg_temp.call(f uuid,p uuid,a jsonb default null,n text default null,save boolean default false)
returns text language sql as $$ select case when save then format('select economics_v2.save_group_posture_scenario(p_granja_id=>%L::uuid,p_period_id=>%L::uuid,p_assumptions=>%L::jsonb,p_note=>%L::text)',f,p,a,n)
  else format('select economics_v2.read_latest_group_posture_scenario(p_granja_id=>%L::uuid,p_period_id=>%L::uuid)',f,p) end; $$;
create function pg_temp.checked(q text,expected text default null,code text default null,field text default null,
  entity uuid default null,writer boolean default false,role_name text default null,exact_message text default null)
returns jsonb language plpgsql as $$ declare b jsonb:=pg_temp.state(); r jsonb; s text; d text; m text; begin
  begin if role_name is not null then execute format('set local role %I',role_name); end if; execute q into r;
  exception when others then get stacked diagnostics s=returned_sqlstate,d=pg_exception_detail,m=message_text; end;
  reset role;
  perform pg_temp.ok(s is not distinct from expected,format('SQLSTATE expected=%s actual=%s message=%s detail=%s',expected,s,m,d));
  perform pg_temp.ok(pg_temp.state()=b,'read/refusal preserves ALL rows, scenarios, sources, sequences, metadata');
  if exact_message is not null then perform pg_temp.ok(m=exact_message,'unchanged exact error message'); end if;
  if code is not null then perform pg_temp.ok(m=case when writer then 'Invalid Group writer request' else 'Invalid Group economics read' end
    and d::jsonb=jsonb_build_object('contract_version','group-economics.forward.v3','code',code,'field',field,'entity_id',entity),'exact DETAIL4'); end if;
  return r; end; $$;
create function pg_temp.saved(v jsonb,b jsonb) returns void language plpgsql set timezone='UTC' as $$
declare row_json jsonb; permitted jsonb; begin
  select pg_temp.utc(s) into strict row_json from economics_v2.group_posture_scenarios s where id=(v->>'scenario_id')::uuid;
  perform pg_temp.ok(v=(row_json-'id')||jsonb_build_object('scenario_id',row_json->'id','result_origin','saved_source','result',row_json->'saved_projection'),'SAVE exact11 equals FULL stored9 row, explicit saved provenance');
  perform pg_temp.ok((row_json->>'created_by')::uuid=auth.uid() and (row_json->>'created_at')::timestamptz>=transaction_timestamp()
    and (row_json->>'created_at')::timestamptz<=clock_timestamp(),'real saving actor/server clock bounded; no caller identity/time');
  select jsonb_agg(x order by x::text) into permitted from (
    select value x from jsonb_array_elements(b->'economics_v2.group_posture_scenarios') where value->>'id'<>row_json->>'id'
    union all select row_json) z;
  perform pg_temp.ok(pg_temp.state()=jsonb_set(b,'{economics_v2.group_posture_scenarios}',permitted),'only EXACT saved row may change; no blanket table exclusion');
end; $$;
select pg_temp.saved(s.value,b.value) from first_save s cross join before_first b;
create function pg_temp.save_checked(q text) returns jsonb language plpgsql as $$
declare b jsonb:=pg_temp.state(); r jsonb; begin execute q into r; perform pg_temp.saved(r,b); return r; end; $$;
-- Independent complete actual-row source oracle: no calls to composer/readers/kernel/canonical helper.
create function pg_temp.projection(v jsonb,p uuid,n integer,kg numeric,cost numeric,a jsonb,m jsonb) returns void
language plpgsql set timezone='UTC' as $$ declare r record; t record; fs jsonb; ps jsonb; fc jsonb; pc jsonb; s jsonb; e jsonb; begin
  select fp.*,pg_temp.utc(fp) period_row,pg_temp.utc(g) group_row,pg_temp.utc(pu) purpose_row,
    pg_temp.utc(ty) type_row,pg_temp.utc(mx) mixture_row into strict r
    from economics_v2.group_posture_financial_periods fp join public.grupos g on g.id=fp.group_id
    join public.cat_proposito_animal pu on pu.id=fp.purpose_id join public.tipo_animal ty on ty.id=g.tipo_animal_id
    join public.mezcla mx on mx.id=fp.mixture_id where fp.id=p;
  select * into strict t from economics_v2.group_posture_population_tracking where granja_id=r.granja_id and group_id=r.group_id and purpose_id=r.purpose_id;
  fs:=pg_temp.canon(jsonb_build_object('source_version','group-posture-feed-source.v1','period',r.period_row,
    'group',r.group_row,'purpose',r.purpose_row,'mixture',r.mixture_row,'components',
    (select jsonb_agg(jsonb_build_object('component',pg_temp.utc(mc),'food',pg_temp.utc(c),'category',pg_temp.utc(cc)) order by mc.id,c.id)
      from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id join public.cat_comida cc on cc.id=c.cat_comida_id where mc.mezcla_id=r.mixture_id)));
  ps:=pg_temp.canon(jsonb_build_object('source_version','group-posture-population-source.v1','period',r.period_row,
    'group',r.group_row,'purpose',r.purpose_row,'type',r.type_row,'mixture',r.mixture_row,'tracking',pg_temp.utc(t),
    'changes',(select coalesce(jsonb_agg(pg_temp.utc(c) order by position),'[]') from economics_v2.group_posture_population_changes c where tracking_id=t.id),
    'reconciliation',(select coalesce(jsonb_agg(jsonb_build_object('animal_id',coalesce(an.id,w.animal_id),
      'witness_farm_id',w.granja_id,'witness_row',w.source_row,'live_row',pg_temp.canon(pg_temp.utc(an))) order by coalesce(an.id,w.animal_id)),'[]')
      from public.animales an full join economics_v2.group_posture_population_sources w on w.animal_id=an.id
      where an.granja_id=r.granja_id or w.granja_id=r.granja_id or an.activo and an.grupo_id=r.group_id and an.proposito_id=r.purpose_id)));
  fc:=jsonb_build_object('context_version','group-posture-feed-source-context.v1','actor_id',auth.uid(),'granja_id',r.granja_id,
    'period_id',p,'mixture_id',r.mixture_id,'mixture_count',1,'component_count',4,'quantity_kg',kg,'total_cost',cost,'source_snapshot',fs,'source_digest',pg_temp.digest(fs));
  pc:=jsonb_build_object('context_version','group-posture-population-source-context.v1','actor_id',auth.uid(),'granja_id',r.granja_id,
    'period_id',p,'group_id',r.group_id,'purpose_id',r.purpose_id,'mixture_id',r.mixture_id,'starts_on',r.starts_on,'as_of',current_date,
    'historical_bird_days',0,'current_active_birds',n,'tracking_id',t.id,'activated_on',t.activated_on,'activated_at',t.activated_at,
    'origin_digest',t.source_digest,'tracking_version',t.version,'source_snapshot',ps,'source_digest',pg_temp.digest(ps));
  s:=pg_temp.canon(jsonb_build_object('source_version','group-posture-projection-source.v1','feed_context',fc,'population_context',pc,'assumptions',a,'metrics',m));
  e:=jsonb_build_object('context_version','group-posture-projection-context.v1','actor_id',auth.uid(),'granja_id',r.granja_id,
    'period_id',p,'group_id',r.group_id,'purpose_id',r.purpose_id,'mixture_id',r.mixture_id,'starts_on',r.starts_on,'as_of',current_date,
    'assumptions',pg_temp.canon(a),'metrics',m,'source_snapshot',s,'source_digest',pg_temp.digest(s));
  perform pg_temp.ok(v=e and (v->'source_snapshot')::text=s::text,'FULL13 projection, literal17 metrics, FULL real sources, canonical UTC/hash');
end; $$;
select pg_temp.ok(s.value->>'note'='Initial scenario' and s.value->>'calculation_version'='group-posture-scenario.v1'
  and s.value->'assumptions'=a.value,'first SAVE normalized note/current version/exact assumptions') from first_save s cross join assumptions a;
select pg_temp.projection(s.value->'result',(p.value->>'id')::uuid,2,7,15,a.value,m.value)
  from first_save s cross join periods p cross join assumptions a cross join metrics m where p.label='covered';
create function pg_temp.read_checked(f uuid,p uuid) returns jsonb language plpgsql set timezone='UTC' as $$
declare r jsonb:=pg_temp.checked(pg_temp.call(f,p)); s jsonb; begin
  select pg_temp.utc(x) into s from economics_v2.group_posture_scenarios x where granja_id=f and period_id=p
    and calculation_version='group-posture-scenario.v1' and assumptions ? 'feed_rate_kg_per_bird_day' order by created_at desc,id desc limit 1;
  if s is null then perform pg_temp.ok(r='[]','authorized empty READ is [] not NULL');
  else perform pg_temp.ok(jsonb_array_length(r)=1 and ((r->0)-'result')=(s-'id')||jsonb_build_object(
    'scenario_id',s->'id','result_origin','recomputed_source'),'READ exact one-element11 envelope, latest rank, unchanged saved audit/provenance'); end if;
  return r; end; $$;
do $catalog$ declare p record; x record; rel oid:='economics_v2.group_posture_scenarios'::regclass; begin
  for x in select * from (values ('save_group_posture_scenario','uuid,uuid,jsonb,text','v',array['p_granja_id','p_period_id','p_assumptions','p_note'],'jsonb'),
    ('read_latest_group_posture_scenario','uuid,uuid','s',array['p_granja_id','p_period_id'],'jsonb'),
    ('guard_group_posture_scenario','','v',array[]::text[],'trigger')) z(name,args,vol,names,ret) loop
    select * into strict p from pg_proc where oid=to_regprocedure('economics_v2.'||x.name||'('||x.args||')');
    perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile::text=x.vol and p.prokind='f'
      and p.prolang=(select oid from pg_language where lanname='plpgsql') and p.prorettype=x.ret::regtype
      and not p.proretset and not p.proisstrict and p.pronargdefaults=0 and p.provariadic=0 and p.proargmodes is null
      and coalesce(p.proargnames,array[]::text[])=x.names and p.pronargs=cardinality(x.names)
      and p.proconfig=array['search_path=""','TimeZone=UTC'] and (select count(*)=1 from pg_proc where pronamespace=p.pronamespace and proname=p.proname),'exact private function metadata');
    perform pg_temp.ok(not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) where grantee<>p.proowner)
      and not has_function_privilege('anon',p.oid,'EXECUTE') and not has_function_privilege('authenticated',p.oid,'EXECUTE')
      and not has_function_privilege('service_role',p.oid,'EXECUTE'),'owner-only function ACL'); end loop;
  perform pg_temp.ok((select relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity from pg_class where oid=rel)
    and not exists(select 1 from pg_policy where polrelid=rel),'table postgres/FORCE RLS/no policies');
  perform pg_temp.ok(not exists(select 1 from pg_class c cross join lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
    where c.oid=rel and a.grantee<>c.relowner) and not exists(select 1 from pg_attribute where attrelid=rel and attacl is not null),'owner-only relation ACL, no column grant escape');
  perform pg_temp.ok((select count(*)=9 and bool_and(atthasdef=false and attnotnull=(attname<>'note')) from pg_attribute where attrelid=rel and attnum>0 and not attisdropped),'exact9 columns, nullability, no defaults');
  for x in select * from (values ('id','uuid'),('granja_id','uuid'),('period_id','uuid'),('calculation_version','text'),
    ('assumptions','jsonb'),('saved_projection','jsonb'),('note','text'),('created_by','uuid'),('created_at','timestamptz')) z(name,typ) loop
    perform pg_temp.ok(exists(select 1 from pg_attribute where attrelid=rel and attname=x.name and atttypid=x.typ::regtype),'exact column type'); end loop;
  perform pg_temp.ok(exists(select 1 from pg_constraint where conrelid=rel and contype='p' and conkey=array[(select attnum from pg_attribute where attrelid=rel and attname='id')])
    and (select count(*)=2 from pg_constraint where conrelid=rel and contype='f' and convalidated
      and (confrelid='public.granjas'::regclass and conkey=array[(select attnum from pg_attribute where attrelid=rel and attname='granja_id')]
        or confrelid='economics_v2.group_posture_financial_periods'::regclass and conkey=array[(select attnum from pg_attribute where attrelid=rel and attname='period_id')])
      and confkey=array[(select attnum from pg_attribute where attrelid=confrelid and attname='id')]),'structural PK and real period/farm FKs, not quoted DDL');
  perform pg_temp.ok(not exists(select 1 from pg_index where indrelid=rel and indisunique and not indisprimary),'retention not blocked by period/version uniqueness');
  perform pg_temp.ok(exists(select 1 from pg_index i where i.indrelid=rel and not i.indisunique and i.indisvalid and i.indisready and i.indnkeyatts=5 and i.indnatts=5 and i.indpred is null
    and (select array_agg(a.attname::text order by k.n) from unnest(i.indkey::smallint[]) with ordinality k(att,n) join pg_attribute a on a.attrelid=rel and a.attnum=k.att where k.n<=5)
      =array['granja_id','period_id','calculation_version','created_at','id'] and i.indoption[3]&1=1 and i.indoption[4]&1=1
    and exists(select 1 from pg_class c join pg_am am on am.oid=c.relam where c.oid=i.indexrelid and am.amname='btree')),'real descending latest-compatible B-tree');
  perform pg_temp.ok((select count(*)=3 and bool_and(tgenabled='O' and not tgisinternal and tgfoid='economics_v2.guard_group_posture_scenario()'::regprocedure
    and tgtype in (31,34,21) and tgnargs=0 and tgqual is null) and count(distinct tgtype)=3 from pg_trigger where tgrelid=rel and not tgisinternal),'EXACT three guard bindings/types, no conditional trigger');
  perform pg_temp.ok(not exists(select 1 from pg_trigger where tgrelid=rel and not tgisinternal and tgname<>case tgtype
    when 31 then 'group_posture_scenario_integrity' when 34 then 'group_posture_scenario_truncate' when 21 then 'group_posture_scenario_verify' end),'exact guard binding names');
  -- Outputs/catalogs cannot prove dynamic composer invocation counts; exactly-once remains producer-review obligation.
end; $catalog$;
do $readers$ declare f record; p uuid; who uuid; r jsonb; a jsonb; m jsonb; begin
  select * into f from ids; select (value->>'id')::uuid into p from periods where label='covered'; select value into a from assumptions; select value into m from metrics;
  foreach who in array array[f.owner_a,f.editor,f.viewer] loop perform pg_temp.actor(who);
    r:=pg_temp.read_checked(f.farm,p); perform pg_temp.projection(r#>'{0,result}',p,2,7,15,a,m);
    perform pg_temp.read_checked(f.farm,(select (value->>'id')::uuid from periods where label='empty')); end loop;
  perform pg_temp.actor(f.owner_a); end; $readers$;
-- Genuine second compatible INSERT proves retention/selection; no forged version, time, hash or ID.
create temp table retained as select pg_temp.utc(s) value from economics_v2.group_posture_scenarios s;
insert into economics_v2.group_posture_scenarios(granja_id,period_id,assumptions,note)
  select farm,(p.value->>'id')::uuid,a.value||'{"expected_unit_price":2}','  Second  ' from ids cross join periods p cross join assumptions a where p.label='covered';
select pg_temp.ok((select count(*)=2 from economics_v2.group_posture_scenarios where period_id=(p.value->>'id')::uuid),'multiple genuine compatible rows retained') from periods p where p.label='covered';
create temp table latest as select (pg_temp.read_checked(farm,(value->>'id')::uuid)->0) value from ids cross join periods where label='covered';
select pg_temp.actor(editor) from ids;
create temp table updated as select pg_temp.save_checked(pg_temp.call(farm,(p.value->>'id')::uuid,a.value,'   ',true)) value
  from ids cross join periods p cross join assumptions a where p.label='covered';
select pg_temp.ok(u.value->'scenario_id'=l.value->'scenario_id' and u.value->'note'='null'::jsonb
  and u.value->>'created_by'=f.editor::text and (u.value->>'created_at')::timestamptz>=(l.value->>'created_at')::timestamptz,
  'SAVE updates SAME newest ID, resets actual creator/time (equal transaction clocks allowed), blank note NULL') from updated u cross join latest l cross join ids f;
select pg_temp.ok(not exists(select 1 from retained r where r.value->>'id'<>(select value->>'scenario_id' from updated)
  and not exists(select 1 from economics_v2.group_posture_scenarios s where pg_temp.utc(s)=r.value)),'nonselected retained rows exactly unchanged');
create temp table repeated as select pg_temp.save_checked(pg_temp.call(farm,(p.value->>'id')::uuid,a.value,null,true)) value from ids cross join periods p cross join assumptions a where p.label='covered';
select pg_temp.ok(r.value->'scenario_id'=u.value->'scenario_id','equivalent repeated SAVE reuses compatible ID, no HTTP idempotence claim') from repeated r cross join updated u;
do $four_inputs$ declare f uuid; p uuid; a jsonb; m jsonb; x record; r jsonb; begin
  select farm into f from ids; select (value->>'id')::uuid into p from periods where label='covered'; select value into a from assumptions; select value into m from metrics;
  for x in select * from (values
    ('{"expected_unit_price":2}'::jsonb,'{"projected_revenue":56,"projected_balance":36,"projected_margin":36}'::jsonb),
    ('{"production_per_day":5}','{"expected_units":35,"projected_revenue":105,"projected_balance":85,"projected_margin":85}'),
    ('{"feed_rate_kg_per_bird_day":1}','{"remaining_days":4,"projected_horizon_days":4,"expected_units":16,"projected_revenue":48,"projected_balance":28,"projected_margin":28}'),
    ('{"other_costs":7}','{"projected_total_cost":22,"projected_balance":62,"projected_margin":62}'),
    ('{"expected_unit_price":0,"production_per_day":0,"other_costs":0}','{"expected_units":0,"projected_revenue":0,"projected_total_cost":15,"projected_balance":-15,"projected_margin":-15}')) z(delta,expected) loop
    if x.delta ? 'feed_rate_kg_per_bird_day' then x.expected:=x.expected||jsonb_build_object('expected_end_exclusive',current_date+4); end if;
    r:=pg_temp.save_checked(pg_temp.call(f,p,a||x.delta,null,true)); perform pg_temp.projection(r->'result',p,2,7,15,a||x.delta,m||x.expected);
  end loop;
  perform pg_temp.save_checked(pg_temp.call(f,p,a,null,true)); end; $four_inputs$;
select pg_temp.actor(owner_a) from ids;
-- Real current-source change after saving: capture remains enabled; no cached metrics on viewer READ.
update public.animales set activo=false where id=(select min(id::text)::uuid from birds);
update public.comida set precio=20.25 where id=(select food_id from ingredients where label='covered' and n=1);
update public.mezcla_comida set cantidad=4.5 where id=(select component_id from ingredients where label='covered' and n=1);
select pg_temp.actor(viewer) from ids;
create temp table current_read as select pg_temp.read_checked(farm,(value->>'id')::uuid) value from ids cross join periods where label='covered';
select pg_temp.projection(r.value#>'{0,result}',(p.value->>'id')::uuid,1,9,25,a.value,
  m.value||'{"available_feed_kg":9,"remaining_kg":9,"current_active_birds":1,"remaining_days":18,"projected_horizon_days":18,"weighted_average_birds":1,
    "expected_units":72,"projected_revenue":216,"projected_total_cost":30,"projected_balance":186,"projected_margin":186}'
    ||jsonb_build_object('expected_end_exclusive',current_date+18)) from current_read r cross join periods p cross join assumptions a cross join metrics m where p.label='covered';
select pg_temp.ok(r.value#>'{0,saved_projection}'=u.value->'saved_projection' and r.value#>>'{0,result,source_digest}'<>u.value#>>'{saved_projection,source_digest}'
  and r.value#>>'{0,created_by}'=f.editor::text and r.value#>>'{0,result,actor_id}'=f.viewer::text,'saved editor provenance retained, real CURRENT viewer source differs') from current_read r cross join updated u cross join ids f;
set local timezone='Pacific/Auckland';
select pg_temp.ok(pg_temp.read_checked(farm,(p.value->>'id')::uuid)=r.value and current_setting('TimeZone')='Pacific/Auckland',
  'same typed source instants canonical +00:00; caller zone restored') from ids cross join periods p cross join current_read r where p.label='covered';
set local timezone='UTC';
select pg_temp.actor(owner_a) from ids;
do $refusals$ declare f record; p uuid; empty_id uuid; a jsonb; x record; who uuid; begin
  select * into f from ids; select (value->>'id')::uuid into p from periods where label='covered';
  select (value->>'id')::uuid into empty_id from periods where label='empty'; select value into a from assumptions;
  perform pg_temp.checked(pg_temp.call(null,p,a,null,true),'22023','invalid_request','granja_id',null,true);
  perform pg_temp.checked(pg_temp.call(f.farm,null),'22023','invalid_request','period_id',null);
  perform pg_temp.checked(pg_temp.call(f.farm,null,a,null,true),'22023','invalid_request','period_id',null,true);
  perform pg_temp.checked(pg_temp.call(f.farm,f.marker,'[]',null,true),'42501','forbidden','period_id',f.marker,true);
  perform pg_temp.actor(f.owner_b); perform pg_temp.checked(pg_temp.call(f.other_farm,p,a,null,true),'42501','forbidden','period_id',p,true);
  perform pg_temp.actor(f.owner_b); perform pg_temp.checked(pg_temp.call(f.other_farm,p),'42501','forbidden','period_id',p);
  perform pg_temp.actor(f.owner_a); perform pg_temp.checked(pg_temp.call(f.farm,f.marker),'42501','forbidden','period_id',f.marker);
  foreach who in array array[f.viewer,f.owner_b,null::uuid] loop perform pg_temp.actor(who);
    perform pg_temp.checked(pg_temp.call(f.farm,p,'[]',null,true),'42501','forbidden','granja_id',f.farm,true); end loop;
  foreach who in array array[f.owner_b,null::uuid] loop perform pg_temp.actor(who);
    perform pg_temp.checked(pg_temp.call(f.farm,empty_id),'42501','forbidden','granja_id',null); end loop;
  perform pg_temp.actor(f.owner_a);
  for x in select v from (values(null::jsonb),('[]'::jsonb),('null'::jsonb)) z(v) loop
    perform pg_temp.checked(pg_temp.call(f.farm,p,x.v,null,true),'22023',null,null,null,false,null,'Projection assumptions must be an object'); end loop;
  for x in select v from (values(a-'other_costs'),(a||'{"extra":1}'),(a||'{"other_costs":null}'),(a||'{"other_costs":"bad"}')) z(v) loop
    perform pg_temp.checked(pg_temp.call(f.farm,p,x.v,null,true),'22023',null,null,null,false,null,'Projection assumptions must be numeric'); end loop;
  perform pg_temp.checked(pg_temp.call(f.farm,p,a||'{"feed_rate_kg_per_bird_day":0}',null,true),'22023',null,null,null,false,null,'Projection assumptions are outside the supported range');
  perform pg_temp.checked(pg_temp.call(f.farm,p,a||'{"feed_rate_kg_per_bird_day":"NaN"}',null,true),'0A000');
  perform pg_temp.checked(pg_temp.call(f.farm,p,a||'{"feed_rate_kg_per_bird_day":0.00000000000000000001}',null,true),'22003');
  for x in select (value->>'id')::uuid id from periods where label in ('missing','closed') loop
    perform pg_temp.checked(pg_temp.call(f.farm,x.id,a,null,true),'55000','population_coverage_unavailable','period_id',x.id); end loop;
end; $refusals$;
update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm from ids);
select pg_temp.checked(pg_temp.call(farm,(p.value->>'id')::uuid),'42501','forbidden','granja_id',null) from ids cross join periods p where p.label='empty';
select pg_temp.checked(pg_temp.call(farm,(p.value->>'id')::uuid,a.value,null,true),'42501','forbidden','granja_id',farm,true) from ids cross join periods p cross join assumptions a where p.label='covered';
update economics_v2.feature_flags set economics_v2_enabled=true where granja_id=(select farm from ids);
delete from public.miembros_granja where granja_id=(select farm from ids) and user_id=(select viewer from ids);
select pg_temp.actor(viewer) from ids;
select pg_temp.checked(pg_temp.call(farm,(p.value->>'id')::uuid),'42501','forbidden','granja_id',null) from ids cross join periods p where p.label='empty';
select pg_temp.actor(owner_a) from ids;
insert into public.miembros_granja(granja_id,user_id,rol) select farm,viewer,'viewer'::public.rol_miembro from ids;
select pg_temp.actor(viewer) from ids;
select pg_temp.checked(format('insert into economics_v2.group_posture_scenarios(granja_id,period_id,assumptions) values(%L::uuid,%L::uuid,%L::jsonb) returning to_jsonb(group_posture_scenarios)',farm,p.value->>'id',a.value),
  '42501','forbidden','granja_id',farm,true) from ids cross join periods p cross join assumptions a where p.label='empty';
select pg_temp.actor(owner_b) from ids;
select pg_temp.checked(format('insert into economics_v2.group_posture_scenarios(granja_id,period_id,assumptions) values(%L::uuid,%L::uuid,%L::jsonb) returning to_jsonb(group_posture_scenarios)',other_farm,p.value->>'id',a.value),
  '42501','forbidden','period_id',(p.value->>'id')::uuid,true) from ids cross join periods p cross join assumptions a where p.label='covered';
select pg_temp.actor(owner_a) from ids;
-- Every directly supplied derived field is refused; raw note/assumptions remain the only writable data.
do $tamper$ declare s record; x record; begin select * into s from economics_v2.group_posture_scenarios order by created_at desc,id desc limit 1;
  for x in select * from (values ('id','gen_random_uuid()'),('granja_id','gen_random_uuid()'),('period_id','gen_random_uuid()'),
    ('calculation_version',quote_literal('unknown')),('saved_projection',quote_literal('{}')||'::jsonb'),
    ('created_by','gen_random_uuid()'),('created_at','clock_timestamp()+interval ''1 day''')) z(col,val) loop
    perform pg_temp.checked(format('update economics_v2.group_posture_scenarios set %I=%s where id=%L::uuid returning to_jsonb(group_posture_scenarios)',x.col,x.val,s.id),
      '23514','invariant_violation','scenario_id',s.id,true); end loop;
  for x in select * from (values ('id','gen_random_uuid()'),('calculation_version',quote_literal('group-posture-scenario.v1')),
    ('saved_projection',quote_literal('{}')||'::jsonb'),('created_by','gen_random_uuid()'),('created_at','now()')) z(col,val) loop
    perform pg_temp.checked(format('insert into economics_v2.group_posture_scenarios(granja_id,period_id,assumptions,%I) values(%L::uuid,%L::uuid,%L::jsonb,%s) returning to_jsonb(group_posture_scenarios)',x.col,s.granja_id,s.period_id,s.assumptions,x.val),
      '23514','invariant_violation','scenario_id',null,true); end loop;
  perform pg_temp.checked(format('delete from economics_v2.group_posture_scenarios where id=%L::uuid returning to_jsonb(group_posture_scenarios)',s.id),'23514','invariant_violation','scenario_id',s.id,true);
  perform pg_temp.checked('truncate economics_v2.group_posture_scenarios','23514','invariant_violation','scenario_id',null,true);
end; $tamper$;
-- Fixture-only rollback quarantine for impossible corruption; NEVER a supported future-version producer.
do $quarantine$ declare f uuid; p uuid; s uuid; b jsonb:=pg_temp.state(); begin
  select farm into f from ids; select (value->>'id')::uuid into p from periods where label='covered'; select (value->>'scenario_id')::uuid into s from updated;
  begin
    alter table economics_v2.group_posture_scenarios disable trigger user;
    update economics_v2.group_posture_scenarios set saved_projection=jsonb_set(saved_projection,'{source_digest}','"corrupt"') where id=s;
    alter table economics_v2.group_posture_scenarios enable trigger user;
    perform pg_temp.checked(pg_temp.call(f,p),'23514','invariant_violation','scenario_id',s);
    perform pg_temp.checked(pg_temp.call(f,p,(select value from assumptions),null,true),'23514','invariant_violation','scenario_id',s,true);
    raise exception using errcode='ZT001'; exception when sqlstate 'ZT001' then null; end;
  perform pg_temp.ok(pg_temp.state()=b,'supported corrupt newest row fails, never falls back; quarantine fully rolled back');
  perform pg_temp.checked(format('update economics_v2.group_posture_scenarios set calculation_version=''future-unapproved'' where id=%L::uuid returning to_jsonb(group_posture_scenarios)',s),
    '23514','invariant_violation','scenario_id',s,true);
end; $quarantine$;
-- Propagated source failure on SELECTED saved row, not only on an unsaved period.
do $source_error$ declare f uuid; p uuid; mix uuid; b jsonb:=pg_temp.state(); begin
  select farm into f from ids; select (value->>'id')::uuid into p from periods where label='covered'; select mixture_id into mix from scopes where label='covered';
  begin update public.mezcla_comida set cantidad=null where mezcla_id=mix;
    perform pg_temp.checked(pg_temp.call(f,p),'23514','invariant_violation','mixture_id',mix);
    raise exception using errcode='ZT001'; exception when sqlstate 'ZT001' then null; end;
  perform pg_temp.ok(pg_temp.state()=b,'current source refusal never returns empty or cached saved metrics; full rollback'); end; $source_error$;
-- Missing tracking is NEGATIVE quarantine only, not supported deletion or fabricated past coverage.
do $missing_coverage$ declare f uuid; p uuid; t uuid; b jsonb:=pg_temp.state(); begin
  select farm into f from ids; select (value->>'id')::uuid into p from periods where label='covered'; select (value->>'id')::uuid into t from activations where label='covered';
  begin
    alter table economics_v2.group_posture_population_changes disable trigger user;
    alter table economics_v2.group_posture_population_tracking disable trigger user;
    delete from economics_v2.group_posture_population_changes where tracking_id=t;
    delete from economics_v2.group_posture_population_tracking where id=t;
    alter table economics_v2.group_posture_population_changes enable trigger user;
    alter table economics_v2.group_posture_population_tracking enable trigger user;
    perform pg_temp.checked(pg_temp.call(f,p),'55000','population_coverage_unavailable','period_id',p);
    raise exception using errcode='ZT001'; exception when sqlstate 'ZT001' then null; end;
  perform pg_temp.ok(pg_temp.state()=b,'selected saved scenario missing coverage propagates55000, no cache/empty fallback; ALL quarantine restored'); end; $missing_coverage$;
-- Fault injection is fixture-local DDL, counted here, restored including catalogs after each subtransaction.
create function pg_temp.fault() returns trigger language plpgsql as $$ begin
  if tg_argv[0]='suppress' then return null; end if;
  if tg_argv[0]='corrupt' then new.saved_projection:=jsonb_set(new.saved_projection,'{source_digest}','"forged"'); return new; end if;
  if tg_argv[0]='late' then
    if new.note is distinct from 'Fixture late replacement' then update economics_v2.group_posture_scenarios set note='Fixture late replacement' where id=new.id; end if;
    return new; end if;
  raise exception using errcode='ZT002',message='Fixture late fault'; end; $$;
do $faults$ declare x record; b jsonb; f uuid; p uuid; a jsonb; q text; begin
  select farm into f from ids; select value into a from assumptions;
  for x in select * from (values ('before','insert','empty','23514','suppress'),('before','update','covered','23514','suppress'),
    ('after','insert','empty','ZT002','raise'),('after','update','covered','ZT002','raise'),
    ('before','insert','empty','23514','corrupt'),('before','update','covered','23514','corrupt'),
    ('after','insert','empty','23514','late'),('after','update','covered','23514','late')) z(timing,event,label,state,mode) loop
    select (value->>'id')::uuid into p from periods where label=x.label; b:=pg_temp.state();
    begin execute format('create trigger zzzz_fixture_fault %s %s on economics_v2.group_posture_scenarios for each row execute function pg_temp.fault(%L)',x.timing,x.event,x.mode);
      q:=pg_temp.call(f,p,a,null,true); perform pg_temp.checked(q,x.state);
      raise exception using errcode='ZT001'; exception when sqlstate 'ZT001' then null; end;
    perform pg_temp.ok(pg_temp.state()=b,'BEFORE/AFTER INSERT/UPDATE failure restores ALL scenario/source/catalog/sequence state'); end loop;
end; $faults$;
do $acl$ declare r text; f uuid; p uuid; a jsonb; q text; begin
  select farm into f from ids; select value into a from assumptions; select (value->>'id')::uuid into p from periods where label='covered';
  foreach r in array array['anon','authenticated','service_role'] loop
    perform pg_temp.ok(not has_table_privilege(r,'economics_v2.group_posture_scenarios','SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'),'no client table rights');
    perform pg_temp.checked(pg_temp.call(f,p),'42501',null,null,null,false,r);
    perform pg_temp.checked(pg_temp.call(f,p,a,null,true),'42501',null,null,null,false,r);
    foreach q in array array['select to_jsonb(s) from economics_v2.group_posture_scenarios s limit 1',
      'insert into economics_v2.group_posture_scenarios(note) values (''forged'')',
      'update economics_v2.group_posture_scenarios set note=''forged''','delete from economics_v2.group_posture_scenarios','truncate economics_v2.group_posture_scenarios'] loop
      perform pg_temp.checked(q,'42501',null,null,null,false,r); end loop; end loop;
end; $acl$;
set constraints all immediate;
select pg_temp.ok(current_date=(clock_timestamp() at time zone 'UTC')::date,'same actual UTC day through end; no fabricated multiday evidence');
select jsonb_build_object('result','fixture_reached_end','fixture','posture-scenario-persistence','marker',f.marker,'ids',to_jsonb(f),
  'scopes',(select jsonb_agg(to_jsonb(s) order by label) from scopes s),'periods',(select jsonb_agg(to_jsonb(p) order by label) from periods p),
  'tracking',(select jsonb_agg(to_jsonb(t) order by label) from activations t),'scenarios',(select jsonb_agg(pg_temp.utc(s) order by id) from economics_v2.group_posture_scenarios s where granja_id=f.farm),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_posture_scenario_persistence_only','live_recomputation_proven',true,
  'actual_multiday_capture_proven',false,'public_http_proven',false,'production_integrated',false,'concurrency_proven',false,'independent_review','pending',
  'cleanup','ROLLBACK; marker/IDs for read-only absence checks; producer/install still require separate consent') evidence from ids f;
rollback;
