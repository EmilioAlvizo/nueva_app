begin;
-- AUTHOR ONLY: human isolated Sandbox, WHOLE file, no author execution or GREEN claim.
-- Scoped MAX900: fixture target540/cap578 + COMPLETE future producer305 + canonical17.
-- Producer305 reserves body245, dependency preflight45, transaction/owner/ACL/comments15.
-- Body245 plan: declarations25, dependency/context coherence45, selected-row validation70,
-- numeric aggregation/full result55, canonical provenance/return/typed errors50.
-- No transfer from other units, hidden runtime helpers, minification or safety cuts.
-- Qualified external dependencies, NOT copied/new: financial identity20261021130000;
-- feed READ20261021140000; expense CREATE20261021200000, current READ/UPDATE20261021210000,
-- current guard/DELETE20261021220000. Canonical20261002203000:30-46 charged17 above.
-- Formula evidence20260923160000:737-925; UI average lib/features/huevos/huevo_models.dart:218-240.
-- Source DDL20260716203237:12-41: creator FK public.perfiles, nullable creator, no positive CHECK.
-- PROPOSED economics_v2.read_group_posture_financial_result(p_granja_id uuid,p_period_id uuid)
-- RETURNS jsonb; exactly two required IN UUID arguments, no overload/default/set return.
-- One new PLPGSQL STABLE SECURITY INVOKER, postgres owner, search_path='', TimeZone=UTC.
-- Revoke EXECUTE from PUBLIC/anon/authenticated/service_role. No new table/public gateway.
-- No DML, sequence calls, locks, persisted settlement, Cycle or population reader dependency.
-- Call qualified feed ONCE, then current expense READ ONCE; propagate native errors unchanged.
-- Both and all source reads use the calling STABLE statement snapshot; not a revocation fence.
-- Verify exact dependency context versions/shapes, actor/farm/period/mixture identities,
-- full identical actual period in both contexts, owned Group/type/postura purpose/mixture.
-- Incoherent contexts:23514/invariant_violation/period_id/input period, never empty fallback.
-- D=UTC current_date, S=financial starts_on, E=least(coalesce(ends_on,D+1),D+1).
-- A: production Group UUID/date>=S AND date<E, no member/animal/feed-interval witness.
-- C: sales Group UUID/date>=S, NO upper bound, including finite FUTURE dates after D/E.
-- NULL sale Group is unattributed; other Groups excluded. Overlapping periods may count twice.
-- Select candidates by Group/date WITHOUT farm filter; validate included actual rows first.
-- Foreign included granja:42501/forbidden/collection_id|sale_id/actual row UUID.
-- Invalid included domain/provenance:23514/invariant_violation/same field/actual row UUID.
-- Check actual ID/group/date, finite date/clocks, created_at<=clock_timestamp(); creator NULL
-- allowed, otherwise exists in public.perfiles (not current farm membership or creator role).
-- buenos/rotos NULL retain legacy SUM(COALESCE(...,0)) if schema permits; nonnull >=0.
-- cantidad >=0 and precio finite>=0; zero allowed by actual DB domain, not UI-only >0 rules.
-- Do not disable NOT NULL/FK/CHECKs to manufacture invalid rows. Date selection excludes
-- out-of-window collections; sales +infinity is a candidate and must fail, future finite valid.
-- Numeric aggregates cast quantity to numeric BEFORE multiplication; no clamps/rounding/floats.
-- Sum overflow23514/invariant_violation/period_id/input; no error-to-empty conversion.
-- New errors message='Invalid Group posture financial result'; DETAIL EXACT4:
-- contract_version='group-economics.forward.v3',code,field,entity_id UUID or JSON null.
-- Dependency auth42501 and null input22023 retain their native message/detail and precedence.
-- Result EXACT20: kind='actual',purpose_code='postura',production_basis='good_eggs',
-- calculation_version='group-posture-financial-actual.v1',good_eggs G,broken_eggs B,
-- production_units G,sold_units Q,revenue R,feed_cost F,direct_cost L,acquisition_cost0,
-- total_cost T=F+L,profit P=R-T,margin P,margin_percentage P*100/R if R>0 else NULL,
-- unit_cost T/G if G>0 else NULL,realized_unit_price R/G if G>0 AND R>0 else NULL,
-- break_even T/(R/G) if positive realized price else NULL,average_sale_price R/Q if Q>0 else0.
-- G/B=sum selected collection counts; Q=sum quantity; R=sum quantity::numeric*UNIT precio.
-- F=qualified feed total_cost (SUM whole food.precio, not kg*price); L=observed ledger_total.
-- Never animal acquisition/baja revenue, bird counts, Cycle IDs or projected actual values.
-- Envelope EXACT16: contract_version,context_version='group-posture-financial-result-context.v1',
-- actor_id,granja_id,period_id,group_id,purpose_id,mixture_id,as_of,production_starts_on,
-- production_end_exclusive,status,result,coverage,source_snapshot,source_digest.
-- coverage EXACT8 is the literal in assert_result below: live/observed/incomplete/unproven.
-- Snapshot EXACT11 below: versions/policies/bounds, BOTH FULL dependency contexts, complete
-- selected actual collection/sale rows ordered date,id, including all NULLs/creator/clocks.
-- source_version='group-posture-financial-result-source.v1'; canonical recursive trim_scale,
-- UTC native +00:00 clocks; digest lower-hex SHA256 UTF8(canonical snapshot::text).
-- First financial close retained despite legitimate mixture correction; costs and eggs remain
-- LIVE even after production close. Digest is provenance, not immutable/as-of settlement.
-- Fixture first NEW runtime reference is a real named call AFTER real setup, uncaught42883;
-- no proposed-function catalog lookup/helper before it. Producer/install consent is separate.
set local timezone='UTC';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() purpose_a,gen_random_uuid() purpose_b;
create temp table sources as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  null::uuid period_id,case when label='today' then current_date else current_date-8 end starts_on,
  case when label in ('closed','overlap') then current_date-3 else null::date end ends_on
