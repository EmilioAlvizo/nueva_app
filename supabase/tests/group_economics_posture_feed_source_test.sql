begin;

-- AUTHOR ONLY. Human isolated Sandbox execution of this WHOLE BEGIN/ROLLBACK file.
-- No implementation, installation, execution, independent review or GREEN is claimed.
-- HARD whole-unit800: fixture<=520; complete future producer/dependencies<=280.
-- Reserve280: declarations/config/comments/owner/ACL25, inline read authorization35,
-- period/reference/boundary validation65, component validation/aggregation65,
-- full-row snapshot/return/error handling55, existing canonical dependency17, slack18.
-- Every temporary helper below is part of the fixture count. No new producer helper.
-- Existing canonical_group_request body/declaration: 20261002203000:30-46 (17 lines),
-- charged ABOVE, not copied/installed here. No writer actor/error helper is reused.
-- Reviewed sources: 20261021130000 complete financial producer/guards; Group read
-- authorization 20261015120000:18-45; legacy aggregate 20260923160000:175-202;
-- source pattern 20261009203330; actual food schema/constraints and direct guards.
-- PROPOSED EXACT CONTRACT: economics_v2.read_group_posture_feed_source(
-- p_granja_id uuid,p_period_id uuid) RETURNS jsonb; postgres owner; STABLE,
-- SECURITY INVOKER, search_path='', TimeZone='UTC'. No PUBLIC/anon/authenticated/
-- service_role EXECUTE, new tables, grants, public API, locks, DML or sequence calls.
-- STABLE pins all source/auth reads to the calling statement's MVCC snapshot;
-- authorization is current at that snapshot, not a promise against later revocation.
-- Inline auth.uid + actual farm.owner_id OR membership owner/editor/viewer + live
-- enabled flag, matching Group READ conventions, NOT writer-only admission policy.
-- Null actor42501/forbidden; authenticated null farm22023/invalid_request;
-- unauthorized/disabled farm42501/forbidden;
-- all use field granja_id/entity_id JSON null, matching the existing Group reader.
-- Then null period22023/invalid_request/period_id/null; absent/foreign period42501/
-- forbidden/period_id/input. Missing/foreign bound Group/purpose/mixture:42501/
-- forbidden/that reference field/its UUID; nonpostura22023/invalid_request/purpose_id.
-- Bad source dates22023/invalid_request/occurred_on/mixture UUID. Invalid financial
-- shape/start/source binding23514/invariant_violation/period_id/period UUID.
-- Missing food/category23514/invariant_violation/mixture_id/mixture UUID; foreign
-- component/food/category42501/forbidden/component_id|food_id|category_id/row UUID.
-- Invalid finite numeric domains, empty/nonpositive total kg, invalid source clocks:
-- 23514/invariant_violation/mixture_id/mixture UUID. No uniqueness/dedication rule
-- beyond actual schema: no meat allocation/open-occupancy or current-bird gates.
-- ALL business errors: message='Invalid Group economics read'; DETAIL exact4 keys
-- contract_version='group-economics.forward.v3',code,field,entity_id (UUID or null).
-- Validate actual same-farm Group (including its same-farm animal type), posture
-- purpose and financial period's ONE bound actual mixture; never all Group mixtures.
-- Validate finite start<=today, source start=financial start, source end null OR
-- finite start<=end<=today. Open financial bounds null and source end null/same-day;
-- production_closed bounds finite start<ends_on<=today, production_closed_on=end-1.
-- Closed financial FIRST bounds are retained, NOT equated to a corrected source end.
-- Period created_at/updated_at and mixture created_at/updated_at finite and ordered.
-- Left-join ALL bound components by mixture UUID, no silent farm-filter omissions;
-- verify component->mixture, component->food->category IDs and each farm explicitly.
-- quantity_kg=COALESCE(SUM(mc.cantidad),0); total_cost=COALESCE(SUM(c.precio),0).
-- mc.cantidad NULL allowed, otherwise finite>0; c.precio NULL allowed, otherwise
-- finite>=0. Food stock c.cantidad finite>0 but NEVER ingredient kg or a multiplier.
-- Aggregate quantity must be finite>0; cost finite>=0. Sum overflow uses same23514.
-- Return EXACT11: context_version='group-posture-feed-source-context.v1',actor_id,
-- granja_id,period_id,mixture_id,mixture_count=1,component_count,quantity_kg,total_cost,
-- source_digest,source_snapshot. Counts/totals are JSON numbers; IDs JSON strings.
-- source_snapshot EXACT6: source_version='group-posture-feed-source.v1',period,
-- group,purpose,mixture,components. Each named row is its COMPLETE actual row JSON;
-- components is an array ordered by mc.id,c.id, each EXACT3: component,food,category,
-- each its COMPLETE actual row, including nulls, IDs, metadata and source clocks.
-- All timestamptz JSON uses UTC (+00:00), including nested metadata; no session-zone
-- dependency. Canonical numeric trim_scale recursively as existing canonical helper;
-- hash LOWER HEX SHA256(UTF8(canonical snapshot::text)). No hash of digest/envelope.
-- Closed reads are CURRENT source forecasts, not as-of history or persisted snapshots.
-- A digest describes this statement's rows; it does NOT freeze future source writes.
-- No Cycle/occupancy/population lookup, projection kernel, persistence or HTTP path.
-- First proposed-function call is uncaught AFTER real financial admission; expected
-- HUMAN RED42883. New signature metadata is inspected ONLY AFTER that first call.

