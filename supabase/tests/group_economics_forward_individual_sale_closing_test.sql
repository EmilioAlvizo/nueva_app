begin;

-- HUMAN isolated Sandbox only: run this ENTIRE file, stop at first error, ROLLBACK.
-- Authoring only. No producer/proxy/migration is created or installed here.
-- Scoped MAX1600 physical lines: fixture MAX800 + ALL future producer code MAX800,
-- including new helpers, complete bodies, comments and ACL. Other unit caps unchanged.
-- Stop if either reserve fails; never hide code elsewhere or remove required coverage.
-- Exact private9, no defaults/overloads/public wrapper:
-- economics_v2.record_group_meat_sale_individual_closing(p_granja_id uuid,
-- p_operation_id uuid,p_period_id uuid,p_animal_id uuid,p_sold_on date,
-- p_saleable_kg numeric,p_total_amount numeric,p_razon_baja_id uuid,p_notes text)
-- RETURNS jsonb, VOLATILE SECURITY INVOKER, owner postgres, search_path=''.
-- Revoke EXECUTE from PUBLIC/anon/authenticated/service_role. Current enabled owner/
-- editor JWT is required even under SQL postgres, for BOTH fresh calls and replays.
-- Request SHA256: canonical_group_request(exact6 envelope)::text, UTF8, lower hex.
-- Envelope: contract_version=group-economics.forward.v3,operation_domain=
-- group-meat-sale-individual-closing.v1,granja_id,actor_id,operation_id,request.
-- Request exact7: period_id,animal_id,sold_on,saleable_kg,total_amount,razon_baja_id,notes.
-- Receipt exact19 is independently constructed in assert_close: distinct version
-- group-meat-sale-individual-closing.v1, singular animal_id/disposition, individual,
-- quantity1, source_status=closed, actual snapshot_id; NOT a batch/transition receipt.
-- Disposition exact6: animal_id,membership_id,exit_event_id,basis_before,basis_after,
-- state_version. Event.reason canonical exact5: provenance_version=
-- group-individual-sale-disposition.v1,sale_id,baja_id,period_id,animal_id.
-- Source digest exact5: digest_version=group-meat-sale-individual-source.v1,sale,
-- baja,binding,disposition={animal_id,membership,event}. ENTIRE actual stored rows;
-- remove ONLY binding.source_digest. Replace ONLY typed sale/baja/binding/event
-- created_at with UTC YYYY-MM-DD"T"HH24:MI:SS.US"Z" (six microseconds).
-- Old batch keeps its DIFFERENT source.v1/dispositions array, receipt/hash/open status/
-- null snapshot and historical event/member rows UNCHANGED, including after closure.
-- Fresh READ COMMITTED: authorize, farm advisory, discover COMPLETE Group/history/
-- animal/period/basis/member/event/entry/operation scope, ordered locks and reread;
-- then reason/sale/baja/binding/feed/header/component/food/catalog/expense/fence locks.
-- Validate captured basis/entry/start lineage and historical batch receipt/request/
-- actual source digest independently of current actor. Refuse unbound relevant facts.
-- Exactly one actual active member; no fake survivor or nonclosing validator bypass.
-- ALL admission before single nextval/reservation/DML. Baja before real individual
-- sale; binding; deactivate/link baja; end membership; exit; dispose basis/version+1;
-- retain acquisition entries; inspect/finalize feed while OPEN; same-position close;
-- actual immutable v3 snapshot exact3(group_name,purpose_code,metrics exact17).
-- Verify actual rows/metrics/source before operation completion LAST. Fail atomically.
-- Replay: authorize and match request first, durable receipt/source/closure/snapshot
-- validation before mutable ACTIVE/OPEN admission; no DML or sequence issue.
-- Error DETAIL exact4: contract_version=group-economics.forward.v3,code,field,entity_id.
-- 22023 invalid_request: null IDs -> own field/null; invalid date/kg/amount -> own
-- field/input period; date before ANY relevant fact -> sold_on/input period; inactive/
-- nonincome reason -> razon_baja_id/reason. 42501 forbidden: inaccessible IDs -> own
-- field/UUID; auth/disabled flag -> existing assert_group_writer_actor precedence.
-- 22023 operation_payload_conflict/operation_id/current op (actor/payload/domain).
-- 23514 closed_period_immutable/period_id/period; not sole/unbound relevant facts ->
-- period_close_unfinalized_facts/period_id/period. Corrupt batch -> invariant_violation/
-- operation_id/HISTORICAL op; corrupt acquisition -> invariant_violation/animal_id/ID;
-- corrupt current replay -> invariant_violation/operation_id/current op. Scope drift/
-- non-READ-COMMITTED ->40001 stale_write/period_id/period. Existing catalog/source
-- conventions and feed inspector typed errors retained. AFTER faults propagate.
-- Reuse references: migrations20261020190000(batch),20261020180000(storage),
-- 20261020170000(ordinary closure mechanics ONLY),20261016210000(feed inspector),
-- 20261002203000(auth/canonical/errors),20261001170000/20261002180052(metrics/read).
-- Never call legacy Cycle sale, ordinary exit or Group-closing as this producer.
-- No exclusive individual provenance claim: installed direct guard protects GROUP.
-- Evidence scope is sequential/private only; public API/HTTP/production/review pending.

create temp table ids as select gen_random_uuid() owner_a,gen_random_uuid() owner_b,
  gen_random_uuid() editor,gen_random_uuid() viewer,gen_random_uuid() outsider,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() meat,gen_random_uuid() group_a,
  gen_random_uuid() control_group,gen_random_uuid() foreign_group,gen_random_uuid() foreign_animal,
  gen_random_uuid() reason,gen_random_uuid() other_reason,gen_random_uuid() foreign_reason,
  gen_random_uuid() category,gen_random_uuid() animal_a,gen_random_uuid() animal_b,
  gen_random_uuid() last_animal,gen_random_uuid() control_a,gen_random_uuid() control_b,
  gen_random_uuid() owner_op,gen_random_uuid() editor_op,gen_random_uuid() batch_op,
  gen_random_uuid() mixture,gen_random_uuid() missing_id,current_date sold_on,
  null::uuid period_id,null::uuid control_period;
create temp table assertions(label text not null);
create temp table receipts(label text primary key,result jsonb);
create temp table gaps(stage text,before_position bigint,after_position bigint);
create function pg_temp.check_true(p_ok boolean,p_label text) returns void
language plpgsql security invoker set search_path='' as $$
begin
  if p_ok is distinct from true then raise exception '%',p_label; end if;
  insert into pg_temp.assertions values(p_label);
