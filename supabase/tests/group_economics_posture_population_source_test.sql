begin;
-- AUTHOR ONLY: human isolated Sandbox postgres execution of this WHOLE BEGIN/ROLLBACK file.
-- User-approved independent MAX900, NOT the tracking unit's earlier MAX1000 exception.
-- Prewrite forecast: fixture460 + complete runtime390 + reused canonical17 =867, margin33.
-- Physical fixture438 + full runtime reserve390 + canonical17 =845, margin55; fixture cap493.
-- Runtime390 includes reader AND actual pure helper, declarations/config/comments/owner/ACL:
-- inventory26/auth40/financial58/origin55/fold97/reconciliation76/snapshot-return-errors38.
-- Reused17: 20261002203000_group_economics_forward_writer_foundations.sql:30-46 canonical.
-- No writer actor/error helper may be called by the STABLE reader; no uncharged runtime helper.
-- Existing qualified financial admission/tracking activation/capture are SETUP, not new runtime.
-- Read sources: tracking20261021160000 (396), financial20261021130000 (316), feed20261021140000
-- (178), kernel20261021120000, tracking fixture493. No baseline is a continuity certificate.
-- FROZEN reader: economics_v2.read_group_posture_population_source(
-- p_granja_id uuid,p_period_id uuid) RETURNS jsonb, STABLE SECURITY INVOKER.
-- FROZEN actual reader-used helper: economics_v2.fold_group_posture_population_history(
-- p_origin jsonb,p_changes jsonb,p_starts_on date,p_as_of date) RETURNS jsonb, IMMUTABLE INVOKER.
-- Both postgres-owned, search_path='', TimeZone=UTC, CALLED ON NULL INPUT, no defaults/overloads,
-- no PUBLIC/anon/authenticated/service_role EXECUTE. No new table, API, DML, locks or sequences.
-- Reader uses ONE statement MVCC snapshot, auth.uid plus actual farm owner OR owner/editor/viewer
-- membership and live enabled flag; historical actors need auth.users identity, NOT current membership.
-- Reader samples clock_timestamp() ONCE on entry; as_of is that server clock's UTC date, never
-- a caller date. All source clocks must be finite and <=that sample. This read-only clock sample
-- is NOT a writer helper or a snapshot refresh; all source/auth SELECTs retain the STABLE snapshot.
-- Do not use statement/transaction timestamp as upper bound: a whole-file client command can
-- predate legitimate setup capture. No guarantees against wall-clock rollback or UTC-midnight races.
-- Financial validation follows feed reader: actual bound period/Group/type/postura purpose/mixture,
-- same farms and IDs, finite/ordered clocks, actual source start=period start, valid source end,
-- open or retained FIRST production_closed shape. Financial close NEVER truncates population days.
-- Coverage requires activated_on<=starts_on<=as_of. Missing tracking OR earlier start =>55000,
-- even with EMPTY roster; never return zero for missing coverage or clamp start to activation.
-- Pure p_origin is the COMPLETE tracking13 JSON row, including version/current_bird_count;
-- source_snapshot EXACT4 source_version='group-posture-population-tracking.v1',group,purpose,animals.
-- Pure p_changes is an array of COMPLETE journal11 rows in position order; no omitted events.
-- Preserve all opaque row metadata/nulls. Animal objects require valid id/farm/type UUIDs,
-- nullable Group/purpose UUIDs and boolean activo; membership pins origin farm/Group/purpose/type.
-- Validate exact header/event keys and JSON domains, UUIDs, nonnegative integral header counts,
-- snapshot count/canonical form/SHA256, Group/purpose identities and postura, unique origin animals,
-- unique event IDs, tracking/animal/actor IDs, contiguous positions1..version, version=array length,
-- finite explicit UTC +00:00 clocks, UTC effective dates, activation<=successive save times<=as_of day.
-- Reader additionally checks actual actor identities and the sampled read-entry upper clock bound.
-- Event digest is SHA256 UTF8 JSONB text of EXACT3 {source_version:'group-posture-population-change.v1',
-- old:old_source,new:new_source}. Null sides are JSON null; remaining keys are never stripped.
-- Reject equal OLD/NEW, irrelevant both-outsider events, invalid target farm/type, false deltas,
-- negative intermediate counts, duplicate entries or exits of absent members. Require FULL OLD
-- equality to retained FULL NEW while member; after exit, outsider edits legitimately break that
-- full-row equality before reentry. Every event still validates its own digest and membership delta.
-- Integrate half-open [starts_on,as_of) at UTC save-DATE boundaries in POSITION order, never sort
-- timestamps to repair chronology; same-day events have zero elapsed contribution. Current count
-- is the final actual snapshot, NOT midnight/end-of-day. No acquisition/alta/baja historical inference.
-- Pure result EXACT3 historical_bird_days numeric,current_active_birds integer,members array of
-- complete final member rows sorted UUID. Final count must equal header.current_bird_count.
-- Reader MUST invoke this actual pure function on full tracking/journal inputs, not duplicate a fold.
-- Reconcile final full members with ALL active Group/purpose candidates, exposing foreign rows,
-- and FULL OUTER JOIN farm witnesses/live UUIDs including outsiders/tombstones; never filter away
-- foreign candidates. Validate witness ownership, live ownership/type farm and pinned member type.
-- Mutable Group/purpose/type names may change; compare pinned identities, not old and current names.
-- Reader result EXACT18: context_version='group-posture-population-source-context.v1',actor_id,
-- granja_id,period_id,group_id,purpose_id,mixture_id,starts_on,as_of,historical_bird_days,
-- current_active_birds,tracking_id,activated_on,activated_at,origin_digest,tracking_version,
-- source_snapshot,source_digest. Dates/IDs strings, days/count/version JSON numbers, no extra keys.
-- Snapshot EXACT9: source_version='group-posture-population-source.v1',period,group,purpose,type,
-- mixture,tracking,changes,reconciliation; each named row is COMPLETE actual JSON, changes by position.
-- Reconciliation by UUID EXACT4 animal_id,witness_farm_id,witness_row,live_row (nullable witness/live).
-- Include union where live farm OR witness farm matches, OR live active Group/purpose matches.
-- All nested typed timestamptz rows serialized INSIDE UTC, canonical recursive trim_scale,
-- SHA256 lowercase hex UTF8 canonical snapshot::text. Current digest is NOT a future-write fence.
-- ALL typed errors message='Invalid Group economics read', DETAIL EXACT4 contract_version=
-- 'group-economics.forward.v3',code,field,entity_id. Reader precedence matches feed:
-- absent actor42501/forbidden/granja_id/null; authenticated null farm22023/invalid_request/same;
-- unauthorized/flag-off42501/forbidden/granja_id/null; null period22023/invalid_request/period_id/null;
-- missing/foreign period42501/forbidden/period_id/input. Bound ref42501/forbidden/ref/UUID;
-- nonpostura22023/invalid_request/purpose_id/UUID; bad mixture dates22023/invalid_request/occurred_on/id;
-- financial invariant23514/invariant_violation/period_id/id. Coverage55000/population_coverage_unavailable/
-- period_id/id. Population corruption23514/invariant_violation/tracking_id/tracking UUID.
-- Helper null args22023/invalid_request/{origin,changes,starts_on,as_of}/null; malformed history,
-- invalid dates/order/domains/casts23514/invariant_violation/tracking_id/origin UUID (null if invalid).
-- Helper earlier start55000/population_coverage_unavailable/tracking_id/origin UUID.
-- First new-function call below is real named reader on today's real financial period and tracking;
-- expected uncaught HUMAN RED42883, BEFORE helper calls/new regprocedure inspections. No POSITIVE
-- fake persisted past, source timestamp rewrite, disabled capture or historical imports.
-- Literal histories below prove arithmetic ONLY. Fresh closed coverage cannot be manufactured:
-- real production_closed requires end>start, so its older start is correctly unavailable today.
set local timezone='UTC';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor,gen_random_uuid() viewer,
  gen_random_uuid() farm,gen_random_uuid() other_farm,gen_random_uuid() kind,
  gen_random_uuid() other_kind,gen_random_uuid() purpose,gen_random_uuid() other_purpose;