from unnest(array['closed','overlap','today','foreign']) label;
update sources set group_id=(select group_id from sources where label='closed'),
  starts_on=current_date-6,ends_on=current_date-2 where label='overlap';
create temp table ingredients as select s.label,n,gen_random_uuid() component_id,
  gen_random_uuid() food_id,gen_random_uuid() category_id,
  case n when 1 then 2.500 else 7.500 end kg,case n when 1 then 8.000 else 4.000 end cost
from sources s cross join generate_series(1,2) n;
create temp table assertions(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void language plpgsql as $$
begin
  if p_ok is distinct from true then raise exception '%',p_label; end if;
  insert into pg_temp.assertions values(p_label);
end; $$;
create function pg_temp.actor(p_actor uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'role','authenticated')::text,true);
end; $$;
-- Full fresh per-object fingerprints: every physical row/NULL/duplicate participates.
-- Sorted fixed-width row hashes avoid giant JSON arrays; literal sequence values included.
-- Equality assumes SHA256 collision resistance; diagnostics reveal names/counts ONLY.
create function pg_temp.state() returns jsonb language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; v_rows jsonb; v_result jsonb:='{}';
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    where ((n.nspname in ('public','economics_v2','group_feed_integrity')
      or (n.nspname='auth' and c.relname='users')) and c.relkind in ('r','p','S'))
      or (n.nspname='pg_catalog' and c.relname=any(array['pg_namespace','pg_class','pg_attribute',
        'pg_constraint','pg_trigger','pg_proc','pg_policy','pg_index','pg_description','pg_depend',
        'pg_type','pg_enum','pg_rewrite','pg_extension','pg_default_acl']))
    order by n.nspname,c.relname loop
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into v_rows;
    else
      execute format($q$with hashes as materialized (
        select encode(sha256(convert_to(to_jsonb(r)::text,'UTF8')),'hex') h from %I.%I r)
        select jsonb_build_object('row_count',count(*),'sha256',
          encode(sha256(convert_to(coalesce(string_agg(h,'' order by h collate "C"),''),'UTF8')),'hex')) from hashes$q$,
        t.nspname,t.relname) into v_rows;
    end if;
    v_result:=v_result||jsonb_build_object(t.nspname||'.'||t.relname,v_rows);
  end loop;
  return v_result;
end; $$;
create function pg_temp.same(p_before jsonb) returns void language plpgsql as $$
declare v_after jsonb:=pg_temp.state(); v_diff jsonb;
begin
  if v_after is distinct from p_before then
    select jsonb_agg(jsonb_build_object('object',coalesce(b.key,a.key),
      'before_count',b.value->'row_count','after_count',a.value->'row_count')) into v_diff
    from jsonb_each(p_before) b full join jsonb_each(v_after) a on a.key=b.key
    where a.value is distinct from b.value;
    raise exception 'State changed (names/counts only): %',v_diff;
  end if;
  perform pg_temp.ok(true,'full source/auth/catalog/sequence state unchanged');