set local timezone='UTC';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() purpose_a,gen_random_uuid() purpose_b;
create temp table sources as select label,gen_random_uuid() group_id,
  gen_random_uuid() mixture_id,current_date-8 starts_on,
  case when label='ended' then current_date-3 else null::date end ends_on
from unnest(array['open','ended','foreign','prior']) label;
update sources set group_id=(select group_id from sources where label='open'),
  starts_on=current_date-20,ends_on=current_date-15 where label='prior';
create temp table ingredients as select s.label,x.n,gen_random_uuid() component_id,
  gen_random_uuid() food_id,gen_random_uuid() category_id,
  case when s.label='prior' then 90::numeric else x.kg end kg,
  case when s.label='prior' then 500::numeric else x.cost end cost
from sources s cross join (values(1,2.500::numeric,10.250::numeric),
  (2,3.500::numeric,null::numeric),(3,null::numeric,0.000::numeric),
  (4,1.000::numeric,4.750::numeric)) x(n,kg,cost);
create temp table assertions(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void
language plpgsql set search_path='' as $$
begin
  if p_ok is distinct from true then raise exception '%',p_label; end if;
  insert into pg_temp.assertions values(p_label);
end; $$;
create function pg_temp.actor(p_actor uuid) returns void
language plpgsql set search_path='' as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'role','authenticated')::text,true);
end; $$;
-- Full physical row JSON, sequences and structural metadata, not a totals checksum.
-- Isolated sequential evidence only: concurrent unrelated writes would invalidate it.
create function pg_temp.state() returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; v_rows jsonb; v_result jsonb:='{}';
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity')
      or (n.nspname='auth' and c.relname='users')) and c.relkind in ('r','p','S')
    order by n.nspname,c.relname loop
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',
        t.nspname,t.relname) into v_rows;
    else
      execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]''::jsonb) from %I.%I r',
        t.nspname,t.relname) into v_rows;
    end if;
    v_result:=v_result||jsonb_build_object(t.nspname||'.'||t.relname,v_rows);
  end loop;
  for t in select * from (values
    ('pg_namespace','r.nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')'),
    ('pg_class','r.relnamespace in (select oid from pg_catalog.pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth''))'),
    ('pg_proc','r.pronamespace in (select oid from pg_catalog.pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth''))'),
    ('pg_attribute','r.attrelid in (select oid from pg_catalog.pg_class where relnamespace in (select oid from pg_catalog.pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')))'),
    ('pg_constraint','r.connamespace in (select oid from pg_catalog.pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth''))'),
    ('pg_trigger','r.tgrelid in (select oid from pg_catalog.pg_class where relnamespace in (select oid from pg_catalog.pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')))'),
    ('pg_policy','true'),
    ('pg_index','r.indrelid in (select oid from pg_catalog.pg_class where relnamespace in (select oid from pg_catalog.pg_namespace where nspname in (''public'',''economics_v2'',''group_feed_integrity'',''auth'')))'),
    ('pg_description','true')) x(catalog,predicate) loop
    execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]''::jsonb) from pg_catalog.%I r where %s',
      t.catalog,t.predicate) into v_rows;
    v_result:=v_result||jsonb_build_object('catalog.'||t.catalog,v_rows);
  end loop;
  return v_result;
