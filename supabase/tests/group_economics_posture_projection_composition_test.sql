begin;
-- AUTHOR ONLY: human isolated Sandbox postgres execution of this WHOLE BEGIN/ROLLBACK file.
-- Human missing-function RED first; producer authoring AND installation need separate consent.
-- HARD complete-unit800. Prewrite forecast: fixture<=500 + ALL new producer<=240 + canonical17
-- =757, margin43. All temporary helpers/comments/setup below count toward the fixture.
-- Producer240 reserve: transaction/name/dependency preflight45; declaration/config20;
-- reader calls/order15; full-context coherence40; single kernel mapping20;
-- assumptions/canonical snapshot/envelope/hash40; owner/closed ACL10; comments/slack50.
-- Exactly ONE new runtime function, no new helpers/tables/journal or hidden/copied reader bodies.
-- Direct small reused canonical17 is charged: 20261002203000:30-46, not copied or reinstalled.
-- Existing independently qualified API dependencies OUTSIDE this diff/current-unit new-code count:
-- population reader+actual fold 20261021170000=307 (fixture438; human GREEN252 reported),
-- feed reader 20261021140000=178 (fixture440), kernel 20261021120000=141 (fixture278).
-- Setup-only existing financial admission/guards 20261021130000=316 (human GREEN241 reported),
-- tracking activation/capture 20261021160000=396 (human GREEN620 reported); no requalification here.
-- Prior MAX900/MAX1000 exceptions do not transfer. No whole-codebase double charge or helper hiding.
-- FROZEN unique name distinguishes source composition from the existing primitive kernel:
-- economics_v2.project_group_posture_financial_period(p_granja_id uuid,p_period_id uuid,
-- p_expected_unit_price numeric,p_production_per_day numeric,
-- p_feed_rate_kg_per_bird_day numeric,p_other_costs numeric) RETURNS jsonb.
-- PLPGSQL STABLE SECURITY INVOKER, CALLED ON NULL INPUT, postgres owner, no defaults/overloads,
-- search_path='', TimeZone=UTC; owner-only ACL, no PUBLIC/anon/authenticated/service_role EXECUTE.
-- No source writes, locks, sequence calls, Cycle fallback, persistence, public gateway or Flutter.
-- Runtime order: feed reader ONCE -> population reader ONCE -> coherence -> kernel ONCE -> envelope.
-- Each reader receives only the exact two supplied IDs. Their errors propagate UNCHANGED;
-- no blanket catch, no writer actor/error helper, no pre-reader assumption validation.
-- Both STABLE readers/auth queries inherit ONE caller-statement MVCC snapshot, not fresh snapshots.
-- Owner/editor/viewer and enabled flag are delegated to qualified read authorization, not writers.
-- Date authority is population.as_of: its EXISTING single clock_timestamp sample, server UTC.
-- Composition samples NO second clock and does NOT compare that sample to current_date/now().
-- Feed has no as_of and uses transaction UTC current_date for validation; retain that dependency
-- limitation honestly. No shared-clock claim across dependency internals or midnight-race guarantee.
-- Financial close does NOT clamp population.as_of/history or force active birds to zero.
-- Require matching actor/farm/period/mixture between contexts and supplied IDs; feed snapshot
-- period/group/purpose/mixture COMPLETE rows equal population snapshot corresponding rows;
-- population direct group/purpose/start/mixture identities match those stored rows and postura.
-- Unexpected context mismatch =>23514, message='Invalid Group economics read', DETAIL EXACT4
-- contract_version='group-economics.forward.v3',code='invariant_violation',field='period_id',entity_id=input.
-- Missing/preactivation coverage remains55000/population_coverage_unavailable/period_id/ID;
-- never repair it with live count, activation clipping, baseline or Cycle membership.
-- Kernel mapping in declared order: population.as_of, population.starts_on,
-- feed.source_snapshot.mixture.fecha_inicio, feed.mixture_count, feed.quantity_kg, feed.total_cost,
-- population.historical_bird_days, population.current_active_birds, the FOUR actual numeric inputs.
-- Preserve legacy assumption comparisons/native NaN/Infinity arithmetic/cast errors; no finite policy.
-- Kernel null22023 'Projection inputs must be present'; range22023
-- 'Projection assumptions are outside the supported range'; native failures unchanged, no wrapper.
-- Output EXACT13: context_version='group-posture-projection-context.v1',actor_id,granja_id,period_id,
-- group_id,purpose_id,mixture_id,starts_on,as_of,assumptions,metrics,source_snapshot,source_digest.
-- assumptions EXACT4 expected_unit_price,production_per_day,feed_rate_kg_per_bird_day,other_costs;
-- retain all actual inputs (canonical numeric scale), no defaults. metrics is actual kernel JSON17,
-- unchanged; production/day is GROUP good eggs/day, cost SUM(food.precio), NOT quantity*price.
-- Snapshot EXACT5 source_version='group-posture-projection-source.v1',feed_context,
-- population_context,assumptions,metrics; COMPLETE contexts, no stripped metadata or digest-only proxy.
-- Snapshot recursively canonical numeric trim_scale, typed nested clocks UTC +00:00;
-- digest lowercase SHA256(UTF8(canonical snapshot::text)). Provenance is not a future-write fence.
-- Real today-only setup below gives zero historical days, two birds, 7kg, cost15;
-- 0.5kg/bird/day =>1kg/day =>7 days (168 hours), group4 eggs/day =>28, price3 =>84,
-- other5 =>cost20 and balance/margin64. No formula copied into expected-metrics helper.
-- Positive elapsed/exhaustion/covered closed-period integration requires actual future days;
-- cannot manufacture that coverage with retimed source clocks, imports or disabled capture.
set local timezone='UTC';
set local datestyle='ISO, YMD';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor,gen_random_uuid() viewer,
  gen_random_uuid() farm,gen_random_uuid() other_farm,gen_random_uuid() kind,
  gen_random_uuid() other_kind,gen_random_uuid() purpose,gen_random_uuid() other_purpose;
