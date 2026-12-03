begin;
-- AUTHOR ONLY: isolated Sandbox, human postgres execution; no installation/execution consent.
-- MAX1000 whole-unit cap: fixture<=557 + complete installed implementation396 + reused47.
-- Original fixture443/reserve510 forecast is fulfilled by the complete396-line migration.
-- Fixture493 + unchanged implementation396 + reused47 =936; remaining margin64.
-- UTC normalization is confined to typed-row oracle serialization, never the source DML.
-- No timestamp/field is dropped; full-row equality, source/event digests and positions remain.
-- Human reruns this WHOLE fixture; this diagnostic-only change needs no migration or reinstall.
-- Reuse47: baseline migration20261021150000:66-87 actor22; foundations20261002203000:
-- 30-46 canonical17,2-9 error8. Baseline/financial20261021130000 admissions are qualified setup,
-- NOT a producer dependency or a continuity certificate. Never modify that qualified baseline.
-- EXACT producer economics_v2.activate_group_posture_population_tracking(
-- p_granja_id uuid,p_group_id uuid,p_purpose_id uuid,p_operation_id uuid) RETURNS jsonb;
-- postgres VOLATILE SECURITY INVOKER, search_path='', TimeZone=UTC, no defaults/overloads.
-- New tables (all postgres, FORCE RLS, zero policies, all client/PUBLIC ACL revoked):
-- group_posture_population_tracking: exact13=id/operation_id/granja_id/group_id/purpose_id/
-- actor_id uuid,activated_on date,activated_at timestamptz,bird_count integer,
-- source_snapshot jsonb,source_digest text,version bigint,current_bird_count integer; all NOT NULL.
-- PK(id), UNIQUE(operation_id), UNIQUE(granja_id,group_id,purpose_id); noncascading farm,
-- composite same-farm Group/purpose, auth actor FKs; purpose/actor indexes. version starts0.
-- Return EXACT11=stored header minus version/current_bird_count; stable replay after changes.
-- source_snapshot EXACT4=source_version:'group-posture-population-tracking.v1',group,purpose,
-- animals (full actual active rows ordered UUID, empty[]); no farm filter hiding dirty candidates.
-- group_posture_population_sources: exact3=animal_id uuid PK,granja_id uuid NOT NULL farm FK,
-- source_row jsonb NULL (SQL NULL tombstone). Full farm mirror seeded at FIRST farm activation,
-- then refreshed on ALL farm animal IUD, even outside tracked scopes; no journal for outsiders.
-- This explicit third table is charged: independent prior-row witness, not hidden infrastructure.
-- group_posture_population_changes: exact11=id uuid PK,tracking_id uuid FK,position bigint,
-- animal_id uuid,actor_id uuid auth FK,saved_at timestamptz,effective_on date,old_source jsonb,
-- new_source jsonb,delta integer,source_digest text; only old/new nullable, at least one object.
-- UNIQUE(tracking_id,position), indexes animal_id/actor_id; NO animal FK, retain DELETE history.
-- id is server mutation-record UUID, NOT HTTP deduplication; transfers have two scope records.
-- All FKs NO ACTION/RESTRICT. Finite clocks; nonnegative counts/versions; positive positions;
-- delta in[-1,1]; snapshot count/version/shape and lowercase SHA256 checks. No sequences.
-- Canonical recursive trim_scale, full source JSON with UTC +00:00 timestamps, SHA256 UTF8 text.
-- Event digest covers EXACT3={source_version:'group-posture-population-change.v1',old,new}.
-- New trigger functions, all () RETURNS trigger, postgres VOLATILE, empty path, TimeZone UTC:
-- guard_group_posture_population_tracking, guard_group_posture_population_sources,
-- guard_group_posture_population_change: INVOKER; capture_group_posture_population_animal,
-- guard_group_posture_population_metadata: DEFINER ONLY for private invariant maintenance.
-- All six new functions: revoke ALL from PUBLIC/anon/authenticated/service_role; no public RPC.
-- Barrier: global advisory xact lock hashtextextended('group-posture-population-barrier',0)
-- BEFORE STATEMENT on ALL animal IUD/TRUNCATE and metadata IUD/TRUNCATE, even untracked;
-- activation and private derivation guards take SAME barrier before reads, then sorted distinct
-- old/new farm group-economics locks, then tracking UUID order. No operation-first lock inversion.
-- READ COMMITTED required on tracking operations; stale isolation40001/stale_write/granja_id.
-- Wrong-farm/type incoming bound Group/purpose candidates refuse42501/forbidden/animal_id/id.
-- Recheck live actual-owner OR owner/editor + flag after waits (auth.uid, never JWT metadata).
-- Activation validates Group/type farm, same-farm pinned postura purpose and ALL candidates;
-- creates its OWN fresh origin, zero valid, no source dates/aggregate/roster arguments.
-- Clocks sampled AFTER barrier: effective date=(saved_at AT TIME ZONE 'UTC')::date, activation
-- likewise from activated_at, NOT transaction/session current_date, acquisition/alta/baja dates.
-- Membership=activo IS TRUE + exact farm/Group/purpose + pinned type; baja_id is provenance.
-- Every canonical OLD!=NEW touching old/new membership emits full OLD/NEW, including cosmetic
-- delta0; true no-op emits nothing. Per-scope position=old version+1 transactionally, no fractions.
-- Public AFTER ROW capture synchronizes mirror; mirror guard derives actual live row vs stored
-- prior row, emits each relevant event BEFORE replacing witness, preserves tombstone on DELETE.
-- Journal BEFORE INSERT accepts ONLY tracking_id/animal_id; independently derives every other
-- field from mirror vs live source; no pending difference/relevance or supplied fields=>23514.
-- Journal AFTER INSERT advances ONLY header version/current count to exact stored journal fold.
-- Mirror/header guards independently validate derivation; direct forged rows cannot invent OLD.
-- No GUC/role/depth bypass. Private journal UPDATE/DELETE/TRUNCATE and mirror DELETE/TRUNCATE
-- refuse; header origin immutable, only exact next journal-derived state transition permitted.
-- Known tombstoned animal UUID reuse refuses; animal id/farm changes touching a tracked farm
-- refuse; incompatible pinned type refuses. Bound Group id/farm/type, purpose id/farm/code,
-- type id/farm, farm id/deletion refuse. Other metadata stays editable. Source TRUNCATE refuses
-- whenever ANY tracking exists; otherwise legacy is unchanged. Flag-off relevant writes REFUSE,
-- not skip; outsiders may change/mirror-refresh without events. Financial close never exits birds.
-- Typed errors: existing exact forward.v3 envelope/message. Nulls22023/invalid_request/arg/null;
-- actor/flag42501/forbidden/granja_id/farm; foreign/missing refs42501/forbidden/ref/id;
-- nonpostura22023/invalid_request/purpose_id/id; operation reuse23514/operation_conflict/
-- operation_id/op; duplicate scope23514/tracking_conflict/group_id/id; incompatible identities
-- 23514/binding_conflict/{animal_id,group_id,purpose_id,type_id,granja_id}/old id;
-- private forgery23514/invariant_violation/{tracking_id,animal_id,change_id}/row id or NULL;
-- source TRUNCATE23514/binding_conflict/scope/NULL. Native client ACL errors: SQLSTATE only.
-- Bindings: animal capture function BEFORE STATEMENT IUDT, BEFORE ROW IUD identity, AFTER ROW
-- IUD capture; metadata function BEFORE STATEMENT IUDT + BEFORE ROW UD on granjas/tipo_animal/
-- grupos/cat_proposito_animal. Each private guard BEFORE ROW IUD + BEFORE STATEMENT T;
-- change guard ALSO AFTER ROW INSERT. No WHEN/UPDATE OF restriction; enabled ordinary triggers.
-- Trigger names: aa_gppt_animal_barrier/aa_gppt_animal_identity/zz_gppt_animal_capture;
-- aa_gppt_<public table>_barrier/aa_gppt_<public table>_identity for the four metadata tables;
-- <private table>_gppt_integrity/<private table>_gppt_truncate; changes additionally
-- group_posture_population_changes_gppt_advance. No preexisting trigger is replaced.
-- Source SQL privileges/RLS are NOT expanded. No whole-two-HTTP baja reversal atomicity claim.
-- Fresh observation + within-fixture capture only: no past coverage, projection, persistence,
-- HTTP, concurrency or privileged-DDL guarantee. Production kernel/feed/financial code unchanged.
set local timezone='UTC';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() editor,gen_random_uuid() viewer,gen_random_uuid() owner_b,
  gen_random_uuid() farm,gen_random_uuid() other_farm,gen_random_uuid() kind,
  gen_random_uuid() other_kind,gen_random_uuid() posture,gen_random_uuid() meat,
  gen_random_uuid() other_purpose,gen_random_uuid() operation,gen_random_uuid() reason,
  gen_random_uuid() baja,gen_random_uuid() mixture;