end; $$;
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture','posture-feed-source','fixture_marker',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Posture feed source A',owner_a from ids
union all select farm_b,owner_b,'Posture feed source B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Posture feed type A',owner_a from ids
union all select type_b,farm_b,'Posture feed type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select purpose_a,farm_a,'Posture feed purpose A','postura',owner_a from ids
union all select purpose_b,farm_b,'Posture feed purpose B','postura',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select s.group_id,case when label='foreign' then farm_b else farm_a end,
  case when label='foreign' then type_b else type_a end,'Feed source '||label,
  case when label='foreign' then owner_b else owner_a end
from ids cross join sources s where label<>'prior';
insert into public.cat_comida(id,granja_id,nombre,created_by)
select i.category_id,case when i.label='foreign' then farm_b else farm_a end,
  'Feed ingredient '||i.food_id::text,case when i.label='foreign' then owner_b else owner_a end
from ids cross join ingredients i;
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
select mixture_id,case when label='foreign' then farm_b else farm_a end,group_id,starts_on,ends_on,
  case when label='foreign' then owner_b else owner_a end
from ids cross join sources order by starts_on,label;
insert into public.comida(id,granja_id,cat_comida_id,cantidad,precio)
select food_id,case when label='foreign' then farm_b else farm_a end,category_id,123.000,cost
from ids cross join ingredients order by n desc,label;
insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
select i.component_id,case when i.label='foreign' then farm_b else farm_a end,s.mixture_id,i.food_id,i.kg
from ids cross join ingredients i join sources s using(label) order by i.n desc,i.label;
select pg_temp.ok(current_user='postgres','owner-controlled private read fixture');
select pg_temp.actor(owner_a) from ids;
create temp table admitted as select s.label,
  economics_v2.admit_group_posture_financial_period(p_granja_id=>f.farm_a::uuid,
    p_group_id=>s.group_id::uuid,p_purpose_id=>f.purpose_a::uuid,p_mixture_id=>s.mixture_id::uuid) result
from ids f cross join sources s where s.label in ('open','ended');
select pg_temp.actor(owner_b) from ids;
insert into admitted select s.label,
  economics_v2.admit_group_posture_financial_period(p_granja_id=>f.farm_b::uuid,
    p_group_id=>s.group_id::uuid,p_purpose_id=>f.purpose_b::uuid,p_mixture_id=>s.mixture_id::uuid)
from ids f cross join sources s where s.label='foreign';
select pg_temp.actor(owner_a) from ids;
set constraints all immediate;
-- Instrument business DML attempts without authorizing them; no auth-schema DDL.
create function pg_temp.observe_dml() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('gpfs.block_dml',true)='on' then
    raise exception using errcode='ZD001',message='Unexpected persistent DML attempt';
  end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname in ('public','economics_v2','group_feed_integrity') and c.relkind in ('r','p') loop
    execute format('create trigger gpfs_no_dml before insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe_dml()',t.nspname,t.relname);
  end loop;
