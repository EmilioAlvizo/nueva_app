\set ON_ERROR_STOP on
\pset pager off
\echo GROUP_MEAT_OPERATIONAL_CARD_R5_20261204_BEGIN
-- HUMAN ONLY. Upload this exact file to Google Cloud Shell and use an EXISTING
-- interactive psql connection to the isolated Sandbox, never production.
-- In psql: \set ON_ERROR_STOP on
--          \pset pager off
--          \i group_economics_operational_meat_card_test.sql
-- On ANY RED, issue ROLLBACK; in THAT SAME connection before doing anything else.
-- Do not infer cleanup from an evidence footer, a disconnected shell, or a prompt.
-- Require the final ROLLBACK command tag and the post-rollback marker on success.
-- No password, installation, migration, business proxy or runtime implementation.
-- Human R1 already reached genuine missing-admission 42883 after valid setup.
-- This revision requests HUMAN GLOBAL_PURPOSE_RED before any backend installation.
-- R3 assertions are authored, NOT execution evidence; R1 does not prove R3 GREEN.
-- The first valid admission has actual costs 200/300/400, NOT 300/300/300.
-- All NEW physical admissions/sales below invoke real authenticated public APIs.
-- Historical fixture DML is explicitly separated from operational API evidence.
-- Sequence positions may advance on failed writes and are NOT rolled back.
-- No concurrency/HTTP/Flutter/visual parity/all-purpose/Cycles-removal proof here.
--
-- GLOBAL PURPOSE whole-artifact forecast: supplied retained base 39,043 +
-- future complete migration <=4,600 + this fixture growth <=600 + Flutter test
-- growth <=120 + same-artifact contingency 700 =45,063 below the 45,100 cap.
-- Future amounts are planning ceilings, not implemented measurements or GREEN.
-- Count complete physical artifacts/bodies, not a diff, before implementation.
--
-- FROZEN NEW PUBLIC contracts (all required arguments, no overload/default):
-- registrar_alta_grupo_carne_v1(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)
--   p_granja_id,p_operation_id,p_grupo_id,p_tipo_animal_id,p_tipo_adquisicion_id,
--   p_fecha_adquisicion,p_animales,p_costo_total,p_proveedor,p_notas -> jsonb.
-- p_animales is a nonempty ordered array of objects: animal_id UUID (the actual
-- new physical ID), proposito_id UUID (explicit, active local/global MEAT), optional
-- costo_adquisicion NUMERIC, brazalete positive smallint, notas text. No inference
-- from species, Group label, or a Group-wide default purpose. All animals in one
-- admission have the same explicit purpose; different MEAT purposes use separate
-- admissions/periods, even in the same physical Group/species.
-- Complete individual costs preserve each source value. An optional total must
-- equal their exact sum. Approved total-only policy for whole-cent lot totals:
-- C=total*100 integer cents; q=animal count; base=floor(C/q); R=C-base*q.
-- Assign base cents to each animal and +1 cent to the LAST R animals in ORIGINAL
-- request/alta array order, never UUID sort. Sum stays exact, spread <=0.01.
-- Thus 100/3 -> 33.33,33.33,33.34; 900/3 -> 300,300,300. Individual explicit
-- NUMERIC costs are NEVER equalized or rounded, including fractional-cent values.
-- Fractional-cent LOT totals are outside this confirmed/tested policy: validation
-- behavior needs confirmation before implementing that edge; do not silently round.
-- Mixed partial costs + total is ambiguous and rejected. Unknown is NOT zero.
-- Explicit zero is valid. Costs are unconstrained NUMERIC in the qualified base.
-- Receipt required subset: contract_version=group-economics.forward.v3,
-- receipt_version=group-meat-admission.v1,operation_id,alta_id,period_id,
-- animal_ids (request order),effective_on (SERVER UTC date),acquisition_cost,
-- replayed. Source acquisition date/notes/supplier/bracelets remain caller data.
-- Child entry operations retain their existing singular lineage/hash contracts;
-- the parent operation has its own durable completed receipt, not a fake entry.
--
-- activar_base_grupo_carne_v1(uuid,uuid,uuid,jsonb) -> jsonb:
-- p_granja_id,p_operation_id,p_grupo_id,p_costos, an ordered complete explicit
-- list of {animal_id,costo_adquisicion} for the selected active MEAT purpose.
-- All currently active animals of that purpose must be included; no past/inactive
-- member is imported. Known source costs must MATCH, never be overwritten.
-- Unknown source costs may be filled ONLY by this explicit authorized input in
-- the same atomic activation. No historical feed/extras/sales/Cycle import.
-- Receipt required subset: receipt_version=group-meat-baseline.v1,operation_id,
-- period_id,animal_ids,acquisition_cost,effective_on,effective_at,replayed plus
-- contract_version as above. effective_at is an immutable server-clock UTC instant
-- between call boundaries, also retained durably, never a client/backdated date.
-- Explicit historical source exclusion/activation boundary must be stored by the
-- implementation; its private table layout is NOT frozen by this fixture.
--
-- registrar_venta_grupo_carne_v1(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)
--   p_granja_id,p_operation_id,p_period_id,p_animal_ids,p_sold_on,p_saleable_kg,
--   p_total_amount,p_razon_baja_id,p_notes -> jsonb. No client closing boolean.
-- Locks determine all four branches. Preserve existing batch/nonclosing and
-- final-individual receipt versions/hashes; new single-nonfinal uses
-- group-meat-sale-individual.v1, final-batch group-meat-sale-batch-closing.v1.
-- Common required keys are the existing qualified sale receipt fields; singular
-- animal_id/disposition for one animal, animal_ids/dispositions for batches.
-- One real sale + one real baja per call, N dispositions, finalization/snapshot
-- exactly once at final exit. Positive actual kg, never a synthetic 1kg.
-- Old record_animal_sale_impl/6 stays unchanged: captured calls fail atomically,
-- unbound legacy calls still work. Do not route native calls through that writer.
-- inspect_group_sale_closing_receipt/6 p_batch=true remains HISTORICAL NONFINAL
-- batch, never repurposed as final batch. Preserve retained/8 and old hashes.
--
-- obtener_contexto_mezcla_grupo_v1(uuid,uuid) -> jsonb:
--   p_granja_id,p_mezcla_id. Read-only, current owner/editor/viewer+feature checks.
-- Required exact envelope: contract_version=group-feed-edit-context.v1,
-- granja_id,source_kind=farmGroup,group_id,can_edit,mixture,assignment,components.
-- mixture is the entire actual public.mezcla row; assignment is exact3:
-- {period_id,status,updated_at}; updated_at is the ALLOCATION token, not header.
-- components is an array of exact2 {component:actual mezcla_comida row,
-- food:actual comida row}, ordered by component.id. No operation IDs, payload
-- hashes, source digests, private ledger rows or invented client version tokens.
-- Existing food APIs remain CREATE/7, UPDATE/9, DELETE/5. Cold restart reads this
-- canonical context before mutation; historical receipts never replace that read.
--
-- FROZEN NEW private authorized DEFINER entry points in economics_v2:
-- record_group_meat_admission_impl(same10),activate_group_meat_baseline_impl(same4),
-- record_group_meat_sale_impl(same9),get_group_feed_context_impl(same2), plus
-- guard_group_meat_operational_consistency() returns trigger.
-- Public wrappers are INVOKER, postgres owner, search_path=''; four impls also
-- postgres owner/search_path='', with authenticated EXECUTE needed by INVOKER
-- delegation. This is NOT a grant to private cores/tables/helpers. PUBLIC, anon,
-- service_role cannot execute either layer; direct impl calls reauthorize too.
-- The trigger function has no client EXECUTE. No broad DEFINER conversion.
-- Proposed source constraint trigger names (DEFERRABLE, row AFTER, enabled):
-- group_meat_operational_animals_consistency on public.animales;
-- group_meat_operational_altas_consistency on public.altas_animales;
-- group_meat_operational_sales_consistency on public.venta_animal;
-- group_meat_operational_bajas_consistency on public.bajas_animales;
-- group_meat_operational_groups_consistency on public.grupos;
-- group_meat_operational_purposes_consistency on public.cat_proposito_animal;
-- group_meat_operational_types_consistency on public.tipo_animal.
-- Protect captured scope only, against completed trusted facts. No GUC, role,
-- trigger-depth, call-stack or impersonation flag is an authorization capability.
-- Gateways defer THESE named constraints around physical+fact writes and force
-- them IMMEDIATE before returning, even if the caller set ALL IMMEDIATE.
-- Temporary observer GUCs below only select adversarial TEST behavior.

begin isolation level read committed;
set local timezone='Pacific/Kiritimati';
set local statement_timeout='120s';
create temp table ids as select
  gen_random_uuid() owner_a,gen_random_uuid() owner_b,gen_random_uuid() editor,
  gen_random_uuid() viewer,gen_random_uuid() outsider,gen_random_uuid() farm_a,
  gen_random_uuid() farm_b,gen_random_uuid() type_a,gen_random_uuid() type_b,
  gen_random_uuid() meat,gen_random_uuid() meat_second,gen_random_uuid() other_purpose,
  gen_random_uuid() global_meat,gen_random_uuid() inactive_global_meat,
  gen_random_uuid() global_other,gen_random_uuid() global_postura,gen_random_uuid() missing_purpose,
  gen_random_uuid() foreign_purpose,gen_random_uuid() acquisition,
  gen_random_uuid() foreign_acquisition,gen_random_uuid() reason,
  gen_random_uuid() global_acquisition,gen_random_uuid() inactive_global_acquisition,
  gen_random_uuid() inactive_acquisition,gen_random_uuid() missing_acquisition,
  gen_random_uuid() foreign_reason,gen_random_uuid() category,
  gen_random_uuid() foreign_category,gen_random_uuid() first_op,
  (clock_timestamp() at time zone 'UTC')::date utc_day;
create temp table scopes as select n,gen_random_uuid() group_id,null::uuid period_id
  from generate_series(1,16) n;
-- 1 heterogeneous/card/final-single; 2 total/final-batch; 3 single-nonfinal then
-- batch-nonfinal then final-batch; 4 baseline; 5 zero; 6 refusal/late-admit faults;
-- 7 foreign; 8 unbound legacy; 9 missing-cost baseline; 10 late-close fault;
-- 11 second purpose same physical Group control; 12 unknown-empty; 13 decimal;
-- 14 baseline known-cost mismatch; 15 total-only 100/3; 16 total-only 100/6.
create temp table animals as select s.n,ordinal,gen_random_uuid() animal_id,
  case when s.n=1 then ordinal*100+100 when s.n=5 then 0::numeric
       when s.n=13 then 0.123456789012345678901::numeric
       when s.n=15 then case when ordinal=3 then 33.34 else 33.33 end
       when s.n=16 then case when ordinal>=3 then 16.67 else 16.66 end
       else 100::numeric end cost
  from scopes s cross join generate_series(1,case when s.n in(3,16) then 6
    when s.n in(1,2,15) then 3 when s.n in(4,9,10,14) then 2 else 1 end) ordinal;
create temp table assertions(label text not null);
create temp table results(label text primary key,result jsonb not null,statement text);
create temp table evidence(key text primary key,value jsonb not null);
create temp table historical(kind text,id uuid primary key);
create temp table clocks(label text primary key,instant timestamptz not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void
language plpgsql security invoker set search_path='' as $$
begin
  if p_ok is distinct from true then raise exception 'Operational meat: %',p_label; end if;
  insert into pg_temp.assertions values(p_label);
end;
$$;
create function pg_temp.actor(p_actor uuid) returns void
language plpgsql security invoker set search_path='' as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,
    'role','authenticated','user_metadata',jsonb_build_object('fixture_marker','retain-me'))::text,true);
end;
$$;
create function pg_temp.payload(p_n integer,p_costs boolean default true,p_purpose uuid default null) returns jsonb
language sql security invoker set search_path='' as $$
  select jsonb_agg(jsonb_build_object('animal_id',a.animal_id,'proposito_id',coalesce(p_purpose,i.meat),
    'brazalete',p_n*100+a.ordinal,'notas','Animal caller note '||a.ordinal)
    ||case when p_costs then jsonb_build_object('costo_adquisicion',a.cost) else '{}'::jsonb end
    order by a.ordinal) from pg_temp.animals a cross join pg_temp.ids i where a.n=p_n;
$$;
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated','{"fixture":"GROUP_MEAT_OPERATIONAL_CARD_R5_20261204"}'::jsonb
from ids cross join lateral unnest(array[owner_a,owner_b,editor,viewer,outsider]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Operational meat A '||farm_a,owner_a from ids
union all select farm_b,owner_b,'Operational meat B '||farm_b,owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor,'editor'::public.rol_miembro from ids
union all select farm_a,viewer,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Operational meat type',owner_a from ids
union all select type_b,farm_b,'Foreign operational type',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select meat,farm_a,'Explicit MEAT','carne',owner_a from ids
union all select meat_second,farm_a,'Second explicit MEAT','carne',owner_a from ids
union all select other_purpose,farm_a,'Explicit OTHER','ornamental',owner_a from ids
union all select foreign_purpose,farm_b,'Foreign MEAT','carne',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by,activo)
select global_meat,null::uuid,'Synthetic global MEAT '||global_meat,'carne',owner_a,true from ids
union all select inactive_global_meat,null::uuid,'Synthetic inactive '||inactive_global_meat,'carne',owner_a,false from ids
union all select global_other,null::uuid,'Synthetic global OTHER '||global_other,'ornamental',owner_a,true from ids
union all select global_postura,null::uuid,'Synthetic global LAYER '||global_postura,'postura',owner_a,true from ids;
insert into public.cat_tipo_adquisicion(id,granja_id,nombre,created_by,activo)
select acquisition,farm_a,'Operational purchase',owner_a,true from ids
union all select foreign_acquisition,farm_b,'Foreign purchase',owner_b,true from ids
union all select global_acquisition,null,'Global purchase '||global_acquisition,owner_a,true from ids
union all select inactive_global_acquisition,null,'Inactive global '||inactive_global_acquisition,owner_a,false from ids
union all select inactive_acquisition,farm_a,'Inactive local purchase',owner_a,false from ids;
insert into public.cat_razon_baja(id,granja_id,nombre,genera_ingreso,created_by)
select reason,farm_a,'Operational sale',true,owner_a from ids
union all select foreign_reason,farm_b,'Foreign sale',true,owner_b from ids;
insert into public.cat_comida(id,granja_id,nombre,created_by)
select category,farm_a,'Operational ingredient',owner_a from ids
union all select foreign_category,farm_b,'Foreign ingredient',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select s.group_id,case when s.n=7 then i.farm_b else i.farm_a end,
  case when s.n=7 then i.type_b else i.type_a end,'Operational Group '||s.n,
  case when s.n=7 then i.owner_b else i.owner_a end from scopes s cross join ids i;