end;
$$;
create function pg_temp.jwt(p_actor uuid) returns void
language plpgsql security invoker set search_path='' as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'role','authenticated')::text,true);
end;
$$;
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated','{"fixture":"individual-sale-closing"}'::jsonb
from ids cross join lateral unnest(array[owner_a,owner_b,editor,viewer,outsider]) u;
select pg_temp.check_true((select count(*)=5 from public.perfiles p join ids i
  on p.id=any(array[i.owner_a,i.owner_b,i.editor,i.viewer,i.outsider])),'real auth-trigger creator profiles');
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Final sale A '||farm_a,owner_a from ids
union all select farm_b,owner_b,'Final sale B '||farm_b,owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor,'editor'::public.rol_miembro from ids
union all select farm_a,viewer,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Final meat',owner_a from ids union all select type_b,farm_b,'Foreign',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select meat,farm_a,'Final meat','carne',owner_a from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select g,farm_a,type_a,'Final Group '||g,owner_a from ids cross join lateral unnest(array[group_a,control_group]) g
union all select foreign_group,farm_b,type_b,'Foreign Group',owner_b from ids;
insert into public.cat_razon_baja(id,granja_id,nombre,genera_ingreso,activo,created_by)
select r,farm_a,'Final reason '||r,true,true,owner_a from ids cross join lateral unnest(array[reason,other_reason]) r
union all select foreign_reason,farm_b,'Foreign reason',true,true,owner_b from ids;
insert into public.cat_comida(id,granja_id,nombre,activo,created_by)
select category,farm_a,'Final ingredient',true,owner_a from ids;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,costo_adquisicion,created_by)
select a,farm_a,type_a,case when a in(control_a,control_b) then control_group else group_a end,
  meat,sold_on-4,100,owner_a from ids
cross join lateral unnest(array[animal_a,animal_b,last_animal,control_a,control_b]) a
union all select foreign_animal,farm_b,type_b,foreign_group,null::uuid,sold_on-4,1,owner_b from ids;
select pg_temp.jwt(owner_a) from ids;
do $admit$
declare f record; a uuid; r jsonb;
begin
  select * into f from pg_temp.ids;
  foreach a in array array[f.animal_a,f.animal_b,f.last_animal,f.control_a,f.control_b] loop
    r:=economics_v2.enter_group_meat_initial(f.farm_a,gen_random_uuid(),a,f.sold_on-4,
      case when a in(f.control_a,f.control_b) then f.control_group else f.group_a end,f.meat,'{}');
    if a in(f.control_a,f.control_b) then update pg_temp.ids set control_period=(r->>'destination_period_id')::uuid;
    else update pg_temp.ids set period_id=(r->>'destination_period_id')::uuid; end if;
  end loop;
end;
$admit$;
select public.crear_mezcla_grupo_v1(f.farm_a,gen_random_uuid(),f.period_id,f.mixture,f.sold_on-1,f.group_a,
  jsonb_build_array(jsonb_build_object('categoria_id',f.category,'cantidad_kg',3,'costo_total',100))) from ids f;
select public.create_group_finance_expense_v1(f.farm_a,gen_random_uuid(),f.period_id,f.sold_on-1,50,'care','Final sale fixture') from ids f;
-- REAL qualified private batch sells TWO of THREE; no fabricated positive receipt.
insert into receipts select 'batch',economics_v2.record_group_meat_sale_nonclosing(
  f.farm_a,f.batch_op,f.period_id,array[f.animal_a,f.animal_b],f.sold_on,150,900,f.reason,null) from ids f;
set constraints all immediate;
set constraints all deferred;
create temp table watched as select n.nspname schema_name,c.relname table_name,c.relkind
from pg_class c join pg_namespace n on n.oid=c.relnamespace where c.relkind in ('r','p','S')
and (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users'));
create temp sequence attempted_dml;
create function pg_temp.state(p_sequences boolean default false) returns jsonb
language plpgsql security definer set search_path='' as $$
declare t record; rows jsonb; result jsonb:='{}';
begin
  for t in select * from pg_temp.watched where (relkind='S')=p_sequences order by schema_name,table_name loop
    if p_sequences then
      execute format('select jsonb_build_object(''last_value'',s.last_value,''log_cnt'',s.log_cnt,''is_called'',s.is_called) from %I.%I s',
        t.schema_name,t.table_name) into rows;
    else
      execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]''::jsonb) from %I.%I r',
        t.schema_name,t.table_name) into rows;
    end if;
    result:=result||jsonb_build_object(t.schema_name||'.'||t.table_name,rows);
  end loop;
  return result;
end;
$$;
create function pg_temp.metadata() returns jsonb language sql security definer set search_path='' as $$
  select jsonb_agg(x order by x::text) from (
    select jsonb_build_array('relation',c.oid,c.relowner,c.relacl,c.relrowsecurity,c.relforcerowsecurity) x
    from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname in ('public','economics_v2','group_feed_integrity','auth')
    union all select jsonb_build_array('function',p.oid,p.proowner,p.proacl,pg_get_functiondef(p.oid))
    from pg_proc p join pg_namespace n on n.oid=p.pronamespace where p.prokind='f'
      and n.nspname in ('public','economics_v2','group_feed_integrity')
    union all select jsonb_build_array('constraint',c.oid,pg_get_constraintdef(c.oid))
    from pg_constraint c join pg_namespace n on n.oid=c.connamespace where n.nspname in ('public','economics_v2','group_feed_integrity')
    union all select jsonb_build_array('trigger',t.oid,pg_get_triggerdef(t.oid),t.tgenabled)
    from pg_trigger t join pg_class c on c.oid=t.tgrelid join pg_namespace n on n.oid=c.relnamespace
      where n.nspname in ('public','economics_v2','group_feed_integrity','auth')
    union all select jsonb_build_array('policy',p.oid,p.polname,p.polcmd,p.polpermissive,p.polroles,
      pg_get_expr(p.polqual,p.polrelid),pg_get_expr(p.polwithcheck,p.polrelid))
    from pg_policy p join pg_class c on c.oid=p.polrelid join pg_namespace n on n.oid=c.relnamespace
      where n.nspname in ('public','economics_v2','group_feed_integrity','auth')
    union all select jsonb_build_array('index',i.indexrelid,pg_get_indexdef(i.indexrelid),i.indisvalid)
    from pg_index i join pg_class c on c.oid=i.indrelid join pg_namespace n on n.oid=c.relnamespace
      where n.nspname in ('public','economics_v2','group_feed_integrity','auth')
  ) q;
$$;
create function pg_temp.observe() returns trigger language plpgsql security invoker set search_path='' as $$
begin
  if current_setting('final_sale.observe',true)='on' then
    perform nextval('pg_temp.attempted_dml');
    raise exception using errcode='ZX831',message='Final sale replay/refusal attempted DML';
  end if;
  return null;
end;
$$;
do $observers$
declare t record;
begin
  execute format('grant usage on schema %I to authenticated,anon,service_role',pg_my_temp_schema()::regnamespace::text);
  for t in select * from pg_temp.watched where relkind<>'S' loop
    execute format('create trigger final_sale_observer before insert or update or delete or truncate on %I.%I
      for each statement execute function pg_temp.observe()',t.schema_name,t.table_name);
  end loop;
end;
$observers$;
-- Dynamic call text contains safely quoted LITERALS, never PL/pgSQL variable names.
create function pg_temp.call_sql(p_op uuid,p_patch jsonb default '{}') returns text
language sql security invoker set search_path='' as $$
  select format('select economics_v2.record_group_meat_sale_individual_closing(%L::uuid,%L::uuid,%L::uuid,%L::uuid,%L::date,%L::numeric,%L::numeric,%L::uuid,%L::text)',
    b->>'farm',p_op,b->>'period',b->>'animal',b->>'day',b->>'kg',b->>'amount',b->>'reason',b->>'notes')
  from (select jsonb_build_object('farm',i.farm_a,'period',i.period_id,'animal',i.last_animal,
    'day',i.sold_on,'kg',50,'amount',300,'reason',i.reason,'notes',null)||p_patch b from pg_temp.ids i) q;
$$;
create function pg_temp.batch_sql() returns text language sql security invoker set search_path='' as $$
  select format('select economics_v2.record_group_meat_sale_nonclosing(%L::uuid,%L::uuid,%L::uuid,%L::uuid[],%L::date,150::numeric,900::numeric,%L::uuid,null::text)',
    farm_a,batch_op,period_id,array[animal_a,animal_b]::text,sold_on,reason) from pg_temp.ids;
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_code text default null,
  p_field text default null,p_entity uuid default null) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare b jsonb; q jsonb; attempt record; r jsonb; st text; detail text;