end; $observers$;
create temp table before_first as select pg_temp.state() value;
select set_config('gpfs.block_dml','on',true);
create temp table first_read as
select economics_v2.read_group_posture_feed_source(p_granja_id=>f.farm_a::uuid,
  p_period_id=>(a.result->>'id')::uuid) result
from ids f cross join admitted a where a.label='open';
select set_config('gpfs.block_dml','off',true);
select pg_temp.ok(pg_temp.state()=b.value,'first read preserves full source/business/auth rows, sequences and metadata') from before_first b;

-- Everything below is reached only after the real new-function call succeeds.
create function pg_temp.read_sql(p_farm uuid,p_period uuid) returns text
language sql set search_path='' as $$
  select format('select economics_v2.read_group_posture_feed_source(p_granja_id=>%L::uuid,p_period_id=>%L::uuid)',p_farm,p_period);
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_detail jsonb default null,
  p_role text default null) returns jsonb language plpgsql set search_path='' as $$
declare v_before jsonb; v_result jsonb; v_state text; v_detail text; v_message text;
begin
  v_before:=pg_temp.state();
  perform set_config('gpfs.block_dml','on',true);
  if p_role is not null then execute format('set local role %I',p_role); end if;
  begin execute p_sql into v_result;
  exception when others then
    get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail,v_message=message_text;
    if p_state is null then raise; end if;
  end;
  reset role;
  perform set_config('gpfs.block_dml','off',true);
  perform pg_temp.ok(pg_temp.state()=v_before,'read/refusal exact state, sequences and metadata equality');
  perform pg_temp.ok(v_state is not distinct from p_state,'expected SQLSTATE: '||coalesce(p_state,'success'));
  if p_detail is not null then
    perform pg_temp.ok(v_detail::jsonb=p_detail and v_message='Invalid Group economics read','exact typed source refusal');
  end if;
  return v_result;
end; $$;
create function pg_temp.detail(p_code text,p_field text,p_entity uuid) returns jsonb
language sql set search_path='' as $$
  select jsonb_build_object('contract_version','group-economics.forward.v3','code',p_code,'field',p_field,'entity_id',p_entity);
$$;
-- Independent oracle: no proposed source helper or production canonical helper.
-- Normalize the actual numeric-typed columns, retaining every other complete row field.
create function pg_temp.oracle(p_period uuid) returns jsonb
language sql set search_path='' set timezone='UTC' as $$
  select jsonb_build_object('source_version','group-posture-feed-source.v1',
    'period',to_jsonb(p),'group',to_jsonb(g),'purpose',to_jsonb(purpose),'mixture',to_jsonb(m),
    'components',(select coalesce(jsonb_agg(jsonb_build_object(
      'component',to_jsonb(mc)||jsonb_build_object('cantidad',trim_scale(mc.cantidad)),
      'food',to_jsonb(c)||jsonb_build_object('cantidad',trim_scale(c.cantidad),'precio',trim_scale(c.precio)),
      'category',to_jsonb(cc)) order by mc.id,c.id),'[]'::jsonb)
      from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id
      join public.cat_comida cc on cc.id=c.cat_comida_id where mc.mezcla_id=m.id))
  from economics_v2.group_posture_financial_periods p
  join public.grupos g on g.id=p.group_id join public.cat_proposito_animal purpose on purpose.id=p.purpose_id
  join public.mezcla m on m.id=p.mixture_id where p.id=p_period;