select pg_temp.ok((select count(*)=5 from public.perfiles p join ids i
  on p.id=any(array[i.owner_a,i.owner_b,i.editor,i.viewer,i.outsider])),'real auth profile provisioning');
select pg_temp.ok((select count(*)=2 from public.miembros_granja m join ids i
  on (m.granja_id=i.farm_a and m.user_id=i.owner_a and m.rol='owner')
  or (m.granja_id=i.farm_b and m.user_id=i.owner_b and m.rol='owner')),'real owner memberships');
select pg_temp.ok(not exists(select 1 from economics_v2.group_occupancy_periods p
  join scopes s on s.group_id=p.group_id),'empty Groups invent neither period nor acquisition');
do $temp_access$
begin
  execute format('grant usage on schema %I to authenticated,anon,service_role',pg_my_temp_schema()::regnamespace::text);
end;
$temp_access$;
grant select on ids,scopes,animals,results,historical,clocks,evidence to authenticated;
grant insert on assertions,results,clocks,evidence,historical to authenticated;
grant update on scopes to authenticated;
select pg_temp.actor(owner_a) from ids;
insert into clocks values('first_before',clock_timestamp());
set local role authenticated;
-- FIRST_RED_ADMISSION: R1 human-confirmed 42883; same valid first call retained.
-- Missing before implementation: registrar_alta_grupo_carne_v1
-- (uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text) does not exist.
insert into results(label,result) select 'first_admission',public.registrar_alta_grupo_carne_v1(
  i.farm_a,i.first_op,s.group_id,i.type_a,i.acquisition,i.utc_day-30,
  pg_temp.payload(1),null::numeric,'Caller supplier','Caller admission note')
from ids i join scopes s on s.n=1;
reset role;
insert into clocks values('first_after',clock_timestamp());
update scopes set period_id=(select (result->>'period_id')::uuid from results where label='first_admission') where n=1;
-- All later accepted calls must also work when the caller never requests deferral.
set constraints all immediate;

-- All catalog/implementation assertions intentionally follow the first real RPC.
create function pg_temp.admit_sql(p_n integer,p_op uuid,p_patch jsonb default '{}') returns text
language sql security invoker set search_path='' as $$
  select format('select public.registrar_alta_grupo_carne_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::date,%L::jsonb,%L::numeric,%L::text,%L::text)',
    b->>'farm',p_op,b->>'group',b->>'type',b->>'acquisition',b->>'day',
    b->'animals',b->>'total',b->>'supplier',b->>'notes')
  from (select jsonb_build_object('farm',i.farm_a,'group',s.group_id,'type',i.type_a,
    'acquisition',i.acquisition,'day',i.utc_day-30,'animals',pg_temp.payload(p_n),
    'total',null,'supplier','Caller supplier','notes','Caller admission note')||p_patch b
    from pg_temp.scopes s cross join pg_temp.ids i where s.n=p_n) q;
$$;
create function pg_temp.sale_sql(p_n integer,p_ids uuid[],p_op uuid,p_amount numeric,
  p_kg numeric,p_patch jsonb default '{}') returns text
language sql security invoker set search_path='' as $$
  select format('select public.registrar_venta_grupo_carne_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid[],%L::date,%L::numeric,%L::numeric,%L::uuid,%L::text)',
    b->>'farm',p_op,b->>'period',p_ids::text,b->>'day',b->>'kg',b->>'amount',b->>'reason',b->>'notes')
  from (select jsonb_build_object('farm',i.farm_a,'period',s.period_id,'day',i.utc_day,
    'kg',p_kg,'amount',p_amount,'reason',i.reason,'notes','Caller sale note')||p_patch b
    from pg_temp.scopes s cross join pg_temp.ids i where s.n=p_n) q;
$$;
create function pg_temp.baseline_sql(p_n integer,p_op uuid,p_costs jsonb default null) returns text
language sql security invoker set search_path='' as $$
  select format('select public.activar_base_grupo_carne_v1(%L::uuid,%L::uuid,%L::uuid,%L::jsonb)',
    i.farm_a,p_op,s.group_id,coalesce(p_costs,(select jsonb_agg(jsonb_build_object(
      'animal_id',a.animal_id,'costo_adquisicion',a.cost) order by a.ordinal) from pg_temp.animals a where a.n=p_n)))
  from pg_temp.ids i cross join pg_temp.scopes s where s.n=p_n;
$$;
-- Read-only privileged observations, never an RPC proxy. Farm-filtered rather
-- than a database-wide business dump. Known fixture tables only, no new layout
-- dependency for the first RED. Sequences deliberately excluded from rollback.
create function pg_temp.state() returns jsonb
language plpgsql security definer set search_path='' as $$
declare t record; rows jsonb; output jsonb:='{}'; farms uuid[];
begin
  select array[farm_a,farm_b] into farms from pg_temp.ids;
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in('r','p') and n.nspname in('public','economics_v2','group_feed_integrity')
      and exists(select 1 from pg_attribute a where a.attrelid=c.oid and a.attname='granja_id' and not a.attisdropped)
    order by n.nspname,c.relname loop
    execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]''::jsonb)
      from %I.%I r where r.granja_id=any($1)',t.nspname,t.relname) into rows using farms;
    output:=output||jsonb_build_object(t.nspname||'.'||t.relname,rows);
  end loop;
  select coalesce(jsonb_agg(to_jsonb(r) order by r.cycle_id,r.animal_id),'[]') into rows
    from economics_v2.cycle_animals r join economics_v2.cycles c on c.id=r.cycle_id where c.granja_id=any(farms);
  output:=output||jsonb_build_object('cycle_animals',rows);
  select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') into rows from public.mezcla_comida r
    where r.mezcla_id in(select id from public.mezcla where granja_id=any(farms))
      or r.comida_id in(select id from public.comida where granja_id=any(farms));
  output:=output||jsonb_build_object('components',rows);
  select coalesce(jsonb_agg(to_jsonb(r) order by r.scope,r.entity_id),'[]') into rows
    from group_feed_integrity.fences r where
      (r.scope='group' and r.entity_id in(select id from public.grupos where granja_id=any(farms)))
      or (r.scope='purpose' and r.entity_id in(select id from public.cat_proposito_animal where granja_id=any(farms)
        or id in(select global_meat from pg_temp.ids union all select global_other from pg_temp.ids
          union all select global_postura from pg_temp.ids union all select inactive_global_meat from pg_temp.ids)));
  output:=output||jsonb_build_object('fences',rows);
  select jsonb_agg(to_jsonb(p) order by p.id) into rows from public.cat_proposito_animal p
    where p.id in(select global_meat from pg_temp.ids union all select inactive_global_meat from pg_temp.ids
      union all select global_other from pg_temp.ids union all select global_postura from pg_temp.ids);
  return output||jsonb_build_object('synthetic_global_catalogs',rows);
end;
$$;
create temp sequence observed_attempts;
grant usage,select on sequence observed_attempts to authenticated,anon,service_role;
create function pg_temp.observe() returns trigger
language plpgsql security invoker set search_path='' as $$
begin
  if current_setting('meat_fixture.observe',true)='on' then
    perform nextval('pg_temp.observed_attempts');
    raise exception using errcode='ZX910',message='Read/replay attempted business DML';
  end if;
  return null;