create temp table scopes as select label,gen_random_uuid() group_id,gen_random_uuid() op
  from unnest(array['a','b','empty','legacy','dirty','foreign','fault']) label;
create temp table birds as select label,gen_random_uuid() id
  from unnest(array['a1','a2','holding','meat','inactive','legacy','dirty','new','reuse']) label;
create temp table assertions(label text not null);
create function pg_temp.ok(v boolean,label text) returns void language plpgsql as $$
begin if v is distinct from true then raise exception '%',label; end if;
  insert into pg_temp.assertions values(label); end; $$;
create function pg_temp.actor(v uuid) returns void language plpgsql as $$ begin
  perform set_config('request.jwt.claim.sub',coalesce(v::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',v,'role','authenticated')::text,true); end; $$;
create function pg_temp.canon(v jsonb) returns jsonb language plpgsql immutable as $$
declare r jsonb; begin case jsonb_typeof(v)
  when 'number' then return to_jsonb(trim_scale((v#>>'{}')::numeric));
  when 'object' then select jsonb_object_agg(key,pg_temp.canon(value)) into r from jsonb_each(v);
  when 'array' then select coalesce(jsonb_agg(pg_temp.canon(value) order by n),'[]') into r from jsonb_array_elements(v) with ordinality a(value,n);
  else return v; end case; return coalesce(r,'{}'); end; $$;
create function pg_temp.digest(v jsonb) returns text language sql as $$ select encode(sha256(convert_to(v::text,'UTF8')),'hex'); $$;
-- Physical full-row/sequence/catalog oracle, no proposed-object lookup before first call.
create function pg_temp.state() returns jsonb language plpgsql set timezone='UTC' as $$
declare t record; rows jsonb; result jsonb:='{}'; begin
  for t in select n.nspname,c.relname,c.relkind from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or n.nspname='auth' and c.relname='users')
      and c.relkind in ('r','p','S') order by 1,2 loop
    if t.relkind='S' then execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into rows;
    else execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]'') from %I.%I r',t.nspname,t.relname) into rows; end if;
    result:=result||jsonb_build_object(t.nspname||'.'||t.relname,rows);
  end loop;
  for t in select * from (values ('pg_namespace','r.nspname'),('pg_class','(select nspname from pg_namespace where oid=r.relnamespace)'),
    ('pg_proc','(select nspname from pg_namespace where oid=r.pronamespace)'),('pg_constraint','(select nspname from pg_namespace where oid=r.connamespace)'),
    ('pg_attribute','(select n.nspname from pg_class c join pg_namespace n on n.oid=c.relnamespace where c.oid=r.attrelid)'),
    ('pg_trigger','(select n.nspname from pg_class c join pg_namespace n on n.oid=c.relnamespace where c.oid=r.tgrelid)'),
    ('pg_policy','(select n.nspname from pg_class c join pg_namespace n on n.oid=c.relnamespace where c.oid=r.polrelid)'),
    ('pg_index','(select n.nspname from pg_class c join pg_namespace n on n.oid=c.relnamespace where c.oid=r.indrelid)'),
    ('pg_description','(select n.nspname from pg_class c join pg_namespace n on n.oid=c.relnamespace where c.oid=r.objoid)')) x(catalog,ns) loop
    execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]'') from pg_catalog.%I r where %s in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')',t.catalog,t.ns) into rows;
    result:=result||jsonb_build_object('catalog.'||t.catalog,rows);
  end loop; return result; end; $$;
insert into auth.users(id,aud,role,raw_user_meta_data)
  select u,'authenticated','authenticated',jsonb_build_object('fixture',marker) from ids cross join lateral unnest(array[owner_a,editor,viewer,owner_b]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
  select farm,owner_a,'Tracking A',owner_a from ids union all select other_farm,owner_b,'Tracking B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
  select farm,editor,'editor'::public.rol_miembro from ids union all select farm,viewer,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled) select farm,true from ids union all select other_farm,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
  select kind,farm,'Tracking kind',owner_a from ids union all select other_kind,other_farm,'Foreign kind',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
  select p,farm,p::text,case when p=meat then 'carne' else 'postura' end,owner_a from ids cross join lateral unnest(array[posture,meat]) p
  union all select other_purpose,other_farm,'Foreign posture','postura',owner_b from ids;