begin
  b:=pg_temp.state(); q:=pg_temp.state(true); select * into attempt from pg_temp.attempted_dml;
  perform set_config('final_sale.observe','on',true);
  begin execute p_sql into r;
  exception when others then
    if p_state is null then raise; end if;
    get stacked diagnostics st=returned_sqlstate,detail=pg_exception_detail;
  end;
  perform set_config('final_sale.observe','off',true);
  perform pg_temp.check_true(pg_temp.state()=b and pg_temp.state(true)=q,'refusal/replay: every business row and sequence unchanged');
  perform pg_temp.check_true((select s.last_value=attempt.last_value and s.log_cnt=attempt.log_cnt
    and s.is_called=attempt.is_called from pg_temp.attempted_dml s),'no zero-row or swallowed DML attempt');
  if p_state is null then perform pg_temp.check_true(r is not null,'actual replay result');
  else
    perform pg_temp.check_true(st=p_state,'expected SQLSTATE '||p_state||': '||p_sql);
    if p_code is not null then
      perform pg_temp.check_true(detail::jsonb=jsonb_build_object('contract_version','group-economics.forward.v3',
        'code',p_code,'field',p_field,'entity_id',p_entity),'exact4 typed error');
    end if;
  end if;
  return r;
end;
$$;
grant select on ids to authenticated,anon,service_role;
grant insert on assertions to authenticated,anon,service_role;
grant select,usage on sequence attempted_dml to authenticated,anon,service_role;
revoke all on function pg_temp.state(boolean),pg_temp.metadata() from public;
grant execute on function pg_temp.state(boolean) to authenticated,anon,service_role;
-- Independent typed timestamp normalization; never hash a timezone-rendered text cast.
create function pg_temp.source_digest(p_sale uuid,p_batch boolean) returns text
language sql stable security invoker set search_path='' as $$
  select encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object(
    'digest_version',case when p_batch then 'group-meat-sale-source.v1' else 'group-meat-sale-individual-source.v1' end,
    'sale',to_jsonb(s)||jsonb_build_object('created_at',to_char(s.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'baja',to_jsonb(b)||jsonb_build_object('created_at',to_char(b.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')),
    'binding',(to_jsonb(x)-'source_digest')||jsonb_build_object('created_at',to_char(x.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')))
    ||jsonb_build_object(case when p_batch then 'dispositions' else 'disposition' end,
      case when p_batch then lineage.rows else lineage.rows->0 end))::text,'UTF8')),'hex')
  from public.venta_animal s join public.bajas_animales b on b.id=s.baja_id
  join economics_v2.group_period_sale_bindings x on x.sale_id=s.id
  cross join lateral (select jsonb_agg(jsonb_build_object('animal_id',e.animal_id,'membership',to_jsonb(m),
    'event',to_jsonb(e)||jsonb_build_object('created_at',to_char(e.created_at at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"')))
    order by e.animal_id) rows from economics_v2.group_occupancy_events e
    join economics_v2.group_occupancy_memberships m on m.id=e.membership_id where e.sale_id=s.id) lineage where s.id=p_sale;
$$;
create function pg_temp.position_gap(p_before jsonb,p_stage text) returns void
language plpgsql security invoker set search_path='' as $$
declare a jsonb:=pg_temp.state(true); k text:='economics_v2.group_economics_event_position_seq'; n bigint;
begin
  n:=(p_before->k->>'last_value')::bigint;
  perform pg_temp.check_true(a-k=p_before-k and (a->k->>'last_value')::bigint=n+1 and (a->k->>'is_called')::boolean,
    'exact ONE issued position, other sequences unchanged: '||p_stage);
  insert into pg_temp.gaps values(p_stage,n,n+1);
end;
$$;
-- All permitted deltas are fully checked by assert_close BEFORE normalization.
create function pg_temp.normalized(p_r jsonb) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare live jsonb:=pg_temp.state(); base jsonb; t text; rows jsonb; f record;
begin
  select b.rows into base from pg_temp.baseline b; select * into f from pg_temp.ids;
  foreach t in array array['public.animales','economics_v2.group_occupancy_memberships',
    'economics_v2.group_animal_acquisition_basis','economics_v2.group_occupancy_periods','economics_v2.group_period_feed_allocations','group_feed_integrity.fences'] loop
    select jsonb_agg(coalesce((select o from jsonb_array_elements(base->t) o where
      case when t='public.animales' then o->>'id'=x->>'id' and x->>'id'=f.last_animal::text
        when t in('economics_v2.group_occupancy_memberships','economics_v2.group_animal_acquisition_basis')
          then o->>'animal_id'=x->>'animal_id' and x->>'animal_id'=f.last_animal::text
        when t='economics_v2.group_occupancy_periods' then o->>'id'=x->>'id' and x->>'id'=f.period_id::text
        when t='economics_v2.group_period_feed_allocations' then o->>'id'=x->>'id' and x->>'period_id'=f.period_id::text
        else o->>'scope'=x->>'scope' and o->>'entity_id'=x->>'entity_id'
          and ((x->>'scope'='purpose' and x->>'entity_id'=f.meat::text) or (x->>'scope'='group' and x->>'entity_id'=f.group_a::text)) end),x))
      into rows from jsonb_array_elements(live->t) x;
    select jsonb_agg(x order by x::text) into rows from jsonb_array_elements(rows) x;
    live:=jsonb_set(live,array[t],rows);
  end loop;
  foreach t in array array['public.venta_animal','public.bajas_animales','economics_v2.group_period_sale_bindings',
    'economics_v2.group_occupancy_events','economics_v2.group_occupancy_operations','economics_v2.group_meat_snapshots'] loop
    select coalesce(jsonb_agg(x order by x::text),'[]'::jsonb) into rows from jsonb_array_elements(live->t) x where not case t
      when 'public.venta_animal' then x->>'id'=p_r->>'sale_id' when 'public.bajas_animales' then x->>'id'=p_r->>'baja_id'
      when 'economics_v2.group_period_sale_bindings' then x->>'sale_id'=p_r->>'sale_id'
      when 'economics_v2.group_occupancy_events' then x->>'id'=p_r->'disposition'->>'exit_event_id'
      when 'economics_v2.group_meat_snapshots' then x->>'id'=p_r->>'snapshot_id'
      else x->>'operation_id'=p_r->>'operation_id' and x->>'granja_id'=f.farm_a::text end;
    live:=jsonb_set(live,array[t],rows);
  end loop;
  return live;
end;
$$;
create function pg_temp.assert_close(p_r jsonb,p_actor uuid,p_op uuid) returns void
language plpgsql security invoker set search_path='' as $$
declare f record; s public.venta_animal%rowtype; b public.bajas_animales%rowtype; e economics_v2.group_occupancy_events%rowtype;
  m economics_v2.group_occupancy_memberships%rowtype; snap economics_v2.group_meat_snapshots%rowtype;
  x economics_v2.group_period_sale_bindings%rowtype; base jsonb; expected jsonb; metrics jsonb; d jsonb; h text; card jsonb; pos bigint;
begin
  select * into f from pg_temp.ids; select z.rows into base from pg_temp.baseline z;
  select * into strict s from public.venta_animal where id=(p_r->>'sale_id')::uuid;
  select * into strict b from public.bajas_animales where id=s.baja_id;
  select * into strict x from economics_v2.group_period_sale_bindings where sale_id=s.id;
  select * into strict e from economics_v2.group_occupancy_events where id=(p_r->'disposition'->>'exit_event_id')::uuid;
  select * into strict m from economics_v2.group_occupancy_memberships where id=e.membership_id;
  select * into strict snap from economics_v2.group_meat_snapshots where id=(p_r->>'snapshot_id')::uuid;
  pos:=(p_r->>'event_position')::bigint;
  perform pg_temp.check_true(row(s.granja_id,s.grupo_id,s.tipo_animal_id,s.animal_id,s.fecha_venta,s.precio,s.peso,
    s.created_by,s.baja_id,s.record_kind,s.quantity,s.total_amount) is not distinct from
    row(f.farm_a,f.group_a,f.type_a,f.last_animal,f.sold_on,null::numeric,50::numeric,p_actor,b.id,'individual',1,300::numeric)
    and isfinite(s.created_at),'actual INDIVIDUAL sale of sole remaining animal, derived qty1/kg50/amount300');
  perform pg_temp.check_true(row(b.granja_id,b.tipo_animal_id,b.razon_baja_id,b.fecha_baja,b.cantidad_animales,b.importe_total,b.notas,b.created_by)
    is not distinct from row(f.farm_a,f.type_a,f.reason,f.sold_on,1,300::numeric,null::text,p_actor) and isfinite(b.created_at),
    'actual matching baja is fiscal linkage, NEVER additional revenue');
  perform pg_temp.check_true(row(x.granja_id,x.period_id,x.record_kind,x.quantity,x.saleable_kg,x.total_amount)
    is not distinct from row(f.farm_a,f.period_id,'individual',1,50::numeric,300::numeric)
    and isfinite(x.created_at) and x.source_digest=pg_temp.source_digest(s.id,false),'actual individual binding/full-row independent digest');
  perform pg_temp.check_true(row(e.granja_id,e.period_id,e.animal_id,e.event_position,e.effective_on,e.action,e.operation_id,e.sale_id,e.basis_transfer_id)
    is not distinct from row(f.farm_a,f.period_id,f.last_animal,pos,f.sold_on,'exit',p_op,s.id,null::uuid)
    and e.reason=economics_v2.canonical_group_request(jsonb_build_object('provenance_version','group-individual-sale-disposition.v1',
      'sale_id',s.id,'baja_id',b.id,'period_id',f.period_id,'animal_id',f.last_animal))::text and isfinite(e.created_at)
    and (select count(*)=1 from economics_v2.group_occupancy_events where operation_id=p_op or sale_id=s.id),'single actual exit/manifest/sale/position');
  perform pg_temp.check_true(exists(select 1 from public.animales a cross join lateral (select z o from jsonb_array_elements(base->'public.animales') z
    where z->>'id'=a.id::text) q where a.id=f.last_animal and to_jsonb(a)-'updated_at'=(o||jsonb_build_object('activo',false,'baja_id',b.id))-'updated_at')
    and exists(select 1 from jsonb_array_elements(base->'economics_v2.group_occupancy_memberships') o where o->>'id'=m.id::text
      and to_jsonb(m)=o||jsonb_build_object('end_position',pos,'position_span',int8range(m.start_position,pos,'[)')))
    and m.animal_id=f.last_animal and m.period_id=f.period_id and m.granja_id=f.farm_a and pos>m.start_position,'exact animal/member deltas');
  perform pg_temp.check_true(exists(select 1 from economics_v2.group_animal_acquisition_basis a cross join lateral
    (select z o from jsonb_array_elements(base->'economics_v2.group_animal_acquisition_basis') z where z->>'animal_id'=a.animal_id::text) q
    where a.animal_id=f.last_animal and to_jsonb(a)=o||jsonb_build_object('remaining_basis',0,'status','disposed',
      'current_account_kind','disposed','current_period_id',null,'disposed_event_id',e.id,'version',1)),'captured100 disposed0/version1 without negative entry');
  perform pg_temp.check_true(exists(select 1 from economics_v2.group_occupancy_periods p cross join lateral
    (select z o from jsonb_array_elements(base->'economics_v2.group_occupancy_periods') z where z->>'id'=p.id::text) q
    where p.id=f.period_id and to_jsonb(p)=o||jsonb_build_object('closed_on',f.sold_on,'end_position',pos,
      'position_span',int8range(p.start_position,pos,'[)')))
    and (select count(*)=3 and bool_and(end_position is not null) from economics_v2.group_occupancy_memberships where period_id=f.period_id),
    'REAL Group closure at individual exit boundary; all three historical members ended');
  perform pg_temp.check_true((select count(*)=1 and bool_and(isfinite(a.finalized_at) and a.finalized_at is not null
    and a.updated_at=a.finalized_at and to_jsonb(a)-'finalized_at'-'updated_at'=o-'finalized_at'-'updated_at')
    from economics_v2.group_period_feed_allocations a cross join lateral (select z o from jsonb_array_elements(
      base->'economics_v2.group_period_feed_allocations') z where z->>'id'=a.id::text) q where a.period_id=f.period_id)
    and exists(select 1 from public.mezcla z where z.id=f.mixture and group_feed_integrity.is_closed_feed_history(z)),
    'actual feed finalization, captured source/version/cost retained and qualified closed H');
  metrics:='{"animal_count":3,"active_animal_count":0,"exited_animal_count":3,"sold_animal_count":3,"feed_source_count":1,"feed_kg_total":3,"feed_cost":100,"acquisition_cost":300,"direct_expense_total":50,"sale_count":2,"saleable_kg":200,"animal_sale_revenue":1200,"total_cost":450,"profit":750,"realized_price_per_kg":6,"break_even_kg":75,"balance_per_animal":250}';
  perform pg_temp.check_true(snap.period_id=f.period_id and snap.granja_id=f.farm_a and isfinite(snap.created_at)
    and snap.snapshot_version='group-meat-snapshot.forward.v3'
    and snap.payload=jsonb_build_object('group_name','Final Group '||f.group_a,'purpose_code','carne','metrics',metrics)
    and (select count(*)=1 from economics_v2.group_meat_snapshots where period_id=f.period_id)
    and economics_v2.calculate_group_period_live_metrics(f.farm_a,f.period_id)=metrics,
    'independent literal17: acquisition300/feed100/expense50/cost450/revenue1200 NOT2400/profit750');
  d:=jsonb_build_object('animal_id',f.last_animal,'membership_id',m.id,'exit_event_id',e.id,'basis_before',100,'basis_after',0,'state_version',1);
  expected:=jsonb_build_object('contract_version','group-economics.forward.v3','receipt_version','group-meat-sale-individual-closing.v1',
    'operation_id',p_op,'sale_id',s.id,'baja_id',b.id,'period_id',f.period_id,'group_id',f.group_a,'animal_id',f.last_animal,
    'disposition',d,'sold_on',f.sold_on,'event_position',pos,'record_kind','individual','quantity',1,'saleable_kg',50,'total_amount',300,
    'source_digest',pg_temp.source_digest(s.id,false),'source_status','closed','snapshot_id',snap.id,'replayed',false);
  h:=encode(sha256(convert_to(economics_v2.canonical_group_request(jsonb_build_object('contract_version','group-economics.forward.v3',
    'operation_domain','group-meat-sale-individual-closing.v1','granja_id',f.farm_a,'actor_id',p_actor,'operation_id',p_op,
    'request',jsonb_build_object('period_id',f.period_id,'animal_id',f.last_animal,'sold_on',f.sold_on,'saleable_kg',50,
      'total_amount',300,'razon_baja_id',f.reason,'notes',null)))::text,'UTF8')),'hex');
  perform pg_temp.check_true(p_r=expected and (select result=expected and payload_hash=h and event_position=pos
    from economics_v2.group_occupancy_operations where granja_id=f.farm_a and operation_id=p_op),'exact19 receipt/exact6 disposition/actor-bound request hash');
  select item into strict card from jsonb_array_elements(economics_v2.list_group_economics_impl(f.farm_a,50,null,null,null)->'items') item
    where item->>'period_id'=f.period_id::text;
  perform pg_temp.check_true(card->>'status'='closed' and card->>'metrics_source'='snapshot'
    and card->>'snapshot_id'=snap.id::text and card->>'metrics_version'=snap.snapshot_version
    and card->'metrics'=metrics and card->'group_name'=snap.payload->'group_name','actual CLOSED reader uses frozen snapshot');
  perform pg_temp.check_true(not exists(select 1 from jsonb_array_elements(base->'group_feed_integrity.fences') o
    where not exists(select 1 from group_feed_integrity.fences z where z.scope=o->>'scope' and z.entity_id::text=o->>'entity_id'
      and z.revision>=(o->>'revision')::bigint)),'fence identities retained and revisions never rewind');
  perform pg_temp.check_true(pg_temp.normalized(p_r)=base,'ONLY independently verified final-sale/closure deltas; old batch, entries, legacy and unrelated FULL rows intact');
end;
$$;
create function pg_temp.late_fault() returns trigger language plpgsql security invoker set search_path='' as $$
declare mode text:=current_setting('final_sale.fault',true); f record; sale public.venta_animal%rowtype; pos bigint;
begin
  if mode is null or mode='off' then return null; end if;
  if (tg_table_name='venta_animal' and mode<>'sale') or (tg_table_name='group_animal_acquisition_basis' and mode<>'disposition')
    or (tg_table_name='group_period_feed_allocations' and mode<>'feed') or (tg_table_name='group_meat_snapshots' and mode<>'snapshot')
    or (tg_table_name='group_occupancy_operations' and mode<>'completion') then return null; end if;
  select * into f from pg_temp.ids;
  -- Separate branch: other trigger row types have no operation_id/result fields.
  if tg_table_name='group_occupancy_operations' then
    if new.operation_id<>f.editor_op or not(new.result ? 'receipt_version') then return null; end if;
  end if;
  select * into strict sale from public.venta_animal where granja_id=f.farm_a and animal_id=f.last_animal and record_kind='individual';
  perform pg_temp.check_true(sale.quantity=1 and sale.peso=50 and sale.total_amount=300 and exists(select 1 from public.bajas_animales b
    where b.id=sale.baja_id and b.cantidad_animales=1 and b.importe_total=300),'fault sees actual persisted individual sale AND prior baja');
  if mode<>'sale' then
    select event_position into strict pos from economics_v2.group_occupancy_events where operation_id=f.editor_op and animal_id=f.last_animal;
    perform pg_temp.check_true(exists(select 1 from public.animales where id=f.last_animal and activo=false and baja_id=sale.baja_id)
      and exists(select 1 from economics_v2.group_occupancy_memberships where animal_id=f.last_animal and end_position=pos)
      and exists(select 1 from economics_v2.group_animal_acquisition_basis where animal_id=f.last_animal and status='disposed'
        and remaining_basis=0 and version=1),'fault sees actual disposition/animal/member/basis storage');
    if mode='feed' then
      perform pg_temp.check_true(old.finalized_at is null and new.finalized_at is not null
        and exists(select 1 from economics_v2.group_period_feed_allocations where id=new.id and finalized_at=new.finalized_at)
        and exists(select 1 from economics_v2.group_occupancy_periods where id=f.period_id and end_position is null)
        and not exists(select 1 from economics_v2.group_meat_snapshots where period_id=f.period_id),'AFTER actual feed finalization while OPEN');
    elsif mode in('snapshot','completion') then
      perform pg_temp.check_true(exists(select 1 from economics_v2.group_occupancy_periods where id=f.period_id and end_position=pos and closed_on=f.sold_on)
        and exists(select 1 from economics_v2.group_period_feed_allocations where period_id=f.period_id and finalized_at is not null)
        and exists(select 1 from economics_v2.group_meat_snapshots where period_id=f.period_id
          and snapshot_version='group-meat-snapshot.forward.v3' and payload->'metrics'->'animal_sale_revenue'='1200'::jsonb),
        'AFTER actual closure/feed/snapshot storage');
    end if;
  end if;
  if mode='completion' then perform pg_temp.assert_close(new.result,f.editor,f.editor_op);
  else perform pg_temp.check_true(exists(select 1 from economics_v2.group_occupancy_operations
    where operation_id=f.editor_op and result='{}'::jsonb),'business receipt remains incomplete until LAST'); end if;
  raise exception using errcode='ZL831',message='Final individual sale AFTER storage: '||mode;
end;
$$;
create trigger final_sale_sale_fault after insert on public.venta_animal for each row execute function pg_temp.late_fault();
create trigger final_sale_disposition_fault after update on economics_v2.group_animal_acquisition_basis for each row execute function pg_temp.late_fault();
create trigger final_sale_feed_fault after update on economics_v2.group_period_feed_allocations for each row execute function pg_temp.late_fault();
create trigger final_sale_snapshot_fault after insert on economics_v2.group_meat_snapshots for each row execute function pg_temp.late_fault();
create trigger final_sale_completion_fault after insert or update on economics_v2.group_occupancy_operations for each row execute function pg_temp.late_fault();
create temp table baseline as select pg_temp.state() rows,pg_temp.metadata() metadata;
-- Check real batch result against the independently computed full-row oracle BEFORE RED.
do $source$
declare f record; r jsonb;
begin
  select * into f from pg_temp.ids; select result into strict r from pg_temp.receipts where label='batch';
  perform pg_temp.check_true(r->>'receipt_version'='group-meat-sale-batch.v1' and r->>'source_status'='open'
    and r->'snapshot_id'='null'::jsonb and r->'quantity'='2'::jsonb and jsonb_array_length(r->'dispositions')=2
    and r->>'source_digest'=pg_temp.source_digest((r->>'sale_id')::uuid,true)
    and pg_temp.checked(pg_temp.batch_sql())=r||'{"replayed":true}'::jsonb,'qualified REAL original batch receipt/source/replay');
  perform pg_temp.check_true(economics_v2.calculate_group_period_live_metrics(f.farm_a,f.period_id)=
    '{"animal_count":3,"active_animal_count":1,"exited_animal_count":2,"sold_animal_count":2,"feed_source_count":1,"feed_kg_total":3,"feed_cost":100,"acquisition_cost":300,"direct_expense_total":50,"sale_count":1,"saleable_kg":150,"animal_sale_revenue":900,"total_cost":450,"profit":450,"realized_price_per_kg":6,"break_even_kg":75,"balance_per_animal":150}'::jsonb
    and exists(select 1 from public.animales where id=f.last_animal and activo and baja_id is null)
    and exists(select 1 from economics_v2.group_occupancy_periods where id=f.period_id and end_position is null and closed_on is null)
    and exists(select 1 from economics_v2.group_period_feed_allocations where period_id=f.period_id and finalized_at is null)
    and not exists(select 1 from economics_v2.group_meat_snapshots where period_id=f.period_id),'real3 -> batch2 -> sole ACTIVE1, OPEN/unfinalized/no snapshot');
end;
$source$;
do $owner$
declare f record; r jsonb; q jsonb; verified boolean:=false; msg text; timezone text:=current_setting('TimeZone'); alternate text; stamp text;
begin
  select * into f from pg_temp.ids; q:=pg_temp.state(true);
  begin
    -- FIRST named new-function call. Missing function 42883 is NOT caught by sentinel.
    r:=economics_v2.record_group_meat_sale_individual_closing(p_granja_id=>f.farm_a,p_operation_id=>f.owner_op,
      p_period_id=>f.period_id,p_animal_id=>f.last_animal,p_sold_on=>f.sold_on,p_saleable_kg=>50::numeric,
      p_total_amount=>300::numeric,p_razon_baja_id=>f.reason,p_notes=>null::text);
    perform pg_temp.assert_close(r,f.owner_a,f.owner_op);
    perform pg_temp.check_true(pg_temp.checked(pg_temp.call_sql(f.owner_op))=r||'{"replayed":true}'::jsonb,'owner exact replay after REAL closure');
    perform pg_temp.check_true(pg_temp.checked(pg_temp.batch_sql())=(select result||'{"replayed":true}'::jsonb from pg_temp.receipts where label='batch'),
      'original batch replay after REAL individual closure keeps original OPEN/null-snapshot receipt');
    select to_jsonb(s)->>'created_at' into stamp from public.venta_animal s where s.id=(r->>'sale_id')::uuid;
    select name into strict alternate from pg_timezone_names where utc_offset<>make_interval(secs=>extract(timezone from current_timestamp)::double precision)
      and (current_timestamp at time zone name)::date=f.sold_on order by name limit 1;
    perform set_config('TimeZone',alternate,true);
    perform pg_temp.check_true((select to_jsonb(s)->>'created_at'<>stamp from public.venta_animal s where s.id=(r->>'sale_id')::uuid)
      and pg_temp.source_digest((r->>'sale_id')::uuid,false)=r->>'source_digest'
      and (select pg_temp.source_digest((result->>'sale_id')::uuid,true)=result->>'source_digest' from pg_temp.receipts where label='batch'),
      'different stored timestamp presentation, identical independent UTC digests for BOTH sales');
    perform pg_temp.check_true(pg_temp.checked(pg_temp.call_sql(f.owner_op))=r||'{"replayed":true}'::jsonb
      and pg_temp.checked(pg_temp.batch_sql())=(select result||'{"replayed":true}'::jsonb from pg_temp.receipts where label='batch'),
      'BOTH actually stored receipts replay unchanged under another TimeZone after closure');
    perform set_config('TimeZone',timezone,true); set constraints all immediate; set constraints all deferred;
    verified:=true; raise exception using errcode='ZO831',message='Restore fully verified owner close';
  exception when sqlstate 'ZO831' then
    get stacked diagnostics msg=message_text;
    if not verified or msg<>'Restore fully verified owner close' then raise; end if;
  end;
  perform pg_temp.check_true(verified and current_setting('TimeZone')=timezone and pg_temp.state()=(select b.rows from pg_temp.baseline b),
    'owner positive fully proved BEFORE sentinel rollback; prior real batch preserved');
  perform pg_temp.position_gap(q,'verified_owner_positive_rollback');
end;
$owner$;
do $refusals$
declare f record; c record; sql text; b jsonb; q jsonb; batch jsonb; allocation uuid;
begin
  select * into f from pg_temp.ids; sql:=pg_temp.call_sql(f.editor_op); perform pg_temp.jwt(f.editor);
  select result into batch from pg_temp.receipts where label='batch';
  select id into strict allocation from economics_v2.group_period_feed_allocations where period_id=f.period_id;
  for c in select patch,field,entity from (values
    ('{"day":null}'::jsonb,'sold_on',f.period_id),('{"day":"infinity"}','sold_on',f.period_id),
    (jsonb_build_object('day',f.sold_on+1),'sold_on',f.period_id),(jsonb_build_object('day',f.sold_on-5),'sold_on',f.period_id),
    (jsonb_build_object('day',f.sold_on-1),'sold_on',f.period_id), -- BEFORE the real historical sale.
    ('{"kg":null}','saleable_kg',f.period_id),('{"kg":0}','saleable_kg',f.period_id),('{"kg":-1}','saleable_kg',f.period_id),
    ('{"kg":"NaN"}','saleable_kg',f.period_id),('{"kg":"Infinity"}','saleable_kg',f.period_id),('{"kg":"-Infinity"}','saleable_kg',f.period_id),
    ('{"amount":null}','total_amount',f.period_id),('{"amount":-1}','total_amount',f.period_id),('{"amount":"NaN"}','total_amount',f.period_id),
    ('{"amount":"Infinity"}','total_amount',f.period_id),('{"amount":"-Infinity"}','total_amount',f.period_id),
    ('{"period":null}','period_id',null::uuid),('{"animal":null}','animal_id',null::uuid),('{"reason":null}','razon_baja_id',null::uuid)
  ) z(patch,field,entity) loop perform pg_temp.checked(pg_temp.call_sql(f.editor_op,c.patch),'22023','invalid_request',c.field,c.entity); end loop;
  perform pg_temp.checked(pg_temp.call_sql(null),'22023','invalid_request','operation_id',null);
  perform pg_temp.checked(pg_temp.call_sql(f.editor_op,'{"farm":null}'),'22023','invalid_request','granja_id',null);
  for c in select patch,field,entity from (values
    (jsonb_build_object('animal',f.missing_id),'animal_id',f.missing_id),(jsonb_build_object('animal',f.foreign_animal),'animal_id',f.foreign_animal),
    (jsonb_build_object('period',f.missing_id),'period_id',f.missing_id),(jsonb_build_object('reason',f.missing_id),'razon_baja_id',f.missing_id),
    (jsonb_build_object('reason',f.foreign_reason),'razon_baja_id',f.foreign_reason),(jsonb_build_object('farm',f.farm_b),'granja_id',f.farm_b)
  ) z(patch,field,entity) loop perform pg_temp.checked(pg_temp.call_sql(f.editor_op,c.patch),'42501','forbidden',c.field,c.entity); end loop;
  perform pg_temp.checked(pg_temp.call_sql(f.editor_op,jsonb_build_object('period',f.control_period,'animal',f.control_a)),
    '23514','period_close_unfinalized_facts','period_id',f.control_period);
  for c in select * from (values
    ('disabled','42501','forbidden','granja_id',f.farm_a),('revoked_editor','42501','forbidden','granja_id',f.farm_a),
    ('inactive_animal','23514','invariant_violation','animal_id',f.last_animal),('inactive_reason','22023','invalid_request','razon_baja_id',f.reason),
    ('nonincome_reason','22023','invalid_request','razon_baja_id',f.reason),('missing_entry','23514','invariant_violation','animal_id',f.last_animal),
    ('basis_drift','23514','invariant_violation','animal_id',f.last_animal),('historical_basis','23514','invariant_violation','animal_id',f.animal_a),
    ('historical_entry','23514','invariant_violation','animal_id',f.animal_a),('batch_incomplete','23514','invariant_violation','operation_id',f.batch_op),
    ('batch_version','23514','invariant_violation','operation_id',f.batch_op),('batch_hash','23514','invariant_violation','operation_id',f.batch_op),
    ('batch_disposition','23514','invariant_violation','operation_id',f.batch_op),('batch_digest','23514','invariant_violation','operation_id',f.batch_op),
    ('batch_sale','23514','invariant_violation','operation_id',f.batch_op),('batch_timestamp','23514','invariant_violation','operation_id',f.batch_op),
    ('batch_baja','23514','invariant_violation','operation_id',f.batch_op),('batch_member','23514','invariant_violation','operation_id',f.batch_op),
    ('missing_allocation','23514','period_close_unfinalized_facts','period_id',f.period_id),('unbound_sale','23514','period_close_unfinalized_facts','period_id',f.period_id),
    ('expense_date','23514','period_close_unfinalized_facts','period_id',f.period_id),
    ('feed_digest','23514','invariant_violation','allocation_id',allocation),('feed_source_cost','23514','invariant_violation','allocation_id',allocation)
  ) z(mode,state,code,field,entity) loop
    b:=pg_temp.state(); q:=pg_temp.state(true);
    begin
      case c.mode
        when 'disabled' then update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a;
        when 'revoked_editor' then update public.miembros_granja set rol='viewer' where granja_id=f.farm_a and user_id=f.editor;
        when 'inactive_animal' then update public.animales set activo=false where id=f.last_animal;
        when 'inactive_reason' then update public.cat_razon_baja set activo=false where id=f.reason;
        when 'nonincome_reason' then update public.cat_razon_baja set genera_ingreso=false where id=f.reason;
        when 'missing_entry' then delete from economics_v2.group_acquisition_basis_entries where animal_id=f.last_animal;
        when 'basis_drift' then update economics_v2.group_animal_acquisition_basis set remaining_basis=99 where animal_id=f.last_animal;
        when 'historical_basis' then update economics_v2.group_animal_acquisition_basis set source_cost=99 where animal_id=f.animal_a;
        when 'historical_entry' then delete from economics_v2.group_acquisition_basis_entries where animal_id=f.animal_a;
        when 'batch_incomplete' then update economics_v2.group_occupancy_operations set result='{}' where operation_id=f.batch_op;
        when 'batch_version' then update economics_v2.group_occupancy_operations set result=result||'{"receipt_version":"wrong"}' where operation_id=f.batch_op;
        when 'batch_hash' then update economics_v2.group_occupancy_operations set payload_hash=repeat('0',64) where operation_id=f.batch_op;
        when 'batch_disposition' then update economics_v2.group_occupancy_operations set result=jsonb_set(result,'{dispositions,0,basis_before}','99') where operation_id=f.batch_op;
        when 'batch_digest' then update economics_v2.group_period_sale_bindings set source_digest=repeat('0',64) where sale_id=(batch->>'sale_id')::uuid;
        when 'batch_sale' then update public.venta_animal set total_amount=901 where id=(batch->>'sale_id')::uuid;
        when 'batch_timestamp' then update public.venta_animal set created_at=created_at+interval '1 microsecond' where id=(batch->>'sale_id')::uuid;
        when 'batch_baja' then update public.bajas_animales set notas='tampered' where id=(batch->>'baja_id')::uuid;
        when 'batch_member' then update economics_v2.group_occupancy_memberships set end_position=end_position+1 where animal_id=f.animal_a;
        when 'missing_allocation' then delete from economics_v2.group_period_feed_allocations where id=allocation;
        when 'unbound_sale' then insert into public.venta_animal(granja_id,grupo_id,tipo_animal_id,animal_id,fecha_venta,record_kind,quantity,peso,total_amount)
          values(f.farm_a,f.group_a,f.type_a,f.last_animal,f.sold_on,'individual',1,1,1);
        when 'feed_digest' then update economics_v2.group_period_feed_allocations set source_digest=repeat('0',64) where id=allocation;
        when 'feed_source_cost' then update public.comida set precio=101 where id in(select comida_id from public.mezcla_comida where mezcla_id=f.mixture);
        when 'expense_date' then update economics_v2.group_period_expenses set occurred_on=f.sold_on-5 where period_id=f.period_id;
      end case;
      perform pg_temp.checked(sql,c.state,c.code,c.field,c.entity);
      raise exception using errcode='ZR831',message='Restore isolated refusal';
    exception when sqlstate 'ZR831' then null;
    end;
    perform pg_temp.check_true(pg_temp.state()=b and pg_temp.state(true)=q,'full tamper/negative setup restored: '||c.mode);
  end loop;
  for c in select unnest(array[f.viewer,f.owner_b,f.outsider,null::uuid]) actor loop
    perform pg_temp.jwt(c.actor); perform pg_temp.checked(sql,'42501','forbidden','granja_id',f.farm_a);
  end loop;
  perform pg_temp.jwt(f.owner_a);
  set local role authenticated; perform pg_temp.checked(sql,'42501'); reset role;
  set local role anon; perform pg_temp.checked(sql,'42501'); reset role;
  set local role service_role; perform pg_temp.checked(sql,'42501'); reset role;
end;
$refusals$;
do $editor$
declare f record; mode text; b jsonb; q jsonb; r jsonb; st text; msg text;
begin
  select * into f from pg_temp.ids; perform pg_temp.jwt(f.editor);
  foreach mode in array array['sale','disposition','feed','snapshot','completion'] loop
    b:=pg_temp.state(); q:=pg_temp.state(true); st:=null; msg:=null;
    perform set_config('final_sale.fault',mode,true);
    begin execute pg_temp.call_sql(f.editor_op) into r;
    exception when others then get stacked diagnostics st=returned_sqlstate,msg=message_text;
    end;
    perform set_config('final_sale.fault','off',true);
    perform pg_temp.check_true(st='ZL831' and msg='Final individual sale AFTER storage: '||mode,'reached exact AFTER-storage stage: '||mode);
    perform pg_temp.check_true(pg_temp.state()=b,'atomic WHOLE rollback preserves real prior batch and ALL business rows: '||mode);
    perform pg_temp.position_gap(q,mode); set constraints all immediate; set constraints all deferred;
  end loop;
  q:=pg_temp.state(true); execute pg_temp.call_sql(f.editor_op) into r;
  perform pg_temp.assert_close(r,f.editor,f.editor_op);
  perform pg_temp.position_gap(q,'editor_success');
  insert into pg_temp.receipts values('individual',r);
  set constraints all immediate; set constraints all deferred;
end;
$editor$;
do $replay_private_and_frozen$
declare f record; r jsonb; batch jsonb; c record; b jsonb; q jsonb; proc record; st text; msg text; item jsonb;
begin
  select * into f from pg_temp.ids; select result into r from pg_temp.receipts where label='individual';
  select result into batch from pg_temp.receipts where label='batch';
  perform pg_temp.check_true(pg_temp.checked(pg_temp.call_sql(f.editor_op,'{"kg":50.00,"amount":300.00}'))=r||'{"replayed":true}'::jsonb,
    'editor exact/numeric-scale replay after real closure, no business DML or sequence');
  for c in select patch from (values('{"notes":""}'::jsonb),('{"notes":" "}'),('{"kg":51}'),('{"amount":301}'),
    (jsonb_build_object('reason',f.other_reason)),(jsonb_build_object('period',f.missing_id)),
    (jsonb_build_object('animal',f.animal_a)),(jsonb_build_object('day',f.sold_on-1))) z(patch) loop
    perform pg_temp.checked(pg_temp.call_sql(f.editor_op,c.patch),'22023','operation_payload_conflict','operation_id',f.editor_op);
  end loop;
  perform pg_temp.checked(pg_temp.call_sql(f.batch_op),'22023','operation_payload_conflict','operation_id',f.batch_op);
  perform pg_temp.jwt(f.owner_a);
  perform pg_temp.checked(pg_temp.call_sql(f.editor_op),'22023','operation_payload_conflict','operation_id',f.editor_op);
  perform pg_temp.check_true(pg_temp.checked(pg_temp.batch_sql())=batch||'{"replayed":true}'::jsonb,'original actor batch replay after REAL closure');
  for c in select unnest(array[f.viewer,f.owner_b,f.outsider,null::uuid]) actor loop
    perform pg_temp.jwt(c.actor); perform pg_temp.checked(pg_temp.call_sql(f.editor_op),'42501','forbidden','granja_id',f.farm_a);
  end loop;
  perform pg_temp.jwt(f.editor);
  set local role authenticated; perform pg_temp.checked(pg_temp.call_sql(f.editor_op),'42501'); reset role;
  set local role anon; perform pg_temp.checked(pg_temp.call_sql(f.editor_op),'42501'); reset role;
  set local role service_role; perform pg_temp.checked(pg_temp.call_sql(f.editor_op),'42501'); reset role;
  for c in select unnest(array['disabled','revoked_editor','incomplete','receipt_version','receipt_snapshot','digest','stored_sale','stored_baja','stored_member']) mode loop
    b:=pg_temp.state(); q:=pg_temp.state(true);
    begin
      case c.mode
        when 'disabled' then update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a;
        when 'revoked_editor' then update public.miembros_granja set rol='viewer' where granja_id=f.farm_a and user_id=f.editor;
        when 'incomplete' then update economics_v2.group_occupancy_operations set result='{}' where operation_id=f.editor_op;
        when 'receipt_version' then update economics_v2.group_occupancy_operations set result=result||'{"receipt_version":"wrong"}' where operation_id=f.editor_op;
        when 'receipt_snapshot' then update economics_v2.group_occupancy_operations set result=jsonb_set(result,'{snapshot_id}',to_jsonb(f.missing_id)) where operation_id=f.editor_op;
        when 'digest' then update economics_v2.group_period_sale_bindings set source_digest=repeat('0',64) where sale_id=(r->>'sale_id')::uuid;
        when 'stored_sale' then update public.venta_animal set created_at=created_at+interval '1 microsecond' where id=(r->>'sale_id')::uuid;
        when 'stored_baja' then update public.bajas_animales set notas='tampered' where id=(r->>'baja_id')::uuid;
        when 'stored_member' then update economics_v2.group_occupancy_memberships set start_position=start_position+1 where animal_id=f.last_animal;
      end case;
      perform pg_temp.checked(pg_temp.call_sql(f.editor_op),case when c.mode in('disabled','revoked_editor') then '42501' else '23514' end,
        case when c.mode in('disabled','revoked_editor') then 'forbidden' else 'invariant_violation' end,
        case when c.mode in('disabled','revoked_editor') then 'granja_id' else 'operation_id' end,
        case when c.mode in('disabled','revoked_editor') then f.farm_a else f.editor_op end);
      raise exception using errcode='ZR831',message='Restore replay corruption';
    exception when sqlstate 'ZR831' then null;
    end;
    perform pg_temp.check_true(pg_temp.state()=b and pg_temp.state(true)=q,'replay tamper/auth restored: '||c.mode);
  end loop;
  perform pg_temp.checked(pg_temp.call_sql(gen_random_uuid()),'23514','closed_period_immutable','period_id',f.period_id);
  b:=pg_temp.state(); q:=pg_temp.state(true); st:=null;
  begin update economics_v2.group_meat_snapshots set payload='{}' where id=(r->>'snapshot_id')::uuid;
  exception when others then get stacked diagnostics st=returned_sqlstate,msg=message_text; end;
  perform pg_temp.check_true(st='23514' and msg='Group economics history is immutable' and pg_temp.state()=b and pg_temp.state(true)=q,
    'real snapshot cannot be rewritten, without disabling any guard');
  begin
    update public.grupos set nombre='Renamed after individual closure' where id=f.group_a;
    select x into strict item from jsonb_array_elements(economics_v2.list_group_economics_impl(f.farm_a,50,null,null,null)->'items') x
      where x->>'period_id'=f.period_id::text;
    perform pg_temp.check_true(item->>'group_name'='Final Group '||f.group_a and item->>'metrics_source'='snapshot'
      and item->'metrics'->'profit'='750'::jsonb,'snapshot reader retains frozen label and metrics after real Group rename');
    raise exception using errcode='ZR831',message='Restore frozen-label probe';
  exception when sqlstate 'ZR831' then null; end;
  perform pg_temp.check_true(pg_temp.state()=b and pg_temp.state(true)=q,'rename probe fully restored');
  select * into strict proc from pg_proc where oid='economics_v2.record_group_meat_sale_individual_closing(uuid,uuid,uuid,uuid,date,numeric,numeric,uuid,text)'::regprocedure;
  perform pg_temp.check_true(proc.pronargs=9 and proc.pronargdefaults=0 and proc.proargmodes is null
    and proc.proargnames=array['p_granja_id','p_operation_id','p_period_id','p_animal_id','p_sold_on','p_saleable_kg','p_total_amount','p_razon_baja_id','p_notes']
    and proc.prorettype='jsonb'::regtype and not proc.proretset and proc.provolatile='v' and not proc.prosecdef
    and proc.proowner='postgres'::regrole and proc.proconfig=array['search_path=""']::text[]
    and not exists(select 1 from aclexplode(coalesce(proc.proacl,acldefault('f',proc.proowner))) a where a.grantee=0 and a.privilege_type='EXECUTE')
    and not exists(select 1 from unnest(array['anon','authenticated','service_role']) role_name where has_function_privilege(role_name,proc.oid,'EXECUTE')),
    'exact private9 required arguments/return/VOLATILE/INVOKER/postgres/empty path/restricted ACL');
  perform pg_temp.check_true((select count(*)=1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace
    where p.proname='record_group_meat_sale_individual_closing' and n.nspname in('public','economics_v2')),'no overload or same-name public wrapper');
  perform pg_temp.check_true(pg_temp.metadata()=(select metadata from pg_temp.baseline),'all existing schema/function/ACL/RLS/constraint/trigger metadata unchanged');
  perform pg_temp.assert_close(r,f.editor,f.editor_op);
end;
$replay_private_and_frozen$;
set constraints all immediate;
select jsonb_build_object('result','group_economics_forward_individual_sale_closing_pass',
  'assertion_count',(select count(*) from assertions),'fixture_ids',(select to_jsonb(i) from ids i),
  'receipts',(select jsonb_agg(to_jsonb(r) order by r.label) from receipts r),
  'position_issuance',(select jsonb_agg(to_jsonb(g) order by g.before_position) from gaps g),
  'proof_scope','private_final_individual_sale_after_real_nonclosing_batch',
  'locking_evidence','sequential_only','public_api_activated',false,'http_proven',false,
  'production_proven',false,'exclusive_private_provenance_proven',false,'independent_review','pending') evidence;
rollback;