create temp table scopes as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  gen_random_uuid() operation from unnest(array['covered','missing','old','closed','foreign','prior']) label;
update scopes set group_id=(select group_id from scopes where label='covered') where label='prior';
create temp table birds as select label,gen_random_uuid() id from unnest(array['a','b','deleted','outsider']) label;
create temp table ingredients as select s.label,x.n,gen_random_uuid() component_id,
  gen_random_uuid() food_id,gen_random_uuid() category_id,x.kg,x.cost from scopes s cross join
  (values(1,2.500::numeric,10.250::numeric),(2,3.500::numeric,null::numeric),
    (3,null::numeric,0.000::numeric),(4,1.000::numeric,4.750::numeric)) x(n,kg,cost);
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
-- Read-only independent state oracle; no observer trigger may mask legitimate negative setup.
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
  select farm,owner_a,'Projection composition',owner_a from ids union all select other_farm,owner_b,'Foreign composition',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
  select farm,editor,'editor'::public.rol_miembro from ids union all select farm,viewer,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled) select farm,true from ids union all select other_farm,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
  select kind,farm,'Composition type',owner_a from ids union all select other_kind,other_farm,'Foreign type',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
  select purpose,farm,'Composition posture','postura',owner_a from ids union all select other_purpose,other_farm,'Foreign posture','postura',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
  select group_id,case when label='foreign' then other_farm else farm end,case when label='foreign' then other_kind else kind end,
    'Composition '||label,case when label='foreign' then owner_b else owner_a end from ids cross join scopes where label<>'prior';
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,activo,fecha_adquisicion,created_by,notas)
  select b.id,f.farm,f.kind,case when b.label='outsider' then null else s.group_id end,f.purpose,true,current_date-100,f.owner_a,b.label
    from ids f cross join birds b cross join scopes s where s.label='covered';
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
  select s.mixture_id,case when s.label='foreign' then f.other_farm else f.farm end,s.group_id,
    case when s.label='prior' then current_date-10 when s.label in ('old','closed') then current_date-3 else current_date end,
    case when s.label='prior' then current_date-8 when s.label='closed' then current_date-1 end,
    case when s.label='foreign' then f.owner_b else f.owner_a end from ids f cross join scopes s
    order by case when s.label='prior' then 0 else 1 end,s.label;