end; $$;
select pg_temp.ok(current_user='postgres','private owner-controlled human fixture');
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Actual result A',owner_a from ids
union all select farm_b,owner_b,'Actual result B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Actual type A',owner_a from ids union all select type_b,farm_b,'Actual type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select purpose_a,farm_a,'Actual posture A','postura',owner_a from ids
union all select purpose_b,farm_b,'Actual posture B','postura',owner_b from ids;
do $setup$ declare f record; s record; i record; v_farm uuid; v_actor uuid; v_period jsonb; begin
  select * into f from pg_temp.ids;
  for s in select * from pg_temp.sources order by starts_on,label loop
    v_farm:=case when s.label='foreign' then f.farm_b else f.farm_a end;
    v_actor:=case when s.label='foreign' then f.owner_b else f.owner_a end;
    perform pg_temp.actor(v_actor);
    if s.label<>'overlap' then
      insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
      values(s.group_id,v_farm,case when s.label='foreign' then f.type_b else f.type_a end,'Actual '||s.label,v_actor);
    end if;
    insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
    values(s.mixture_id,v_farm,s.group_id,s.starts_on,s.ends_on,v_actor);
    for i in select * from pg_temp.ingredients where label=s.label order by n desc loop
      insert into public.cat_comida(id,granja_id,nombre,created_by) values(i.category_id,v_farm,'Actual ingredient',v_actor);
      insert into public.comida(id,granja_id,cat_comida_id,cantidad,precio) values(i.food_id,v_farm,i.category_id,123,i.cost);
      insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
      values(i.component_id,v_farm,s.mixture_id,i.food_id,i.kg);
    end loop;
    v_period:=economics_v2.admit_group_posture_financial_period(v_farm,s.group_id,
      case when s.label='foreign' then f.purpose_b else f.purpose_a end,s.mixture_id);
    update pg_temp.sources set period_id=(v_period->>'id')::uuid where label=s.label;
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $setup$;
create temp table collections as select gen_random_uuid() id,x.label,x.tested_date,x.good,x.broken
from (values ('before',current_date-9,64,9),('start',current_date-8,8,1),
  ('last',current_date-4,12,3),('end',current_date-3,4,0),('future',current_date+1,32,5),
  ('zero',current_date-7,0,0),('today',current_date,4,1)) x(label,tested_date,good,broken);
insert into public.recoleccion_huevo(id,granja_id,grupo_id,fecha_recoleccion,buenos,rotos,created_by)
select c.id,f.farm_a,s.group_id,c.tested_date,c.good,c.broken,
  case when c.label='zero' then null else f.viewer_a end
from collections c cross join ids f join sources s on s.label=case when c.label='today' then 'today' else 'closed' end;
create temp table sales as select gen_random_uuid() id,x.label,x.tested_date,x.quantity,x.price
from (values ('before',current_date-9,64,10.000::numeric),('start',current_date-8,2,10.000),
  ('after_close',current_date-3,2,10.000),('future',current_date+1,4,10.000),
  ('zero',current_date-7,0,0.000),('unattributed',current_date,64,10.000),
  ('other_group',current_date-1,64,10.000),('today',current_date,2,10.000)) x(label,tested_date,quantity,price);
insert into public.venta_huevo(id,granja_id,grupo_id,fecha_venta,cantidad,precio,created_by)
select v.id,case when v.label='other_group' then f.farm_b else f.farm_a end,
  case when v.label='unattributed' then null else s.group_id end,v.tested_date,v.quantity,v.price,
  case when v.label='zero' then null else f.viewer_a end
from sales v cross join ids f join sources s on s.label=case
  when v.label='today' then 'today' when v.label='other_group' then 'foreign' else 'closed' end;
create temp table expenses as select s.label,economics_v2.create_group_posture_financial_expense(
  p_granja_id=>f.farm_a::uuid,p_period_id=>s.period_id::uuid,p_occurred_on=>current_date::date,
  p_amount=>8.000::numeric,p_category=>'Actual fixture'::text,p_note=>null::text) id
from ids f cross join sources s where s.label in ('closed','today');
set constraints all immediate;
-- Fixture-only statement observers forbid business DML while a reader is under test.
create function pg_temp.observe_dml() returns trigger language plpgsql as $$
begin
  if current_setting('gpfr.block_dml',true)='on' then
    raise exception using errcode='ZD001',message='Unexpected business DML attempt';
  end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where n.nspname in ('public','economics_v2','group_feed_integrity') and c.relkind in ('r','p') loop
    execute format('create trigger gpfr_no_dml before insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe_dml()',t.nspname,t.relname);
  end loop;
end; $observers$;
create temp table first_read(result jsonb);
do $first$ declare v_before jsonb; begin
  perform set_config('gpfr.block_dml','on',true); v_before:=pg_temp.state();
-- FIRST NEW runtime reference: real valid named two-UUID call; HUMAN uncaught RED42883.
insert into pg_temp.first_read
select economics_v2.read_group_posture_financial_result(p_granja_id=>f.farm_a::uuid,
  p_period_id=>s.period_id::uuid) result from ids f cross join sources s where s.label='closed';
  perform pg_temp.same(v_before); perform set_config('gpfr.block_dml','off',true);