end;
$$;
do $observers$
declare t record;
begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in('r','p') and n.nspname in('public','economics_v2','group_feed_integrity') loop
    execute format('create trigger operational_meat_observer before insert or update or delete or truncate on %I.%I
      for each statement execute function pg_temp.observe()',t.nspname,t.relname);
  end loop;
end;
$observers$;
-- p_quiet protects positive reads/replays; rejected writes may perform legitimate
-- intermediate DML, but their complete transactional state must be unchanged.
-- Never swallow missing-object/permission errors as a generic successful refusal.
create function pg_temp.checked(p_sql text,p_state text default null,p_quiet boolean default false,
  p_code text default null) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare before_state jsonb; before_attempt bigint; before_called boolean;
  r jsonb; actual_state text; detail text; after_attempt bigint; after_called boolean;
begin
  before_state:=pg_temp.state();
  select last_value,is_called into before_attempt,before_called from pg_temp.observed_attempts;
  perform set_config('meat_fixture.observe',case when p_quiet then 'on' else 'off' end,true);
  begin execute p_sql into r;
  exception when others then
    if p_state is null then raise; end if;
    get stacked diagnostics actual_state=returned_sqlstate,detail=pg_exception_detail;
  end;
  perform set_config('meat_fixture.observe','off',true);
  perform pg_temp.ok(actual_state is not distinct from p_state,
    'exact SQLSTATE expected='||coalesce(p_state,'successful call')||', actual='||coalesce(actual_state,'successful call')
    ||', expected refusal code='||coalesce(p_code,'not specified')
    ||', exception detail present='||(nullif(detail,'') is not null)::text);
  if p_state is not null or p_quiet then
    perform pg_temp.ok(pg_temp.state()=before_state,'all fixture farm physical/fact/receipt/Cycle rows unchanged');
  end if;
  if p_quiet then
    select last_value,is_called into after_attempt,after_called from pg_temp.observed_attempts;
    perform pg_temp.ok(row(before_attempt,before_called)=row(after_attempt,after_called),'no attempted DML, even caught or zero-row');
  end if;
  if p_code is not null then
    perform pg_temp.ok(detail::jsonb->>'code'=p_code,'typed refusal code '||p_code);
  end if;
  return r;
end;
$$;
create function pg_temp.invoke(p_label text,p_sql text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare r jsonb;
begin
  perform pg_temp.ok(current_user='authenticated','operational call under authenticated role');
  execute p_sql into r;
  insert into pg_temp.results values(p_label,r,p_sql);
  return r;
end;
$$;
create function pg_temp.replay(p_label text) returns void
language plpgsql security invoker set search_path='' as $$
declare original record; r jsonb;
begin
  select * into strict original from pg_temp.results where label=p_label;
  r:=pg_temp.checked(original.statement,null,true);
  perform pg_temp.ok(r=original.result||jsonb_build_object('replayed',true),'durable historical replay '||p_label);
end;
$$;
update results set statement=pg_temp.admit_sql(1,(select first_op from ids)) where label='first_admission';
create function pg_temp.card(p_n integer) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare r jsonb; item jsonb; period uuid;
begin
  select period_id into period from pg_temp.scopes where n=p_n;
  r:=pg_temp.checked(format('select public.list_group_economics(%L::uuid,50,null::date,null::uuid,null::bigint)',
    (select farm_a from pg_temp.ids)),null,true);
  select value into strict item from jsonb_array_elements(r->'items') where value->>'period_id'=period::text;
  perform pg_temp.ok(item->>'group_id'=(select group_id::text from pg_temp.scopes where n=p_n)
    and item->>'purpose_code'='carne' and item->>'stable_key'='group-period:'||period,'actual qualified MEAT card identity');
  return item;
end;
$$;
create function pg_temp.metrics(p_n integer,p_count integer,p_active integer,p_acquisition numeric,
  p_feed numeric,p_extra numeric,p_revenue numeric) returns void
language plpgsql security invoker set search_path='' as $$
declare m jsonb; total numeric:=p_acquisition+p_feed+p_extra;
begin
  m:=pg_temp.card(p_n)->'metrics';
  perform pg_temp.ok((m->>'animal_count')::integer=p_count and (m->>'active_animal_count')::integer=p_active,'actual admitted/active denominator');
  perform pg_temp.ok((m->>'acquisition_cost')::numeric=p_acquisition,'actual acquisition line item');
  perform pg_temp.ok((m->>'feed_cost')::numeric=p_feed,'actual food line item');
  perform pg_temp.ok((m->>'direct_expense_total')::numeric=p_extra,'actual extra line item');
  perform pg_temp.ok((m->>'animal_sale_revenue')::numeric=p_revenue,'actual sale income, not projected price');
  perform pg_temp.ok((m->>'total_cost')::numeric=total and (m->>'profit')::numeric=p_revenue-total,'expense and profit exact NUMERIC');
  perform pg_temp.ok((m->>'balance_per_animal')::numeric=(p_revenue-total)/p_count,'balance is (actual revenue-total)/all admitted animals');
end;
$$;
create function pg_temp.assert_admission(p_n integer,p_label text,p_cost numeric,p_count integer,
  p_acquisition uuid default null,p_purpose uuid default null) returns void
language plpgsql security invoker set search_path='' as $$
declare r jsonb; s record; i record;
begin
  select result into strict r from pg_temp.results where label=p_label;
  select * into s from pg_temp.scopes where n=p_n; select * into i from pg_temp.ids;
  perform pg_temp.ok(r @> jsonb_build_object('contract_version','group-economics.forward.v3',
    'receipt_version','group-meat-admission.v1','period_id',s.period_id,'acquisition_cost',p_cost,
    'effective_on',i.utc_day,'replayed',false),'admission required durable receipt');
  perform pg_temp.ok(r->'animal_ids'=(select jsonb_agg(animal_id order by ordinal) from pg_temp.animals where n=p_n),'receipt actual IDs preserve request order');
  perform pg_temp.ok((select count(*)=p_count and sum(a.costo_adquisicion)=p_cost
    and bool_and(a.activo and a.baja_id is null and a.alta_id=(r->>'alta_id')::uuid
      and a.grupo_id=s.group_id and a.granja_id=i.farm_a and a.tipo_animal_id=i.type_a
      and a.proposito_id=coalesce(p_purpose,i.meat) and a.tipo_adquisicion_id=coalesce(p_acquisition,i.acquisition)
      and a.fecha_adquisicion=i.utc_day-30 and a.created_by=auth.uid()
      and a.brazalete=p_n*100+f.ordinal and a.notas='Animal caller note '||f.ordinal)
    from public.animales a join pg_temp.animals f on f.animal_id=a.id where f.n=p_n),'physical animals, date, actor and caller metadata preserved');
  perform pg_temp.ok((select cantidad_animales=p_count and costo_total=p_cost
    and proveedor='Caller supplier' and notas='Caller admission note' and fecha_alta=i.utc_day-30
    from public.altas_animales where id=(r->>'alta_id')::uuid),'real alta conserves total and original metadata');
  perform pg_temp.ok((select count(*)=p_count from economics_v2.group_occupancy_memberships where period_id=s.period_id and end_position is null),'real complete active membership');
  perform pg_temp.ok((select count(*)=p_count and sum(b.source_cost)=p_cost
    and bool_and(b.source_cost=a.costo_adquisicion and b.initial_basis=b.source_cost and b.remaining_basis=b.initial_basis)
    from economics_v2.group_animal_acquisition_basis b join public.animales a on a.id=b.animal_id
    join pg_temp.animals f on f.animal_id=a.id where f.n=p_n),'basis exactly matches each physical source, not only aggregate');
  perform pg_temp.ok((select count(*)=1 and bool_and(starts_on=i.utc_day) from economics_v2.group_occupancy_periods
    where group_id=s.group_id and purpose_id=coalesce(p_purpose,i.meat) and end_position is null),'first arrival autoopens server UTC period');
end;
$$;
-- Direct privileged evidence assertions are NOT delegated under a fake client role.
select pg_temp.assert_admission(1,'first_admission',900,3);
select pg_temp.ok((select bool_and(a.costo_adquisicion=f.cost) from public.animales a
  join animals f on f.animal_id=a.id where f.n=1),'200/300/400 retained individually');
set local role authenticated;
select pg_temp.metrics(1,3,3,900,0,0,0);
select pg_temp.replay('first_admission');
select pg_temp.checked(pg_temp.admit_sql(1,(select first_op from ids),'{"notes":"different"}'),
  '22023',false,'operation_payload_conflict');
reset role;

-- Qualified metadata, scoped new capabilities, existing protected core posture.
-- GLOBAL_ACQUISITION_RED: before the corrective migration this valid call raises
-- 42501/forbidden for acquisition_type_id. On RED, ROLLBACK in this connection.
-- Synthetic catalogs only: never alter the real global Compra record.
savepoint global_acquisition_positive;
set local role authenticated;
select pg_temp.invoke('global_admission',pg_temp.admit_sql(6,gen_random_uuid(),
  jsonb_build_object('acquisition',i.global_acquisition))) from ids i;
reset role;
update scopes set period_id=(select (result->>'period_id')::uuid from results
  where label='global_admission') where n=6;
select pg_temp.assert_admission(6,'global_admission',100,1,i.global_acquisition) from ids i;
select pg_temp.ok((select a.tipo_adquisicion_id=i.global_acquisition
  from public.altas_animales a where a.id=(r.result->>'alta_id')::uuid),
  'global acquisition preserved on real alta') from ids i cross join results r where r.label='global_admission';
set local role authenticated;
select pg_temp.replay('global_admission');
reset role;
rollback to savepoint global_acquisition_positive;
release savepoint global_acquisition_positive;

-- GLOBAL_PURPOSE_RED: first NEW expected failure is this valid positive admission,
-- currently 42501/forbidden, detail field purpose_id. Not a negative-test success.
-- HUMAN: execute the full fixture; on failure issue ROLLBACK; in this connection.
\echo GLOBAL_PURPOSE_RED_EXPECT_VALID_POSITIVE_ADMISSION
savepoint global_purpose_positive;
set local role authenticated;
select pg_temp.invoke('global_purpose_positive',pg_temp.admit_sql(6,gen_random_uuid(),
  jsonb_build_object('animals',pg_temp.payload(6,true,i.global_meat)))) from ids i;
reset role;
update scopes set period_id=(select (result->>'period_id')::uuid from results
  where label='global_purpose_positive') where n=6;
select pg_temp.assert_admission(6,'global_purpose_positive',100,1,null,i.global_meat) from ids i;
set local role authenticated;
select pg_temp.replay('global_purpose_positive');
reset role;
rollback to savepoint global_purpose_positive;
release savepoint global_purpose_positive;

create temp table function_contracts(signature text primary key,is_definer boolean,client boolean);
insert into function_contracts values
 ('public.registrar_alta_grupo_carne_v1(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',false,true),
 ('public.activar_base_grupo_carne_v1(uuid,uuid,uuid,jsonb)',false,true),
 ('public.registrar_venta_grupo_carne_v1(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',false,true),
 ('public.obtener_contexto_mezcla_grupo_v1(uuid,uuid)',false,true),
 ('economics_v2.record_group_meat_admission_impl(uuid,uuid,uuid,uuid,uuid,date,jsonb,numeric,text,text)',true,true),
 ('economics_v2.activate_group_meat_baseline_impl(uuid,uuid,uuid,jsonb)',true,true),
 ('economics_v2.record_group_meat_sale_impl(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',true,true),
 ('economics_v2.get_group_feed_context_impl(uuid,uuid)',true,true),
 ('economics_v2.guard_group_meat_operational_consistency()',true,false),
 ('economics_v2.enter_group_meat_initial(uuid,uuid,uuid,date,uuid,uuid,jsonb)',false,false),
 ('economics_v2.record_group_meat_sale_nonclosing(uuid,uuid,uuid,uuid[],date,numeric,numeric,uuid,text)',false,false),
 ('economics_v2.record_group_meat_sale_individual_closing(uuid,uuid,uuid,uuid,date,numeric,numeric,uuid,text)',false,false);
do $function_security$
declare c record; p record;
begin
  for c in select * from function_contracts loop
    select * into strict p from pg_proc where oid=c.signature::regprocedure;
    perform pg_temp.ok(p.prosecdef=c.is_definer and p.proowner='postgres'::regrole
      and p.pronargdefaults=0 and p.proconfig @> array['search_path=""'],'qualified function posture '||c.signature);
    perform pg_temp.ok(p.prorettype=case when c.signature like '%guard_group_meat_operational_consistency%'
      then 'trigger'::regtype else 'jsonb'::regtype end and not p.proretset,'qualified return contract '||c.signature);
    perform pg_temp.ok((select count(*)=1 from pg_proc x where x.pronamespace=p.pronamespace and x.proname=p.proname),
      'no ambiguous overload '||c.signature);
    perform pg_temp.ok(has_function_privilege('authenticated',p.oid,'EXECUTE')=c.client
      and not has_function_privilege('anon',p.oid,'EXECUTE')
      and not has_function_privilege('service_role',p.oid,'EXECUTE'),'scoped execute ACL '||c.signature);
    perform pg_temp.ok(not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a
      where a.grantee=0 and a.privilege_type='EXECUTE'),'no PUBLIC execute '||c.signature);
  end loop;
end;
$function_security$;
create temp table constraint_contracts(table_name text,trigger_name text);
insert into constraint_contracts values
 ('animales','group_meat_operational_animals_consistency'),
 ('altas_animales','group_meat_operational_altas_consistency'),
 ('venta_animal','group_meat_operational_sales_consistency'),
 ('bajas_animales','group_meat_operational_bajas_consistency'),
 ('grupos','group_meat_operational_groups_consistency'),
 ('cat_proposito_animal','group_meat_operational_purposes_consistency'),
 ('tipo_animal','group_meat_operational_types_consistency');
select pg_temp.ok((select count(*)=7 and bool_and(t.tgdeferrable and t.tgenabled='O'
  and t.tgconstraint<>0 and t.tgfoid='economics_v2.guard_group_meat_operational_consistency()'::regprocedure)
  from constraint_contracts c join pg_trigger t on t.tgrelid=('public.'||c.table_name)::regclass
    and t.tgname=c.trigger_name),'seven named scoped DEFERRABLE consistency triggers');
select pg_temp.ok((select count(*)=5 and bool_and(c.relrowsecurity and c.relforcerowsecurity
  and not has_table_privilege('authenticated',c.oid,'SELECT,INSERT,UPDATE,DELETE'))
  from pg_class c where c.oid in('economics_v2.group_animal_acquisition_basis'::regclass,
    'economics_v2.group_acquisition_basis_entries'::regclass,'economics_v2.group_period_sale_bindings'::regclass,
    'economics_v2.group_period_feed_allocations'::regclass,'economics_v2.group_period_expenses'::regclass)),
  'private facts remain forced RLS and closed to client tables');
-- Capture only the integration's concrete dependencies, not unrelated privileges.
-- Fixture-owned observers/callbacks are excluded; no application metadata may drift.
create function pg_temp.metadata() returns jsonb
language sql security definer set search_path='' as $$
  select jsonb_agg(x order by x::text) from (
    select jsonb_build_array('function',p.oid,p.proowner,p.proacl,pg_get_functiondef(p.oid)) x
    from pg_proc p where p.oid in(select signature::regprocedure from pg_temp.function_contracts)
      or p.oid in('economics_v2.record_animal_sale_impl(uuid,uuid[],date,numeric,numeric,text)'::regprocedure,
        'public.registrar_alta_animales(uuid,uuid,uuid,uuid,uuid,date,integer,integer[],text,numeric,text)'::regprocedure,
        'economics_v2.inspect_group_sale_closing_receipt(uuid,uuid,uuid,uuid,boolean,boolean)'::regprocedure,
        'economics_v2.inspect_group_sale_closing_retained(uuid[],uuid[],uuid[],uuid,uuid,uuid,uuid,uuid)'::regprocedure,
        'public.list_group_economics(uuid,integer,date,uuid,bigint)'::regprocedure)
    union all select jsonb_build_array('trigger',t.oid,t.tgenabled,pg_get_triggerdef(t.oid))
    from pg_trigger t where t.tgrelid in('public.animales'::regclass,'public.altas_animales'::regclass,
      'public.bajas_animales'::regclass,'public.venta_animal'::regclass,'public.grupos'::regclass,
      'public.cat_proposito_animal'::regclass,'public.tipo_animal'::regclass,'public.mezcla'::regclass,
      'public.mezcla_comida'::regclass,'public.comida'::regclass,'economics_v2.group_occupancy_periods'::regclass,
      'economics_v2.group_meat_snapshots'::regclass,'economics_v2.group_occupancy_operations'::regclass)
      and t.tgname<>'operational_meat_observer' and t.tgname not like 'zzzz_operational_%'
    union all select jsonb_build_array('relation',c.oid,c.relowner,c.relacl,c.relrowsecurity,c.relforcerowsecurity)
    from pg_class c where c.oid in('public.animales'::regclass,'public.altas_animales'::regclass,
      'public.bajas_animales'::regclass,'public.venta_animal'::regclass,'public.grupos'::regclass,
      'economics_v2.group_occupancy_periods'::regclass,'economics_v2.group_meat_snapshots'::regclass,
      'economics_v2.group_animal_acquisition_basis'::regclass,'economics_v2.group_period_feed_allocations'::regclass)
    union all select jsonb_build_array('constraint',c.oid,pg_get_constraintdef(c.oid)) from pg_constraint c
      where c.conrelid in('public.animales'::regclass,'public.altas_animales'::regclass,
        'public.bajas_animales'::regclass,'public.venta_animal'::regclass,'public.grupos'::regclass,
        'economics_v2.group_occupancy_periods'::regclass,'economics_v2.group_occupancy_memberships'::regclass)
  ) dependencies;
$$;
insert into evidence values('metadata_before',pg_temp.metadata());

-- Admission validation uses a real pristine physical Group. Expected failures are
-- typed domain/authorization failures, never NULL placeholders or missing RPCs.
set local role authenticated;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',pg_temp.payload(6,false))),
  '23514',false,'incomplete_acquisition_basis');
select pg_temp.checked(pg_temp.admit_sql(2,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_set(pg_temp.payload(2,false),'{0,costo_adquisicion}','200'),'total',900)),
  '22023',false,'ambiguous_acquisition_basis');
-- Approved whole-cent 100/3 and 100/6 positive cases follow in fresh scopes.
-- Fractional-cent LOT totals remain unconfirmed; no rejection/rounding rule invented.
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('total',101)),
  '22023',false,'invalid_request');
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_set(pg_temp.payload(6),'{0,costo_adquisicion}','-1'))),'22023',false,'invalid_request');
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_set(pg_temp.payload(6),'{0,costo_adquisicion}','"NaN"'))),'22023',false,'invalid_request');
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  pg_temp.payload(6)||pg_temp.payload(6))),'22023',false,'invalid_request');
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_build_array((pg_temp.payload(6)->0)-'animal_id'))),'22023',false,'invalid_request');
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_build_array((pg_temp.payload(6)->0)-'proposito_id'))),'22023',false,'invalid_request');
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_set(pg_temp.payload(6),'{0,proposito_id}',to_jsonb(i.other_purpose)))),'22023',false,'invalid_request') from ids i;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_set(pg_temp.payload(6),'{0,proposito_id}',to_jsonb(i.foreign_purpose)))),'42501',false,'forbidden') from ids i;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('type',i.type_b)),
  '42501',false,'forbidden') from ids i;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('acquisition',i.foreign_acquisition)),
  '42501',false,'forbidden') from ids i;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('acquisition',i.missing_acquisition)),
  '42501',false,'forbidden') from ids i;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('acquisition',i.inactive_acquisition)),
  '22023',false,'invalid_request') from ids i;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('acquisition',i.inactive_global_acquisition)),
  '22023',false,'invalid_request') from ids i;
select pg_temp.checked(pg_temp.admit_sql(7,gen_random_uuid()),'42501',false,'forbidden');
select pg_temp.actor(viewer) from ids;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'42501',false,'forbidden');
select pg_temp.checked(replace(pg_temp.admit_sql(6,gen_random_uuid()),'public.registrar_alta_grupo_carne_v1',
  'economics_v2.record_group_meat_admission_impl'),'42501',false,'forbidden');