insert into public.cat_comida(id,granja_id,nombre,created_by)
  select i.category_id,case when i.label='foreign' then other_farm else farm end,'Composition ingredient '||i.food_id,
    case when i.label='foreign' then owner_b else owner_a end from ids cross join ingredients i;
insert into public.comida(id,granja_id,cat_comida_id,cantidad,precio)
  select food_id,case when label='foreign' then other_farm else farm end,category_id,123.000,
    case when label='prior' then 999::numeric else cost end from ids cross join ingredients order by n desc,label;
insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
  select i.component_id,case when i.label='foreign' then other_farm else farm end,s.mixture_id,i.food_id,
    case when i.label='prior' then 100::numeric else i.kg end from ids cross join ingredients i join scopes s using(label) order by i.n desc,i.label;
select pg_temp.ok(current_user='postgres' and current_setting('transaction_isolation')='read committed','human postgres READ COMMITTED required');
select pg_temp.actor(owner_a) from ids;
create temp table periods as select s.label,economics_v2.admit_group_posture_financial_period(f.farm,s.group_id,f.purpose,s.mixture_id) value
  from ids f cross join scopes s where s.label not in ('foreign','prior');
select pg_temp.actor(owner_b) from ids;
insert into periods select s.label,economics_v2.admit_group_posture_financial_period(f.other_farm,s.group_id,f.other_purpose,s.mixture_id)
  from ids f cross join scopes s where s.label='foreign';
select pg_temp.actor(owner_a) from ids;
create temp table activations as select s.label,economics_v2.activate_group_posture_population_tracking(f.farm,s.group_id,f.purpose,s.operation) value
  from ids f cross join scopes s where s.label in ('covered','old','closed');
select pg_temp.actor(editor) from ids;
update public.animales set activo=false where id=(select id from birds where label='a');
update public.animales set notas='Actual outsider gap' where id=(select id from birds where label='a');
update public.animales set activo=true where id=(select id from birds where label='a');
update public.animales set notas='Actual captured metadata' where id=(select id from birds where label='a');
delete from public.animales where id=(select id from birds where label='deleted');
select pg_temp.actor(owner_a) from ids;
set constraints all immediate;
select pg_temp.ok(current_date=(clock_timestamp() at time zone 'UTC')::date
  and (select bool_and((value->>'activated_on')::date=current_date) from activations),
  'actual UTC activation day only; rerun after midnight, never retime captured rows');
create temp table before_first as select pg_temp.state() value;
-- FIRST NEW FUNCTION CALL: real qualified sources; missing producer must raise uncaught42883.
create temp table first_read as select economics_v2.project_group_posture_financial_period(
  p_granja_id=>f.farm::uuid,p_period_id=>(p.value->>'id')::uuid,
  p_expected_unit_price=>3::numeric,p_production_per_day=>4::numeric,
  p_feed_rate_kg_per_bird_day=>0.5::numeric,p_other_costs=>5::numeric) value
  from ids f cross join periods p where p.label='covered';
-- No proposed-function catalog/signature lookup occurred before the genuine call above.
select pg_temp.ok(pg_temp.state()=value,'first projection leaves ALL rows/sequences/catalog unchanged') from before_first;
create function pg_temp.call(f uuid,p uuid,a jsonb default '{"expected_unit_price":3,"production_per_day":4,"feed_rate_kg_per_bird_day":0.5,"other_costs":5}')
returns text language sql as $$ select format('select economics_v2.project_group_posture_financial_period(p_granja_id=>%L::uuid,p_period_id=>%L::uuid,p_expected_unit_price=>%L::numeric,p_production_per_day=>%L::numeric,p_feed_rate_kg_per_bird_day=>%L::numeric,p_other_costs=>%L::numeric)',
  f,p,a->>'expected_unit_price',a->>'production_per_day',a->>'feed_rate_kg_per_bird_day',a->>'other_costs'); $$;
create function pg_temp.checked(q text,expected text default null,code text default null,field text default null,
  entity uuid default null,role_name text default null,exact_message text default null) returns jsonb language plpgsql as $$