create temp table scopes as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  gen_random_uuid() operation from unnest(array['covered','empty','missing','old','old_empty','closed','foreign']) label;
create temp table birds as select label,gen_random_uuid() id from unnest(array['a','b','outsider','deleted','foreign']) label;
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
-- Read-only independent oracle: ALL business/private rows, sequences and relevant structural metadata.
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
    ('pg_index','(select relnamespace::regnamespace::text from pg_class where oid=r.indrelid)'),
    ('pg_description','(select relnamespace::regnamespace::text from pg_class where oid=r.objoid)')) x(tab,ns) loop
    execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]'') from pg_catalog.%I r where %s in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')',t.tab,t.ns) into r;
    result:=result||jsonb_build_object('catalog.'||t.tab,r); end loop; return result; end; $$;
insert into auth.users(id,aud,role,raw_user_meta_data)
  select u,'authenticated','authenticated',jsonb_build_object('fixture',marker) from ids cross join lateral unnest(array[owner_a,owner_b,editor,viewer]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
  select farm,owner_a,'Population source',owner_a from ids union all select other_farm,owner_b,'Foreign source',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
  select farm,editor,'editor'::public.rol_miembro from ids union all select farm,viewer,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled) select farm,true from ids union all select other_farm,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
  select kind,farm,'Source type',owner_a from ids union all select other_kind,other_farm,'Foreign type',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
  select purpose,farm,'Source posture','postura',owner_a from ids union all select other_purpose,other_farm,'Foreign posture','postura',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
  select group_id,case when label='foreign' then other_farm else farm end,case when label='foreign' then other_kind else kind end,
    'Source '||label,case when label='foreign' then owner_b else owner_a end from ids cross join scopes;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,activo,fecha_adquisicion,created_by,notas)
  select b.id,f.farm,f.kind,case when b.label='outsider' then null else s.group_id end,f.purpose,true,current_date-100,f.owner_a,b.label
    from ids f cross join birds b cross join scopes s where s.label='covered' and b.label<>'foreign';
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,activo,created_by,notas)
  select gen_random_uuid(),f.farm,f.kind,s.group_id,f.purpose,true,f.owner_a,'nonempty pre-origin financial period'
    from ids f cross join scopes s where s.label='old';
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,activo,created_by)
  select b.id,f.other_farm,f.other_kind,s.group_id,f.other_purpose,true,f.owner_b
    from ids f cross join birds b cross join scopes s where b.label='foreign' and s.label='foreign';
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
  select s.mixture_id,case when s.label='foreign' then f.other_farm else f.farm end,s.group_id,
    case when s.label in ('old','old_empty','closed') then current_date-3 else current_date end,
    case when s.label='closed' then current_date-1 end,case when s.label='foreign' then f.owner_b else f.owner_a end from ids f cross join scopes s;
select pg_temp.ok(current_user='postgres','human postgres required');
select pg_temp.actor(owner_a) from ids;
create temp table periods as select s.label,economics_v2.admit_group_posture_financial_period(f.farm,s.group_id,f.purpose,s.mixture_id) value
  from ids f cross join scopes s where s.label<>'foreign';