end; $first$;

-- Reached only after a separately authorized producer has made the first call succeed.
create function pg_temp.read_sql(p_farm uuid,p_period uuid) returns text language sql as $$
  select format('select economics_v2.read_group_posture_financial_result(p_granja_id=>%L::uuid,p_period_id=>%L::uuid)',p_farm,p_period);
$$;
create function pg_temp.detail(p_code text,p_field text,p_entity uuid) returns jsonb language sql as $$
  select jsonb_build_object('contract_version','group-economics.forward.v3','code',p_code,'field',p_field,'entity_id',p_entity);
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_detail jsonb default null,
  p_message text default null,p_role text default null) returns jsonb language plpgsql as $$
declare v_before jsonb:=pg_temp.state(); v_result jsonb; v_state text; v_detail text; v_message text;
begin
  perform set_config('gpfr.block_dml','on',true);
  begin
    if p_role is not null then execute format('set local role %I',p_role); end if;
    execute p_sql into v_result;
  exception when others then
    get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail,v_message=message_text;
    if p_state is null then raise exception 'Unexpected reader SQLSTATE % (payload suppressed)',v_state; end if;
  end;
  reset role;
  perform set_config('gpfr.block_dml','off',true);
  perform pg_temp.same(v_before);
  perform pg_temp.ok(v_state is not distinct from p_state,'expected success or typed refusal');
  if p_detail is not null then perform pg_temp.ok(v_detail::jsonb=p_detail,'exact4 error detail'); end if;
  if p_message is not null then perform pg_temp.ok(v_message=p_message,'native or new error message unchanged'); end if;
  return v_result;