insert into public.cat_razon_baja(id,granja_id,nombre,created_by) select reason,farm,'Tracking reason',owner_a from ids;
insert into public.bajas_animales(id,granja_id,tipo_animal_id,razon_baja_id,fecha_baja,cantidad_animales,created_by)
  select baja,farm,kind,reason,(clock_timestamp() at time zone 'UTC')::date-2,1,owner_a from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
  select group_id,case when label='foreign' then other_farm else farm end,case when label='foreign' then other_kind else kind end,
    'Tracking '||label,case when label='foreign' then owner_b else owner_a end from ids cross join scopes;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,costo_adquisicion,activo,created_by,notas)
  select b.id,case when b.label='dirty' then f.other_farm else f.farm end,f.kind,case when b.label='holding' then null else s.group_id end,
    case when b.label='meat' then f.meat else f.posture end,(clock_timestamp() at time zone 'UTC')::date-30,12.500,b.label<>'inactive',f.owner_a,b.label
  from ids f cross join birds b join scopes s on s.label=case when b.label in ('legacy','dirty') then b.label else 'a' end
  where b.label not in ('new','reuse');
select pg_temp.ok(current_user='postgres','human postgres execution required');
select pg_temp.actor(owner_a) from ids;
create temp table old_baseline as select economics_v2.admit_group_posture_population_baseline(f.farm,s.group_id,f.posture,gen_random_uuid()) value
  from ids f cross join scopes s where s.label='a';
create temp table old_empty as select economics_v2.admit_group_posture_population_baseline(f.farm,s.group_id,f.posture,gen_random_uuid()) value
  from ids f cross join scopes s where s.label='empty';
-- A real intermediate change followed by exact restoration does NOT certify the interval.
update public.animales set activo=false where id=(select id from birds where label='a1');
update public.animales set activo=true where id=(select id from birds where label='a1');
set constraints all immediate;
create temp table before_first as select pg_temp.state() value,clock_timestamp() started;
-- FIRST new-object call: named/typed, valid real sources, uncaught expected HUMAN RED42883.
create temp table first_activation as
select economics_v2.activate_group_posture_population_tracking(p_granja_id=>f.farm::uuid,
  p_group_id=>s.group_id::uuid,p_purpose_id=>f.posture::uuid,p_operation_id=>f.operation::uuid) result
from ids f cross join scopes s where s.label='a';
-- All proposed-table and regprocedure inspection starts BELOW the genuine first RED call.
create function pg_temp.call(f uuid,g uuid,p uuid,o uuid) returns text language sql as $$
  select format('select economics_v2.activate_group_posture_population_tracking(p_granja_id=>%L::uuid,p_group_id=>%L::uuid,p_purpose_id=>%L::uuid,p_operation_id=>%L::uuid)',f,g,p,o); $$;
create function pg_temp.checked(q text,expected text default null,code text default null,field text default null,
  entity uuid default null,role_name text default null) returns jsonb language plpgsql as $$
declare before_value jsonb:=pg_temp.state(); r jsonb; state text; detail text; message text; begin
  begin if role_name is not null then execute format('set local role %I',role_name); end if;
    if q ~* '^select ' then execute q into r; else execute q; end if;
  exception when others then get stacked diagnostics state=returned_sqlstate,detail=pg_exception_detail,message=message_text; end;
  reset role;
  perform pg_temp.ok(state is not distinct from expected,format('SQLSTATE expected=%s actual=%s SQL=%s message=%s detail=%s',expected,state,q,message,detail));
  if expected is not null then perform pg_temp.ok(pg_temp.state()=before_value,'refusal/fault restores ALL rows/sequences/metadata'); end if;
  if code is not null then perform pg_temp.ok(message='Invalid Group writer request' and detail::jsonb=
    jsonb_build_object('contract_version','group-economics.forward.v3','code',code,'field',field,'entity_id',entity),'exact typed envelope'); end if;
  return r; end; $$;
create function pg_temp.origin(r jsonb,f uuid,g uuid,p uuid,o uuid,actor uuid) returns void language plpgsql set timezone='UTC' as $$
declare snapshot jsonb; expected jsonb; begin
  select pg_temp.canon(jsonb_build_object('source_version','group-posture-population-tracking.v1','group',to_jsonb(gr),'purpose',to_jsonb(pu),
    'animals',(select coalesce(jsonb_agg(to_jsonb(a) order by a.id),'[]') from public.animales a where a.grupo_id=g and a.proposito_id=p and a.activo)))
  into snapshot from public.grupos gr cross join public.cat_proposito_animal pu where gr.id=g and pu.id=p;
  expected:=jsonb_build_object('id',r->'id','operation_id',o,'granja_id',f,'group_id',g,'purpose_id',p,'actor_id',actor,
    'activated_at',r->'activated_at','activated_on',((r->>'activated_at')::timestamptz at time zone 'UTC')::date,
    'bird_count',jsonb_array_length(snapshot->'animals'),'source_snapshot',snapshot,'source_digest',pg_temp.digest(snapshot));
  perform pg_temp.ok(r=expected and (r->>'id')::uuid is not null,'exact11 fresh full canonical origin and independent digest');
  perform pg_temp.ok((r->>'activated_at')::timestamptz between (select started from pg_temp.before_first) and clock_timestamp(),'fresh bounded server clock');
  perform pg_temp.ok(exists(select 1 from economics_v2.group_posture_population_tracking t where t.id=(r->>'id')::uuid
    and to_jsonb(t)=r||jsonb_build_object('version',0,'current_bird_count',r->'bird_count')),'exact persisted13 initial state'); end; $$;
select pg_temp.origin(r.result,f.farm,s.group_id,f.posture,f.operation,f.owner_a) from first_activation r cross join ids f cross join scopes s where s.label='a';
select pg_temp.ok((r.result->>'activated_at')::timestamptz>(b.value->>'observed_at')::timestamptz
  and r.result->>'id'<>b.value->>'id','restored old roster never backdates or reuses origin') from first_activation r cross join old_baseline b;
select pg_temp.ok(pg_temp.state()-array['economics_v2.group_posture_population_tracking','economics_v2.group_posture_population_sources']=
  value-array['economics_v2.group_posture_population_tracking','economics_v2.group_posture_population_sources'],'activation changes ONLY header and explicit farm mirror') from before_first;