$$;
create function pg_temp.assert_result(p_result jsonb,p_period uuid,p_actor uuid,p_kg numeric,p_cost numeric)
returns void language plpgsql set search_path='' as $$
declare v_snapshot jsonb; v_expected jsonb;
begin
  v_snapshot:=pg_temp.oracle(p_period);
  v_expected:=jsonb_build_object('context_version','group-posture-feed-source-context.v1',
    'actor_id',p_actor,'granja_id',v_snapshot->'period'->'granja_id','period_id',p_period,
    'mixture_id',v_snapshot->'mixture'->'id','mixture_count',1,
    'component_count',jsonb_array_length(v_snapshot->'components'),'quantity_kg',p_kg,'total_cost',p_cost,
    'source_snapshot',v_snapshot,'source_digest',encode(sha256(convert_to(v_snapshot::text,'UTF8')),'hex'));
  perform pg_temp.ok(p_result=v_expected,'exact11 envelope, complete ordered rows and independent digest');
  perform pg_temp.ok((p_result->'source_snapshot')::text=v_snapshot::text,'canonical numeric text, not just JSON numeric equality');
end; $$;
select pg_temp.assert_result(r.result,(a.result->>'id')::uuid,f.owner_a,7,15)
from first_read r cross join ids f cross join admitted a where a.label='open';

do $reads_and_authority$
declare f record; a record; q record; v_period uuid; v_sql text; v_result jsonb; v_before jsonb;
begin
  select * into f from pg_temp.ids;
  select (result->>'id')::uuid into v_period from pg_temp.admitted where label='open';
  v_sql:=pg_temp.read_sql(f.farm_a,v_period);
  for a in select * from pg_temp.admitted where label in ('open','ended') loop
    v_result:=pg_temp.checked(pg_temp.read_sql(f.farm_a,(a.result->>'id')::uuid));
    perform pg_temp.assert_result(v_result,(a.result->>'id')::uuid,f.owner_a,7,15);
    perform pg_temp.ok(v_result->'source_snapshot'->'period'=a.result,'open/already-closed actual admitted row');
  end loop;
  perform pg_temp.ok((select count(*)=2 from public.mezcla where grupo_id=(select group_id from pg_temp.sources where label='open')),
    'prior Group mixture exists but bound mixture_count remains one');
  for q in select * from (values(f.editor_a),(f.viewer_a)) x(actor) loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.assert_result(pg_temp.checked(v_sql),v_period,q.actor,7,15);
  end loop;
  perform pg_temp.actor(f.owner_a);
  for q in select * from (values
    (null::uuid,v_period,'22023','invalid_request','granja_id',null::uuid),
    (f.farm_a,null::uuid,'22023','invalid_request','period_id',null::uuid),
    (f.farm_a,gen_random_uuid(),'42501','forbidden','period_id',null::uuid),
    (f.farm_a,(select (result->>'id')::uuid from pg_temp.admitted where label='foreign'),'42501','forbidden','period_id',null::uuid),
    (f.farm_b,v_period,'42501','forbidden','granja_id',null::uuid)) x(farm,period,state,code,field,entity) loop
    perform pg_temp.checked(pg_temp.read_sql(q.farm,q.period),q.state,
      pg_temp.detail(q.code,q.field,case when q.field='period_id' then q.period else q.entity end));
  end loop;
  for q in select * from (values(f.owner_b),(null::uuid)) x(actor) loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.checked(v_sql,'42501',pg_temp.detail('forbidden','granja_id',null));
  end loop;
  perform pg_temp.checked(pg_temp.read_sql(null,null),'42501',pg_temp.detail('forbidden','granja_id',null));
  perform pg_temp.actor(f.owner_a);
  v_before:=pg_temp.state();
  begin
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.owner_a;
    perform pg_temp.assert_result(pg_temp.checked(v_sql),v_period,f.owner_a,7,15);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'actual farm owner read does not require membership duplication');
  begin
    update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a;
    perform pg_temp.checked(v_sql,'42501',pg_temp.detail('forbidden','granja_id',null));
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'flag probe restored');
  begin
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.viewer_a;
    perform pg_temp.actor(f.viewer_a);
    perform pg_temp.checked(v_sql,'42501',pg_temp.detail('forbidden','granja_id',null));
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'live viewer revocation probe restored');
  perform pg_temp.actor(f.owner_a);
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    perform pg_temp.checked(v_sql,'42501',null,q.role_name);
  end loop;
end; $reads_and_authority$;