select pg_temp.actor(owner_b) from ids;
insert into periods select s.label,economics_v2.admit_group_posture_financial_period(f.other_farm,s.group_id,f.other_purpose,s.mixture_id)
  from ids f cross join scopes s where s.label='foreign';
select pg_temp.actor(owner_a) from ids;
create temp table activations as select s.label,economics_v2.activate_group_posture_population_tracking(f.farm,s.group_id,f.purpose,s.operation) value
  from ids f cross join scopes s where s.label in ('covered','empty','old','old_empty','closed');
select pg_temp.actor(editor) from ids;
update public.animales set activo=false where id=(select id from birds where label='a');
update public.animales set notas='legitimate outsider gap' where id=(select id from birds where label='a');
update public.animales set activo=true where id=(select id from birds where label='a');
update public.animales set notas='member cosmetic' where id=(select id from birds where label='a');
update public.animales set notas='farm-wide outsider witness' where id=(select id from birds where label='outsider');
delete from public.animales where id=(select id from birds where label='deleted');
delete from public.miembros_granja where granja_id=(select farm from ids) and user_id=(select editor from ids);
select pg_temp.actor(owner_a) from ids;
set constraints all immediate;
select pg_temp.ok(current_date=(clock_timestamp() at time zone 'UTC')::date
  and (select bool_and((value->>'activated_on')::date=current_date) from activations),
  'whole fixture must stay on its actual UTC activation day; rerun after midnight, never retime sources');
create temp table before_first as select pg_temp.state() value;
-- FIRST NEW FUNCTION CALL: valid named REAL reader, uncaught expected HUMAN RED42883.
create temp table first_read as
select economics_v2.read_group_posture_population_source(p_granja_id=>f.farm::uuid,
  p_period_id=>(p.value->>'id')::uuid) value from ids f cross join periods p where p.label='covered';
-- No new signature/catalog inspection or pure-helper call occurs above this line.
select pg_temp.ok(pg_temp.state()=value,'first real read preserves all rows/sequences/metadata') from before_first;
create function pg_temp.call(f uuid,p uuid) returns text language sql as $$
  select format('select economics_v2.read_group_posture_population_source(p_granja_id=>%L::uuid,p_period_id=>%L::uuid)',f,p); $$;
create function pg_temp.checked(q text,expected text default null,code text default null,field text default null,
  entity uuid default null,role_name text default null) returns jsonb language plpgsql as $$
declare b jsonb:=pg_temp.state(); r jsonb; s text; d text; m text; begin
  begin if role_name is not null then execute format('set local role %I',role_name); end if; execute q into r;
  exception when others then get stacked diagnostics s=returned_sqlstate,d=pg_exception_detail,m=message_text; end;
  reset role;
  perform pg_temp.ok(s is not distinct from expected,format('SQLSTATE expected=%s actual=%s message=%s detail=%s',expected,s,m,d));
  perform pg_temp.ok(pg_temp.state()=b,'every read/refusal preserves ALL business/source/sequence/catalog state');
  if code is not null then perform pg_temp.ok(m='Invalid Group economics read' and d::jsonb=jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',code,'field',field,'entity_id',entity),'exact read DETAIL4'); end if;
  return r; end; $$;
-- Independent full-source oracle, NOT a temporal fold; expected days/count supplied as literal facts.
create function pg_temp.expected(p uuid,n integer) returns jsonb language plpgsql set timezone='UTC' as $$
declare s jsonb; t economics_v2.group_posture_population_tracking%rowtype; r record; begin
  select fp.*,pg_temp.utc(fp) period_row,pg_temp.utc(g) group_row,pg_temp.utc(pu) purpose_row,
    pg_temp.utc(ty) type_row,pg_temp.utc(m) mixture_row into strict r
    from economics_v2.group_posture_financial_periods fp join public.grupos g on g.id=fp.group_id
    join public.cat_proposito_animal pu on pu.id=fp.purpose_id join public.tipo_animal ty on ty.id=g.tipo_animal_id
    join public.mezcla m on m.id=fp.mixture_id where fp.id=p;
  select * into strict t from economics_v2.group_posture_population_tracking where granja_id=r.granja_id and group_id=r.group_id and purpose_id=r.purpose_id;
  s:=pg_temp.canon(jsonb_build_object('source_version','group-posture-population-source.v1','period',r.period_row,
    'group',r.group_row,'purpose',r.purpose_row,'type',r.type_row,'mixture',r.mixture_row,'tracking',pg_temp.utc(t),
    'changes',(select coalesce(jsonb_agg(pg_temp.utc(c) order by c.position),'[]') from economics_v2.group_posture_population_changes c where c.tracking_id=t.id),
    'reconciliation',(select coalesce(jsonb_agg(jsonb_build_object('animal_id',coalesce(a.id,w.animal_id),
      'witness_farm_id',w.granja_id,'witness_row',w.source_row,'live_row',pg_temp.canon(pg_temp.utc(a))) order by coalesce(a.id,w.animal_id)),'[]')
      from public.animales a full join economics_v2.group_posture_population_sources w on w.animal_id=a.id
      where a.granja_id=r.granja_id or w.granja_id=r.granja_id or a.activo and a.grupo_id=r.group_id and a.proposito_id=r.purpose_id)));
  return jsonb_build_object('context_version','group-posture-population-source-context.v1','actor_id',auth.uid(),
    'granja_id',r.granja_id,'period_id',p,'group_id',r.group_id,'purpose_id',r.purpose_id,'mixture_id',r.mixture_id,
    'starts_on',r.starts_on,'as_of',(clock_timestamp() at time zone 'UTC')::date,'historical_bird_days',0::numeric,
    'current_active_birds',n,'tracking_id',t.id,'activated_on',t.activated_on,'activated_at',t.activated_at,
    'origin_digest',t.source_digest,'tracking_version',t.version,'source_snapshot',s,'source_digest',pg_temp.digest(s)); end; $$;
select pg_temp.ok(r.value=pg_temp.expected((p.value->>'id')::uuid,2),'exact18 real zero elapsed/current2, full canonical provenance/digest')
  from first_read r cross join periods p where p.label='covered';
select pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid))=pg_temp.expected((p.value->>'id')::uuid,0),
  'covered EMPTY is valid zero, not unavailable') from ids f cross join periods p where p.label='empty';