end; $$;
-- Independent complete source oracle: no proposed reader or qualified reader invocation.
-- Recursive numeric normalization is fixture-only and charged here, not a runtime helper.
create function pg_temp.canon(p jsonb) returns jsonb language plpgsql as $$
declare v jsonb;
begin
  case jsonb_typeof(p)
    when 'number' then return to_jsonb(trim_scale((p#>>'{}')::numeric));
    when 'object' then select coalesce(jsonb_object_agg(key,pg_temp.canon(value)),'{}') into v from jsonb_each(p);
    when 'array' then select coalesce(jsonb_agg(pg_temp.canon(value) order by n),'[]') into v
      from jsonb_array_elements(p) with ordinality a(value,n);
    else return p;
  end case;
  return v;
end; $$;
create function pg_temp.snapshot(p_id uuid,p_actor uuid) returns jsonb language plpgsql set timezone='UTC' as $$
declare p record; v_feed jsonb; v_feed_context jsonb; v_expense jsonb;
begin
  select * into strict p from economics_v2.group_posture_financial_periods where id=p_id;
  select pg_temp.canon(jsonb_build_object('source_version','group-posture-feed-source.v1','period',to_jsonb(p),
    'group',to_jsonb(g),'purpose',to_jsonb(c),'mixture',to_jsonb(m),'components',
    (select jsonb_agg(jsonb_build_object('component',to_jsonb(mc),'food',to_jsonb(food),'category',to_jsonb(cc)) order by mc.id,food.id)
      from public.mezcla_comida mc join public.comida food on food.id=mc.comida_id
      join public.cat_comida cc on cc.id=food.cat_comida_id where mc.mezcla_id=p.mixture_id))) into v_feed
  from public.grupos g cross join public.cat_proposito_animal c cross join public.mezcla m
  where g.id=p.group_id and c.id=p.purpose_id and m.id=p.mixture_id;
  select jsonb_build_object('context_version','group-posture-feed-source-context.v1','actor_id',p_actor,
    'granja_id',p.granja_id,'period_id',p.id,'mixture_id',p.mixture_id,'mixture_count',1,'component_count',count(*),
    'quantity_kg',sum(coalesce(mc.cantidad,0)),'total_cost',sum(coalesce(c.precio,0)),'source_snapshot',v_feed,
    'source_digest',encode(sha256(convert_to(v_feed::text,'UTF8')),'hex')) into v_feed_context
  from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id where mc.mezcla_id=p.mixture_id;
  select jsonb_build_object('contract_version','group-economics.forward.v3','granja_id',p.granja_id,
    'period_id',p.id,'period',to_jsonb(p),'ledger_scope','observed_only','historical_costs_complete',false,
    'observed_count',count(*),'ledger_total',coalesce(sum(e.amount),0),
    'expenses',coalesce(jsonb_agg(to_jsonb(e) order by e.occurred_on,e.id),'[]')) into v_expense
  from economics_v2.group_posture_financial_expenses e where e.period_id=p.id;
  return pg_temp.canon(jsonb_build_object('source_version','group-posture-financial-result-source.v1',
    'production_policy','direct_group_date','sales_policy','group_date_lower_bound_only',
    'production_starts_on',p.starts_on,'production_end_exclusive',least(coalesce(p.ends_on,current_date+1),current_date+1),
    'sales_starts_on',p.starts_on,'sales_end_exclusive',null,'feed_context',v_feed_context,'expense_context',v_expense,
    'collections',(select coalesce(jsonb_agg(to_jsonb(c) order by c.fecha_recoleccion,c.id),'[]')
      from public.recoleccion_huevo c where c.grupo_id=p.group_id and c.fecha_recoleccion>=p.starts_on
        and c.fecha_recoleccion<least(coalesce(p.ends_on,current_date+1),current_date+1)),
    'sales',(select coalesce(jsonb_agg(to_jsonb(s) order by s.fecha_venta,s.id),'[]')
      from public.venta_huevo s where s.grupo_id=p.group_id and s.fecha_venta>=p.starts_on)));
end; $$;
create temp table expected as select jsonb_build_object('kind','actual','purpose_code','postura',
  'production_basis','good_eggs','calculation_version','group-posture-financial-actual.v1',
  'good_eggs',20,'broken_eggs',4,'production_units',20,'sold_units',8,'revenue',80,
  'feed_cost',12,'direct_cost',8,'acquisition_cost',0,'total_cost',20,'profit',60,'margin',60,
  'margin_percentage',75,'unit_cost',1,'realized_unit_price',4,'break_even',5,'average_sale_price',10) metrics;
create function pg_temp.assert_result(r jsonb,p_id uuid,p_actor uuid,p_metrics jsonb) returns void
language plpgsql set timezone='UTC' as $$
declare p record; v_snapshot jsonb; v_expected jsonb;
begin
  select * into strict p from economics_v2.group_posture_financial_periods where id=p_id;
  v_snapshot:=pg_temp.snapshot(p_id,p_actor);
  v_expected:=jsonb_build_object('contract_version','group-economics.forward.v3',
    'context_version','group-posture-financial-result-context.v1','actor_id',p_actor,'granja_id',p.granja_id,
    'period_id',p.id,'group_id',p.group_id,'purpose_id',p.purpose_id,'mixture_id',p.mixture_id,
    'as_of',current_date,'production_starts_on',p.starts_on,
    'production_end_exclusive',least(coalesce(p.ends_on,current_date+1),current_date+1),'status',p.status,'result',p_metrics,
    'coverage',jsonb_build_object('production_attribution','direct_group_date','membership_witness_required',false,
      'purpose_unproven',true,'window_overlap_possible',true,'sales_upper_bound',null,
      'ledger_scope','observed_only','historical_costs_complete',false,'result_mode','live'),
    'source_snapshot',v_snapshot,'source_digest',encode(sha256(convert_to(v_snapshot::text,'UTF8')),'hex'));
  perform pg_temp.ok(r=v_expected,'exact16 envelope, exact20 literal metrics, exact8 coverage and full provenance');
  perform pg_temp.ok((r->'source_snapshot')::text=v_snapshot::text,'canonical numeric/UTC text and independent full-row digest');
end; $$;
select pg_temp.assert_result(r.result,s.period_id,f.owner_a,e.metrics)
from first_read r cross join ids f cross join expected e cross join sources s where s.label='closed';

do $cases$ declare f record; s record; q record; v_sql text; v_before jsonb; v_original jsonb;
  v_result jsonb; v_base jsonb; v_expected jsonb; v_token timestamptz; v_expense uuid; v_closed jsonb;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='closed';
  select metrics into v_base from pg_temp.expected; v_sql:=pg_temp.read_sql(f.farm_a,s.period_id);
  v_original:=pg_temp.checked(v_sql);
  perform pg_temp.ok(not exists(select 1 from public.animales where grupo_id=s.group_id),
    'positive closed actual production without ANY animal or population witness');
  for q in select * from (values
    ('today','{"good_eggs":4,"broken_eggs":1,"production_units":4,"sold_units":2,"revenue":20,"profit":0,"margin":0,"margin_percentage":0,"unit_cost":5,"realized_unit_price":5,"break_even":4}'::jsonb),
    ('overlap','{"good_eggs":16,"broken_eggs":3,"production_units":16,"sold_units":6,"revenue":60,"direct_cost":0,"total_cost":12,"profit":48,"margin":48,"margin_percentage":80,"unit_cost":0.75,"realized_unit_price":3.75,"break_even":3.2}'::jsonb)) x(label,delta) loop
    perform pg_temp.assert_result(pg_temp.checked(pg_temp.read_sql(f.farm_a,(select period_id from pg_temp.sources where label=q.label))),
      (select period_id from pg_temp.sources where label=q.label),f.owner_a,v_base||q.delta);
  end loop;
  -- Literal boundaries make exclusions observable; future sale included, future collection not.
  perform pg_temp.ok(jsonb_array_length(v_original#>'{source_snapshot,collections}')=3
    and jsonb_array_length(v_original#>'{source_snapshot,sales}')=4,'S/E boundaries, zero rows and no join multiplication');
  for q in select * from (values(f.editor_a),(f.viewer_a)) x(actor) loop
    perform pg_temp.actor(q.actor); perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,q.actor,v_base);
  end loop;
  perform pg_temp.actor(f.owner_a);
  for q in select * from (values
    (null::uuid,s.period_id,'22023','invalid_request','granja_id',null::uuid),
    (f.farm_a,null::uuid,'22023','invalid_request','period_id',null::uuid),
    (f.farm_a,gen_random_uuid(),'42501','forbidden','period_id',null::uuid),
    (f.farm_a,(select period_id from pg_temp.sources where label='foreign'),'42501','forbidden','period_id',null::uuid),
    (f.farm_b,s.period_id,'42501','forbidden','granja_id',null::uuid)) x(farm,period,state,code,field,entity) loop
    perform pg_temp.checked(pg_temp.read_sql(q.farm,q.period),q.state,
      pg_temp.detail(q.code,q.field,case when q.field='period_id' then q.period else q.entity end),'Invalid Group economics read');
  end loop;
  for q in select * from (values(f.owner_b),(null::uuid)) x(actor) loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.checked(v_sql,'42501',pg_temp.detail('forbidden','granja_id',null),'Invalid Group economics read');
  end loop;
  perform pg_temp.checked(pg_temp.read_sql(null,null),'42501',pg_temp.detail('forbidden','granja_id',null),'Invalid Group economics read');
  perform pg_temp.actor(f.owner_a);
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    perform pg_temp.checked(v_sql,'42501',null,null,q.role_name);
  end loop;
  v_before:=pg_temp.state();
  for q in select * from (values
    ('owner','delete from public.miembros_granja where granja_id=$1 and user_id=$2',f.owner_a,false),
    ('viewer','delete from public.miembros_granja where granja_id=$1 and user_id=$2',f.viewer_a,true),
    ('flag','update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=$1',f.owner_a,true)) x(label,mutation,actor,refuses) loop
    begin
      execute q.mutation using f.farm_a,q.actor; perform pg_temp.actor(q.actor);
      if q.refuses then perform pg_temp.checked(v_sql,'42501',pg_temp.detail('forbidden','granja_id',null),'Invalid Group economics read');
      else perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,q.actor,v_base); end if;
      if q.label='viewer' then
        perform pg_temp.actor(f.owner_a);
        perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_base);
      end if; -- Historical source creator need not remain a farm member.
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.same(v_before);
  end loop;
  perform pg_temp.actor(f.owner_a);
  -- Real mutations, each fully rolled back, with literal independent expected economics.
  for q in select * from (values
    ('zero_good','update public.recoleccion_huevo set buenos=0 where grupo_id=$1',
      '{"good_eggs":0,"production_units":0,"unit_cost":null,"realized_unit_price":null,"break_even":null}'::jsonb),
    ('no_sales','delete from public.venta_huevo where grupo_id=$1',
      '{"sold_units":0,"revenue":0,"profit":-20,"margin":-20,"margin_percentage":null,"realized_unit_price":null,"break_even":null,"average_sale_price":0}'::jsonb),
    ('zero_price','update public.venta_huevo set precio=0 where grupo_id=$1',
      '{"revenue":0,"profit":-20,"margin":-20,"margin_percentage":null,"realized_unit_price":null,"break_even":null,"average_sale_price":0}'::jsonb),
    ('more_good','update public.recoleccion_huevo set buenos=32 where grupo_id=$1 and fecha_recoleccion=current_date-4',
      '{"good_eggs":40,"production_units":40,"unit_cost":0.5,"realized_unit_price":2,"break_even":10}'::jsonb),
    ('sale_price','update public.venta_huevo set precio=30.000 where grupo_id=$1 and fecha_venta=current_date+1',
      '{"revenue":160,"profit":140,"margin":140,"margin_percentage":87.5,"realized_unit_price":8,"break_even":2.5,"average_sale_price":20}'::jsonb)) x(label,mutation,delta) loop
    begin
      execute q.mutation using s.group_id; v_result:=pg_temp.checked(v_sql);
      perform pg_temp.assert_result(v_result,s.period_id,f.owner_a,v_base||q.delta);
      perform pg_temp.ok(v_result->>'source_digest'<>v_original->>'source_digest','live actual source mutation changes provenance');
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.same(v_before);
  end loop;
  begin
    update public.recoleccion_huevo set buenos=0,rotos=0 where grupo_id=s.group_id;
    delete from public.venta_huevo where grupo_id=s.group_id;
    v_expected:=v_base||'{"good_eggs":0,"broken_eggs":0,"production_units":0,"sold_units":0,"revenue":0,"profit":-20,"margin":-20,"margin_percentage":null,"unit_cost":null,"realized_unit_price":null,"break_even":null,"average_sale_price":0}'::jsonb;
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_expected);
    delete from public.recoleccion_huevo where grupo_id=s.group_id;
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_expected);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
  begin
    update public.comida set precio=16.000,cantidad=999 where id=(select food_id from pg_temp.ingredients where label='closed' and n=1);
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_base||
      '{"feed_cost":20,"total_cost":28,"profit":52,"margin":52,"margin_percentage":65,"unit_cost":1.4,"break_even":7}'::jsonb);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
  select id into v_expense from pg_temp.expenses where label='closed';
  begin
    select updated_at into v_token from economics_v2.group_posture_financial_expenses where id=v_expense;
    perform economics_v2.update_group_posture_financial_expense(f.farm_a,v_expense,s.period_id,v_token,current_date,16,'Updated actual',null);
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_base||
      '{"direct_cost":16,"total_cost":28,"profit":52,"margin":52,"margin_percentage":65,"unit_cost":1.4,"break_even":7}'::jsonb);
    select updated_at into v_token from economics_v2.group_posture_financial_expenses where id=v_expense;
    perform economics_v2.delete_group_posture_financial_expense(f.farm_a,v_expense,s.period_id,v_token);
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_base||
      '{"direct_cost":0,"total_cost":12,"profit":68,"margin":68,"margin_percentage":85,"unit_cost":0.6,"break_even":3}'::jsonb);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
  begin
    select to_jsonb(p) into v_closed from economics_v2.group_posture_financial_periods p where id=s.period_id;
    update public.mezcla set fecha_termino=null where id=s.mixture_id;
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_base);
    perform pg_temp.ok((select to_jsonb(p)=v_closed from economics_v2.group_posture_financial_periods p where id=s.period_id),
      'first financial closure retained despite legitimate source reopening');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
  begin
    insert into public.animales(granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,costo_adquisicion,activo,created_by)
    select f.farm_a,f.type_a,s.group_id,f.purpose_a,current_date,900,true,f.owner_a from generate_series(1,2);
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,v_base);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
  begin
    update public.grupos set nombre='Renamed actual Group' where id=s.group_id;
    update public.cat_proposito_animal set nombre='Renamed actual purpose' where id=f.purpose_a;
    v_result:=pg_temp.checked(v_sql);
    perform pg_temp.assert_result(v_result,s.period_id,f.owner_a,v_base);
    perform pg_temp.ok(v_result->>'source_digest'<>v_original->>'source_digest','full mutable metadata in provenance');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.ok(pg_temp.checked(v_sql)=v_original,'caller timezone independent UTC envelope/digest');
  perform set_config('TimeZone','UTC',true);