select pg_temp.actor(outsider) from ids;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'42501',false,'forbidden');
select pg_temp.checked((select statement from results where label='first_admission'),'42501',false,'forbidden');
select pg_temp.actor(null);
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'42501',false,'forbidden');
reset role;
select pg_temp.actor(owner_a) from ids;
update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm_a from ids);
set local role authenticated;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'42501',false,'forbidden');
select pg_temp.checked((select statement from results where label='first_admission'),'42501',false,'forbidden');
reset role;
update economics_v2.feature_flags set economics_v2_enabled=true where granja_id=(select farm_a from ids);
update public.cat_proposito_animal set activo=false where id=(select meat_second from ids);
set local role authenticated;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  jsonb_set(pg_temp.payload(6),'{0,proposito_id}',to_jsonb(i.meat_second)))),'22023',false,'invalid_request') from ids i;
reset role;
update public.cat_proposito_animal set activo=true where id=(select meat_second from ids);
-- Deliberately make new-case request order DESCENDING by UUID. A producer that
-- sorts UUIDs before allocating the remainder cannot accidentally pass this test.
with ranked as (select n,animal_id,row_number() over(partition by n order by animal_id desc) ordinal
  from animals where n in(15,16))
update animals a set animal_id=r.animal_id from ranked r where a.n=r.n and a.ordinal=r.ordinal;
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.invoke('rounded_lot_3',pg_temp.admit_sql(15,gen_random_uuid(),
  jsonb_build_object('animals',pg_temp.payload(15,false),'total',100)));
select pg_temp.invoke('rounded_lot_6',pg_temp.admit_sql(16,gen_random_uuid(),
  jsonb_build_object('animals',pg_temp.payload(16,false),'total',100)));
update scopes set period_id=(select (result->>'period_id')::uuid from results where label=
  case n when 15 then 'rounded_lot_3' else 'rounded_lot_6' end) where n in(15,16);
reset role;
select pg_temp.assert_admission(15,'rounded_lot_3',100,3);
select pg_temp.assert_admission(16,'rounded_lot_6',100,6);
select pg_temp.ok((select array_agg(a.costo_adquisicion order by f.ordinal)=
  case f.n when 15 then array[33.33,33.33,33.34]::numeric[]
    else array[16.66,16.66,16.67,16.67,16.67,16.67]::numeric[] end
  and sum(a.costo_adquisicion)=100 and max(a.costo_adquisicion)-min(a.costo_adquisicion)<=0.01
  and bool_and(a.costo_adquisicion*100=trunc(a.costo_adquisicion*100))
  from public.animales a join animals f on f.animal_id=a.id where f.n=s.n group by f.n),
  'approved whole-cent lot '||s.n||': exact ordered physical costs, sum 100, spread <=one cent')
from scopes s where s.n in(15,16);
select pg_temp.ok((select array_agg(e.signed_amount order by f.ordinal)=
  case f.n when 15 then array[33.33,33.33,33.34]::numeric[]
    else array[16.66,16.66,16.67,16.67,16.67,16.67]::numeric[] end
  and count(*)=case f.n when 15 then 3 else 6 end and sum(e.signed_amount)=100
  from economics_v2.group_acquisition_basis_entries e join animals f on f.animal_id=e.animal_id
  where f.n=s.n and e.entry_kind='initial' and e.period_id=s.period_id group by f.n),
  'approved rounded lot '||s.n||': exact acquisition entries match original request order and total')
from scopes s where s.n in(15,16);
select pg_temp.ok((select array_agg(animal_id order by ordinal)=array_agg(animal_id order by animal_id desc)
  from animals where n=s.n),'request IDs descend, so UUID ascending is not alta order')
from scopes s where s.n in(15,16);
set local role authenticated;
select pg_temp.metrics(15,3,3,100,0,0,0);
select pg_temp.metrics(16,6,6,100,0,0,0);
-- checked/replay compares complete physical rows, basis, entries and durable
-- receipt state: remainder assignment must not move on a matching retry.
select pg_temp.replay('rounded_lot_3');
select pg_temp.replay('rounded_lot_6');
select pg_temp.checked(pg_temp.admit_sql(s.n,(r.result->>'operation_id')::uuid,
  jsonb_build_object('animals',(select jsonb_agg(value order by ordinal desc)
    from jsonb_array_elements(pg_temp.payload(s.n,false)) with ordinality items(value,ordinal)),
    'total',100)),'22023',false,'operation_payload_conflict')
from scopes s join results r on r.label=case s.n when 15 then 'rounded_lot_3' else 'rounded_lot_6' end
where s.n in(15,16);
reset role;
select pg_temp.actor(editor) from ids;
set local role authenticated;
select pg_temp.invoke('total_only',pg_temp.admit_sql(2,gen_random_uuid(),
  jsonb_build_object('animals',pg_temp.payload(2,false),'total',900)));
update scopes set period_id=(select (result->>'period_id')::uuid from results where label='total_only') where n=2;
reset role;
select pg_temp.assert_admission(2,'total_only',900,3);
select pg_temp.ok((select bool_and(a.costo_adquisicion=300) from public.animales a join animals f on f.animal_id=a.id where f.n=2),
  'lot total-only is equally assigned, not applied as 900 per animal');
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.invoke('zero',pg_temp.admit_sql(5,gen_random_uuid()));
select pg_temp.invoke('decimal',pg_temp.admit_sql(13,gen_random_uuid()));
select pg_temp.invoke('four_branches_setup',pg_temp.admit_sql(3,gen_random_uuid()));
select pg_temp.invoke('late_close_setup',pg_temp.admit_sql(10,gen_random_uuid()));
update scopes set period_id=(select (result->>'period_id')::uuid from results where label=
  case n when 5 then 'zero' when 13 then 'decimal' when 3 then 'four_branches_setup' when 10 then 'late_close_setup' end)
  where n in(5,13,3,10);
reset role;
select pg_temp.assert_admission(5,'zero',0,1);
select pg_temp.assert_admission(13,'decimal',0.123456789012345678901,1);
set local role authenticated;
select pg_temp.metrics(5,1,1,0,0,0,0);
select pg_temp.metrics(13,1,1,0.123456789012345678901,0,0,0);
reset role;

-- A subsequent physical admission must REUSE the Group/purpose period. No
-- direct journal-only enter call, no manufactured membership or acquisition.
insert into animals values(1,4,gen_random_uuid(),50);
set local role authenticated;
select pg_temp.invoke('same_group_reuse',pg_temp.admit_sql(1,gen_random_uuid(),jsonb_build_object(
  'animals',jsonb_build_array(pg_temp.payload(1)->3))));
reset role;
select pg_temp.ok((select result->>'period_id'=(select period_id::text from scopes where n=1)
  from results where label='same_group_reuse'),'new physical admission reuses same Group/purpose period');
select pg_temp.ok((select count(*)=1 from economics_v2.group_occupancy_periods where group_id=(select group_id from scopes where n=1)),
  'same Group has no artificial overlapping MEAT period');
-- A second MEAT purpose of the SAME species/Group has its OWN editable food scope.
set local role authenticated;
select pg_temp.invoke('second_purpose',pg_temp.admit_sql(11,gen_random_uuid(),jsonb_build_object(
  'group',(select group_id from scopes where n=1),'animals',jsonb_set(pg_temp.payload(11),'{0,proposito_id}',to_jsonb(i.meat_second))))) from ids i;
update scopes set group_id=(select group_id from scopes where n=1),
  period_id=(select (result->>'period_id')::uuid from results where label='second_purpose') where n=11;
reset role;
select pg_temp.ok((select count(*)=2 and count(distinct purpose_id)=2 from economics_v2.group_occupancy_periods
  where group_id=(select group_id from scopes where n=1) and end_position is null),'period cardinality is by purpose, not species');
select pg_temp.ok(not exists(select 1 from economics_v2.group_occupancy_periods where group_id=(select group_id from scopes where n=12)),
  'uninhabited unknown-purpose Group still has no period or invented cost');

-- Real food CRUD + canonical restart context. No private core invocation, no
-- p_expected_updated_at fabrication, no header stamp used as allocation version.
create temp table food(n integer primary key,mixture_id uuid,period_id uuid,create_op uuid,
  create_result jsonb,context_before jsonb,context_after jsonb,update_result jsonb);
grant select,insert,update on food to authenticated;
set local role authenticated;
insert into food(n,mixture_id,period_id,create_op)
select s.n,gen_random_uuid(),s.period_id,gen_random_uuid() from scopes s where n in(1,2,11);
update food f set create_result=public.crear_mezcla_grupo_v1(i.farm_a,f.create_op,f.period_id,
  f.mixture_id,i.utc_day,s.group_id,jsonb_build_array(jsonb_build_object('categoria_id',i.category,
  'cantidad_kg',3,'costo_total',case when f.n=1 then 90 else 12 end))) from ids i,scopes s where s.n=f.n;
insert into results(label,result,statement) select 'feed_create_'||f.n,f.create_result,
  format('select public.crear_mezcla_grupo_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::date,%L::uuid,%L::jsonb)',
  i.farm_a,f.create_op,f.period_id,f.mixture_id,i.utc_day,s.group_id,jsonb_build_array(jsonb_build_object(
  'categoria_id',i.category,'cantidad_kg',3,'costo_total',case when f.n=1 then 90 else 12 end)))
  from food f cross join ids i join scopes s on s.n=f.n;
update food f set context_before=pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',i.farm_a,f.mixture_id),null,true)
  from ids i;
reset role;
create function pg_temp.assert_context(p_n integer,p_context jsonb,p_can_edit boolean) returns void
language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare f record; actual_mix jsonb; actual_assignment jsonb; actual_components jsonb;
begin
  select * into strict f from pg_temp.food where n=p_n;
  select to_jsonb(m) into strict actual_mix from public.mezcla m where m.id=f.mixture_id;
  select jsonb_build_object('period_id',a.period_id,'status',case when p.end_position is null then 'open' else 'closed' end,
    'updated_at',a.updated_at) into strict actual_assignment from economics_v2.group_period_feed_allocations a
    join economics_v2.group_occupancy_periods p on p.id=a.period_id where a.mixture_id=f.mixture_id;
  select jsonb_agg(jsonb_build_object('component',to_jsonb(mc),'food',to_jsonb(c)) order by mc.id)
    into actual_components from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id where mc.mezcla_id=f.mixture_id;
  perform pg_temp.ok(p_context=jsonb_build_object('contract_version','group-feed-edit-context.v1',
    'granja_id',(select farm_a from pg_temp.ids),'source_kind','farmGroup','group_id',(actual_mix->>'grupo_id')::uuid,
    'can_edit',p_can_edit,'mixture',actual_mix,'assignment',actual_assignment,'components',actual_components),
    'exact safe canonical context from actual mix/components/food/allocation, no private provenance');
end;
$$;
select pg_temp.assert_context(n,context_before,true) from food;
select pg_temp.ok((select bool_and((context_before->'assignment'->>'updated_at')::timestamptz=a.updated_at)
  from food f join economics_v2.group_period_feed_allocations a on a.mixture_id=f.mixture_id),'context uses actual assignment token');
select pg_temp.actor(viewer) from ids;
set local role authenticated;
insert into evidence select 'viewer_context',pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_a,f.mixture_id),null,true) from ids i cross join food f where f.n=1;
select pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_b,f.mixture_id),'42501',true) from ids i cross join food f where f.n=1;
reset role;
select pg_temp.assert_context(1,(select value from evidence where key='viewer_context'),false);
select pg_temp.actor(outsider) from ids;
set local role authenticated;
select pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_a,f.mixture_id),'42501',true) from ids i cross join food f where f.n=1;
reset role;
update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm_a from ids);
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_a,f.mixture_id),'42501',true) from ids i cross join food f where f.n=1;
reset role;
update economics_v2.feature_flags set economics_v2_enabled=true where granja_id=(select farm_a from ids);
select pg_temp.actor(editor) from ids;
set local role authenticated;
-- Exact caller assignment token obtained above, after a conceptual cold restart.
update food f set update_result=public.actualizar_mezcla_grupo_v1(p_granja_id=>i.farm_a,p_operation_id=>gen_random_uuid(),p_period_id=>f.period_id,
  p_mezcla_id=>f.mixture_id,p_expected_updated_at=>(f.context_before->'assignment'->>'updated_at')::timestamptz,p_fecha_inicio=>i.utc_day,p_fecha_termino=>null::date,p_grupo_id=>s.group_id,
  p_ingredientes=>jsonb_build_array(jsonb_build_object('categoria_id',i.category,'cantidad_kg',4,'costo_total',
    case when f.n=1 then 120 else 12 end)))
  from ids i,scopes s where f.n in(1,11) and s.n=f.n;
insert into results(label,result,statement) select 'feed_update_1',f.update_result,
  format('select public.actualizar_mezcla_grupo_v1(p_granja_id=>%L::uuid,p_operation_id=>%L::uuid,p_period_id=>%L::uuid,p_mezcla_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_fecha_inicio=>%L::date,p_fecha_termino=>null::date,p_grupo_id=>%L::uuid,p_ingredientes=>%L::jsonb)',
    i.farm_a,f.update_result->>'operation_id',f.period_id,f.mixture_id,
    f.context_before->'assignment'->>'updated_at',i.utc_day,s.group_id,
    jsonb_build_array(jsonb_build_object('categoria_id',i.category,'cantidad_kg',4,'costo_total',120)))
  from food f cross join ids i join scopes s on s.n=f.n where f.n=1;
select pg_temp.replay('feed_update_1');
update food f set context_after=pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_a,f.mixture_id),null,true) from ids i where f.n in(1,11);
select pg_temp.checked(format('select public.actualizar_mezcla_grupo_v1(p_granja_id=>%L::uuid,p_operation_id=>%L::uuid,p_period_id=>%L::uuid,p_mezcla_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_fecha_inicio=>%L::date,p_fecha_termino=>null::date,p_grupo_id=>%L::uuid,p_ingredientes=>%L::jsonb)',
  i.farm_a,gen_random_uuid(),f.period_id,f.mixture_id,f.context_before->'assignment'->>'updated_at',i.utc_day,s.group_id,
  jsonb_build_array(jsonb_build_object('categoria_id',i.category,'cantidad_kg',4,'costo_total',121))),
  '40001',false,'stale_write') from food f cross join ids i join scopes s on s.n=f.n where f.n=1;