do $source_changes$
declare f record; a record; s record; i record; q record; v_sql text; v_period uuid;
  v_before jsonb; v_original jsonb; v_result jsonb; v_row jsonb;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='open';
  select * into i from pg_temp.ingredients where label='open' and n=1;
  select (result->>'id')::uuid into v_period from pg_temp.admitted where label='open';
  v_sql:=pg_temp.read_sql(f.farm_a,v_period); v_original:=pg_temp.checked(v_sql);
  v_before:=pg_temp.state();
  begin
    update public.comida set precio=20.250,cantidad=999 where id=i.food_id;
    update public.mezcla_comida set cantidad=4.500 where id=i.component_id;
    v_result:=pg_temp.checked(v_sql);
    perform pg_temp.assert_result(v_result,v_period,f.owner_a,9,25);
    perform pg_temp.ok(v_result->>'source_digest'<>v_original->>'source_digest','real current values reflected, no frozen digest claim');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'numeric mutation restored');
  begin
    update public.grupos set nombre='Renamed feed Group' where id=s.group_id;
    update public.cat_proposito_animal set nombre='Renamed posture purpose' where id=f.purpose_a;
    update public.cat_comida set activo=false,nombre='Archived renamed ingredient' where id=i.category_id;
    v_result:=pg_temp.checked(v_sql);
    perform pg_temp.assert_result(v_result,v_period,f.owner_a,7,15);
    perform pg_temp.ok(v_result->>'source_digest'<>v_original->>'source_digest','legitimate complete metadata participates in provenance');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'metadata mutation restored');
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.ok(pg_temp.checked(v_sql)=v_original,'caller timezone does not change envelope or UTC digest');
  perform set_config('TimeZone','UTC',true);
  for q in select unnest(array['null','current_date-8','current_date-1']) boundary loop
    begin
      update public.mezcla set fecha_termino=current_date-3 where id=s.mixture_id;
      select to_jsonb(p) into v_row from economics_v2.group_posture_financial_periods p where id=v_period;
      perform pg_temp.ok(v_row->>'status'='production_closed' and (v_row->>'ends_on')::date=current_date-3,
        'real source transition closes financial production');
      execute format('update public.mezcla set fecha_termino=%s where id=%L',q.boundary,s.mixture_id);
      v_result:=pg_temp.checked(v_sql);
      perform pg_temp.assert_result(v_result,v_period,f.owner_a,7,15);
      perform pg_temp.ok(v_result->'source_snapshot'->'period'=v_row,'retained FIRST close survives valid actual source-end correction');
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.ok(pg_temp.state()=v_before,'source closure/correction probe fully restored');
  end loop;
  -- Owner-controlled dirty rows permitted by actual UUID FKs; never disable guards,
  -- constraints or financial integrity, and never directly INSERT a fake period.
  for q in select * from (values
    (format('update public.grupos set tipo_animal_id=%L where id=%L',f.type_b,s.group_id),'42501','group_id',s.group_id),
    (format('update public.mezcla_comida set granja_id=%L where id=%L',f.farm_b,i.component_id),'42501','component_id',i.component_id),
    (format('update public.comida set granja_id=%L where id=%L',f.farm_b,i.food_id),'42501','food_id',i.food_id),
    (format('update public.cat_comida set granja_id=%L where id=%L',f.farm_b,i.category_id),'42501','category_id',i.category_id),
    (format('update public.mezcla_comida set comida_id=%L where id=%L',(select food_id from pg_temp.ingredients where label='foreign' and n=1),i.component_id),'42501','food_id',(select food_id from pg_temp.ingredients where label='foreign' and n=1)),
    (format('update public.comida set cat_comida_id=%L where id=%L',(select category_id from pg_temp.ingredients where label='foreign' and n=1),i.food_id),'42501','category_id',(select category_id from pg_temp.ingredients where label='foreign' and n=1)),
    (format('update public.mezcla_comida set cantidad=null where mezcla_id=%L',s.mixture_id),'23514','mixture_id',s.mixture_id),
    (format('delete from public.mezcla_comida where mezcla_id=%L',s.mixture_id),'23514','mixture_id',s.mixture_id),
    (format('update public.mezcla set updated_at=''infinity''::timestamptz where id=%L',s.mixture_id),'23514','mixture_id',s.mixture_id),
    (format('update public.mezcla set created_at=''infinity''::timestamptz where id=%L',s.mixture_id),'23514','mixture_id',s.mixture_id),
    (format('update public.mezcla set updated_at=created_at-interval ''1 second'' where id=%L',s.mixture_id),'23514','mixture_id',s.mixture_id)
    ) x(mutation,state,field,entity) loop
    begin
      execute q.mutation;
      perform pg_temp.checked(v_sql,q.state,pg_temp.detail(case when q.state='42501' then 'forbidden' else 'invariant_violation' end,q.field,q.entity));
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.ok(pg_temp.state()=v_before,'schema-permitted dirty source probe fully restored');
  end loop;
  -- These domains are already enforced by table CHECKs: probe the real constraints,
  -- not an impossible corrupt row obtained by disabling constraints or triggers.
  for q in select * from (values
    (format('update public.mezcla_comida set cantidad=0 where id=%L',i.component_id)),
    (format('update public.mezcla_comida set cantidad=''NaN''::numeric where id=%L',i.component_id)),
    (format('update public.comida set precio=-1 where id=%L',i.food_id)),
    (format('update public.comida set precio=''Infinity''::numeric where id=%L',i.food_id)),
    (format('update public.comida set cantidad=0 where id=%L',i.food_id))) x(mutation) loop
    begin
      begin
        execute q.mutation;
        raise exception using errcode='ZX002',message='Existing numeric CHECK did not refuse';
      exception when check_violation then null; end;
      perform pg_temp.assert_result(pg_temp.checked(v_sql),v_period,f.owner_a,7,15);
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.ok(pg_temp.state()=v_before,'existing numeric constraint refusal leaves actual source unchanged');
  end loop;