end; $cases$;

do $invalid_sources$ declare f record; s record; q record; v_before jsonb; v_sql text; begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='closed';
  v_before:=pg_temp.state(); v_sql:=pg_temp.read_sql(f.farm_a,s.period_id);
  -- Actual schema permits these dirty rows; guards and constraints stay enabled.
  for q in select * from (values
    ('public.recoleccion_huevo','start','granja_id',quote_literal(f.farm_b),'42501','collection_id'),
    ('public.venta_huevo','future','granja_id',quote_literal(f.farm_b),'42501','sale_id'),
    ('public.recoleccion_huevo','start','buenos','-1','23514','collection_id'),
    ('public.recoleccion_huevo','start','rotos','-1','23514','collection_id'),
    ('public.venta_huevo','future','cantidad','-1','23514','sale_id'),
    ('public.venta_huevo','future','precio','-1','23514','sale_id'),
    ('public.venta_huevo','future','precio','''NaN''::numeric','23514','sale_id'),
    ('public.venta_huevo','future','precio','''Infinity''::numeric','23514','sale_id'),
    ('public.venta_huevo','future','precio','''-Infinity''::numeric','23514','sale_id'),
    ('public.venta_huevo','future','fecha_venta','''infinity''::date','23514','sale_id'),
    ('public.recoleccion_huevo','start','created_at','''infinity''::timestamptz','23514','collection_id'),
    ('public.recoleccion_huevo','start','created_at','current_timestamp+interval ''1 day''','23514','collection_id'),
    ('public.venta_huevo','future','created_at','current_timestamp+interval ''1 day''','23514','sale_id'),
    ('public.venta_huevo','future','created_at','''infinity''::timestamptz','23514','sale_id')) x(tbl,label,col,expression,state,field) loop
    begin
      declare v_id uuid; begin
        if q.field='collection_id' then select id into v_id from pg_temp.collections where label=q.label;
        else select id into v_id from pg_temp.sales where label=q.label; end if;
        execute format('update %s set %I=%s where id=$1',q.tbl,q.col,q.expression) using v_id;
        perform pg_temp.checked(v_sql,q.state,pg_temp.detail(case when q.state='42501' then 'forbidden' else 'invariant_violation' end,q.field,v_id),
          'Invalid Group posture financial result');
      end;
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.same(v_before);
  end loop;
  begin
    update public.grupos set tipo_animal_id=f.type_b where id=s.group_id;
    perform pg_temp.checked(v_sql,'42501',pg_temp.detail('forbidden','group_id',s.group_id),'Invalid Group economics read');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
  -- Wrong-purpose period fabrication would require bypassing qualified guards: NOT done.
  begin
    begin
      update public.cat_proposito_animal set codigo_calculo='carne' where id=f.purpose_a;
      raise exception using errcode='ZX002',message='Bound purpose guard failed';
    exception when check_violation then null; end;
    perform pg_temp.assert_result(pg_temp.checked(v_sql),s.period_id,f.owner_a,(select metrics from pg_temp.expected));
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same(v_before);
end; $invalid_sources$;

do $private_contract$ declare p record; q record; begin
  select * into strict p from pg_proc where oid='economics_v2.read_group_posture_financial_result(uuid,uuid)'::regprocedure;
  perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile='s'
    and p.prorettype='jsonb'::regtype and p.pronargs=2 and p.pronargdefaults=0 and not p.proretset
    and p.proargmodes is null and p.proargtypes[0]='uuid'::regtype and p.proargtypes[1]='uuid'::regtype
    and p.proargnames=array['p_granja_id','p_period_id']::text[]
    and p.prolang=(select oid from pg_language where lanname='plpgsql')
    and p.proconfig @> array['search_path=""','TimeZone=UTC'] and cardinality(p.proconfig)=2
    and not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a
      where a.grantee=0 and a.privilege_type='EXECUTE'),'exact private required signature/STABLE/invoker/owner/path/UTC/PUBLIC ACL');
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    perform pg_temp.ok(not has_function_privilege(q.role_name,p.oid,'EXECUTE'),'no client/service EXECUTE');
  end loop;
  perform pg_temp.ok((select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace
    and proname='read_group_posture_financial_result'),'no overloads');
  -- Structural actual-schema evidence, never quoted deparser text or guard bypasses.
  for q in select unnest(array['public.recoleccion_huevo','public.venta_huevo']) tbl loop
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=q.tbl::regclass
      and c.contype='f' and c.convalidated and c.confrelid='public.perfiles'::regclass
      and c.conkey=array[(select attnum from pg_attribute where attrelid=q.tbl::regclass and attname='created_by')]::smallint[]
      and c.confkey=array[(select attnum from pg_attribute where attrelid='public.perfiles'::regclass and attname='id')]::smallint[]),
      'actual creator FK is profile identity, not current membership');
  end loop;
  perform pg_temp.ok((select count(*)=2 from pg_attribute where attrelid='public.recoleccion_huevo'::regclass
    and attname in ('buenos','rotos') and attnotnull and not attisdropped),
    'NULL-count mutation is impossible in current schema; no NOT NULL bypass');
  set constraints all immediate;
end; $private_contract$;
select jsonb_build_object('result','fixture_reached_end','marker',f.marker,'ids',to_jsonb(f),
  'period_sources',(select jsonb_agg(to_jsonb(s) order by label) from sources s),
  'ingredients',(select jsonb_agg(to_jsonb(i) order by label,n) from ingredients i),
  'collection_ids',(select jsonb_agg(id order by label) from collections),
  'sale_ids',(select jsonb_agg(id order by label) from sales),'expenses',(select jsonb_agg(to_jsonb(e) order by label) from expenses e),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_posture_financial_actual_result_only',
  'production_policy','A_direct_group_date','sales_policy','C_lower_bound_only','sales_upper_bound',null,
  'historical_costs_complete',false,'purpose_unproven',true,'multiplecount_possible',true,'window_overlap_possible',true,
  'settlement_snapshot_proven',false,'http_tested',false,'production_gateway_integrated',false,
  'nullable_collection_counts_tested',false,'wrong_purpose_corrupt_period_injected',false,
  'concurrency_proven',false,'independent_review','pending','full_group_replacement_proven',false,
  'cleanup','ROLLBACK; marker/IDs support read-only absence checks, never cleanup DELETEs') evidence from ids f;
rollback;