select pg_temp.checked(format('select public.actualizar_mezcla_grupo_v1(p_granja_id=>%L::uuid,p_operation_id=>%L::uuid,p_period_id=>%L::uuid,p_mezcla_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_fecha_inicio=>%L::date,p_fecha_termino=>null::date,p_grupo_id=>%L::uuid,p_ingredientes=>%L::jsonb)',
  i.farm_a,gen_random_uuid(),f.period_id,f.mixture_id,f.context_after->'assignment'->>'updated_at',i.utc_day,
  (select group_id from scopes where n=2),jsonb_build_array(jsonb_build_object('categoria_id',i.category,'cantidad_kg',4,'costo_total',120))),
  '42501',false,'forbidden') from food f cross join ids i where f.n=1;
-- A historical CREATE receipt has an OLD token; replay MUST NOT change the latest
-- context or manufacture a fresh clock. Both same-Group MEAT purposes stay editable.
select pg_temp.actor(owner_a) from ids;
select pg_temp.replay('feed_create_1');
select pg_temp.ok(pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',i.farm_a,f.mixture_id),null,true)=f.context_after,
  'historical create replay never substitutes stale token for restart context') from food f cross join ids i where f.n=1;
select pg_temp.metrics(1,4,4,950,120,0,0);
-- Delete sibling food with REAL current context; primary allocation remains.
select pg_temp.invoke('feed_delete_2',format('select public.eliminar_mezcla_grupo_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::timestamptz)',
  i.farm_a,gen_random_uuid(),f.period_id,f.mixture_id,f.context_before->'assignment'->>'updated_at')) from food f cross join ids i where f.n=2;
select pg_temp.replay('feed_delete_2');
reset role;
select pg_temp.assert_context(1,(select context_after from food where n=1),true);
select pg_temp.assert_context(11,(select context_after from food where n=11),true);
select pg_temp.ok((select (context_after->'assignment'->>'updated_at')::timestamptz>
  (context_before->'assignment'->>'updated_at')::timestamptz from food where n=1),'feed update advances assignment token');
select pg_temp.ok(not exists(select 1 from public.mezcla where id=(select mixture_id from food where n=2))
  and not exists(select 1 from economics_v2.group_period_feed_allocations where mixture_id=(select mixture_id from food where n=2)),
  'food DELETE removes real header and allocation atomically');
select pg_temp.ok(not exists(select 1 from public.mezcla_comida mc where mc.mezcla_id=(select mixture_id from food where n=2))
  and not exists(select 1 from public.comida c where c.id in(select (x->'food'->>'id')::uuid
    from food f cross join lateral jsonb_array_elements(f.context_before->'components') x where f.n=2)),
  'food DELETE removes real components and owned food, not just accounting allocation');

-- Expense CRUD shares the same real Group period as admissions and food.
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.invoke('expense_create',format('select public.create_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::date,30::numeric,''Care'',''Caller extra note'')',
  i.farm_a,gen_random_uuid(),s.period_id,i.utc_day)) from ids i join scopes s on s.n=1;
select pg_temp.invoke('expense_update',format('select public.update_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::timestamptz,%L::date,45::numeric,''Care'',''Edited extra note'')',
  i.farm_a,gen_random_uuid(),r.result->>'expense_id',s.period_id,r.result->>'updated_at',i.utc_day))
  from ids i join scopes s on s.n=1 join results r on r.label='expense_create';
select pg_temp.checked(format('select public.update_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::timestamptz,%L::date,46::numeric,''Care'',null::text)',
  i.farm_a,gen_random_uuid(),r.result->>'expense_id',s.period_id,r.result->>'updated_at',i.utc_day),'40001',false,'stale_write')
  from ids i join scopes s on s.n=1 join results r on r.label='expense_create';
select pg_temp.metrics(1,4,4,950,120,45,0);
select pg_temp.invoke('expense_delete',format('select public.delete_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::timestamptz)',
  i.farm_a,gen_random_uuid(),r.result->>'expense_id',s.period_id,r.result->>'updated_at'))
  from ids i join scopes s on s.n=1 join results r on r.label='expense_update';
select pg_temp.replay('expense_delete');
select pg_temp.replay('expense_create');
select pg_temp.replay('expense_update');
select pg_temp.invoke('expense_retained',format('select public.create_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::date,60::numeric,''Care'',''Retained extra'')',
  i.farm_a,gen_random_uuid(),s.period_id,i.utc_day)) from ids i join scopes s on s.n=1;
select pg_temp.metrics(1,4,4,950,120,60,0);
reset role;

-- Baseline historical SETUP: actual old physical rows, real legacy food/sale,
-- persisted old Cycle links/expense. These are NOT native operational evidence.
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,costo_adquisicion,created_by)
select a.animal_id,i.farm_a,i.type_a,s.group_id,i.meat,i.utc_day-90,
  case when a.n=9 and a.ordinal=1 then null else a.cost end,i.owner_a
from animals a join scopes s on s.n=a.n cross join ids i where a.n in(4,9,14,8);
create temp table legacy_scope as select gen_random_uuid() cycle_id,gen_random_uuid() old_mix,
  gen_random_uuid() old_animal,gen_random_uuid() old_expense;
grant select on pg_temp.legacy_scope to authenticated;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,costo_adquisicion,created_by)
select l.old_animal,i.farm_a,i.type_a,s.group_id,i.meat,i.utc_day-120,999,i.owner_a
from legacy_scope l cross join ids i join scopes s on s.n=4;
set local role authenticated;
select public.crear_mezcla_completa(i.farm_a,l.old_mix,i.utc_day-20,s.group_id,
  jsonb_build_array(jsonb_build_object('categoria_id',i.category,'cantidad_kg',7,'costo_total',777)))
from legacy_scope l cross join ids i join scopes s on s.n=4;
insert into historical select 'sale',public.registrar_venta_animal_v2(i.farm_a,array[l.old_animal],i.utc_day-10,888,20,'Old historical sale')
from legacy_scope l cross join ids i;
reset role;
insert into historical select 'mixture',old_mix from legacy_scope;
insert into economics_v2.cycles(id,granja_id,proposito_id,starts_on,created_by)
select l.cycle_id,i.farm_a,i.meat,i.utc_day-90,i.owner_a from legacy_scope l cross join ids i;
insert into economics_v2.cycle_animals(cycle_id,animal_id,joined_on,acquisition_cost_snapshot)
select l.cycle_id,a.animal_id,i.utc_day-90,a.cost from legacy_scope l cross join ids i join animals a on a.n=4;
insert into economics_v2.cycle_expenses(id,cycle_id,granja_id,occurred_on,amount,note,created_by)
select l.old_expense,l.cycle_id,i.farm_a,i.utc_day-20,666,'Old Cycle extra',i.owner_a from legacy_scope l cross join ids i;
insert into economics_v2.cycle_feeds(cycle_id,granja_id,mezcla_id,starts_on,ends_on,created_by)
select l.cycle_id,i.farm_a,l.old_mix,i.utc_day-20,i.utc_day-15,i.owner_a from legacy_scope l cross join ids i;
insert into historical select 'cycle',cycle_id from legacy_scope;
insert into historical select 'expense',old_expense from legacy_scope;
create function pg_temp.legacy_state() returns jsonb
language sql security definer set search_path='' as $$
  select jsonb_build_object('cycle',to_jsonb(c),
    'animals',(select jsonb_agg(to_jsonb(r) order by animal_id) from economics_v2.cycle_animals r where cycle_id=c.id),
    'extras',(select jsonb_agg(to_jsonb(r) order by id) from economics_v2.cycle_expenses r where cycle_id=c.id),
    'feeds',(select jsonb_agg(to_jsonb(r) order by id) from economics_v2.cycle_feeds r where cycle_id=c.id),
    'mix',(select to_jsonb(r) from public.mezcla r where id=l.old_mix),
    'components',(select jsonb_agg(to_jsonb(mc) order by mc.id) from public.mezcla_comida mc where mezcla_id=l.old_mix),
    'foods',(select jsonb_agg(to_jsonb(f) order by f.id) from public.comida f join public.mezcla_comida mc on mc.comida_id=f.id where mc.mezcla_id=l.old_mix),
    'sale',to_jsonb(v),'baja',to_jsonb(b),'old_animal',to_jsonb(a))
  from pg_temp.legacy_scope l join economics_v2.cycles c on c.id=l.cycle_id
    join pg_temp.historical h on h.kind='sale' join public.venta_animal v on v.id=h.id
    join public.bajas_animales b on b.id=v.baja_id join public.animales a on a.id=l.old_animal;
$$;
insert into evidence values('legacy_exact_before',pg_temp.legacy_state());
insert into evidence values('legacy_before_baseline',pg_temp.state());
insert into clocks values('baseline_before',clock_timestamp());
set local role authenticated;
select pg_temp.checked(pg_temp.admit_sql(4,gen_random_uuid(),jsonb_build_object('animals',jsonb_build_array(
  jsonb_build_object('animal_id',gen_random_uuid(),'proposito_id',i.meat,'costo_adquisicion',100)))),
  '23514',false,'baseline_required') from ids i;
select pg_temp.checked(pg_temp.baseline_sql(14,gen_random_uuid(),
  (select jsonb_agg(jsonb_build_object('animal_id',a.animal_id,'costo_adquisicion',
    case when ordinal=1 then 999 else a.cost end) order by ordinal) from animals a where a.n=14)),
  '22023',false,'invalid_request');
select pg_temp.checked(pg_temp.baseline_sql(9,gen_random_uuid(),
  (select jsonb_agg(jsonb_build_object('animal_id',a.animal_id) order by ordinal) from animals a where a.n=9)),
  '22023',false,'invalid_request');
select pg_temp.invoke('baseline',pg_temp.baseline_sql(4,gen_random_uuid()));
update scopes set period_id=(select (result->>'period_id')::uuid from results where label='baseline') where n=4;
select pg_temp.invoke('baseline_unknown_explicit',pg_temp.baseline_sql(9,gen_random_uuid()));
update scopes set period_id=(select (result->>'period_id')::uuid from results where label='baseline_unknown_explicit') where n=9;
reset role;
insert into clocks values('baseline_after',clock_timestamp());
select pg_temp.ok((select r.result @> jsonb_build_object('contract_version','group-economics.forward.v3',
  'receipt_version','group-meat-baseline.v1','acquisition_cost',200,'effective_on',i.utc_day,'replayed',false)
  and (r.result->>'effective_at')::timestamptz between b.instant and e.instant
  from results r cross join ids i join clocks b on b.label='baseline_before'
  join clocks e on e.label='baseline_after' where r.label='baseline'),'explicit baseline immutable server UTC boundary');
select pg_temp.ok((select count(*)=2 and bool_and(e.effective_on=i.utc_day)
  from economics_v2.group_occupancy_events e cross join ids i where e.period_id=(select period_id from scopes where n=4)),
  'baseline starts prospectively, never at historical acquisition or Cycle date');
select pg_temp.ok((select count(*)=2 and sum(costo_adquisicion)=200 from public.animales a
  join animals f on f.animal_id=a.id where f.n=9),'explicit missing costs are stored in physical source, not a ledger-only override');
select pg_temp.ok(not exists(select 1 from economics_v2.group_occupancy_memberships m
  join legacy_scope l on m.animal_id=l.old_animal),'historical inactive member not imported');
select pg_temp.ok(not exists(select 1 from economics_v2.group_period_feed_allocations a
  join legacy_scope l on a.mixture_id=l.old_mix)
  and not exists(select 1 from economics_v2.group_period_sale_bindings b join historical h on h.kind='sale' and h.id=b.sale_id),
  'legacy mixture and sale remain explicitly outside prospective unit');
set local role authenticated;
select pg_temp.metrics(4,2,2,200,0,0,0);
select pg_temp.replay('baseline');
select pg_temp.checked(pg_temp.baseline_sql(4,gen_random_uuid()),'23514',false,'baseline_already_active');
reset role;

-- Unsupported captured legacy sales/direct corrections must fail with complete
-- rollback. They may not return success and leave a deferred corrupt transaction.
-- Meanwhile uncaptured legacy Group still uses the UNCHANGED old public writer.
set constraints all immediate;
set local role authenticated;
select pg_temp.checked(format('select to_jsonb(public.registrar_venta_animal_v2(%L::uuid,%L::uuid[],%L::date,100::numeric,20::numeric,null::text))',
  i.farm_a,array[a.animal_id]::text,i.utc_day),'23514',false)
from ids i join animals a on a.n=1 and a.ordinal=1;
select pg_temp.checked(format('select to_jsonb(economics_v2.record_animal_sale_impl(%L::uuid,%L::uuid[],%L::date,100::numeric,20::numeric,null::text))',
  i.farm_a,array[a.animal_id]::text,i.utc_day),'23514',false)
from ids i join animals a on a.n=1 and a.ordinal=1;
select pg_temp.checked(format('update public.animales set costo_adquisicion=999 where id=%L::uuid returning to_jsonb(animales)',a.animal_id),'23514',false)
  from animals a where n=1 and ordinal=1;
select pg_temp.checked(format('update public.animales set grupo_id=%L::uuid where id=%L::uuid returning to_jsonb(animales)',
  s.group_id,a.animal_id),'23514',false) from animals a join scopes s on s.n=6 where a.n=1 and a.ordinal=1;
insert into historical select 'unbound_sale',public.registrar_venta_animal_v2(i.farm_a,array[a.animal_id],i.utc_day,123,21,'Unbound still supported')
  from ids i join animals a on a.n=8;
reset role;
select pg_temp.ok((select not a.activo and a.baja_id=v.baja_id and v.total_amount=123
  from public.animales a join animals f on f.animal_id=a.id join historical h on h.kind='unbound_sale'
  join public.venta_animal v on v.id=h.id where f.n=8),'unbound legacy unchanged physical sale');

-- Real sale assertions, independently inspecting physical/fact deltas. Common
-- receipt source_digest is verified through retained qualified inspector/replay;
-- exact private digest/hash fixtures remain necessary, not replaced by this test.
create function pg_temp.assert_sale(p_n integer,p_label text,p_ids uuid[],p_amount numeric,p_kg numeric,p_final boolean) returns void
language plpgsql security invoker set search_path='' as $$
declare r jsonb; sale public.venta_animal%rowtype; baja public.bajas_animales%rowtype;
  p economics_v2.group_occupancy_periods%rowtype; expected_kind text; dispositions jsonb;