declare b jsonb:=pg_temp.state(); r jsonb; s text; d text; m text; begin
  begin if role_name is not null then execute format('set local role %I',role_name); end if; execute q into r;
  exception when others then get stacked diagnostics s=returned_sqlstate,d=pg_exception_detail,m=message_text; end;
  reset role;
  perform pg_temp.ok(s is not distinct from expected,format('SQLSTATE expected=%s actual=%s message=%s detail=%s',expected,s,m,d));
  perform pg_temp.ok(pg_temp.state()=b,'every read/refusal preserves ALL business/source/sequence/catalog state');
  if exact_message is not null then perform pg_temp.ok(m=exact_message,'unchanged kernel message'); end if;
  if code is not null then perform pg_temp.ok(m='Invalid Group economics read' and d::jsonb=jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',code,'field',field,'entity_id',entity),'exact unchanged reader DETAIL4'); end if;
  return r; end; $$;
-- Independent COMPLETE actual-row oracles, not calls to either reader, fold, kernel or canonical.
-- Days/count/kg/cost are supplied known literal facts from each case, not recomputed forecasts.
create function pg_temp.contexts(p uuid,n integer,kg numeric,cost numeric) returns jsonb language plpgsql set timezone='UTC' as $$
declare r record; t economics_v2.group_posture_population_tracking%rowtype; fs jsonb; ps jsonb; fc jsonb; pc jsonb; begin
  select fp.*,pg_temp.utc(fp) period_row,pg_temp.utc(g) group_row,pg_temp.utc(pu) purpose_row,
    pg_temp.utc(ty) type_row,pg_temp.utc(m) mixture_row into strict r
    from economics_v2.group_posture_financial_periods fp join public.grupos g on g.id=fp.group_id
    join public.cat_proposito_animal pu on pu.id=fp.purpose_id join public.tipo_animal ty on ty.id=g.tipo_animal_id
    join public.mezcla m on m.id=fp.mixture_id where fp.id=p;
  select * into strict t from economics_v2.group_posture_population_tracking where granja_id=r.granja_id and group_id=r.group_id and purpose_id=r.purpose_id;
  fs:=pg_temp.canon(jsonb_build_object('source_version','group-posture-feed-source.v1','period',r.period_row,
    'group',r.group_row,'purpose',r.purpose_row,'mixture',r.mixture_row,'components',
    (select jsonb_agg(jsonb_build_object('component',pg_temp.utc(mc),'food',pg_temp.utc(c),'category',pg_temp.utc(cc)) order by mc.id,c.id)
      from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id join public.cat_comida cc on cc.id=c.cat_comida_id where mc.mezcla_id=r.mixture_id)));
  ps:=pg_temp.canon(jsonb_build_object('source_version','group-posture-population-source.v1','period',r.period_row,
    'group',r.group_row,'purpose',r.purpose_row,'type',r.type_row,'mixture',r.mixture_row,'tracking',pg_temp.utc(t),
    'changes',(select coalesce(jsonb_agg(pg_temp.utc(c) order by position),'[]') from economics_v2.group_posture_population_changes c where tracking_id=t.id),
    'reconciliation',(select coalesce(jsonb_agg(jsonb_build_object('animal_id',coalesce(a.id,w.animal_id),
      'witness_farm_id',w.granja_id,'witness_row',w.source_row,'live_row',pg_temp.canon(pg_temp.utc(a))) order by coalesce(a.id,w.animal_id)),'[]')
      from public.animales a full join economics_v2.group_posture_population_sources w on w.animal_id=a.id
      where a.granja_id=r.granja_id or w.granja_id=r.granja_id or a.activo and a.grupo_id=r.group_id and a.proposito_id=r.purpose_id)));
  fc:=jsonb_build_object('context_version','group-posture-feed-source-context.v1','actor_id',auth.uid(),'granja_id',r.granja_id,
    'period_id',p,'mixture_id',r.mixture_id,'mixture_count',1,'component_count',4,'quantity_kg',kg,'total_cost',cost,'source_snapshot',fs,'source_digest',pg_temp.digest(fs));
  pc:=jsonb_build_object('context_version','group-posture-population-source-context.v1','actor_id',auth.uid(),
    'granja_id',r.granja_id,'period_id',p,'group_id',r.group_id,'purpose_id',r.purpose_id,'mixture_id',r.mixture_id,
    'starts_on',r.starts_on,'as_of',(clock_timestamp() at time zone 'UTC')::date,'historical_bird_days',0::numeric,
    'current_active_birds',n,'tracking_id',t.id,'activated_on',t.activated_on,'activated_at',t.activated_at,
    'origin_digest',t.source_digest,'tracking_version',t.version,'source_snapshot',ps,'source_digest',pg_temp.digest(ps));
  return jsonb_build_object('feed_context',fc,'population_context',pc); end; $$;
create temp table literal_metrics as select '{"purpose_code":"postura","production_basis":"good_eggs",
  "available_feed_kg":7,"historical_bird_days":0,"consumed_kg":0,"remaining_kg":7,
  "current_active_birds":2,"remaining_days":7,"projected_horizon_days":7,
  "weighted_average_birds":2,"expected_units":28,"projected_revenue":84,
  "projected_total_cost":20,"projected_balance":64,"projected_margin":64}'::jsonb
  ||jsonb_build_object('as_of',current_date,'expected_end_exclusive',current_date+7) value;