-- General independent event oracle: derives ALL changed animal rows and expected BOTH scopes.
-- Convert typed rows INSIDE UTC; an already-built JSON argument would retain the wrong offset.
create function pg_temp.utc(v anyelement) returns jsonb
language plpgsql stable set search_path='' set timezone='UTC' as $$
begin return pg_catalog.to_jsonb(v); end; $$;
-- Privacy-bounded diagnostics: all unexpected differing keys, presence, JSON types and row counts only.
-- Full-state equality remains authoritative and unsampled; never emit raw objects, rows or credentials.
create function pg_temp.state_diff(b jsonb,a jsonb) returns jsonb language plpgsql set search_path='' as $$
declare result jsonb;
begin
  select coalesce(jsonb_object_agg(d.key,jsonb_build_object(
    'before_present',b?d.key,'after_present',a?d.key,
    'before_type',jsonb_typeof(d.old_value),'after_type',jsonb_typeof(d.new_value),
    'before_row_count',case when jsonb_typeof(d.old_value)='array' then jsonb_array_length(d.old_value) end,
    'after_row_count',case when jsonb_typeof(d.new_value)='array' then jsonb_array_length(d.new_value) end
    ) order by d.key),'{}')
    into result from (
      select coalesce(o.key,n.key) key,o.value old_value,n.value new_value
      from jsonb_each(b) o full join jsonb_each(a) n on o.key=n.key
      where o.value is distinct from n.value and coalesce(o.key,n.key) not in
        ('public.animales','economics_v2.group_posture_population_tracking','economics_v2.group_posture_population_sources','economics_v2.group_posture_population_changes')) d;
  return result;
end; $$;
create function pg_temp.mutate(q text,role_name text default 'authenticated') returns void language plpgsql as $$
declare before_value jsonb:=pg_temp.state(); after_value jsonb; x record; t record; oldrow jsonb; newrow jsonb;
  expected jsonb; actual jsonb; prior jsonb; pos bigint; journal_count bigint; count_now integer; start_at timestamptz:=clock_timestamp(); begin
  perform pg_temp.checked(q,null,null,null,null,role_name); after_value:=pg_temp.state();
  perform pg_temp.ok(before_value-array['public.animales','economics_v2.group_posture_population_tracking','economics_v2.group_posture_population_sources','economics_v2.group_posture_population_changes']=
    after_value-array['public.animales','economics_v2.group_posture_population_tracking','economics_v2.group_posture_population_sources','economics_v2.group_posture_population_changes'],
    format('all old objects, baselines, metadata and sequences untouched; sql=%s role=%s timezone=%s diff=%s',
      q,role_name,current_setting('TimeZone'),pg_temp.state_diff(before_value,after_value)));
  for t in select * from economics_v2.group_posture_population_tracking order by id loop
    select value into prior from jsonb_array_elements(before_value->'economics_v2.group_posture_population_tracking') where value->>'id'=t.id::text;
    pos:=(prior->>'version')::bigint; count_now:=(prior->>'current_bird_count')::integer;
    for x in select d.* from (select coalesce(o.value->>'id',n.value->>'id') id,o.value oldrow,n.value newrow
      from jsonb_array_elements(before_value->'public.animales') o full join jsonb_array_elements(after_value->'public.animales') n
      on o.value->>'id'=n.value->>'id' where pg_temp.canon(o.value) is distinct from pg_temp.canon(n.value)) d
      order by (select c.position from economics_v2.group_posture_population_changes c where c.tracking_id=t.id
        and c.animal_id=d.id::uuid and c.position>(prior->>'version')::bigint),d.id loop
      oldrow:=pg_temp.canon(x.oldrow); newrow:=pg_temp.canon(x.newrow);
      if coalesce((oldrow->>'activo')::boolean and oldrow->>'grupo_id'=t.group_id::text and oldrow->>'proposito_id'=t.purpose_id::text,false)
        or coalesce((newrow->>'activo')::boolean and newrow->>'grupo_id'=t.group_id::text and newrow->>'proposito_id'=t.purpose_id::text,false) then
        pos:=pos+1;
        select pg_temp.utc(c) into actual from economics_v2.group_posture_population_changes c where c.tracking_id=t.id and c.position=pos;
        expected:=jsonb_build_object('id',actual->'id','tracking_id',t.id,'position',pos,'animal_id',x.id::uuid,'actor_id',auth.uid(),
          'saved_at',actual->'saved_at','effective_on',((actual->>'saved_at')::timestamptz at time zone 'UTC')::date,'old_source',oldrow,'new_source',newrow,
          'delta',coalesce(((newrow->>'activo')::boolean and newrow->>'grupo_id'=t.group_id::text and newrow->>'proposito_id'=t.purpose_id::text)::integer,0)
            -coalesce(((oldrow->>'activo')::boolean and oldrow->>'grupo_id'=t.group_id::text and oldrow->>'proposito_id'=t.purpose_id::text)::integer,0),
          'source_digest',pg_temp.digest(jsonb_build_object('source_version','group-posture-population-change.v1','old',oldrow,'new',newrow)));
        perform pg_temp.ok(actual=expected and (actual->>'id')::uuid is not null and (actual->>'saved_at')::timestamptz between start_at and clock_timestamp(),'exact11 event full OLD/NEW, delta, UTC save day, order, digest');
        count_now:=count_now+(actual->>'delta')::integer;
      end if;
    end loop;
    actual:=pg_temp.utc(t);
    expected:=prior||jsonb_build_object('version',pos,'current_bird_count',count_now);
    select count(*) into journal_count from economics_v2.group_posture_population_changes c where c.tracking_id=t.id;
    perform pg_temp.ok(actual=expected and journal_count=pos,
      format('only exact journal-fold state advances; actual=%s expected=%s journal_count=%s expected_count=%s',actual,expected,journal_count,pos));
  end loop;
  perform pg_temp.ok(not exists(select 1 from jsonb_array_elements(before_value->'economics_v2.group_posture_population_changes') e
    where not exists(select 1 from economics_v2.group_posture_population_changes c where pg_temp.utc(c)=e.value)),'all prior journal rows retained exactly');
  perform pg_temp.ok(not exists(select 1 from jsonb_array_elements(before_value->'economics_v2.group_posture_population_sources') e
    where not exists(select 1 from economics_v2.group_posture_population_sources s where s.animal_id=(e.value->>'animal_id')::uuid)),'prior mirror identities and tombstones retained');
  perform pg_temp.ok(not exists(select 1 from economics_v2.group_posture_population_sources s left join public.animales a on a.id=s.animal_id
    where s.source_row is distinct from pg_temp.canon(pg_temp.utc(a))) and not exists(select 1 from public.animales a
    where exists(select 1 from economics_v2.group_posture_population_tracking bound where bound.granja_id=a.granja_id)
      and not exists(select 1 from economics_v2.group_posture_population_sources s where s.animal_id=a.id)),'full farm mirror matches live rows/tombstones'); end; $$;