begin
  select result into strict r from pg_temp.results where label=p_label;
  select * into strict sale from public.venta_animal where id=(r->>'sale_id')::uuid;
  select * into strict baja from public.bajas_animales where id=(r->>'baja_id')::uuid;
  select x.* into strict p from economics_v2.group_occupancy_periods x join pg_temp.scopes s on s.period_id=x.id where s.n=p_n;
  expected_kind:=case when cardinality(p_ids)=1 then 'individual' else 'group' end;
  perform pg_temp.ok(r @> jsonb_build_object('contract_version','group-economics.forward.v3','period_id',p.id,
    'group_id',p.group_id,'record_kind',expected_kind,'quantity',cardinality(p_ids),
    'saleable_kg',p_kg,'total_amount',p_amount,'source_status',case when p_final then 'closed' else 'open' end,'replayed',false),
    'branch-aware actual receipt '||p_label);
  perform pg_temp.ok(r->>'receipt_version'=case when cardinality(p_ids)=1 then
    case when p_final then 'group-meat-sale-individual-closing.v1' else 'group-meat-sale-individual.v1' end
    else case when p_final then 'group-meat-sale-batch-closing.v1' else 'group-meat-sale-batch.v1' end end,'preserved and new distinct receipt versions');
  perform pg_temp.ok(sale.baja_id=baja.id and sale.record_kind=expected_kind and sale.quantity=cardinality(p_ids)
    and sale.total_amount=p_amount and sale.peso=p_kg and sale.granja_id=p.granja_id
    and baja.cantidad_animales=cardinality(p_ids) and baja.importe_total=p_amount
    and baja.notas='Caller sale note' and sale.created_by=auth.uid() and baja.created_by=auth.uid()
    and sale.fecha_venta=(select utc_day from pg_temp.ids) and baja.fecha_baja=sale.fecha_venta,
    'real one sale and one baja, actual positive weight, actor, date and preserved notes');
  perform pg_temp.ok((select count(*)=cardinality(p_ids) and bool_and(not a.activo and a.baja_id=baja.id)
    from public.animales a where a.id=any(p_ids)),'all actual selected animals deactivated and linked to one baja');
  perform pg_temp.ok((select count(*)=cardinality(p_ids) and bool_and(b.status='disposed' and b.remaining_basis=0
    and b.current_account_kind='disposed' and b.current_period_id is null and b.disposed_event_id is not null)
    from economics_v2.group_animal_acquisition_basis b where b.animal_id=any(p_ids)),'N acquisition dispositions retain zero remaining basis');
  perform pg_temp.ok((select count(*)=cardinality(p_ids) and bool_and(e.action='exit' and e.period_id=p.id)
    from economics_v2.group_occupancy_events e where e.sale_id=sale.id),'N trusted physical sale exit facts');
  select jsonb_agg(jsonb_build_object('animal_id',e.animal_id,'membership_id',m.id,'exit_event_id',e.id,
    'basis_before',b.initial_basis,'basis_after',0,'state_version',b.version) order by e.animal_id)
    into dispositions from economics_v2.group_occupancy_events e
      join economics_v2.group_occupancy_memberships m on m.id=e.membership_id
      join economics_v2.group_animal_acquisition_basis b on b.animal_id=e.animal_id
    where e.sale_id=sale.id and m.end_position=e.event_position and b.disposed_event_id=e.id;
  perform pg_temp.ok(jsonb_array_length(dispositions)=cardinality(p_ids)
    and case when cardinality(p_ids)=1 then r->'disposition'=dispositions->0 and r->>'animal_id'=p_ids[1]::text
      else r->'dispositions'=dispositions
        and (select array_agg(x order by x) from jsonb_array_elements_text(r->'animal_ids') x)=
          (select array_agg(x::text order by x::text) from unnest(p_ids) x) end,
    'receipt dispositions independently match actual ended membership, event and disposed basis');
  perform pg_temp.ok((select count(*)=1 and bool_and(b.quantity=cardinality(p_ids) and b.total_amount=p_amount
    and b.saleable_kg=p_kg and b.source_digest=r->>'source_digest')
    from economics_v2.group_period_sale_bindings b where b.sale_id=sale.id and b.period_id=p.id),'one exact binding, not doubled revenue');
  perform pg_temp.ok((p.end_position is not null)=p_final and (p.closed_on is not null)=p_final,'period closes only at final selected active set');
  perform pg_temp.ok((select count(*)=case when p_final then 1 else 0 end
    from economics_v2.group_meat_snapshots where period_id=p.id),'exactly one terminal snapshot or no premature snapshot');
  if p_final then
    perform pg_temp.ok(not exists(select 1 from economics_v2.group_occupancy_memberships where period_id=p.id and end_position is null)
      and not exists(select 1 from economics_v2.group_period_feed_allocations where period_id=p.id and finalized_at is null),'final membership and feed finalization complete');
    perform pg_temp.ok((select s.id=(r->>'snapshot_id')::uuid
      and s.payload->'metrics'=economics_v2.calculate_group_period_live_metrics(p.granja_id,p.id)
      from economics_v2.group_meat_snapshots s where s.period_id=p.id),'terminal receipt references actual immutable full-metrics snapshot');
  else
    perform pg_temp.ok(r->'snapshot_id'='null'::jsonb,'nonfinal receipt has no snapshot');
  end if;
end;
$$;
-- All branches run with caller ALL IMMEDIATE. Gateway must arrange atomic
-- physical changes + facts itself; a caller may not need to loosen constraints.
set local role authenticated;
-- Sale admission failures are checked against a real, still OPEN captured unit.
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id) from animals where n=10),gen_random_uuid(),300,0),
  '22023',false,'invalid_request');
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id) from animals where n=10),gen_random_uuid(),-1,40),
  '22023',false,'invalid_request');
select pg_temp.checked(pg_temp.sale_sql(10,array[a.animal_id,a.animal_id],gen_random_uuid(),100,20),
  '22023',false,'invalid_request') from animals a where n=10 and ordinal=1;
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id) from animals where n=10),gen_random_uuid(),300,40,
  jsonb_build_object('reason',i.foreign_reason)),'42501',false,'forbidden') from ids i;
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id) from animals where n=10),gen_random_uuid(),300,40,
  jsonb_build_object('farm',i.farm_b)),'42501',false,'forbidden') from ids i;
select pg_temp.actor(viewer) from ids;
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id) from animals where n=10),gen_random_uuid(),300,40),
  '42501',false,'forbidden');
select pg_temp.checked(format('select public.create_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::date,10::numeric,''Care'',null::text)',
  i.farm_a,gen_random_uuid(),s.period_id,i.utc_day),'42501',false,'forbidden') from ids i join scopes s on s.n=10;
select pg_temp.actor(owner_a) from ids;
select pg_temp.invoke('single_nonfinal',pg_temp.sale_sql(3,array[a.animal_id],gen_random_uuid(),150,20))
from animals a where n=3 and ordinal=1;
reset role;
select pg_temp.assert_sale(3,'single_nonfinal',array[a.animal_id],150,20,false) from animals a where n=3 and ordinal=1;
set local role authenticated;
select pg_temp.metrics(3,6,5,600,0,0,150);
select pg_temp.invoke('batch_nonfinal',pg_temp.sale_sql(3,(select array_agg(animal_id order by ordinal) from animals where n=3 and ordinal in(2,3)),gen_random_uuid(),300,40));
reset role;
select pg_temp.assert_sale(3,'batch_nonfinal',(select array_agg(animal_id order by ordinal) from animals where n=3 and ordinal in(2,3)),300,40,false);
set local role authenticated;
select pg_temp.metrics(3,6,3,600,0,0,450);
select pg_temp.invoke('batch_final_after_prior',pg_temp.sale_sql(3,(select array_agg(animal_id order by ordinal) from animals where n=3 and ordinal in(4,5,6)),gen_random_uuid(),450,60));
select pg_temp.invoke('batch_final',pg_temp.sale_sql(2,(select array_agg(animal_id order by ordinal) from animals where n=2),gen_random_uuid(),1200,90));
-- Physical Group1 still contains a second-purpose animal. Finality is scoped to
-- the selected purpose, never to species or total current physical Group count.
select pg_temp.invoke('card_batch_partial',pg_temp.sale_sql(1,(select array_agg(animal_id order by ordinal) from animals where n=1 and ordinal in(1,2,3)),gen_random_uuid(),1200,90));
reset role;
select pg_temp.assert_sale(1,'card_batch_partial',(select array_agg(animal_id order by ordinal) from animals where n=1 and ordinal in(1,2,3)),1200,90,false);
set local role authenticated;
select pg_temp.metrics(1,4,1,950,120,60,1200);
select pg_temp.invoke('card_single_final',pg_temp.sale_sql(1,array[a.animal_id],gen_random_uuid(),400,30)) from animals a where n=1 and ordinal=4;
-- Historical unbound source/Cycle rows must not permanently block baseline close.
select pg_temp.invoke('baseline_final',pg_temp.sale_sql(4,(select array_agg(animal_id order by ordinal) from animals where n=4),gen_random_uuid(),500,40));
reset role;
-- Current period is now closed: inspect historical nonfinal physical facts and
-- receipt through replay below, not by pretending current period remains open.
-- Nonfinal state was independently asserted immediately after each real call.
select pg_temp.assert_sale(3,'batch_final_after_prior',(select array_agg(animal_id order by ordinal) from animals where n=3 and ordinal in(4,5,6)),450,60,true);
select pg_temp.assert_sale(2,'batch_final',(select array_agg(animal_id order by ordinal) from animals where n=2),1200,90,true);
select pg_temp.assert_sale(1,'card_single_final',array[a.animal_id],400,30,true) from animals a where n=1 and ordinal=4;
select pg_temp.assert_sale(4,'baseline_final',(select array_agg(animal_id order by ordinal) from animals where n=4),500,40,true);
set local role authenticated;
select pg_temp.metrics(1,4,0,950,120,60,1600);
select pg_temp.metrics(2,3,0,900,0,0,1200);
select pg_temp.metrics(3,6,0,600,0,0,900);
select pg_temp.metrics(4,2,0,200,0,0,500);
select pg_temp.replay('single_nonfinal');
select pg_temp.replay('batch_nonfinal');
select pg_temp.replay('batch_final_after_prior');
select pg_temp.replay('batch_final');
select pg_temp.replay('card_batch_partial');
select pg_temp.replay('card_single_final');
select pg_temp.replay('baseline_final');
select pg_temp.replay('first_admission');
select pg_temp.replay('baseline');
select pg_temp.checked(pg_temp.sale_sql(1,array[a.animal_id],gen_random_uuid(),400,30),'23514',false,'closed_period_immutable')
  from animals a where n=1 and ordinal=4;
select pg_temp.actor(editor) from ids;
select pg_temp.replay('feed_update_1');
select pg_temp.actor(owner_a) from ids;
select pg_temp.checked(format('select public.actualizar_mezcla_grupo_v1(p_granja_id=>%L::uuid,p_operation_id=>%L::uuid,p_period_id=>%L::uuid,p_mezcla_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_fecha_inicio=>%L::date,p_fecha_termino=>null::date,p_grupo_id=>%L::uuid,p_ingredientes=>%L::jsonb)',
  i.farm_a,gen_random_uuid(),f.period_id,f.mixture_id,f.context_after->'assignment'->>'updated_at',i.utc_day,s.group_id,
  jsonb_build_array(jsonb_build_object('categoria_id',i.category,'cantidad_kg',4,'costo_total',120))),
  '23514',false,'closed_period_immutable') from food f cross join ids i join scopes s on s.n=f.n where f.n=1;
reset role;
select pg_temp.ok(pg_temp.legacy_state()=(select value from evidence where key='legacy_exact_before'),
  'baseline, native terminal sale and replay do not mutate/import old Cycle/feed/extra/sale rows');
select pg_temp.ok((select end_position is null from economics_v2.group_occupancy_periods where id=(select period_id from scopes where n=11)),
  'other purpose remains open after MEAT card selected-purpose closure');
select pg_temp.ok((select bool_and(a.activo) from public.animales a join animals f on f.animal_id=a.id where f.n=11),
  'other purpose physical animal not accidentally sold');
insert into evidence select 'snapshot_closed',to_jsonb(s) from economics_v2.group_meat_snapshots s
  where s.period_id=(select period_id from scopes where n=1);
-- History's own immutable trigger must reject even a privileged no-op mutation;
-- a client permission denial alone would NOT prove snapshot immutability.
select pg_temp.checked(format('update economics_v2.group_meat_snapshots set payload=payload where period_id=%L::uuid returning to_jsonb(group_meat_snapshots)',
  s.period_id),'23514',false) from scopes s where s.n=1;
set local role authenticated;
select pg_temp.checked(format('update public.animales set activo=true,baja_id=null where id=%L::uuid returning to_jsonb(animales)',
  a.animal_id),'23514',false) from animals a where n=1 and ordinal=4;
select pg_temp.checked(format('update economics_v2.group_meat_snapshots set payload=payload where period_id=%L::uuid returning to_jsonb(group_meat_snapshots)',
  s.period_id),'42501',false) from scopes s where s.n=1;
select pg_temp.card(1);
reset role;
select pg_temp.ok((select to_jsonb(s)=(select value from evidence where key='snapshot_closed')
  from economics_v2.group_meat_snapshots s where s.period_id=(select period_id from scopes where n=1)),
  'reads/refusals/replays retain exact closed snapshot');
-- Durable replay must detect corrupted completed receipt, not return cached JSON
-- blindly. The savepoint restores corruption independently of assertion success.
savepoint corrupted_receipt;
update economics_v2.group_occupancy_operations o set result=jsonb_set(o.result,'{source_digest}','"tampered-receipt"')
where o.granja_id=(select farm_a from ids) and o.operation_id=
  (select (result->>'operation_id')::uuid from results where label='card_single_final');
set local role authenticated;
select pg_temp.checked((select statement from results where label='card_single_final'),'23514',true,'invariant_violation');
reset role;
rollback to savepoint corrupted_receipt;
release savepoint corrupted_receipt;

-- Adversarial AFTER callbacks. They are test-only source/identity attacks, never
-- an implementation authorization channel; each installation is rolled back.
create function pg_temp.admission_callback() returns trigger
language plpgsql security definer set search_path='' as $$
declare mode text:=current_setting('meat_fixture.callback',true);
begin
  if new.id not in(select animal_id from pg_temp.animals where n=6) then return null; end if;
  if mode='actor' then
    perform pg_temp.actor((select viewer from pg_temp.ids));
  elsif mode='metadata' then
    update public.animales set notas='Callback clobber' where id=new.id;
  elsif mode='farm' then
    update public.animales set grupo_id=(select group_id from pg_temp.scopes where n=7) where id=new.id;
  end if;
  return null;