do $metadata$ declare x record; p record; role_name text; begin
  for x in select * from (values('read_group_posture_population_source(uuid,uuid)','s',array['p_granja_id','p_period_id']),
    ('fold_group_posture_population_history(jsonb,jsonb,date,date)','i',array['p_origin','p_changes','p_starts_on','p_as_of'])) v(sig,vol,args) loop
    select * into strict p from pg_proc where oid=('economics_v2.'||x.sig)::regprocedure;
    perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile::text=x.vol
      and p.prorettype='jsonb'::regtype and not p.proretset and not p.proisstrict and p.pronargdefaults=0
      and p.proargnames=x.args and p.proconfig @> array['search_path=""','TimeZone=UTC']
      and (select count(*)=1 from pg_proc where pronamespace=p.pronamespace and proname=p.proname),'exact function metadata/signature');
    perform pg_temp.ok(not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) where grantee=0),'no PUBLIC execute');
    foreach role_name in array array['anon','authenticated','service_role'] loop
      perform pg_temp.ok(not has_function_privilege(role_name,p.oid,'EXECUTE'),'no client execute'); end loop;
    if x.vol='s' then perform pg_temp.ok(p.prosrc ~ 'economics_v2\.fold_group_posture_population_history\s*\(',
      'reader source names actual production fold; static evidence only, no call-graph execution claim'); end if;
  end loop; end; $metadata$;
-- Pure literal universe: no rows below are persisted to business/tracking/source tables.
create temp table literal_birds as select label,doc::jsonb row_value from (values
  ('a','{"id":"00000000-0000-0000-0000-000000000001","granja_id":"00000000-0000-0000-0000-000000000010","tipo_animal_id":"00000000-0000-0000-0000-000000000020","grupo_id":"00000000-0000-0000-0000-000000000030","proposito_id":"00000000-0000-0000-0000-000000000040","activo":true,"notas":"A"}'),
  ('b','{"id":"00000000-0000-0000-0000-000000000002","granja_id":"00000000-0000-0000-0000-000000000010","tipo_animal_id":"00000000-0000-0000-0000-000000000020","grupo_id":"00000000-0000-0000-0000-000000000030","proposito_id":"00000000-0000-0000-0000-000000000040","activo":true,"notas":"B"}'),
  ('c','{"id":"00000000-0000-0000-0000-000000000003","granja_id":"00000000-0000-0000-0000-000000000010","tipo_animal_id":"00000000-0000-0000-0000-000000000020","grupo_id":"00000000-0000-0000-0000-000000000030","proposito_id":"00000000-0000-0000-0000-000000000040","activo":true,"notas":"C"}')) x(label,doc);
create temp table literal_events as select n,jsonb_build_object('id',('00000000-0000-0000-0000-'||lpad((100+n)::text,12,'0'))::uuid,
  'tracking_id','00000000-0000-0000-0000-000000000050','position',n,'animal_id',b.row_value->'id',
  'actor_id','00000000-0000-0000-0000-000000000060','saved_at',at,'effective_on',day,'old_source',oldrow,'new_source',newrow,'delta',delta) doc
  from (values(1,'a','2026-01-03T12:00:00+00:00','2026-01-03',-1),
    (2,'c','2026-01-04T12:00:00+00:00','2026-01-04',1),(3,'a','2026-01-05T12:00:00+00:00','2026-01-05',1),
    (4,'a','2026-01-06T12:00:00+00:00','2026-01-06',0)) x(n,label,at,day,delta) join literal_birds b using(label)
  cross join lateral (select case n when 2 then null when 3 then b.row_value||'{"activo":false,"notas":"outside edited"}' else b.row_value end oldrow,
    case n when 1 then b.row_value||'{"activo":false}' when 4 then b.row_value||'{"notas":"A cosmetic"}' else b.row_value end newrow) sides;
-- Hash oracle uses the literal FULL payload, never the under-test helper or its expected arithmetic.
create function pg_temp.seal_events(c jsonb) returns jsonb language sql as $$
  select coalesce(jsonb_agg(e||jsonb_build_object('source_digest',pg_temp.digest(jsonb_build_object(
    'source_version','group-posture-population-change.v1','old',e->'old_source','new',e->'new_source'))) order by n),'[]')
  from jsonb_array_elements(c) with ordinality x(e,n); $$;
create function pg_temp.seal_origin(o jsonb) returns jsonb language sql as $$
  select o||jsonb_build_object('source_digest',pg_temp.digest(o->'source_snapshot')); $$;