create temp table literal_assumptions as select '{"expected_unit_price":3,"production_per_day":4,"feed_rate_kg_per_bird_day":0.5,"other_costs":5}'::jsonb value;
create function pg_temp.assert_result(v jsonb,p uuid,n integer,kg numeric,cost numeric,a jsonb,m jsonb) returns void language plpgsql set timezone='UTC' as $$
declare c jsonb:=pg_temp.contexts(p,n,kg,cost); s jsonb; pc jsonb:=c->'population_context'; e jsonb; x record; begin
  s:=pg_temp.canon(c||jsonb_build_object('source_version','group-posture-projection-source.v1','assumptions',a,'metrics',m));
  e:=jsonb_build_object('context_version','group-posture-projection-context.v1','actor_id',auth.uid(),
    'granja_id',pc->'granja_id','period_id',p,'group_id',pc->'group_id','purpose_id',pc->'purpose_id','mixture_id',pc->'mixture_id',
    'starts_on',pc->'starts_on','as_of',pc->'as_of','assumptions',pg_temp.canon(a),'metrics',m,'source_snapshot',s,'source_digest',pg_temp.digest(s));
  perform pg_temp.ok(v=e,'FULL exact13 envelope, literal17 metrics, actual4 assumptions, independently built complete contexts and hash');
  perform pg_temp.ok((v->'source_snapshot')::text=s::text and v->>'source_digest' ~ '^[0-9a-f]{64}$','canonical text/UTC/digest, not only JSON numeric equality');
  for x in select * from (values(v,13),(v->'metrics',17),(v->'assumptions',4),(v->'source_snapshot',5),
    (v#>'{source_snapshot,feed_context}',11),(v#>'{source_snapshot,population_context}',18),
    (v#>'{source_snapshot,feed_context,source_snapshot}',6),(v#>'{source_snapshot,population_context,source_snapshot}',9)) z(doc,nkeys) loop
    perform pg_temp.ok((select count(*)=x.nkeys from jsonb_object_keys(x.doc)),'exact provenance/envelope field count'); end loop;
end; $$;
select pg_temp.assert_result(r.value,(p.value->>'id')::uuid,2,7,15,a.value,m.value)
  from first_read r cross join periods p cross join literal_assumptions a cross join literal_metrics m where p.label='covered';
do $metadata$ declare p record; role_name text; begin
  select * into strict p from pg_proc where oid='economics_v2.project_group_posture_financial_period(uuid,uuid,numeric,numeric,numeric,numeric)'::regprocedure;
  perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile='s' and p.prokind='f'
    and p.prolang=(select oid from pg_language where lanname='plpgsql') and p.prorettype='jsonb'::regtype
    and not p.proretset and not p.proisstrict and p.pronargs=6 and p.pronargdefaults=0 and p.provariadic=0
    and p.proargnames=array['p_granja_id','p_period_id','p_expected_unit_price','p_production_per_day','p_feed_rate_kg_per_bird_day','p_other_costs']
    and p.proconfig @> array['search_path=""','TimeZone=UTC']
    and (select count(*)=1 from pg_proc where pronamespace=p.pronamespace and proname=p.proname),'exact private6 metadata, no kernel overload');
  perform pg_temp.ok(not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) where grantee<>p.proowner),'only owner explicit ACL');
  foreach role_name in array array['anon','authenticated','service_role'] loop
    perform pg_temp.ok(not has_function_privilege(role_name,p.oid,'EXECUTE'),'no client execute'); end loop;
  perform pg_temp.ok(has_function_privilege('postgres',p.oid,'EXECUTE'),'owner retains execute');
  perform pg_temp.ok(p.prosrc ~ 'economics_v2\.read_group_posture_feed_source\s*\('
    and p.prosrc ~ 'economics_v2\.read_group_posture_population_source\s*\('
    and p.prosrc ~ 'economics_v2\.calculate_group_posture_projection\s*\(',
    'bounded static dependency-name evidence ONLY; exact call count/order needs producer review');