end;
$$;
create trigger zzzz_operational_admission_callback after insert on public.animales
for each row execute function pg_temp.admission_callback();
create function pg_temp.late_admission_fault() returns trigger
language plpgsql security invoker set search_path='' as $$
begin
  if current_setting('meat_fixture.callback',true)='late_admission' and new.result<>'{}'::jsonb
    and exists(select 1 from public.animales a join pg_temp.animals f on f.animal_id=a.id where f.n=6) then
    raise exception using errcode='ZX911',message='Late admission fault after real physical insertion and trusted entry completion';
  end if;
  return null;
end;
$$;
create trigger zzzz_operational_admission_late_fault after insert or update on economics_v2.group_occupancy_operations
for each row execute function pg_temp.late_admission_fault();
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select set_config('meat_fixture.callback','actor',true);
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'42501',false);
select pg_temp.actor(owner_a) from ids;
select set_config('meat_fixture.callback','metadata',true);
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'23514',false);
select set_config('meat_fixture.callback','farm',true);
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'23514',false);
select set_config('meat_fixture.callback','late_admission',true);
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'ZX911',false);
select set_config('meat_fixture.callback','off',true);
reset role;
select pg_temp.ok(not exists(select 1 from public.animales a join animals f on f.animal_id=a.id where f.n=6)
  and not exists(select 1 from economics_v2.group_occupancy_periods where group_id=(select group_id from scopes where n=6)),
  'late admission fault rolls back physical insertion, alta, facts and period together');
create function pg_temp.late_sale_fault() returns trigger
language plpgsql security invoker set search_path='' as $$
begin
  if current_setting('meat_fixture.callback',true)='late_sale'
    and new.period_id=(select period_id from pg_temp.scopes where n=10) then
    if exists(select 1 from public.animales a join pg_temp.animals f on f.animal_id=a.id where f.n=10 and a.activo)
      or not exists(select 1 from economics_v2.group_period_sale_bindings where period_id=new.period_id) then
      raise exception 'Late sale observer did not reach actual physical disposition';
    end if;
    raise exception using errcode='ZX912',message='Late final sale fault after physical sale, baja, dispositions and snapshot insertion';
  end if;
  return null;
end;
$$;
create trigger zzzz_operational_sale_late_fault after insert on economics_v2.group_meat_snapshots
for each row execute function pg_temp.late_sale_fault();
create function pg_temp.sale_callback() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if new.granja_id=(select farm_a from pg_temp.ids) then
    if current_setting('meat_fixture.callback',true)='sale_actor' then
      perform pg_temp.actor((select viewer from pg_temp.ids));
    elsif current_setting('meat_fixture.callback',true)='sale_source' then
      update public.bajas_animales set notas='Callback sale clobber' where id=new.baja_id;
    end if;
  end if;
  return null;
end;
$$;
create trigger zzzz_operational_sale_callback after insert on public.venta_animal
for each row execute function pg_temp.sale_callback();
set local role authenticated;
select set_config('meat_fixture.callback','sale_actor',true);
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id order by ordinal) from animals where n=10),gen_random_uuid(),300,40),'42501',false);
select pg_temp.actor(owner_a) from ids;
select set_config('meat_fixture.callback','sale_source',true);
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id order by ordinal) from animals where n=10),gen_random_uuid(),300,40),'23514',false);
select set_config('meat_fixture.callback','late_sale',true);
select pg_temp.checked(pg_temp.sale_sql(10,(select array_agg(animal_id order by ordinal) from animals where n=10),gen_random_uuid(),300,40),'ZX912',false);
select set_config('meat_fixture.callback','off',true);
select pg_temp.metrics(10,2,2,200,0,0,0);
reset role;
select pg_temp.ok(not exists(select 1 from economics_v2.group_meat_snapshots where period_id=(select period_id from scopes where n=10)),
  'late terminal fault removes snapshot and does not strand closed period');

-- Synthetic global-purpose matrix. Savepoint restores all original local scopes,
-- receipts, metadata observers and catalogs before the retained final oracles.
-- These are authored HUMAN SQL scenarios, not agent execution evidence.
savepoint global_purpose_matrix;
insert into scopes select n,gen_random_uuid(),null from generate_series(17,22) n;
insert into animals select s.n,o,gen_random_uuid(),100 from scopes s
  cross join lateral generate_series(1,case when s.n=17 then 6 when s.n=19 then 2 else 1 end) o
  where s.n between 17 and 22;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select s.group_id,case when n=22 then i.farm_b else i.farm_a end,
  case when n=22 then i.type_b else i.type_a end,'Global fixture Group '||n,
  case when n=22 then i.owner_b else i.owner_a end from scopes s cross join ids i where n between 17 and 22;
-- A separate local purpose with the SAME code must remain a separate partition.
update scopes set group_id=(select group_id from scopes where n=17) where n=21;
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.invoke('gp_admit_'||s.n,pg_temp.admit_sql(s.n,gen_random_uuid(),jsonb_build_object(
  'animals',pg_temp.payload(s.n,true,case when s.n=21 then i.meat else i.global_meat end))))
  from scopes s cross join ids i where s.n in(17,18,21);
update scopes set period_id=(select (result->>'period_id')::uuid from results where label='gp_admit_'||scopes.n)
  where n in(17,18,21);
reset role;
select pg_temp.assert_admission(s.n,'gp_admit_'||s.n,case when s.n=17 then 600 else 100 end,
  case when s.n=17 then 6 else 1 end,null,case when s.n=21 then i.meat else i.global_meat end)
  from scopes s cross join ids i where s.n in(17,18,21);
select pg_temp.ok((select count(*)=2 and count(distinct purpose_id)=2 from economics_v2.group_occupancy_periods
  where group_id=(select group_id from scopes where n=17) and end_position is null),
  'global and local same-code IDs coexist in one physical Group without remapping');
-- Second farm uses exactly the SAME synthetic global catalog ID, never owns it.
select pg_temp.actor(owner_b) from ids;
set local role authenticated;
select pg_temp.invoke('gp_farm_b',pg_temp.admit_sql(22,gen_random_uuid(),jsonb_build_object(
  'farm',i.farm_b,'type',i.type_b,'acquisition',i.global_acquisition,'animals',pg_temp.payload(22,true,i.global_meat)))) from ids i;
update scopes set period_id=(select (result->>'period_id')::uuid from results where label='gp_farm_b') where n=22;
select pg_temp.replay('gp_farm_b');
select pg_temp.checked(format('select public.list_group_economics(%L::uuid,50,null::date,null::uuid,null::bigint)',
  i.farm_a),'42501',true,'forbidden') from ids i;
reset role;
select pg_temp.ok((select p.granja_id=i.farm_b and p.purpose_id=i.global_meat and a.granja_id=i.farm_b
  and a.proposito_id=i.global_meat and a.tipo_animal_id=i.type_b and b.granja_id=i.farm_b and b.initial_basis=100
  from scopes s join economics_v2.group_occupancy_periods p on p.id=s.period_id
  join animals f on f.n=s.n join public.animales a on a.id=f.animal_id
  join economics_v2.group_animal_acquisition_basis b on b.animal_id=a.id where s.n=22),
  'second farm physical animal, period and basis retain exact shared purpose and own farm') from ids i;
create function pg_temp.farm_b_state() returns jsonb
language sql security definer set search_path='' as $$
  select jsonb_object_agg(k,(select coalesce(jsonb_agg(v order by v::text),'[]'::jsonb)
    from jsonb_array_elements(rows) v where v->>'granja_id'=(select farm_b::text from pg_temp.ids)))
  from jsonb_each(pg_temp.state()) x(k,rows);
$$;
insert into evidence values('gp_farm_b_before_a',pg_temp.farm_b_state());
select pg_temp.actor(owner_a) from ids;
set local role authenticated;
select pg_temp.checked((select statement from results where label='gp_farm_b'),'42501',false,'forbidden');
select pg_temp.checked(format('select public.list_group_economics(%L::uuid,50,null::date,null::uuid,null::bigint)',
  i.farm_b),'42501',true,'forbidden') from ids i;
select pg_temp.replay('gp_admit_17');
select pg_temp.metrics(17,6,6,600,0,0,0);
select pg_temp.ok(pg_temp.card(17)->>'purpose_id'=i.global_meat::text,
  'live card exposes exact global ID, not same-code local ID') from ids i;
-- A cursor anchored at a global period must validate, independently of UUID sort.
select pg_temp.checked(format('select public.list_group_economics(%L::uuid,1,%L::date,%L::uuid,%L::bigint)',
  i.farm_a,i.utc_day,s.period_id,(pg_temp.checked(format(
    'select public.list_group_economics(%L::uuid,50,null::date,null::uuid,null::bigint)',i.farm_a),null,true)->>'read_position')::bigint),
  null,true) from ids i join scopes s on s.n=17;
-- Both global and local fresh invalid catalogs remain refused without any DML.
-- Global non-MEAT fails purpose eligibility before active/MEAT classification.
select pg_temp.checked(pg_temp.admit_sql(20,gen_random_uuid(),jsonb_build_object('animals',
  pg_temp.payload(20,true,v.purpose))),v.state,false,v.code)
from ids i cross join lateral (values(i.foreign_purpose,'42501','forbidden'),
  (i.missing_purpose,'42501','forbidden'),(i.inactive_global_meat,'22023','invalid_request'),
  (i.global_other,'42501','forbidden'),(i.global_postura,'42501','forbidden'),
  (i.other_purpose,'22023','invalid_request')) v(purpose,state,code);