do $activation$ declare f record; s record; r jsonb; original jsonb; q record; saved jsonb; begin
  select * into f from ids; select result into original from first_activation;
  for s in select * from scopes where label in ('b','empty') order by label loop
    perform set_config('TimeZone',case when s.label='empty' then 'Pacific/Auckland' else 'UTC' end,true);
    perform pg_temp.actor(f.editor); r:=pg_temp.checked(pg_temp.call(f.farm,s.group_id,f.posture,s.op));
    perform pg_temp.origin(r,f.farm,s.group_id,f.posture,s.op,f.editor);
    if s.label='empty' then perform pg_temp.ok(r->>'bird_count'='0' and (r->>'activated_at')::timestamptz>
      (select (value->>'observed_at')::timestamptz from old_empty),'empty also has fresh origin after qualified baseline'); end if;
  end loop;
  perform set_config('TimeZone','UTC',true);
  select * into s from scopes where label='a'; perform pg_temp.actor(f.owner_a); saved:=pg_temp.state();
  perform pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,s.group_id,f.posture,f.operation))=original and pg_temp.state()=saved,'owner replay zero persistent changes');
  for q in select * from (values(f.farm,s.group_id,f.posture,gen_random_uuid(),'23514','tracking_conflict','group_id',s.group_id),
    (f.farm,s.group_id,f.meat,f.operation,'23514','operation_conflict','operation_id',f.operation),
    (f.farm,null::uuid,f.posture,f.operation,'22023','invalid_request','group_id',null::uuid),
    (f.farm,s.group_id,null::uuid,f.operation,'22023','invalid_request','purpose_id',null::uuid),
    (f.farm,s.group_id,f.posture,null::uuid,'22023','invalid_request','operation_id',null::uuid),
    (null::uuid,s.group_id,f.posture,f.operation,'22023','invalid_request','granja_id',null::uuid)) x(farm,g,p,op,state,code,field,entity) loop
    perform pg_temp.checked(pg_temp.call(q.farm,q.g,q.p,q.op),q.state,q.code,q.field,q.entity); end loop;
  for q in select unnest(array[f.viewer,f.owner_b,null::uuid]) actor loop perform pg_temp.actor(q.actor);
    perform pg_temp.checked(pg_temp.call(f.farm,s.group_id,f.posture,f.operation),'42501','forbidden','granja_id',f.farm); end loop;
  perform pg_temp.actor(f.owner_a);
  for q in select * from (values((select group_id from scopes where label='foreign'),f.posture,'42501','forbidden','group_id'),
    ((select group_id from scopes where label='fault'),f.other_purpose,'42501','forbidden','purpose_id'),
    ((select group_id from scopes where label='fault'),f.meat,'22023','invalid_request','purpose_id')) x(g,p,state,code,field) loop
    perform pg_temp.checked(pg_temp.call(f.farm,q.g,q.p,gen_random_uuid()),q.state,q.code,q.field,case when q.field='group_id' then q.g else q.p end); end loop;
  perform pg_temp.checked(pg_temp.call(f.farm,(select group_id from scopes where label='dirty'),f.posture,gen_random_uuid()),'42501','forbidden','animal_id',(select id from birds where label='dirty'));
  perform pg_temp.checked(format('update public.animales set grupo_id=%L where id=%L',s.group_id,(select id from birds where label='dirty')),
    '42501','forbidden','animal_id',(select id from birds where label='dirty'));
  saved:=pg_temp.state(); perform pg_temp.actor(f.editor);
  perform pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,s.group_id,f.posture,f.operation))=original and pg_temp.state()=saved,'editor replay keeps original actor/clocks');
  perform pg_temp.actor(f.owner_a);
end; $activation$;
do $capture$ declare f record; a uuid; b uuid; x record; saved jsonb; original jsonb; begin
  select * into f from ids; select group_id into a from scopes where label='a'; select group_id into b from scopes where label='b';
  perform pg_temp.actor(f.editor);
  perform pg_temp.mutate(format('insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,created_by,fecha_adquisicion) values(%L,%L,%L,%L,%L,%L,%L)',
    (select id from birds where label='new'),f.farm,f.kind,a,f.posture,f.editor,(clock_timestamp() at time zone 'UTC')::date-200));
  for x in select * from (values ('a1','activo=false'),('a1','activo=true'),('a1',format('grupo_id=%L',b)),
    ('holding',format('grupo_id=%L',a)),('legacy',format('grupo_id=%L',b)),('legacy',format('grupo_id=%L',(select group_id from scopes where label='legacy'))),
    ('meat',format('proposito_id=%L',f.posture)),('a2',format('proposito_id=%L',f.meat)),
    ('a1',format('grupo_id=%L',a)),('inactive','activo=true'),('a1','notas=''cosmetic'',fecha_adquisicion=current_date-10'),
    ('a1','notas=notas'),('legacy','notas=''untracked legacy allowed''')) v(label,assignment) loop
    perform pg_temp.mutate(format('update public.animales set %s where id=%L',x.assignment,(select id from birds where label=x.label))); end loop;
  -- Representative multi-row body of bulk writers; oracle checks every row, not a manual journal.
  perform pg_temp.mutate(format('update public.animales set activo=false where id in (%L,%L)',(select id from birds where label='a1'),(select id from birds where label='new')));
  perform pg_temp.mutate(format('update public.animales set activo=true,baja_id=null where id in (%L,%L)',(select id from birds where label='a1'),(select id from birds where label='new')));
  perform pg_temp.mutate(format('delete from public.animales where id=%L',(select id from birds where label='new')));
  perform pg_temp.mutate(format('update public.animales set baja_id=%L where id=%L',f.baja,(select id from birds where label='a1')));
  saved:=pg_temp.state(); perform pg_temp.checked(format('update public.bajas_animales set fecha_baja=current_date-1 where id=%L',f.baja),null,null,null,null,'authenticated');
  perform pg_temp.ok(pg_temp.state()-'public.bajas_animales'=saved-'public.bajas_animales','baja date correction alone NEVER retimes population');
  perform pg_temp.mutate(format('update public.animales set activo=false where id=%L',(select id from birds where label='a1')));
  perform pg_temp.mutate(format('update public.animales set activo=true,baja_id=null where id=%L',(select id from birds where label='a1')));
  perform pg_temp.mutate(format('insert into public.animales(id,granja_id,tipo_animal_id,created_by) values(%L,%L,%L,%L)',(select id from birds where label='reuse'),f.farm,f.kind,f.editor));
  perform pg_temp.mutate(format('delete from public.animales where id=%L',(select id from birds where label='reuse')));
  perform pg_temp.checked(format('insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,created_by) values(%L,%L,%L,%L,%L,%L)',
    (select id from birds where label='new'),f.farm,f.kind,a,f.posture,f.editor),'23514','binding_conflict','animal_id',(select id from birds where label='new'),'authenticated');
  perform pg_temp.actor(f.owner_a); select result into original from first_activation; saved:=pg_temp.state();
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.ok(pg_temp.checked(pg_temp.call(f.farm,a,f.posture,f.operation))=original and pg_temp.state()=saved,'replay preserves ORIGINAL origin despite captured changes and caller timezone');
  perform pg_temp.ok(current_setting('TimeZone')='Pacific/Auckland','alternate caller timezone preserved before source DML');
  perform pg_temp.mutate(format('update public.animales set notas=''other timezone save'' where id=%L',(select id from birds where label='a1')));
  perform pg_temp.ok(current_setting('TimeZone')='Pacific/Auckland','UTC oracle restores alternate caller timezone after source DML');
  perform set_config('TimeZone','UTC',true);
  update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm;
  perform pg_temp.checked(pg_temp.call(f.farm,a,f.posture,f.operation),'42501','forbidden','granja_id',f.farm);
  perform pg_temp.checked(format('update public.animales set activo=false where id=%L',(select id from birds where label='a1')),'42501','forbidden','granja_id',f.farm,'authenticated');
  perform pg_temp.mutate(format('update public.animales set notas=''flag off outsider'' where id=%L',(select id from birds where label='legacy')));
  update economics_v2.feature_flags set economics_v2_enabled=true where granja_id=f.farm;
  delete from public.miembros_granja where granja_id=f.farm and user_id=f.editor; perform pg_temp.actor(f.editor);
  perform pg_temp.checked(pg_temp.call(f.farm,a,f.posture,f.operation),'42501','forbidden','granja_id',f.farm);
  perform pg_temp.actor(f.owner_a);
  saved:=pg_temp.state(); update public.grupos set nombre='Editable pinned Group name' where id=a;
  perform pg_temp.ok(pg_temp.state()-'public.grupos'=saved-'public.grupos','nonidentity metadata remains editable without population events');
  perform pg_temp.actor(f.viewer); saved:=pg_temp.state();
  perform pg_temp.mutate(format('update public.animales set activo=false where id=%L',(select id from birds where label='a1')));
  perform pg_temp.ok(pg_temp.state()=saved,'source RLS still denies viewer mutation; definer capture grants nothing'); perform pg_temp.actor(f.owner_a);