create temp table literal_history as select jsonb_build_object('id','00000000-0000-0000-0000-000000000050',
  'operation_id','00000000-0000-0000-0000-000000000070','granja_id','00000000-0000-0000-0000-000000000010',
  'group_id','00000000-0000-0000-0000-000000000030','purpose_id','00000000-0000-0000-0000-000000000040',
  'actor_id','00000000-0000-0000-0000-000000000060','activated_on','2026-01-01','activated_at','2026-01-01T00:00:00+00:00',
  'bird_count',2,'source_snapshot',s,'source_digest',pg_temp.digest(s),'version',4,'current_bird_count',3) origin,
  pg_temp.seal_events((select jsonb_agg(doc order by n) from literal_events)) changes
  from (select jsonb_build_object('source_version','group-posture-population-tracking.v1',
    'group','{"id":"00000000-0000-0000-0000-000000000030","granja_id":"00000000-0000-0000-0000-000000000010","tipo_animal_id":"00000000-0000-0000-0000-000000000020","nombre":"literal Group"}'::jsonb,
    'purpose','{"id":"00000000-0000-0000-0000-000000000040","granja_id":"00000000-0000-0000-0000-000000000010","codigo_calculo":"postura","nombre":"literal purpose"}'::jsonb,
    'animals',(select jsonb_agg(row_value order by label) from literal_birds where label in ('a','b'))) s) snapshot;
create function pg_temp.fold_call(o jsonb,c jsonb,s date,a date) returns text language sql as $$
  select format('select economics_v2.fold_group_posture_population_history(p_origin=>%L::jsonb,p_changes=>%L::jsonb,p_starts_on=>%L::date,p_as_of=>%L::date)',o,c,s,a); $$;
create function pg_temp.fold_ok(o jsonb,c jsonb,s date,a date,days numeric,n integer,members jsonb) returns void language plpgsql as $$
begin perform pg_temp.ok(pg_temp.checked(pg_temp.fold_call(o,c,s,a))=jsonb_build_object('historical_bird_days',days,
  'current_active_birds',n,'members',members),'exact pure result: independent literal elapsed days and full current members'); end; $$;