reset role;
-- Privileged catalog attacks exercise data guards, not client RLS denials. The
-- complete state oracle includes both farms AND the synthetic NULL-farm catalogs.
select pg_temp.checked(format('update public.cat_proposito_animal set %s where id=%L::uuid returning to_jsonb(cat_proposito_animal)',
  mutation,i.global_meat),'23514',false) from ids i cross join (values
  ('activo=false'),('codigo_calculo=''ornamental'''),('granja_id='''||(select farm_a from ids)||'''::uuid')) v(mutation);
select pg_temp.checked(format('delete from public.cat_proposito_animal where id=%L::uuid returning to_jsonb(cat_proposito_animal)',
  i.global_meat),'23514',false) from ids i;
-- Explicit historical global baseline: source rows are fixture setup, not a
-- journal-only substitute for admission. No production ID/history is rewritten.
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,costo_adquisicion,created_by)
select a.animal_id,i.farm_a,i.type_a,s.group_id,i.global_meat,i.utc_day-90,
  case when a.ordinal=1 then null else a.cost end,i.owner_a
from animals a join scopes s on s.n=a.n cross join ids i where a.n=19;
insert into clocks values('gp_baseline_before',clock_timestamp());
set local role authenticated;
select pg_temp.invoke('gp_baseline',pg_temp.baseline_sql(19,gen_random_uuid()));
update scopes set period_id=(select (result->>'period_id')::uuid from results where label='gp_baseline') where n=19;
select pg_temp.replay('gp_baseline');
select pg_temp.metrics(19,2,2,200,0,0,0);
reset role;
insert into clocks values('gp_baseline_after',clock_timestamp());
select pg_temp.ok((select p.purpose_id=i.global_meat and p.granja_id=i.farm_a and
  (r.result->>'effective_at')::timestamptz between b.instant and e.instant
  from results r join scopes s on s.n=19 join economics_v2.group_occupancy_periods p on p.id=s.period_id
  join clocks b on b.label='gp_baseline_before' join clocks e on e.label='gp_baseline_after'
  where r.label='gp_baseline'),'global baseline pins exact purpose and immutable prospective server boundary') from ids i;
select pg_temp.ok((select count(*)=2 and sum(b.initial_basis)=200 and bool_and(a.proposito_id=i.global_meat
  and a.costo_adquisicion=b.source_cost and b.current_period_id=s.period_id)
  from animals f join public.animales a on a.id=f.animal_id
  join economics_v2.group_animal_acquisition_basis b on b.animal_id=a.id join scopes s on s.n=f.n where f.n=19),
  'global baseline fills explicit unknown physical cost and conserves individual basis') from ids i;
-- Real global food CRUD, cold context and retained historical replay.
set local role authenticated;
insert into food(n,mixture_id,period_id,create_op) select n,gen_random_uuid(),period_id,gen_random_uuid()
  from scopes where n in(17,18);
select pg_temp.invoke('gp_feed_'||f.n,format(
  'select public.crear_mezcla_grupo_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::date,%L::uuid,%L::jsonb)',
  i.farm_a,f.create_op,f.period_id,f.mixture_id,i.utc_day,s.group_id,jsonb_build_array(jsonb_build_object(
    'categoria_id',i.category,'cantidad_kg',3,'costo_total',12)))) from food f cross join ids i
  join scopes s on s.n=f.n where f.n in(17,18);
update food f set context_before=pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_a,f.mixture_id),null,true) from ids i where f.n in(17,18);
select pg_temp.invoke('gp_feed_update',format(
  'select public.actualizar_mezcla_grupo_v1(p_granja_id=>%L::uuid,p_operation_id=>%L::uuid,p_period_id=>%L::uuid,p_mezcla_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_fecha_inicio=>%L::date,p_fecha_termino=>null::date,p_grupo_id=>%L::uuid,p_ingredientes=>%L::jsonb)',
  i.farm_a,gen_random_uuid(),f.period_id,f.mixture_id,f.context_before->'assignment'->>'updated_at',i.utc_day,s.group_id,
  jsonb_build_array(jsonb_build_object('categoria_id',i.category,'cantidad_kg',4,'costo_total',16))))
  from food f cross join ids i join scopes s on s.n=f.n where f.n=17;
update food f set context_after=pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_a,f.mixture_id),null,true) from ids i where f.n=17;
select pg_temp.replay('gp_feed_17');
select pg_temp.replay('gp_feed_update');
select pg_temp.invoke('gp_feed_delete',format(
  'select public.eliminar_mezcla_grupo_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::timestamptz)',
  i.farm_a,gen_random_uuid(),f.period_id,f.mixture_id,f.context_before->'assignment'->>'updated_at'))
  from food f cross join ids i where f.n=18;
select pg_temp.replay('gp_feed_delete');
reset role;
select pg_temp.assert_context(17,context_after,true) from food where n=17;
select pg_temp.ok(not exists(select 1 from public.mezcla where id=(select mixture_id from food where n=18))
  and not exists(select 1 from economics_v2.group_period_feed_allocations where period_id=(select period_id from scopes where n=18)),
  'global food delete removes physical header and allocation');
-- Legacy/direct header, component and food bypasses stay closed, including when
-- rollout is disabled. No test GUC grants authority; these are ordinary writes.
create function pg_temp.global_unallocated_bypass() returns void
language plpgsql security invoker set search_path='' as $$
declare i record; s record;
begin
  select * into i from pg_temp.ids; select * into s from pg_temp.scopes where n=18;
  -- Global-only Group: no local same-code period can accidentally satisfy a guard.
  perform pg_temp.checked(format('select to_jsonb(public.crear_mezcla_completa(%L::uuid,%L::uuid,%L::date,%L::uuid,%L::jsonb))',
    i.farm_a,gen_random_uuid(),i.utc_day,s.group_id,jsonb_build_array(jsonb_build_object(
    'categoria_id',i.category,'cantidad_kg',1,'costo_total',1))),'23514',false,'forward_group_period_required');
  perform pg_temp.checked(format('insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,created_by)
    values(%L::uuid,%L::uuid,%L::uuid,%L::date,%L::uuid) returning to_jsonb(mezcla)',
    gen_random_uuid(),i.farm_a,s.group_id,i.utc_day,i.owner_a),'23514',false,'forward_group_period_required');
end;
$$;
set local role authenticated;
select pg_temp.global_unallocated_bypass();
reset role;
savepoint gp_rollout;
update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm_a from ids);
set local role authenticated;
select pg_temp.global_unallocated_bypass();
select pg_temp.checked(format('update public.mezcla set fecha_inicio=fecha_inicio where id=%L::uuid returning to_jsonb(mezcla)',
  mixture_id),'23514',false) from food where n=17;
select pg_temp.checked(format('update public.mezcla_comida set cantidad=cantidad where id=%L::uuid returning to_jsonb(mezcla_comida)',
  x->'component'->>'id'),'23514',false) from food f cross join lateral jsonb_array_elements(f.context_after->'components') x where n=17;
select pg_temp.checked(format('update public.comida set precio=precio where id=%L::uuid returning to_jsonb(comida)',
  x->'food'->>'id'),'23514',false) from food f cross join lateral jsonb_array_elements(f.context_after->'components') x where n=17;
reset role;
rollback to savepoint gp_rollout;
release savepoint gp_rollout;
-- Extra CRUD uses the global period, with typed replay and exact total accounting.
set local role authenticated;
select pg_temp.invoke('gp_extra_create',format(
  'select public.create_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::date,10::numeric,''Care'',null::text)',
  i.farm_a,gen_random_uuid(),s.period_id,i.utc_day)) from ids i join scopes s on s.n=17;
select pg_temp.invoke('gp_extra_update',format(
  'select public.update_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::timestamptz,%L::date,20::numeric,''Care'',null::text)',
  i.farm_a,gen_random_uuid(),r.result->>'expense_id',s.period_id,r.result->>'updated_at',i.utc_day))
  from ids i join scopes s on s.n=17 join results r on r.label='gp_extra_create';
select pg_temp.metrics(17,6,6,600,16,20,0);
select pg_temp.invoke('gp_extra_delete',format(
  'select public.delete_group_finance_expense_v1(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::timestamptz)',
  i.farm_a,gen_random_uuid(),r.result->>'expense_id',s.period_id,r.result->>'updated_at'))
  from ids i join scopes s on s.n=17 join results r on r.label='gp_extra_update';
select pg_temp.replay('gp_extra_create');
select pg_temp.replay('gp_extra_update');
select pg_temp.replay('gp_extra_delete');
select pg_temp.metrics(17,6,6,600,16,0,0);
-- Captured global legacy sales, transfer-to-Group and holding-to-NULL source
-- corrections are unsupported and must fail closed with unchanged complete state.
select pg_temp.checked(format('select to_jsonb(public.registrar_venta_animal_v2(%L::uuid,%L::uuid[],%L::date,100::numeric,20::numeric,null::text))',
  i.farm_a,array[a.animal_id]::text,i.utc_day),'23514',false) from ids i join animals a on a.n=17 and a.ordinal=1;
select pg_temp.checked(format('update public.animales set grupo_id=%L::uuid where id=%L::uuid returning to_jsonb(animales)',
  s.group_id,a.animal_id),'23514',false) from animals a join scopes s on s.n=20 where a.n=17 and a.ordinal=1;
select pg_temp.checked(format('update public.animales set grupo_id=null where id=%L::uuid returning to_jsonb(animales)',
  a.animal_id),'23514',false) from animals a where a.n=17 and a.ordinal=1;
select pg_temp.checked(format('select to_jsonb(public.registrar_alta_animales(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::date,1,null::integer[],null::text,100::numeric,null::text))',
  i.farm_a,i.type_a,s.group_id,i.global_meat,i.acquisition,i.utc_day),'23514',false) from ids i join scopes s on s.n=18;
-- Preserve the ordinary non-MEAT LOCAL writer and food behavior, without adding
-- support for global Ornamental/Postura. Scope 20 has no captured period.
select pg_temp.invoke('gp_local_nonmeat_alta',format(
  'select to_jsonb(public.registrar_alta_animales(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::date,1,null::integer[],null::text,100::numeric,null::text))',
  i.farm_a,i.type_a,s.group_id,i.other_purpose,i.acquisition,i.utc_day)) from ids i join scopes s on s.n=20;
select pg_temp.invoke('gp_local_nonmeat_food',format(
  'select to_jsonb(public.crear_mezcla_completa(%L::uuid,%L::uuid,%L::date,%L::uuid,%L::jsonb))',
  i.farm_a,gen_random_uuid(),i.utc_day,s.group_id,jsonb_build_array(jsonb_build_object(
  'categoria_id',i.category,'cantidad_kg',1,'costo_total',2)))) from ids i join scopes s on s.n=20;
-- Existing late-admission callback targets still-pristine scope 6. Reuse it with
-- global purpose so the injected error occurs AFTER physical/trusted entry DML.
select set_config('meat_fixture.callback','late_admission',true);
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid(),jsonb_build_object('animals',
  pg_temp.payload(6,true,i.global_meat))),'ZX911',false) from ids i;
select set_config('meat_fixture.callback','off',true);
-- All four sale branches use real physical animals and distinct receipt oracles.
reset role;
create function pg_temp.global_late_sale_fault() returns trigger
language plpgsql security invoker set search_path='' as $$
begin
  if new.period_id=(select period_id from pg_temp.scopes where n=18)
    and current_setting('meat_fixture.callback',true)='global_late_sale' then
    perform pg_temp.ok(not exists(select 1 from public.animales a join pg_temp.animals f on f.animal_id=a.id
      where f.n=18 and a.activo) and exists(select 1 from economics_v2.group_period_sale_bindings where period_id=new.period_id),
      'global late fault reached physical sale and trusted binding');
    raise exception using errcode='ZX913',message='Late global final sale fault after physical disposition and snapshot';
  end if;
  return null;
end;
$$;
create trigger zzzz_operational_global_sale_late_fault after insert on economics_v2.group_meat_snapshots
  for each row execute function pg_temp.global_late_sale_fault();
set local role authenticated;
select set_config('meat_fixture.callback','global_late_sale',true);
select pg_temp.checked(pg_temp.sale_sql(18,(select array_agg(animal_id) from animals where n=18),gen_random_uuid(),150,20),'ZX913',false);
select set_config('meat_fixture.callback','off',true);
select pg_temp.metrics(18,1,1,100,0,0,0);
select pg_temp.invoke('gp_single_nonfinal',pg_temp.sale_sql(17,array[a.animal_id],gen_random_uuid(),150,20))
  from animals a where n=17 and ordinal=1;
reset role;
select pg_temp.assert_sale(17,'gp_single_nonfinal',array[a.animal_id],150,20,false) from animals a where n=17 and ordinal=1;
set local role authenticated;
select pg_temp.invoke('gp_batch_nonfinal',pg_temp.sale_sql(17,(select array_agg(animal_id order by ordinal)
  from animals where n=17 and ordinal in(2,3)),gen_random_uuid(),300,40));
reset role;
select pg_temp.assert_sale(17,'gp_batch_nonfinal',(select array_agg(animal_id order by ordinal)
  from animals where n=17 and ordinal in(2,3)),300,40,false);
set local role authenticated;
select pg_temp.invoke('gp_batch_final',pg_temp.sale_sql(17,(select array_agg(animal_id order by ordinal)
  from animals where n=17 and ordinal in(4,5,6)),gen_random_uuid(),450,60));
select pg_temp.invoke('gp_single_final',pg_temp.sale_sql(18,(select array_agg(animal_id) from animals where n=18),gen_random_uuid(),150,20));
reset role;
select pg_temp.assert_sale(17,'gp_batch_final',(select array_agg(animal_id order by ordinal)
  from animals where n=17 and ordinal in(4,5,6)),450,60,true);
select pg_temp.assert_sale(18,'gp_single_final',(select array_agg(animal_id) from animals where n=18),150,20,true);
select pg_temp.ok((select end_position is null from economics_v2.group_occupancy_periods where id=(select period_id from scopes where n=21))
  and (select a.activo from public.animales a join animals f on f.animal_id=a.id where f.n=21),
  'closing global partition leaves same-code local partition and physical animal open');
insert into evidence select 'gp_snapshot',to_jsonb(s) from economics_v2.group_meat_snapshots s
  where period_id=(select period_id from scopes where n=17);
select pg_temp.checked(format('update economics_v2.group_meat_snapshots set payload=payload where period_id=%L::uuid returning to_jsonb(group_meat_snapshots)',
  s.period_id),'23514',false) from scopes s where n=17;
set local role authenticated;
select pg_temp.replay(label) from results where label in('gp_single_nonfinal','gp_batch_nonfinal','gp_batch_final',
  'gp_single_final','gp_admit_17','gp_baseline','gp_feed_17','gp_feed_update','gp_extra_create','gp_extra_update','gp_extra_delete');
select pg_temp.metrics(17,6,0,600,16,0,900);
select pg_temp.metrics(18,1,0,100,0,0,150);
select pg_temp.ok(pg_temp.card(17)->>'purpose_id'=i.global_meat::text and pg_temp.card(17)->>'metrics_source'='snapshot',
  'closed historical card retains exact global purpose and snapshot metrics') from ids i;
select pg_temp.checked(format('update public.animales set activo=true,baja_id=null where id=%L::uuid returning to_jsonb(animales)',
  a.animal_id),'23514',false) from animals a where n=18;
reset role;
select pg_temp.ok((select to_jsonb(s)=(select value from evidence where key='gp_snapshot') from economics_v2.group_meat_snapshots s
  where period_id=(select period_id from scopes where n=17)),'global history exact snapshot unchanged after refusals and replay');
select pg_temp.ok(pg_temp.farm_b_state()=(select value from evidence where key='gp_farm_b_before_a'),
  'all second-farm physical/fact/receipt rows unchanged by first-farm lifecycle');
select pg_temp.ok((select count(*)=1 and bool_and(a.proposito_id=i.other_purpose and a.activo)
  from public.animales a where a.grupo_id=(select group_id from scopes where n=20))
  and not exists(select 1 from economics_v2.group_occupancy_periods where group_id=(select group_id from scopes where n=20)),
  'ordinary local non-MEAT alta remains physical and does not invent a captured period') from ids i;
select pg_temp.ok(pg_temp.metadata()=(select value from evidence where key='metadata_before'),
  'global business matrix changes no installed bodies, ACL, RLS, constraints or metadata');
select 'GLOBAL_PURPOSE_MATRIX_AUTHORED_REACHED' marker,count(*) real_receipts from results where label like 'gp_%';
rollback to savepoint global_purpose_matrix;
release savepoint global_purpose_matrix;

-- Anonymous/service SQL roles cannot invoke new public or private entry points,
-- even with an owner sub claim. Owner claims are not an EXECUTE capability.
grant select on ids,scopes,animals,food to anon,service_role;
grant insert on assertions to anon,service_role;
set local role anon;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'42501',true);
select pg_temp.checked(format('select public.obtener_contexto_mezcla_grupo_v1(%L::uuid,%L::uuid)',
  i.farm_a,f.mixture_id),'42501',true) from ids i cross join food f where f.n=1;
reset role;
set local role service_role;
select pg_temp.checked(pg_temp.admit_sql(6,gen_random_uuid()),'42501',true);
reset role;
-- Reaching this constraint flush is necessary but NOT sufficient evidence: every
-- positive gateway above was called with ALL IMMEDIATE before its RETURN.
set constraints all immediate;
select pg_temp.ok(not exists(select 1 from economics_v2.group_occupancy_operations o
  where o.granja_id in(select farm_a from ids union all select farm_b from ids) and o.result='{}'::jsonb),
  'no incomplete trusted operations survive any accepted public call');
select pg_temp.ok(pg_temp.metadata()=(select value from evidence where key='metadata_before'),
  'qualified old/new bodies ACL RLS temporal/period/purpose/posture/feed hooks and constraints retained exactly');
select pg_temp.ok((select count(*)=7 from results where label in('single_nonfinal','batch_nonfinal',
  'batch_final_after_prior','batch_final','card_batch_partial','card_single_final','baseline_final')),
  'all four branches exercised in composed real physical flows');
select pg_temp.ok((select count(*)=2 from results where label in('rounded_lot_3','rounded_lot_6')),
  'both approved whole-cent rounded lot admissions reached real receipt evidence');
select 'GROUP_MEAT_OPERATIONAL_CARD_R5_20261204_EVIDENCE' marker,count(*) authored_assertions_reached,
  (select count(*) from results) real_receipts,
  'Sequential SQL-role evidence only; inspect every error and final ROLLBACK command tag' limits
from assertions;
-- Explicit footer follows evidence. A footer alone is NOT proof of transaction closure.
rollback;
\echo GROUP_MEAT_OPERATIONAL_CARD_R5_20261204_ROLLBACK_RETURNED_CHECK_COMMAND_TAG