end; $capture$;
-- Actual qualifying mixture close is independent; no fake financial UPDATE or population exit.
do $financial$ declare f record; g uuid; saved jsonb; begin
  select * into f from ids; select group_id into g from scopes where label='a';
  insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,created_by) values(f.mixture,f.farm,g,current_date-3,f.owner_a);
  perform economics_v2.admit_group_posture_financial_period(f.farm,g,f.posture,f.mixture); saved:=pg_temp.state();
  update public.mezcla set fecha_termino=current_date-1 where id=f.mixture;
  perform pg_temp.ok(exists(select 1 from economics_v2.group_posture_financial_periods where mixture_id=f.mixture and status='production_closed')
    and pg_temp.state()-array['public.mezcla','economics_v2.group_posture_financial_periods','group_feed_integrity.fences']=
      saved-array['public.mezcla','economics_v2.group_posture_financial_periods','group_feed_integrity.fences'],'real production close preserves ALL population/source/history state');
  perform pg_temp.mutate(format('update public.animales set notas=''captured after production close'' where id=%L',(select id from birds where label='a1')));
end; $financial$;
-- Statement faults do NOT replace legitimate BEFORE ROW validation; only activated on journal I.
create function pg_temp.fault() returns trigger language plpgsql as $$ begin
  if current_setting('gppt.fault',true)=tg_when then raise exception using errcode='ZF001',message='Injected journal persistence fault'; end if; return null; end; $$;
create trigger gppt_fault_before before insert on economics_v2.group_posture_population_changes for each statement execute function pg_temp.fault();
create trigger gppt_fault_after after insert on economics_v2.group_posture_population_changes for each statement execute function pg_temp.fault();
create trigger gppt_header_fault_before before insert on economics_v2.group_posture_population_tracking for each statement execute function pg_temp.fault();
create trigger gppt_header_fault_after after insert on economics_v2.group_posture_population_tracking for each statement execute function pg_temp.fault();
do $faults_and_guards$ declare f record; a uuid; animal uuid; q record; phase text; begin
  select * into f from ids; select group_id into a from scopes where label='a'; select id into animal from birds where label='a1';
  foreach phase in array array['BEFORE','AFTER'] loop perform set_config('gppt.fault',phase,true);
    perform pg_temp.checked(format('update public.animales set activo=false where id=%L',animal),'ZF001',null,null,null,'authenticated');
    perform pg_temp.actor(f.owner_b); perform pg_temp.checked(pg_temp.call(f.other_farm,(select group_id from scopes where label='foreign'),f.other_purpose,gen_random_uuid()),'ZF001');
    perform pg_temp.actor(f.owner_a); end loop;
  perform set_config('gppt.fault','',true);
  for q in select * from (values('animales',animal,'id=gen_random_uuid()','animal_id'),('animales',animal,format('granja_id=%L',f.other_farm),'animal_id'),
    ('animales',animal,format('tipo_animal_id=%L',f.other_kind),'animal_id'),('grupos',a,format('tipo_animal_id=%L',f.other_kind),'group_id'),
    ('cat_proposito_animal',f.posture,'codigo_calculo=''carne''','purpose_id'),('tipo_animal',f.kind,format('granja_id=%L',f.other_farm),'type_id'),
    ('grupos',a,'id=gen_random_uuid()','group_id'),('cat_proposito_animal',f.posture,'id=gen_random_uuid()','purpose_id'),
    ('granjas',f.farm,'id=gen_random_uuid()','granja_id')) x(tab,id,assignment,field) loop
    perform pg_temp.checked(format('update public.%I set %s where id=%L',q.tab,q.assignment,q.id),'23514','binding_conflict',q.field,q.id); end loop;
  for q in select * from (values('grupos',a,'group_id'),('cat_proposito_animal',f.posture,'purpose_id'),
    ('tipo_animal',f.kind,'type_id'),('granjas',f.farm,'granja_id')) x(tab,id,field) loop
    perform pg_temp.checked(format('delete from public.%I where id=%L',q.tab,q.id),'23514','binding_conflict',q.field,q.id); end loop;
  for phase in select unnest(array['animales','grupos','cat_proposito_animal','tipo_animal','granjas']) loop
    perform pg_temp.checked(format('truncate public.%I cascade',phase),'23514','binding_conflict','scope',null); end loop;