end; $source_changes$;

do $private_contract$
declare p record; q record;
begin
  select * into strict p from pg_proc where oid='economics_v2.read_group_posture_feed_source(uuid,uuid)'::regprocedure;
  perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile='s'
    and p.prorettype='jsonb'::regtype and p.pronargs=2 and p.pronargdefaults=0 and not p.proretset
    and p.proargnames=array['p_granja_id','p_period_id']::text[]
    and p.proconfig @> array['search_path=""','TimeZone=UTC']
    and not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) x
      where x.grantee=0 and x.privilege_type='EXECUTE'),'exact private signature, owner, STABLE invoker, UTC/path/PUBLIC ACL');
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    perform pg_temp.ok(not has_function_privilege(q.role_name,p.oid,'EXECUTE'),'no client/service_role EXECUTE: '||q.role_name);
  end loop;
  perform pg_temp.ok((select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace
    and proname='read_group_posture_feed_source'),'one exact proposed signature, no overload');
  set constraints all immediate;
end; $private_contract$;
select jsonb_build_object('result','fixture_reached_end','fixture','posture-feed-source',
  'marker',f.marker,'ids',to_jsonb(f),'sources',(select jsonb_agg(to_jsonb(s) order by label) from sources s),
  'ingredients',(select jsonb_agg(to_jsonb(i) order by label,n) from ingredients i),
  'admissions',(select jsonb_agg(to_jsonb(a) order by label) from admitted a),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_posture_feed_source_only',
  'cleanup','ROLLBACK; marker and IDs are for read-only absence checks, never cleanup DELETEs',
  'concurrency_proven',false,'independent_review','pending','http_tested',false,
  'full_projection_proven',false,'historical_population_proven',false,'persistence_proven',false,
  'production_gateway_integrated',false,'full_group_replacement_proven',false) evidence from ids f;
rollback;