end; $metadata$;
do $authority$ declare f record; p uuid; x record; who uuid; a jsonb; m jsonb; begin
  select * into f from ids; select (value->>'id')::uuid into p from periods where label='covered';
  select value into a from literal_assumptions; select value into m from literal_metrics;
  foreach who in array array[f.owner_a,f.editor,f.viewer] loop perform pg_temp.actor(who);
    perform pg_temp.assert_result(pg_temp.checked(pg_temp.call(f.farm,p)),p,2,7,15,a,m); end loop;
  perform pg_temp.actor(f.owner_a);
  perform pg_temp.checked(pg_temp.call(null,p),'22023','invalid_request','granja_id');
  perform pg_temp.checked(pg_temp.call(f.farm,null),'22023','invalid_request','period_id');
  perform pg_temp.checked(pg_temp.call(f.farm,f.marker),'42501','forbidden','period_id',f.marker);
  perform pg_temp.checked(pg_temp.call(f.farm,(select (value->>'id')::uuid from periods where label='foreign')),
    '42501','forbidden','period_id',(select (value->>'id')::uuid from periods where label='foreign'));
  for x in select * from periods where label in ('missing','old','closed') loop
    perform pg_temp.checked(pg_temp.call(f.farm,(x.value->>'id')::uuid),'55000','population_coverage_unavailable','period_id',(x.value->>'id')::uuid);
    perform pg_temp.checked(pg_temp.call(f.farm,(x.value->>'id')::uuid,a||'{"expected_unit_price":-1}'),
      '55000','population_coverage_unavailable','period_id',(x.value->>'id')::uuid); end loop;
  foreach who in array array[f.owner_b,null::uuid] loop perform pg_temp.actor(who);
    perform pg_temp.checked(pg_temp.call(f.farm,p,a||'{"expected_unit_price":null}'),'42501','forbidden','granja_id'); end loop;
  perform pg_temp.checked(pg_temp.call(null,null),'42501','forbidden','granja_id');
  perform pg_temp.actor(f.owner_a);
  foreach who in array array[f.owner_a,f.editor,f.viewer] loop perform pg_temp.actor(who);
    perform pg_temp.checked(pg_temp.call(f.other_farm,p),'42501','forbidden','granja_id'); end loop;
  perform pg_temp.actor(f.owner_a);