create temp table literal_members as select jsonb_agg(case label when 'a' then row_value||'{"notas":"A cosmetic"}' else row_value end order by label) value from literal_birds;
select pg_temp.fold_ok(origin,changes,'2026-01-02','2026-01-07',11,3,m.value) from literal_history cross join literal_members m;
-- Independent calendar oracle: A [Jan2,Jan3)+[Jan5,Jan7)=3; B=5; C [Jan4,Jan7)=3 =>11.
select pg_temp.fold_ok(origin,changes,'2026-01-01','2026-01-07',13,3,m.value) from literal_history cross join literal_members m;
select pg_temp.fold_ok(origin,changes,'2026-01-06','2026-01-07',3,3,m.value) from literal_history cross join literal_members m;
select pg_temp.fold_ok(origin,changes,'2026-01-07','2026-01-07',0,3,m.value) from literal_history cross join literal_members m;
select pg_temp.fold_ok(origin||'{"version":0,"current_bird_count":2}','[]','2026-01-02','2026-01-07',10,2,origin#>'{source_snapshot,animals}') from literal_history;
create temp table zero_history as select origin||jsonb_build_object('bird_count',0,'version',0,'current_bird_count',0,
  'source_snapshot',s,'source_digest',pg_temp.digest(s)) origin from literal_history
  cross join lateral (select jsonb_set(origin->'source_snapshot','{animals}','[]') s) x;
select pg_temp.fold_ok(origin,'[]','2026-01-02','2026-01-07',0,0,'[]') from zero_history;
-- Event at exclusive end changes CURRENT birds but contributes no elapsed days on that date.
create temp table end_boundary as select origin||'{"version":5,"current_bird_count":2}' origin,
  pg_temp.seal_events(changes||jsonb_build_array(jsonb_build_object('id','00000000-0000-0000-0000-000000000105',
    'tracking_id',origin->'id','position',5,'animal_id',b.row_value->'id','actor_id',origin->'actor_id',
    'saved_at','2026-01-07T00:00:00+00:00','effective_on','2026-01-07','old_source',b.row_value,'new_source',null,'delta',-1))) changes
  from literal_history cross join literal_birds b where b.label='b';
select pg_temp.fold_ok(origin,changes,'2026-01-02','2026-01-07',11,2,
  (select jsonb_agg(e.value order by e.value->>'id') from literal_members m,jsonb_array_elements(m.value) e where e.value->>'notas'<>'B')) from end_boundary;
-- All enter/exit/cosmetic events on activation day: elapsed area is final3 * six days, not an event sum.
create temp table same_day as select origin,pg_temp.seal_events((select jsonb_agg(e||jsonb_build_object(
  'saved_at','2026-01-01T12:00:00+00:00','effective_on','2026-01-01') order by n)
  from jsonb_array_elements(changes) with ordinality x(e,n))) changes from literal_history;
select pg_temp.fold_ok(origin,changes,'2026-01-01','2026-01-07',18,3,m.value) from same_day cross join literal_members m;
-- A second exit would drive a naive delta sum below zero; valid nonnegative header cannot excuse it.
create temp table double_exit as select pg_temp.seal_origin(jsonb_set(origin||'{"bird_count":1,"version":2,"current_bird_count":0}',
  '{source_snapshot,animals}',jsonb_build_array(origin#>'{source_snapshot,animals,0}'))) origin,
  pg_temp.seal_events(jsonb_build_array(changes->0,(changes->0)||jsonb_build_object(
    'id','00000000-0000-0000-0000-000000000102','position',2,'saved_at','2026-01-04T12:00:00+00:00','effective_on','2026-01-04'))) changes from literal_history;
select pg_temp.checked(pg_temp.fold_call(origin,changes,'2026-01-02','2026-01-07'),
  '23514','invariant_violation','tracking_id',(origin->>'id')::uuid) from double_exit;
do $pure_refusals$ declare h record; x record; id uuid:='00000000-0000-0000-0000-000000000050'; begin
  select * into h from literal_history;
  for x in select * from (values (null::jsonb,h.changes,'2026-01-02'::date,'2026-01-07'::date,'origin'),
    (h.origin,null,'2026-01-02','2026-01-07','changes'),(h.origin,h.changes,null,'2026-01-07','starts_on'),
    (h.origin,h.changes,'2026-01-02',null,'as_of')) v(o,c,s,a,field) loop
    perform pg_temp.checked(pg_temp.fold_call(x.o,x.c,x.s,x.a),'22023','invalid_request',x.field); end loop;
  perform pg_temp.checked(pg_temp.fold_call(h.origin,h.changes,'2025-12-31','2026-01-07'),'55000','population_coverage_unavailable','tracking_id',id);
  for x in select * from (values
    (h.origin||'{"version":5}',h.changes),(h.origin||'{"current_bird_count":-1}',h.changes),
    (h.origin||'{"current_bird_count":2}',h.changes),(h.origin||'{"bird_count":3}',h.changes),
    (h.origin||'{"source_digest":"0000000000000000000000000000000000000000000000000000000000000000"}',h.changes),
    (h.origin||'{"activated_at":"infinity"}',h.changes),(h.origin||'{"extra":true}',h.changes),
    (pg_temp.seal_origin(jsonb_set(h.origin||'{"bird_count":3,"current_bird_count":4}','{source_snapshot,animals}',
      (h.origin#>'{source_snapshot,animals}')||jsonb_build_array(h.origin#>'{source_snapshot,animals,0}'))),h.changes),
    (pg_temp.seal_origin(jsonb_set(h.origin,'{source_snapshot,group,id}','"00000000-0000-0000-0000-000000000099"')),h.changes),
    (h.origin,jsonb_set(h.changes,'{1,position}','3')),(h.origin,jsonb_set(h.changes,'{1,id}',h.changes#>'{0,id}')),
    (h.origin,jsonb_set(h.changes,'{1,saved_at}','"2026-01-02T12:00:00+00:00"')),
    (h.origin,jsonb_set(jsonb_set(h.changes,'{1,saved_at}','"2026-01-02T12:00:00+00:00"'),'{1,effective_on}','"2026-01-02"')),
    (h.origin,jsonb_set(h.changes,'{0,delta}','1')),(h.origin,jsonb_set(h.changes,'{0,actor_id}','"not-a-uuid"')),
    (h.origin,jsonb_set(h.changes,'{0,saved_at}','"infinity"')),
    (h.origin,jsonb_set(jsonb_set(h.changes,'{0,saved_at}','"2025-12-31T12:00:00+00:00"'),'{0,effective_on}','"2025-12-31"')),
    (h.origin,jsonb_set(h.changes,'{0,saved_at}','"2026-01-03T12:00:00"')),
    (h.origin,jsonb_set(h.changes,'{0,position}','"1"')),(h.origin,jsonb_set(h.changes,'{0,extra}','true')),
    (h.origin,jsonb_set(h.changes,'{0,tracking_id}','"00000000-0000-0000-0000-000000000099"')),
    (h.origin,jsonb_set(h.changes,'{0,source_digest}','"bad"')),
    (h.origin,pg_temp.seal_events(jsonb_set(h.changes,'{0,old_source,notas}','"forged prior member"'))),
    (h.origin,pg_temp.seal_events(jsonb_set(h.changes,'{2,old_source,activo}','true'))),
    (h.origin,pg_temp.seal_events(jsonb_set(h.changes,'{2,new_source,tipo_animal_id}','"00000000-0000-0000-0000-000000000099"'))),
    (h.origin,pg_temp.seal_events(jsonb_set(h.changes,'{2,new_source,granja_id}','"00000000-0000-0000-0000-000000000099"'))),
    (h.origin,pg_temp.seal_events(jsonb_set(h.changes,'{2,new_source,id}','"00000000-0000-0000-0000-000000000099"'))),
    (h.origin,pg_temp.seal_events(jsonb_set(jsonb_set(h.changes,'{0,old_source,activo}','false'),'{0,new_source,notas}','"irrelevant outsider edit"'))),
    (h.origin,jsonb_set(jsonb_set(h.changes,'{3,saved_at}','"2026-01-08T12:00:00+00:00"'),'{3,effective_on}','"2026-01-08"')),
    (h.origin,pg_temp.seal_events(jsonb_set(h.changes,'{3,new_source}',h.changes#>'{3,old_source}'))),
    (h.origin,jsonb_set(h.changes,'{0,position}','1.5')),(h.origin,'{}'::jsonb)) v(o,c) loop
    perform pg_temp.checked(pg_temp.fold_call(x.o,x.c,'2026-01-02','2026-01-07'),'23514','invariant_violation','tracking_id',id); end loop;
  perform pg_temp.checked(pg_temp.fold_call(h.origin,h.changes,'2026-01-08','2026-01-07'),'23514','invariant_violation','tracking_id',id);
  perform pg_temp.checked(pg_temp.fold_call(h.origin,h.changes,'2026-01-02','infinity'),'23514','invariant_violation','tracking_id',id);
  perform pg_temp.checked(pg_temp.fold_call(h.origin||'{"id":"bad"}',h.changes,'2026-01-02','2026-01-07'),'23514','invariant_violation','tracking_id');
end; $pure_refusals$;
-- Wrapper integration stays truthful: only actual save-today capture, including historical editor now removed.
select pg_temp.ok(pg_temp.checked(pg_temp.fold_call(pg_temp.utc(t),
  (select coalesce(jsonb_agg(pg_temp.utc(c) order by position),'[]') from economics_v2.group_posture_population_changes c where tracking_id=t.id),
  current_date,current_date))=jsonb_build_object('historical_bird_days',0,'current_active_birds',2,'members',
  (select jsonb_agg(pg_temp.canon(pg_temp.utc(a)) order by a.id) from public.animales a where a.grupo_id=t.group_id and a.proposito_id=t.purpose_id and a.activo)),
  'same actual helper accepts full real captured outsider-gap history') from economics_v2.group_posture_population_tracking t
  where t.id=(select (value->>'id')::uuid from activations where label='covered');
select pg_temp.ok((select version=4 and bird_count=3 and current_bird_count=2 from economics_v2.group_posture_population_tracking
  where id=(select (value->>'id')::uuid from activations where label='covered'))
  and exists(select 1 from economics_v2.group_posture_population_sources where animal_id=(select id from birds where label='deleted') and source_row is null)
  and exists(select 1 from economics_v2.group_posture_financial_periods where id=(select (value->>'id')::uuid from periods where label='closed') and status='production_closed'),
  'real capture exercised exactly exit/reentry/cosmetic/delete; tombstone and genuine closed period exist');
do $unavailable_and_auth$ declare f record; x record; p uuid; a uuid; begin
  select * into f from ids; select (value->>'id')::uuid into p from periods where label='covered';
  for x in select * from periods where label in ('missing','old','old_empty','closed') loop
    perform pg_temp.checked(pg_temp.call(f.farm,(x.value->>'id')::uuid),'55000','population_coverage_unavailable','period_id',(x.value->>'id')::uuid); end loop;
  perform pg_temp.checked(pg_temp.call(f.farm,null),'22023','invalid_request','period_id');
  perform pg_temp.checked(pg_temp.call(null,p),'22023','invalid_request','granja_id');
  perform pg_temp.checked(pg_temp.call(f.farm,f.marker),'42501','forbidden','period_id',f.marker);
  perform pg_temp.checked(pg_temp.call(f.farm,(select (value->>'id')::uuid from periods where label='foreign')),
    '42501','forbidden','period_id',(select (value->>'id')::uuid from periods where label='foreign'));
  foreach a in array array[f.owner_b,f.editor,null::uuid] loop perform pg_temp.actor(a);
    perform pg_temp.checked(pg_temp.call(f.farm,p),'42501','forbidden','granja_id'); end loop;
  perform pg_temp.checked(pg_temp.call(null,null),'42501','forbidden','granja_id');
  perform pg_temp.actor(f.viewer); perform pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,p))=pg_temp.expected(p,2),'viewer READ authorized, not writer actor');
  perform pg_temp.actor(f.owner_a); end; $unavailable_and_auth$;
insert into public.miembros_granja(granja_id,user_id,rol) select farm,editor,'editor'::public.rol_miembro from ids;
select pg_temp.actor(editor) from ids;
select pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid))=pg_temp.expected((p.value->>'id')::uuid,2),'live editor reader authorized') from ids f cross join periods p where p.label='covered';
select pg_temp.actor(owner_a) from ids;
update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm from ids);
select pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid),'42501','forbidden','granja_id') from ids f cross join periods p where p.label='covered';
update economics_v2.feature_flags set economics_v2_enabled=true where granja_id=(select farm from ids);
create temp table before_names as select value from first_read;
update public.grupos set nombre='Mutable current Group name' where id=(select group_id from scopes where label='covered');
update public.cat_proposito_animal set nombre='Mutable current purpose name' where id=(select purpose from ids);
update public.tipo_animal set nombre='Mutable current type name' where id=(select kind from ids);
set local timezone='Pacific/Auckland';
select pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid))=pg_temp.expected((p.value->>'id')::uuid,2)
  and (pg_temp.expected((p.value->>'id')::uuid,2)->>'source_digest')<>(select value->>'source_digest' from before_names)
  and current_setting('TimeZone')='Pacific/Auckland','typed UTC serialization, full mutable metadata changes digest without retiming origin')
  from ids f cross join periods p where p.label='covered';
set local timezone='UTC';
-- TEST ONLY negative corruption. Each setup succeeds normally, then reader must refuse; no observer
-- trigger/error masks storage validation. Deliberate subtransaction rollback restores DDL AND rows.
create function pg_temp.corrupt(q text,expected text default '23514',code text default 'invariant_violation',
  field text default 'tracking_id',entity uuid default null) returns void language plpgsql as $$
declare b jsonb:=pg_temp.state(); f uuid; p uuid; t uuid; begin
  select farm into f from pg_temp.ids; select (value->>'id')::uuid into p from pg_temp.periods where label='covered';
  select (value->>'id')::uuid into t from pg_temp.activations where label='covered';
  begin execute q;
    perform pg_temp.checked(pg_temp.call(f,p),expected,code,field,coalesce(entity,t));
    raise exception using errcode='ZT001',message='Rollback successful negative corruption';
  exception when sqlstate 'ZT001' then null; end;
  perform pg_temp.ok(pg_temp.state()=b,'negative corruption completely restored rows/guards/catalog'); end; $$;
do $corruption$ declare t uuid; a uuid; q text; begin
  select (value->>'id')::uuid into t from activations where label='covered'; select id into a from birds where label='a';
  foreach q in array array[
    format('alter table economics_v2.group_posture_population_tracking disable trigger user; update economics_v2.group_posture_population_tracking set version=version+1 where id=%L',t),
    format('alter table economics_v2.group_posture_population_tracking disable trigger user; update economics_v2.group_posture_population_tracking set current_bird_count=current_bird_count+1 where id=%L',t),
    format('alter table economics_v2.group_posture_population_tracking disable trigger user; update economics_v2.group_posture_population_tracking set source_digest=repeat(''0'',64) where id=%L',t),
    format('alter table economics_v2.group_posture_population_changes disable trigger user; update economics_v2.group_posture_population_changes set source_digest=repeat(''0'',64) where tracking_id=%L and position=1',t),
    format('alter table economics_v2.group_posture_population_changes disable trigger user; update economics_v2.group_posture_population_changes set old_source=jsonb_set(old_source,''{notas}'',''"forged member OLD"'') where tracking_id=%L and position=1; update economics_v2.group_posture_population_changes set source_digest=pg_temp.digest(jsonb_build_object(''source_version'',''group-posture-population-change.v1'',''old'',old_source,''new'',new_source)) where tracking_id=%L and position=1',t,t),
    format('alter table economics_v2.group_posture_population_changes disable trigger user; update economics_v2.group_posture_population_changes c set saved_at=h.activated_at,effective_on=h.activated_on from economics_v2.group_posture_population_tracking h where c.tracking_id=h.id and h.id=%L and c.position=2',t),
    format('alter table economics_v2.group_posture_population_changes disable trigger user; update economics_v2.group_posture_population_changes set position=position+100 where tracking_id=%L',t),
    format('alter table economics_v2.group_posture_population_changes disable trigger user; update economics_v2.group_posture_population_changes set saved_at=saved_at+interval ''2 days'',effective_on=effective_on+2 where tracking_id=%L and position=1',t),
    format('alter table economics_v2.group_posture_population_sources disable trigger user; update economics_v2.group_posture_population_sources set source_row=jsonb_set(source_row,''{notas}'',''"tampered"'') where animal_id=%L',a),
    format('alter table economics_v2.group_posture_population_sources disable trigger user; delete from economics_v2.group_posture_population_sources where animal_id=%L',a),
    'alter table economics_v2.group_posture_population_sources disable trigger user; update economics_v2.group_posture_population_sources set source_row=jsonb_set(source_row,''{notas}'',''"outsider corruption"'') where animal_id=(select id from pg_temp.birds where label=''outsider'')',
    format('alter table economics_v2.group_posture_population_sources disable trigger user; update economics_v2.group_posture_population_sources set source_row=jsonb_build_object(''id'',animal_id,''granja_id'',granja_id) where animal_id=(select id from pg_temp.birds where label=''deleted'')'),
    format('alter table public.animales disable trigger user; update public.animales set activo=false where id=%L',a),
    format('alter table public.animales disable trigger user; alter table economics_v2.group_posture_population_sources disable trigger user; update public.animales set tipo_animal_id=(select other_kind from pg_temp.ids) where id=%L; update economics_v2.group_posture_population_sources s set source_row=pg_temp.canon(pg_temp.utc(a)) from public.animales a where s.animal_id=a.id and a.id=%L',a,a),
    'alter table public.animales disable trigger user; alter table economics_v2.group_posture_population_sources disable trigger user; update public.animales set tipo_animal_id=(select other_kind from pg_temp.ids) where id=(select id from pg_temp.birds where label=''outsider''); update economics_v2.group_posture_population_sources s set source_row=pg_temp.canon(pg_temp.utc(a)) from public.animales a where s.animal_id=a.id and a.id=(select id from pg_temp.birds where label=''outsider'')',
    'alter table public.animales disable trigger user; update public.animales set grupo_id=(select group_id from pg_temp.scopes where label=''covered''),proposito_id=(select purpose from pg_temp.ids) where id=(select id from pg_temp.birds where label=''foreign'')',
    format('alter table public.animales disable trigger user; update public.animales set granja_id=(select other_farm from pg_temp.ids) where id=%L',a)
  ] loop perform pg_temp.corrupt(q); end loop; end; $corruption$;
-- Actual bound-source negative shapes, never counterfeit positive financial periods.
select pg_temp.corrupt(format('alter table public.cat_proposito_animal disable trigger user; update public.cat_proposito_animal set codigo_calculo=''carne'' where id=%L',purpose),
  '22023','invalid_request','purpose_id',purpose) from ids;
select pg_temp.corrupt(format('alter table public.mezcla disable trigger user; update public.mezcla set fecha_inicio=fecha_inicio-1 where id=%L',s.mixture_id),
  '23514','invariant_violation','period_id',(p.value->>'id')::uuid) from scopes s join periods p using(label) where s.label='covered';
select pg_temp.corrupt(format('alter table economics_v2.group_posture_financial_periods disable trigger user; update economics_v2.group_posture_financial_periods set starts_on=starts_on-1 where id=%L',p.value->>'id'),
  '23514','invariant_violation','period_id',(p.value->>'id')::uuid) from periods p where p.label='covered';
do $private_acl$ declare f record; p uuid; r text; begin
  select * into f from ids; select (value->>'id')::uuid into p from periods where label='covered';
  foreach r in array array['anon','authenticated','service_role'] loop
    perform pg_temp.checked(pg_temp.call(f.farm,p),'42501',null,null,null,r);
    perform pg_temp.checked(pg_temp.fold_call((select origin from literal_history),(select changes from literal_history),'2026-01-02','2026-01-07'),
      '42501',null,null,null,r); end loop; end; $private_acl$;
set constraints all immediate;
select pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,(p.value->>'id')::uuid))=pg_temp.expected((p.value->>'id')::uuid,2),
  'final real source intact after every negative case') from ids f cross join periods p where p.label='covered';
select jsonb_build_object('result','fixture_reached_end','fixture','posture-population-source','marker',f.marker,'ids',to_jsonb(f),
  'periods',(select jsonb_agg(jsonb_build_object('label',label,'id',value->'id') order by label) from periods),
  'tracking',(select jsonb_agg(jsonb_build_object('label',label,'id',value->'id') order by label) from activations),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_posture_population_source_only',
  'elapsed_arithmetic_literal_proven',true,'actual_multiday_capture_proven',false,'full_projection_proven',false,
  'persistence_proven',false,'public_http_proven',false,'production_integrated',false,'concurrency_proven',false,
  'independent_review','pending','cleanup','ROLLBACK; IDs for read-only absence checks only') evidence from ids f;
rollback;