end; $faults_and_guards$;
do $privacy$ declare t record; p record; column_spec record; r text; q text; change_uuid uuid; row_uuid uuid; begin
  for t in select * from (values('group_posture_population_tracking',13,'tracking_id'),('group_posture_population_sources',3,'animal_id'),('group_posture_population_changes',11,'change_id')) x(tab,columns,field) loop
    perform pg_temp.ok((select relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity from pg_class where oid=('economics_v2.'||t.tab)::regclass)
      and not exists(select 1 from pg_policy where polrelid=('economics_v2.'||t.tab)::regclass)
      and (select count(*)=t.columns from pg_attribute where attrelid=('economics_v2.'||t.tab)::regclass and attnum>0 and not attisdropped),'exact private table shape/owner/FORCE RLS');
    for r in select unnest(array['anon','authenticated','service_role']) loop
      perform pg_temp.ok(not has_table_privilege(r,'economics_v2.'||t.tab,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'),'no client table privileges');
      foreach q in array array['select to_jsonb(x) from economics_v2.%I x','insert into economics_v2.%I default values','update economics_v2.%I set %s','delete from economics_v2.%I','truncate economics_v2.%I'] loop
        perform pg_temp.checked(format(q,t.tab,case when t.field='animal_id' then 'animal_id=animal_id' else 'id=id' end),'42501',null,null,null,r); end loop;
    end loop;
    perform pg_temp.ok(not exists(select 1 from pg_class c,lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a where c.oid=('economics_v2.'||t.tab)::regclass and a.grantee=0),'no PUBLIC table ACL');
  end loop;
  for column_spec in select * from (values
    ('group_posture_population_tracking','id:uuid,operation_id:uuid,granja_id:uuid,group_id:uuid,purpose_id:uuid,actor_id:uuid,activated_on:date,activated_at:timestamp with time zone,bird_count:integer,source_snapshot:jsonb,source_digest:text,version:bigint,current_bird_count:integer'),
    ('group_posture_population_sources','animal_id:uuid,granja_id:uuid,source_row:jsonb'),
    ('group_posture_population_changes','id:uuid,tracking_id:uuid,position:bigint,animal_id:uuid,actor_id:uuid,saved_at:timestamp with time zone,effective_on:date,old_source:jsonb,new_source:jsonb,delta:integer,source_digest:text')) x(tab,fields) loop
    for r in select unnest(string_to_array(column_spec.fields,',')) loop perform pg_temp.ok(exists(select 1 from pg_attribute
      where attrelid=('economics_v2.'||column_spec.tab)::regclass and attname=split_part(r,':',1) and format_type(atttypid,atttypmod)=split_part(r,':',2)
        and attnotnull=(attname not in ('source_row','old_source','new_source'))),'exact column type/nullability '||r); end loop;
  end loop;
  for t in select * from (values('activate_group_posture_population_tracking(uuid,uuid,uuid,uuid)',false,'jsonb'),
    ('guard_group_posture_population_tracking()',false,'trigger'),('guard_group_posture_population_sources()',false,'trigger'),
    ('guard_group_posture_population_change()',false,'trigger'),('capture_group_posture_population_animal()',true,'trigger'),
    ('guard_group_posture_population_metadata()',true,'trigger')) x(sig,definer,result_type) loop
    select * into strict p from pg_proc where oid=('economics_v2.'||t.sig)::regprocedure;
    perform pg_temp.ok(p.proowner='postgres'::regrole and p.prosecdef=t.definer and p.provolatile='v' and p.prorettype=t.result_type::regtype
      and p.proconfig @> array['search_path=""','TimeZone=UTC'] and p.pronargdefaults=0 and not p.proretset
      and (select count(*)=1 from pg_proc where pronamespace=p.pronamespace and proname=p.proname),'exact closed function metadata/no overload');
    perform pg_temp.ok(not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a where a.grantee=0),'no PUBLIC EXECUTE');
    for r in select unnest(array['anon','authenticated','service_role']) loop perform pg_temp.ok(not has_function_privilege(r,p.oid,'EXECUTE'),'no client EXECUTE'); end loop;
    if t.result_type='jsonb' then perform pg_temp.ok(p.proargnames=array['p_granja_id','p_group_id','p_purpose_id','p_operation_id'],'exact named producer signature'); end if;
  end loop;
  select c.id into change_uuid from economics_v2.group_posture_population_changes c join economics_v2.group_posture_population_tracking bound on bound.id=c.tracking_id
    where bound.granja_id=(select farm from ids) order by c.saved_at limit 1;
  perform pg_temp.checked(format('insert into economics_v2.group_posture_population_changes select * from economics_v2.group_posture_population_changes where id=%L',change_uuid),'23514','invariant_violation','change_id',change_uuid);
  perform pg_temp.checked(format('update economics_v2.group_posture_population_changes set delta=delta where id=%L',change_uuid),'23514','invariant_violation','change_id',change_uuid);
  perform pg_temp.checked(format('delete from economics_v2.group_posture_population_changes where id=%L',change_uuid),'23514','invariant_violation','change_id',change_uuid);
  perform pg_temp.checked('truncate economics_v2.group_posture_population_changes','23514','invariant_violation','change_id',null);
  perform pg_temp.checked(format('insert into economics_v2.group_posture_population_changes(tracking_id,animal_id) select tracking_id,animal_id from economics_v2.group_posture_population_changes where id=%L',change_uuid),'23514','invariant_violation','change_id',null);
  for t in select * from (values('group_posture_population_tracking','tracking_id','id','current_bird_count=current_bird_count+1'),
    ('group_posture_population_sources','animal_id','animal_id','source_row=''{}''::jsonb')) x(tab,field,key,assignment) loop
    execute format('select %I from economics_v2.%I where granja_id=$1 limit 1',t.key,t.tab) into row_uuid using (select farm from ids);
    perform pg_temp.checked(format('insert into economics_v2.%I select * from economics_v2.%I where %I=%L',t.tab,t.tab,t.key,row_uuid),'23514','invariant_violation',t.field,row_uuid);
    perform pg_temp.checked(format('update economics_v2.%I set %s where %I=%L',t.tab,t.assignment,t.key,row_uuid),'23514','invariant_violation',t.field,row_uuid);
    perform pg_temp.checked(format('delete from economics_v2.%I where %I=%L',t.tab,t.key,row_uuid),'23514','invariant_violation',t.field,row_uuid);
    if t.tab='group_posture_population_tracking' then
      -- Native FK validation precedes BEFORE TRUNCATE triggers; keep this refusal separately.
      perform pg_temp.checked('truncate economics_v2.group_posture_population_tracking','0A000');
      -- Explicit private FK closure; documented table-list order reaches the tracking guard first.
      perform pg_temp.checked('truncate economics_v2.group_posture_population_tracking, economics_v2.group_posture_population_changes',
        '23514','invariant_violation',t.field,null);
    else perform pg_temp.checked(format('truncate economics_v2.%I',t.tab),'23514','invariant_violation',t.field,null); end if;
  end loop;
  for r in select unnest(array['anon','authenticated','service_role']) loop perform pg_temp.checked(pg_temp.call((select farm from ids),
    (select group_id from scopes where label='a'),(select posture from ids),(select operation from ids)),'42501',null,null,null,r); end loop;
end; $privacy$;
do $bindings_and_keys$ declare x record; y record; begin
  for x in select * from (values('public.animales','capture_group_posture_population_animal',array[62,31,29]),
    ('public.granjas','guard_group_posture_population_metadata',array[62,27]),('public.tipo_animal','guard_group_posture_population_metadata',array[62,27]),
    ('public.grupos','guard_group_posture_population_metadata',array[62,27]),('public.cat_proposito_animal','guard_group_posture_population_metadata',array[62,27]),
    ('economics_v2.group_posture_population_tracking','guard_group_posture_population_tracking',array[31,34]),
    ('economics_v2.group_posture_population_sources','guard_group_posture_population_sources',array[31,34]),
    ('economics_v2.group_posture_population_changes','guard_group_posture_population_change',array[31,34,5])) v(tab,fn,kinds) loop
    for y in select unnest(x.kinds) kind loop perform pg_temp.ok((select count(*)=1 from pg_trigger
      where tgrelid=x.tab::regclass and tgfoid=('economics_v2.'||x.fn||'()')::regprocedure and tgtype=y.kind
        and tgname=case when x.tab='public.animales' then case y.kind when 62 then 'aa_gppt_animal_barrier' when 31 then 'aa_gppt_animal_identity' else 'zz_gppt_animal_capture' end
          when x.tab like 'public.%' then 'aa_gppt_'||split_part(x.tab,'.',2)||case y.kind when 62 then '_barrier' else '_identity' end
          else split_part(x.tab,'.',2)||'_gppt_'||case y.kind when 31 then 'integrity' when 34 then 'truncate' else 'advance' end end
        and tgenabled='O' and not tgisinternal and tgqual is null and tgattr::text=''),'actual complete source/private trigger integration '||x.tab||'/'||y.kind); end loop;
  end loop;
  -- Compare catalog structure, never deparser quoting or search_path-dependent relation names.
  for x in select * from (values('group_posture_population_tracking','p','id'),('group_posture_population_tracking','u','operation_id'),
    ('group_posture_population_tracking','u','granja_id,group_id,purpose_id'),('group_posture_population_sources','p','animal_id'),
    ('group_posture_population_changes','p','id'),('group_posture_population_changes','u','tracking_id,position')) v(tab,kind,fields) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint k join pg_index i on i.indexrelid=k.conindid and i.indrelid=k.conrelid
      where k.conrelid=('economics_v2.'||x.tab)::regclass and k.contype::text=x.kind
        and k.convalidated and not k.condeferrable and not k.condeferred
        and i.indisunique and i.indisvalid and i.indisready and i.indimmediate and i.indisprimary=(x.kind='p')
        and array(select a.attname::text from unnest(k.conkey) with ordinality c(attnum,n)
          join pg_attribute a on a.attrelid=k.conrelid and a.attnum=c.attnum order by c.n)=string_to_array(x.fields,',')),
      format('required identity/order key table=economics_v2.%s type=%s ordered_columns=%s validated/nondeferrable/valid immediate unique index',x.tab,x.kind,x.fields)); end loop;
  for x in select * from (values('group_posture_population_tracking','public.granjas','granja_id','id'),
    ('group_posture_population_tracking','public.grupos','granja_id,group_id','granja_id,id'),
    ('group_posture_population_tracking','public.cat_proposito_animal','granja_id,purpose_id','granja_id,id'),
    ('group_posture_population_tracking','auth.users','actor_id','id'),('group_posture_population_sources','public.granjas','granja_id','id'),
    ('group_posture_population_changes','economics_v2.group_posture_population_tracking','tracking_id','id'),
    ('group_posture_population_changes','auth.users','actor_id','id')) v(tab,parent,fields,parent_fields) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint k where k.conrelid=('economics_v2.'||x.tab)::regclass and k.contype='f'
      and k.confrelid=x.parent::regclass and k.confdeltype in ('a','r') and k.confupdtype in ('a','r')
      and k.convalidated and not k.condeferrable and not k.condeferred
      and array(select a.attname::text from unnest(k.conkey) with ordinality c(attnum,n)
        join pg_attribute a on a.attrelid=k.conrelid and a.attnum=c.attnum order by c.n)=string_to_array(x.fields,',')
      and array(select a.attname::text from unnest(k.confkey) with ordinality c(attnum,n)
        join pg_attribute a on a.attrelid=k.confrelid and a.attnum=c.attnum order by c.n)=string_to_array(x.parent_fields,',')),
      format('required FK table=economics_v2.%s type=f ordered_columns=%s references=%s ordered_columns=%s validated/nondeferrable/noncascading',
        x.tab,x.fields,x.parent,x.parent_fields)); end loop;
  perform pg_temp.ok(not exists(select 1 from pg_constraint where conrelid in ('economics_v2.group_posture_population_changes'::regclass,
    'economics_v2.group_posture_population_sources'::regclass) and contype='f' and confrelid='public.animales'::regclass),'DELETE-safe source UUID retention');
end; $bindings_and_keys$;
set constraints all immediate;
select pg_temp.ok((select to_jsonb(b)=o.value from economics_v2.group_posture_population_baselines b cross join old_baseline o where b.id=(o.value->>'id')::uuid),'qualified baseline unchanged throughout');
select pg_temp.ok((select to_jsonb(b)=o.value from economics_v2.group_posture_population_baselines b cross join old_empty o where b.id=(o.value->>'id')::uuid),'qualified empty baseline unchanged throughout');
select jsonb_build_object('result','fixture_reached_end','fixture','posture-population-tracking','marker',f.marker,'ids',to_jsonb(f),
  'scopes',(select jsonb_agg(to_jsonb(s) order by label) from scopes s),'birds',(select jsonb_agg(to_jsonb(b) order by label) from birds b),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_posture_population_tracking_only',
  'continuous_capture_within_fixture',true,'historical_coverage_proven',false,'full_projection_proven',false,'http_tested',false,
  'persistence_proven',false,'public_activation_proven',false,'production_integrated',false,'concurrency_proven',false,
  'locking_evidence','sequential_only','independent_review','pending','cleanup','ROLLBACK; IDs for read-only absence checks only') evidence from ids f;
rollback;