end; $authority$;
update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm from ids);
select pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid),'42501','forbidden','granja_id') from ids f cross join periods p where p.label='covered';
update economics_v2.feature_flags set economics_v2_enabled=true where granja_id=(select farm from ids);
delete from public.miembros_granja where granja_id=(select farm from ids) and user_id=(select viewer from ids);
select pg_temp.actor(viewer) from ids;
select pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid),'42501','forbidden','granja_id') from ids f cross join periods p where p.label='covered';
select pg_temp.actor(owner_a) from ids;
insert into public.miembros_granja(granja_id,user_id,rol) select farm,viewer,'viewer'::public.rol_miembro from ids;
-- Four actual assumptions, including legitimate zeroes and native nonfinite semantics.
do $assumptions$ declare f uuid; p uuid; a jsonb; m jsonb; x record; r jsonb; begin
  select farm into f from ids; select (value->>'id')::uuid into p from periods where label='covered';
  select value into a from literal_assumptions; select value into m from literal_metrics;
  for x in select * from (values
    ('{"expected_unit_price":2}'::jsonb,'{"projected_revenue":56,"projected_balance":36,"projected_margin":36}'::jsonb),
    ('{"production_per_day":5}','{"expected_units":35,"projected_revenue":105,"projected_balance":85,"projected_margin":85}'),
    ('{"feed_rate_kg_per_bird_day":1}','{"remaining_days":4,"projected_horizon_days":4,"expected_units":16,"projected_revenue":48,"projected_balance":28,"projected_margin":28}'),
    ('{"other_costs":7}','{"projected_total_cost":22,"projected_balance":62,"projected_margin":62}'),
    ('{"expected_unit_price":0,"production_per_day":0,"other_costs":0}','{"expected_units":0,"projected_revenue":0,"projected_total_cost":15,"projected_balance":-15,"projected_margin":-15}'),
    ('{"expected_unit_price":"NaN"}','{"projected_revenue":"NaN","projected_balance":"NaN","projected_margin":"NaN"}'),
    ('{"expected_unit_price":"Infinity"}','{"projected_revenue":"Infinity","projected_balance":"Infinity","projected_margin":"Infinity"}')) z(delta,metrics) loop
    if x.delta ? 'feed_rate_kg_per_bird_day' then x.metrics:=x.metrics||jsonb_build_object('expected_end_exclusive',current_date+4); end if;
    r:=pg_temp.checked(pg_temp.call(f,p,a||x.delta)); perform pg_temp.assert_result(r,p,2,7,15,a||x.delta,m||x.metrics);
    perform pg_temp.ok(r->>'source_digest'<>(select value->>'source_digest' from first_read),'actual assumption participates in composition digest'); end loop;
  for x in select key from jsonb_each(a) loop
    perform pg_temp.checked(pg_temp.call(f,p,a||jsonb_build_object(x.key,null)),'22023',null,null,null,null,'Projection inputs must be present'); end loop;
  for x in select * from (values ('expected_unit_price',-1::numeric),('production_per_day',-1),
    ('feed_rate_kg_per_bird_day',0),('feed_rate_kg_per_bird_day',-1),('other_costs',-1),('expected_unit_price','-Infinity'::numeric)) z(k,v) loop
    perform pg_temp.checked(pg_temp.call(f,p,a||jsonb_build_object(x.k,x.v)),'22023',null,null,null,null,'Projection assumptions are outside the supported range'); end loop;
  perform pg_temp.checked(pg_temp.call(f,p,a||'{"feed_rate_kg_per_bird_day":"NaN"}'),'0A000');
  perform pg_temp.checked(pg_temp.call(f,p,a||'{"feed_rate_kg_per_bird_day":0.00000000000000000001}'),'22003');
end; $assumptions$;
-- Valid real mutations under intact capture/guards. Each read has its own pre/post state check.
update public.animales set activo=false where id=(select id from birds where label='a');
select pg_temp.assert_result(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid)),(p.value->>'id')::uuid,1,7,15,a.value,
  m.value||'{"current_active_birds":1,"remaining_days":14,"projected_horizon_days":14,"weighted_average_birds":1,"expected_units":56,"projected_revenue":168,"projected_balance":148,"projected_margin":148}'
    ||jsonb_build_object('expected_end_exclusive',current_date+14)) from ids f cross join periods p cross join literal_assumptions a cross join literal_metrics m where p.label='covered';
update public.animales set activo=false where id=(select id from birds where label='b');
select pg_temp.assert_result(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid)),(p.value->>'id')::uuid,0,7,15,a.value,
  m.value||'{"current_active_birds":0,"remaining_days":null,"projected_horizon_days":null,"expected_end_exclusive":null,"weighted_average_birds":0,"expected_units":0,"projected_revenue":0,"projected_balance":-20,"projected_margin":-20}')
  from ids f cross join periods p cross join literal_assumptions a cross join literal_metrics m where p.label='covered';
update public.animales set activo=true where id in (select id from birds where label in ('a','b'));
update public.comida set precio=20.250,cantidad=999 where id=(select food_id from ingredients where label='covered' and n=1);
update public.mezcla_comida set cantidad=4.500 where id=(select component_id from ingredients where label='covered' and n=1);
create temp table changed_read as select pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid)) value from ids f cross join periods p where p.label='covered';
select pg_temp.assert_result(r.value,(p.value->>'id')::uuid,2,9,25,a.value,
  m.value||'{"available_feed_kg":9,"remaining_kg":9,"remaining_days":9,"projected_horizon_days":9,"expected_units":36,"projected_revenue":108,"projected_total_cost":30,"projected_balance":78,"projected_margin":78}'
    ||jsonb_build_object('expected_end_exclusive',current_date+9)) from changed_read r cross join periods p cross join literal_assumptions a cross join literal_metrics m where p.label='covered';
select pg_temp.ok(c.value->>'source_digest'<>o.value->>'source_digest'
  and c.value#>>'{source_snapshot,population_context,source_digest}'<>o.value#>>'{source_snapshot,population_context,source_digest}'
  and c.value#>>'{source_snapshot,feed_context,source_digest}'<>o.value#>>'{source_snapshot,feed_context,source_digest}',
  'real capture and feed mutation reflected in BOTH full source digests and combined provenance') from changed_read c cross join first_read o;
set local timezone='Pacific/Auckland';
select pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid))=c.value
  and current_setting('TimeZone')='Pacific/Auckland','caller zone restored; nested typed timestamps remain canonical UTC') from ids f cross join periods p cross join changed_read c where p.label='covered';
set local timezone='UTC';
-- Schema-permitted feed refusal proves it precedes bad assumptions and missing coverage.
-- Deliberate subtransaction rollback restores negative setup, with no observer BEFORE STATEMENT.
do $source_refusal$ declare f uuid; p uuid; mix uuid; a jsonb; b jsonb; x record; begin
  select farm into f from ids; select value into a from literal_assumptions;
  for x in select s.label,s.mixture_id,(v.value->>'id')::uuid period_id from scopes s join periods v using(label)
    where s.label in ('covered','missing') loop b:=pg_temp.state();
    begin update public.mezcla_comida set cantidad=null where mezcla_id=x.mixture_id;
      perform pg_temp.checked(pg_temp.call(f,x.period_id,a||'{"expected_unit_price":-1}'),'23514','invariant_violation','mixture_id',x.mixture_id);
      raise exception using errcode='ZT001'; exception when sqlstate 'ZT001' then null; end;
    perform pg_temp.ok(pg_temp.state()=b,'feed negative setup fully restored'); end loop;
end; $source_refusal$;
do $private_acl$ declare f uuid; p uuid; r text; begin
  select farm into f from ids; select (value->>'id')::uuid into p from periods where label='covered';
  foreach r in array array['anon','authenticated','service_role'] loop
    perform pg_temp.checked(pg_temp.call(f,p),'42501',null,null,null,r); end loop;
end; $private_acl$;
set constraints all immediate;
select pg_temp.ok(current_date=(clock_timestamp() at time zone 'UTC')::date
  and (select current_bird_count=2 and version=8 from economics_v2.group_posture_population_tracking
    where id=(select (value->>'id')::uuid from activations where label='covered')),
  'same-day actual capture exit/reentry/cosmetic/delete plus four valid membership changes; no retiming');
select pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid))=c.value,'final real source intact after all refusals')
  from ids f cross join periods p cross join changed_read c where p.label='covered';
select jsonb_build_object('result','fixture_reached_end','fixture','posture-projection-composition','marker',f.marker,'ids',to_jsonb(f),
  'scopes',(select jsonb_agg(to_jsonb(s) order by label) from scopes s),'birds',(select jsonb_agg(to_jsonb(b) order by label) from birds b),
  'ingredients',(select jsonb_agg(to_jsonb(i) order by label,n) from ingredients i),
  'periods',(select jsonb_agg(to_jsonb(p) order by label) from periods p),'tracking',(select jsonb_agg(to_jsonb(t) order by label) from activations t),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_posture_projection_composition_only',
  'projection_composed_with_real_sources',true,'actual_multiday_capture_proven',false,'scenarios_persisted',false,
  'public_http_proven',false,'production_integrated',false,'concurrency_proven',false,'independent_review','pending',
  'cleanup','ROLLBACK; marker/IDs for read-only absence checks only; no HTTP idempotence claim') evidence from ids f;
rollback;
