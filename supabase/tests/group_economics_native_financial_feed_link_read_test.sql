begin;
-- AUTHOR ONLY: human isolated Sandbox, WHOLE BEGIN/ROLLBACK. No execution/install consent.
-- MAX1100 whole unit: fixture<=600 + complete runtime400 + reused43 + coupled27 + slack30.
-- Target535; runtime400 includes preflight35, table/keys/indexes50, guard90, LINK85,
-- common READ115, trigger/owner/RLS/ACL/comments25. Forecast, not implemented fit proof.
-- Reused43: 20261002203000 error/writer lines2-27 and canonical lines30-46, unchanged.
-- Existing qualified OPEN/CLOSE/identity/posture reader are not copied/reinstalled.
-- EXACT proposed private economics_v2 APIs, required args, RETURNS jsonb, postgres owner:
-- link_group_financial_period_feed(p_granja_id uuid,p_period_id uuid,p_mixture_id uuid,
--   p_starts_on date,p_ends_on date): VOLATILE INVOKER, search_path='', TimeZone='UTC'.
-- read_group_financial_period_feed_source(p_granja_id uuid,p_source_kind text,p_period_id uuid):
-- STABLE INVOKER, same config; one calling-statement MVCC snapshot, no locks/DML/sequences.
-- EXACT new table group_financial_period_feeds, ordered11 columns: id,granja_id,group_id,
-- period_id,mixture_id uuid; starts_on,ends_on date; created_at,updated_at timestamptz;
-- created_by,updated_by uuid: five UUID identities + two dates
-- + two clocks + two actors; ends_on alone nullable. Server UUID/Group/actors/clocks.
-- PK(id), UNIQUE(mixture_id); composite noncascade immediate FKs (granja_id,group_id,
-- period_id)->group_financial_periods(granja_id,group_id,id), (granja_id,group_id,mixture_id)
-- ->public.mezcla(granja_id,grupo_id,id). TWO new parent UNIQUE support indexes plus
-- child FK-prefix indexes; actor auth.users FKs indexed. No view FK/backfill/new DEFINER.
-- FORCE RLS/no policies; all table/column/function ACL closed PUBLIC/anon/authenticated/
-- service_role. Only new guard_group_financial_period_feed() and the two APIs are added.
-- Guard INVOKER VOLATILE UTC/empty path; BEFORE derives/checks identity/audits; AFTER
-- verifies storage, auto-ends earlier open peers, then rejects remaining overlap23514.
-- UPDATE only NULL end->matching new peer start, preserving identity/creation and deriving
-- update audit; DELETE/TRUNCATE refused. No GUC/depth/role/call-stack/owner authorization.
-- Read Committed writes: global population barrier, farm lock, farm/Group/type/purpose,
-- native period/source rows in deterministic order; owner/editor+flag rechecked after waits.
-- Native remains ORNAMENTAL ONLY. Witness: actual animal matching farm/Group/purpose,
-- even inactive, no baja/member/occupancy gate. Names/species NEVER classify purpose.
-- Product cardinality: postura single mixture; carne/ornamental sequential mixtures.
-- LINK native/open only; finite period.start<=start<=UTC today, optional finite start<end<=today.
-- No binding containment in mixture dates. Native mixture uniqueness23505, not idempotence;
-- historical Cycle coexistence allowed; no import/backfill/cross-model sum/HTTP dedup claim.
-- Uniqueness is native-only, not a new rejection of an existing posture financial binding.
-- LINK exact3: context_version='group-financial-feed-link.v1',period(common13),binding(full11).
-- Only new binding + authorized peer auto-end/audit may change; native period untouched.
-- READ exact12: context_version='group-financial-feed-context.v1',actor_id,granja_id,
-- source_kind,period_id,mixture_count,component_count,quantity_kg,total_cost,source_snapshot,
-- source_digest,source_provenance. mixture_count=ALL bindings; other totals=contributors only.
-- Snapshot exact6: source_version='group-financial-feed-source.v1',period(common13),group,
-- purpose,bindings,window. Bindings ordered starts_on,id; exact4 binding,mixture,components,
-- in_financial_window. Components ordered component.id,food.id; exact3 complete actual rows
-- component/food/category, all nulls/metadata retained. Posture binding=NULL, no cloned store.
-- Window exact4 starts_on,ends_on,uncovered_intervals,interpretation='observed_bindings_only';
-- [financial start, close last day+1 or UTC tomorrow). Gaps exact2 starts_on/ends_on, ascending.
-- Overlap, not source-own dates, decides contributors; each mixture once, full SUM(food.precio),
-- SUM(component.cantidad), NULL ignored, never kg*price/days. Validate ALL source rows,
-- including noncontributors: no filtered-away foreign foods/categories. Empty native=0 totals.
-- Complete source validation matches qualified posture numeric/date/clock domains, except
-- native mixture start need not equal period start. Valid source corrections remain LIVE.
-- Native provenance exact3 model,reader_context_version=NULL,reader_source_digest=NULL.
-- Posture calls unchanged read_group_posture_feed_source ONCE; adapt its full rows/metrics,
-- provenance retains its context_version/digest. No repeated cost or duplicate row payload.
-- UTC row serialization INSIDE functions; recursive trim_scale; lowerhex SHA256(UTF8(snapshot::text)).
-- Errors DETAIL exact4 contract_version='group-economics.forward.v3',code,field,entity_id.
-- LINK message 'Invalid Group writer request'; READ 'Invalid Group economics read'; posture
-- refusals propagate unchanged. 42501 forbidden farm/period/mixture ownership; null required/
-- dates/unknown kind22023 invalid_request; absent witness22023 purpose_id; closed23514
-- closed_period_immutable/period_id; overlap23514 binding_conflict/starts_on/period_id;
-- storage23514 invariant_violation/binding_id; stronger isolation40001 stale_write/period_id.
-- Native source move/delete23503 and duplicate23505 are actual FK/UNIQUE errors, not remapped.
-- Native READ source errors preserve posture field/code/entity semantics (occurred_on,
-- mixture_id,component_id,food_id,category_id). Required input entity NULL; date entity period.
-- Future coupled27: shared fixture378 native-only TRUNCATE0A000, explicit parent+child23514
-- invariant_violation/period_id/NULL, no CASCADE; structural keys at431-489 if needed.
-- Human later reruns shared identity + posture identity/feed; widen graph only if bodies change.
set local timezone='UTC';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() ornamental,gen_random_uuid() posture,
  gen_random_uuid() ornamental_b,gen_random_uuid() native_group,gen_random_uuid() other_group,
  gen_random_uuid() posture_group,gen_random_uuid() foreign_group,gen_random_uuid() animal_id,gen_random_uuid() posture_witness;
create temp table sources as select x.*,gen_random_uuid() mixture_id,
  case when label='posture' then posture_group when label='foreign' then foreign_group
    when label='other' then other_group else native_group end group_id
from ids cross join (values('first',30),('second',25),('third',20),('spare',15),
  ('bounded',16),('unbound',14),('posture',8),('foreign',8),('other',8)) x(label,age);
create temp table ingredients as select s.label,n,gen_random_uuid() component_id,
  gen_random_uuid() food_id,gen_random_uuid() category_id,kg,cost
from sources s cross join (values(1,2.500::numeric,10.250::numeric),
  (2,3.500::numeric,NULL::numeric),(3,NULL::numeric,0.000::numeric),(4,1.000::numeric,4.750::numeric)) x(n,kg,cost);
create temp table assertions(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void language plpgsql set search_path='' as $$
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
select u,'authenticated','authenticated',jsonb_build_object('fixture','native-financial-feed','marker',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Native feed A',owner_a from ids union all select farm_b,owner_b,'Native feed B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Hens',owner_a from ids union all select type_b,farm_b,'Foreign type',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select ornamental,farm_a,'Ornamental','ornamental',owner_a from ids
union all select posture,farm_a,'Egg purpose','postura',owner_a from ids
union all select ornamental_b,farm_b,'Foreign ornamental','ornamental',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select g,farm_a,type_a,'Feed Group '||g::text,owner_a from ids
cross join lateral unnest(array[native_group,other_group,posture_group]) g
union all select foreign_group,farm_b,type_b,'Foreign Group',owner_b from ids;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,activo,created_by)
select animal_id,farm_a,type_a,native_group,ornamental,false,owner_a from ids
union all select posture_witness,farm_a,type_a,posture_group,ornamental,false,owner_a from ids;
insert into public.cat_comida(id,granja_id,nombre,created_by)
select category_id,case when label='foreign' then farm_b else farm_a end,'Ingredient '||food_id::text,
  case when label='foreign' then owner_b else owner_a end from ids cross join ingredients;
select pg_temp.actor(owner_a) from ids;
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
select mixture_id,case when label='foreign' then farm_b else farm_a end,group_id,current_date-age,
  current_date-age+1,case when label='foreign' then owner_b else owner_a end from ids cross join sources order by age desc;
insert into public.comida(id,granja_id,cat_comida_id,cantidad,precio)
select food_id,case when label='foreign' then farm_b else farm_a end,category_id,123.000,cost from ids cross join ingredients;
insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
select component_id,case when i.label='foreign' then farm_b else farm_a end,mixture_id,food_id,kg
from ids cross join ingredients i join sources s using(label) order by i.n desc;
create temp table posture_admitted as select economics_v2.admit_group_posture_financial_period(
  farm_a,posture_group,posture,s.mixture_id) value from ids cross join sources s where label='posture';
create temp table qualified_posture as select economics_v2.read_group_posture_feed_source(farm_a,(value->>'id')::uuid) value
from ids cross join posture_admitted;
create temp table periods as select 'main'::text label,economics_v2.open_group_financial_period(
  p_granja_id=>farm_a,p_group_id=>native_group,p_purpose_id=>ornamental,p_starts_on=>current_date-10) value from ids;
insert into periods select 'empty',economics_v2.open_group_financial_period(farm_a,native_group,ornamental,current_date-10) from ids;
insert into periods select 'witnessless',economics_v2.open_group_financial_period(farm_a,other_group,ornamental,current_date-10) from ids;
insert into periods select 'coexisting_posture',economics_v2.open_group_financial_period(farm_a,posture_group,ornamental,current_date-10) from ids;
create temp table legacy_cycle as select public.crear_ciclo_v2_con_fechas(farm_a,ornamental,current_date-10,NULL::date) id from ids;
select public.reemplazar_alimento_ciclo_v2(farm_a,c.id,s.mixture_id,current_date-8,NULL::date)
from ids cross join legacy_cycle c cross join sources s where s.label='first';
create temp table original_rows as select s.label,to_jsonb(m) mixture from sources s join public.mezcla m on m.id=s.mixture_id;
set constraints all immediate;
select pg_temp.ok(current_user='postgres','private owner-controlled human fixture');
-- Hash EVERY cell/row as a sorted multiset; keep literal sequence state, never print hashes.
create function pg_temp.state(p_without_bindings boolean default false) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; v jsonb; result jsonb:='{}';
begin
  for t in select n.nspname,c.relname,c.relkind from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in ('r','p','S') and (n.nspname in ('public','economics_v2','group_feed_integrity') or n.nspname='auth')
    and not (p_without_bindings and n.nspname='economics_v2' and c.relname='group_financial_period_feeds') order by 1,2 loop
    if t.relkind='S' then
      execute format('select jsonb_build_array(last_value,is_called) from %I.%I',t.nspname,t.relname) into v;
    else
      execute format('select jsonb_build_array(count(*),encode(sha256(convert_to(coalesce(string_agg(h,'''' order by h),''''),''UTF8'')),''hex'')) '
        ||'from (select encode(sha256(convert_to(to_jsonb(r)::text,''UTF8'')),''hex'') h from %I.%I r) q',t.nspname,t.relname) into v;
    end if;
    result:=result||jsonb_build_object(t.nspname||'.'||t.relname,v);
  end loop;
  for t in select * from (values
    ('pg_namespace','r.nspname !~ ''^pg_(toast_)?temp_'''),
    ('pg_class','r.relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'),
    ('pg_proc','r.pronamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'),
    ('pg_attribute','r.attrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_constraint','r.connamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'),
    ('pg_index','r.indrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_trigger','r.tgrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_policy','true'),('pg_description','true'),('pg_auth_members','true'),('pg_roles','true')) x(name,predicate) loop
    execute format('select jsonb_build_array(count(*),encode(sha256(convert_to(coalesce(string_agg(h,'''' order by h),''''),''UTF8'')),''hex'')) '
      ||'from (select encode(sha256(convert_to(to_jsonb(r)::text,''UTF8'')),''hex'') h from pg_catalog.%I r where %s) q',t.name,t.predicate) into v;
    result:=result||jsonb_build_object('catalog.'||t.name,v);
  end loop;
  return result;
end; $$;
-- Generic existing-state fingerprint, not a binding-row query or new-signature lookup.
create temp table first_baseline as select pg_temp.state(true) value;
create temp table first_clock as select clock_timestamp() started_at;
-- FIRST NEW CALL: human RED42883 must escape before binding rows/common READ/signature checks.
create temp table first_link as select economics_v2.link_group_financial_period_feed(
  p_granja_id=>f.farm_a::uuid,p_period_id=>(p.value->>'period_id')::uuid,p_mixture_id=>s.mixture_id::uuid,
  p_starts_on=>(current_date-8)::date,p_ends_on=>NULL::date) value
from ids f cross join periods p cross join sources s where p.label='main' and s.label='first';
select pg_temp.ok(pg_temp.state(true)=b.value,'first LINK preserves every nonbinding business/auth/fence/catalog/sequence cell') from first_baseline b;
create function pg_temp.checked(p_sql text,p_state text default NULL,p_code text default NULL,
  p_field text default NULL,p_entity uuid default NULL,p_constraint text default NULL) returns jsonb language plpgsql set search_path='' as $$
declare before_state jsonb:=pg_temp.state(); result jsonb; actual text; detail_text text; error_message text; actual_constraint text;
  is_read boolean:=p_sql like 'select economics_v2.read_group_financial_period_feed_source(%';
  old_block text:=current_setting('gff.block_dml',true);
begin
  if is_read then perform set_config('gff.block_dml','on',true); end if;
  begin execute p_sql into result;
  exception when others then
    if p_state is null then raise; end if;
    get stacked diagnostics actual=returned_sqlstate,detail_text=pg_exception_detail,error_message=message_text,actual_constraint=constraint_name;
  end;
  if is_read then perform set_config('gff.block_dml',coalesce(old_block,''),true); end if;
  perform pg_temp.ok(actual is not distinct from p_state,'expected SQLSTATE; SQL redacted');
  if p_constraint is not null then perform pg_temp.ok(actual_constraint=p_constraint,'actual native FK, not legacy Cycle refusal'); end if;
  perform pg_temp.ok(pg_temp.state()=before_state,'all persistent rows/catalog/sequences unchanged');
  if p_code is not null then
    perform pg_temp.ok(detail_text::jsonb=jsonb_build_object('contract_version','group-economics.forward.v3',
      'code',p_code,'field',p_field,'entity_id',p_entity)
      and error_message=case when is_read then 'Invalid Group economics read' else 'Invalid Group writer request' end,'exact typed refusal');
  end if;
  return result;
end; $$;
create function pg_temp.link_sql(f uuid,p uuid,m uuid,s date,e date) returns text language sql set search_path='' as $$
  select format('select economics_v2.link_group_financial_period_feed(p_granja_id=>%L::uuid,p_period_id=>%L::uuid,p_mixture_id=>%L::uuid,p_starts_on=>%L::date,p_ends_on=>%L::date)',f,p,m,s,e);
$$;
create function pg_temp.read_sql(f uuid,k text,p uuid) returns text language sql set search_path='' as $$
  select format('select economics_v2.read_group_financial_period_feed_source(p_granja_id=>%L::uuid,p_source_kind=>%L::text,p_period_id=>%L::uuid)',f,k,p);
$$;
-- Read-only instrumentation is enabled ONLY around READ, never source validation/mutation.
create function pg_temp.observe() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('gff.block_dml',true)='on' then raise exception using errcode='ZD001',message='Unexpected reader DML'; end if;
  return NULL;
end; $$;
do $observe$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in ('r','p') and n.nspname in ('public','economics_v2','group_feed_integrity') loop
    execute format('create trigger gff_observe before insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe()',t.nspname,t.relname);
  end loop;
end; $observe$;
create function pg_temp.components(m uuid) returns jsonb language sql set search_path='' set timezone='UTC' as $$
  select coalesce(jsonb_agg(jsonb_build_object('component',to_jsonb(mc)||jsonb_build_object('cantidad',trim_scale(mc.cantidad)),
    'food',to_jsonb(c)||jsonb_build_object('cantidad',trim_scale(c.cantidad),'precio',trim_scale(c.precio)),
    'category',to_jsonb(cc)) order by mc.id,c.id),'[]'::jsonb)
  from public.mezcla_comida mc join public.comida c on c.id=mc.comida_id join public.cat_comida cc on cc.id=c.cat_comida_id
  where mc.mezcla_id=m;
$$;
create function pg_temp.oracle(f uuid,k text,p uuid) returns jsonb language plpgsql set search_path='' set timezone='UTC' as $$
declare identity_row jsonb; g public.grupos; purpose public.cat_proposito_animal; bindings jsonb; gaps jsonb;
  first_date date; last_date date; m public.mezcla; origin jsonb; snapshot jsonb; metrics jsonb;
begin
  select to_jsonb(v) into identity_row from economics_v2.group_financial_period_identities v
    where v.granja_id=f and v.source_kind=k and v.period_id=p;
  select * into g from public.grupos where id=(identity_row->>'group_id')::uuid;
  select * into purpose from public.cat_proposito_animal where id=(identity_row->>'purpose_id')::uuid;
  first_date:=(identity_row->>'starts_on')::date; last_date:=coalesce((identity_row->>'ends_on')::date,current_date+1);
  if k='native_financial_period' then
    select coalesce(jsonb_agg(jsonb_build_object('binding',to_jsonb(b),'mixture',to_jsonb(mix),
      'components',pg_temp.components(mix.id),'in_financial_window',b.starts_on<last_date and coalesce(b.ends_on,last_date)>first_date)
      order by b.starts_on,b.id),'[]'::jsonb) into bindings
    from economics_v2.group_financial_period_feeds b join public.mezcla mix on mix.id=b.mixture_id where b.period_id=p;
    select coalesce(jsonb_agg(jsonb_build_object('starts_on',lower(r),'ends_on',upper(r)) order by lower(r)),'[]'::jsonb) into gaps
    from unnest(datemultirange(daterange(first_date,last_date,'[)'))-coalesce((select range_agg(
      daterange(greatest(b.starts_on,first_date),least(coalesce(b.ends_on,last_date),last_date),'[)'))
      from economics_v2.group_financial_period_feeds b where b.period_id=p and b.starts_on<last_date
        and coalesce(b.ends_on,last_date)>first_date),'{}'::datemultirange)) r;
    origin:=jsonb_build_object('model',k,'reader_context_version',NULL,'reader_source_digest',NULL);
  else
    select mix.* into m from economics_v2.group_posture_financial_periods fp join public.mezcla mix on mix.id=fp.mixture_id where fp.id=p;
    bindings:=jsonb_build_array(jsonb_build_object('binding',NULL,'mixture',to_jsonb(m),'components',pg_temp.components(m.id),'in_financial_window',true));
    gaps:='[]'; select value into origin from pg_temp.qualified_posture;
    origin:=jsonb_build_object('model',k,'reader_context_version',origin->'context_version','reader_source_digest',origin->'source_digest');
  end if;
  select jsonb_build_object('mixture_count',jsonb_array_length(bindings),'component_count',count(*),
    'quantity_kg',trim_scale(coalesce(sum((c#>>'{component,cantidad}')::numeric),0)),
    'total_cost',trim_scale(coalesce(sum((c#>>'{food,precio}')::numeric),0))) into metrics
  from jsonb_array_elements(bindings) b cross join lateral jsonb_array_elements(b->'components') c where (b->>'in_financial_window')::boolean;
  snapshot:=jsonb_build_object('source_version','group-financial-feed-source.v1','period',identity_row,'group',to_jsonb(g),
    'purpose',to_jsonb(purpose),'bindings',bindings,'window',jsonb_build_object('starts_on',first_date,'ends_on',last_date,
      'uncovered_intervals',gaps,'interpretation','observed_bindings_only'));
  return metrics||jsonb_build_object('context_version','group-financial-feed-context.v1','actor_id',auth.uid(),'granja_id',f,
    'source_kind',k,'period_id',p,'source_snapshot',snapshot,'source_provenance',origin,
    'source_digest',encode(sha256(convert_to(snapshot::text,'UTF8')),'hex'));
end; $$;
create function pg_temp.read_checked(f uuid,k text,p uuid,kg numeric,cost numeric) returns jsonb language plpgsql set search_path='' as $$
declare result jsonb; expected jsonb;
begin
  expected:=pg_temp.oracle(f,k,p); perform set_config('gff.block_dml','on',true);
  result:=pg_temp.checked(pg_temp.read_sql(f,k,p)); perform set_config('gff.block_dml','off',true);
  perform pg_temp.ok(result=expected and (result->'source_snapshot')::text=(expected->'source_snapshot')::text,'exact12 full rows and independent canonical UTC digest');
  perform pg_temp.ok((result->>'quantity_kg')::numeric=kg and (result->>'total_cost')::numeric=cost,'independent literal kg/full costs');
  return result;
end; $$;
create function pg_temp.link_checked(f uuid,p uuid,m uuid,s date,e date) returns jsonb language plpgsql set search_path='' set timezone='UTC' as $$
declare before_state jsonb:=pg_temp.state(true); old_rows jsonb; expected jsonb; result jsonb; b jsonb; started timestamptz:=clock_timestamp();
begin
  select coalesce(jsonb_agg(to_jsonb(x) order by x.id),'[]') into old_rows from economics_v2.group_financial_period_feeds x;
  execute pg_temp.link_sql(f,p,m,s,e) into result; b:=result->'binding';
  perform pg_temp.ok(result=jsonb_build_object('context_version','group-financial-feed-link.v1','period',
    (select to_jsonb(v) from economics_v2.group_financial_period_identities v where v.source_kind='native_financial_period' and v.period_id=p),'binding',b)
    and b=(select to_jsonb(x) from economics_v2.group_financial_period_feeds x where x.id=(b->>'id')::uuid)
    and b @> jsonb_build_object('granja_id',f,'period_id',p,'mixture_id',m,'starts_on',s,'ends_on',e,'created_by',auth.uid(),'updated_by',auth.uid())
    and (b->>'created_at')::timestamptz=(b->>'updated_at')::timestamptz and (b->>'created_at')::timestamptz between started and clock_timestamp(),
    'exact persisted LINK row, identity and derived audits');
  select coalesce(jsonb_agg(case when (r->>'period_id')::uuid=p and r->'ends_on'='null'::jsonb and (r->>'starts_on')::date<s
    then r||jsonb_build_object('ends_on',s,'updated_at',to_jsonb(x)->'updated_at','updated_by',auth.uid()) else r end order by r->>'id'),'[]') into expected
  from jsonb_array_elements(old_rows) r join economics_v2.group_financial_period_feeds x on x.id=(r->>'id')::uuid;
  perform pg_temp.ok(pg_temp.state(true)=before_state and
    (select coalesce(jsonb_agg(to_jsonb(x) order by x.id),'[]') from economics_v2.group_financial_period_feeds x where x.id<>(b->>'id')::uuid)=expected
    and (select count(*) from economics_v2.group_financial_period_feeds)=jsonb_array_length(old_rows)+1,'only new row and authorized prior auto-end change');
  perform pg_temp.ok(not exists(select 1 from jsonb_array_elements(old_rows) r join economics_v2.group_financial_period_feeds x on x.id=(r->>'id')::uuid
    where (r->>'period_id')::uuid=p and r->'ends_on'='null'::jsonb and (r->>'starts_on')::date<s
      and (x.updated_at<started or x.updated_at<=(r->>'updated_at')::timestamptz or x.updated_at>clock_timestamp())),'strict auto-end audit interval');
  return result;
end; $$;
do $links_and_reads$
declare f record; p uuid; empty_id uuid; s record; result jsonb; b jsonb; before_state jsonb; restored_source jsonb; coexisting_id uuid;
begin
  select * into f from pg_temp.ids; select (value->>'period_id')::uuid into p from pg_temp.periods where label='main';
  select (value->>'period_id')::uuid into empty_id from pg_temp.periods where label='empty';
  select value into result from pg_temp.first_link; b:=result->'binding';
  perform pg_temp.ok(result=jsonb_build_object('context_version','group-financial-feed-link.v1',
    'period',(select value from pg_temp.periods where label='main'),'binding',b)
    and b @> jsonb_build_object('granja_id',f.farm_a,'group_id',f.native_group,'period_id',p,
      'mixture_id',(select mixture_id from pg_temp.sources where label='first'),'starts_on',current_date-8,'ends_on',NULL)
    and b=(select to_jsonb(x) from economics_v2.group_financial_period_feeds x where x.id=(b->>'id')::uuid)
    and (select count(*)=1 from economics_v2.group_financial_period_feeds where granja_id=f.farm_a)
    and (b->>'created_at')::timestamptz between (select started_at from pg_temp.first_clock) and clock_timestamp()
    and (b->>'created_at')::timestamptz=(b->>'updated_at')::timestamptz
    and (b->>'created_by')::uuid=f.owner_a and (b->>'updated_by')::uuid=f.owner_a,'first LINK exact row and derived audits');
  perform pg_temp.ok((select not activo from public.animales where id=f.animal_id)
    and exists(select 1 from economics_v2.cycle_feeds cf join pg_temp.sources source_row on source_row.mixture_id=cf.mezcla_id where source_row.label='first'),
    'inactive witness and historical Cycle attribution coexist without duplicate native costs');
  perform pg_temp.ok(not exists(select 1 from pg_temp.original_rows r join public.mezcla m on m.id=(r.mixture->>'id')::uuid
    where r.mixture is distinct from to_jsonb(m)),'first LINK preserves all prepared source headers');
  perform pg_temp.read_checked(f.farm_a,'native_financial_period',p,7,15);
  result:=pg_temp.read_checked(f.farm_a,'native_financial_period',empty_id,0,0);
  perform pg_temp.ok(result->'mixture_count'='0'::jsonb and jsonb_array_length(result#>'{source_snapshot,window,uncovered_intervals}')=1,'empty native is observed zero, not coverage');
  perform pg_temp.actor(f.editor_a);
  for s in select * from pg_temp.sources where label in ('second','third') order by age desc loop
    perform pg_temp.link_checked(f.farm_a,p,s.mixture_id,current_date-case when s.label='second' then 5 else 2 end,NULL);
  end loop;
  perform pg_temp.actor(f.owner_a); result:=pg_temp.read_checked(f.farm_a,'native_financial_period',p,21,45);
  perform pg_temp.ok(result->'mixture_count'='3'::jsonb and result->'component_count'='12'::jsonb
    and (select count(*)=3 from economics_v2.group_financial_period_feeds where period_id=p),'three sequential mixtures, never all Group history');
  for s in select * from pg_temp.sources where label='first' loop
    perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,s.mixture_id,current_date-1,NULL),'23505');
    perform pg_temp.checked(pg_temp.link_sql(f.farm_a,empty_id,s.mixture_id,current_date-1,NULL),'23505');
  end loop;
  select * into s from pg_temp.sources where label='spare';
  perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,s.mixture_id,current_date-6,current_date-4),'23514','binding_conflict','starts_on',p);
  before_state:=pg_temp.state();
  result:=economics_v2.close_group_financial_period(f.farm_a,p,(select updated_at from economics_v2.group_financial_periods where id=p),current_date-4);
  perform pg_temp.ok((pg_temp.state()-'economics_v2.group_financial_periods')=(before_state-'economics_v2.group_financial_periods'),
    'qualified boundary close leaves all bindings/source/auth/fences/catalog/sequences unchanged');
  update pg_temp.periods set value=result where label='main';
  result:=pg_temp.read_checked(f.farm_a,'native_financial_period',p,14,30);
  perform pg_temp.ok(result->'mixture_count'='3'::jsonb and (result#>>'{source_snapshot,bindings,2,in_financial_window}')::boolean=false,
    'closed financial window excludes late cost but retains full late source provenance');
  perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,s.mixture_id,current_date-1,NULL),'23514','closed_period_immutable','period_id',p);
  result:=pg_temp.read_checked(f.farm_a,'posture_financial_period',(select (value->>'id')::uuid from pg_temp.posture_admitted),7,15);
  perform pg_temp.ok(result->'source_provenance'->'reader_source_digest'=(select value->'source_digest' from pg_temp.qualified_posture)
    and (result#>'{source_snapshot,bindings,0,components}')=(select value#>'{source_snapshot,components}' from pg_temp.qualified_posture),
    'common dispatch conserves original qualified posture rows/cost/digest without second model sum');
  restored_source:=jsonb_build_object('source_version','group-posture-feed-source.v1',
    'period',((result#>'{source_snapshot,period}')-'source_kind'-'period_id'-'stable_key'-'policy_code')||jsonb_build_object(
      'id',result->'period_id','mixture_id',result#>'{source_snapshot,bindings,0,mixture,id}'),
    'group',result#>'{source_snapshot,group}','purpose',result#>'{source_snapshot,purpose}',
    'mixture',result#>'{source_snapshot,bindings,0,mixture}','components',result#>'{source_snapshot,bindings,0,components}');
  perform pg_temp.ok(restored_source::text=(select (value->'source_snapshot')::text from pg_temp.qualified_posture)
    and encode(sha256(convert_to(restored_source::text,'UTF8')),'hex')=result#>>'{source_provenance,reader_source_digest}',
    'original full posture source context reconstructs losslessly, no duplicate rows in common payload');
  select (value->>'period_id')::uuid into coexisting_id from pg_temp.periods where label='coexisting_posture';
  perform pg_temp.link_checked(f.farm_a,coexisting_id,(select mixture_id from pg_temp.sources where label='posture'),current_date-8,NULL);
  perform pg_temp.read_checked(f.farm_a,'native_financial_period',coexisting_id,7,15);
  perform pg_temp.read_checked(f.farm_a,'posture_financial_period',(select (value->>'id')::uuid from pg_temp.posture_admitted),7,15);
end; $links_and_reads$;
do $arguments_and_authority$
declare f record; p uuid; s record; q record; mode text; before_state jsonb;
begin
  select * into f from pg_temp.ids; select (value->>'period_id')::uuid into p from pg_temp.periods where label='empty';
  select * into s from pg_temp.sources where label='spare';
  for q in select * from (values(NULL::date,NULL::date),(current_date+1,NULL),(current_date-11,NULL),
    ('infinity'::date,NULL),(current_date-1,current_date-1),(current_date-1,current_date+1),
    (current_date-1,'infinity'::date)) x(starts_on,ends_on) loop
    perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,s.mixture_id,q.starts_on,q.ends_on),'22023','invalid_request',
      case when q.starts_on is null or q.starts_on>current_date or q.starts_on<current_date-10 then 'starts_on' else 'ends_on' end,p);
  end loop;
  perform pg_temp.checked(pg_temp.link_sql(f.farm_a,NULL,s.mixture_id,current_date,NULL),'22023','invalid_request','period_id',NULL);
  perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,NULL,current_date,NULL),'22023','invalid_request','mixture_id',NULL);
  perform pg_temp.checked(pg_temp.link_sql(NULL,p,s.mixture_id,current_date,NULL),'22023','invalid_request','granja_id',NULL);
  for mode in select unnest(array['wrong_purpose','missing_animal']) loop
    before_state:=pg_temp.state();
    begin
      if mode='wrong_purpose' then update public.animales set proposito_id=f.posture where id=f.animal_id;
      else delete from public.animales where id=f.animal_id; end if;
      perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,s.mixture_id,current_date,NULL),'22023','invalid_request','purpose_id',f.ornamental);
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then NULL; end;
    perform pg_temp.ok(pg_temp.state()=before_state,'exact-purpose witness required, not any Group animal');
  end loop;
  for q in select * from pg_temp.sources where label in ('other','foreign') loop
    perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,q.mixture_id,current_date,NULL),'42501','forbidden','mixture_id',q.mixture_id);
  end loop;
  perform pg_temp.checked(pg_temp.link_sql(f.farm_a,(select (value->>'period_id')::uuid from pg_temp.periods where label='witnessless'),
    (select mixture_id from pg_temp.sources where label='other'),current_date,NULL),'22023','invalid_request','purpose_id',f.ornamental);
  for mode in select unnest(array['viewer','foreign','anonymous','disabled','revoked']) loop
    before_state:=pg_temp.state();
    begin
      if mode='disabled' then update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a; end if;
      if mode='revoked' then delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.editor_a; end if;
      perform pg_temp.actor(case mode when 'viewer' then f.viewer_a when 'foreign' then f.owner_b when 'anonymous' then NULL when 'revoked' then f.editor_a else f.owner_a end);
      perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,s.mixture_id,current_date,NULL),'42501','forbidden','granja_id',f.farm_a);
      if mode<>'viewer' then perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',p),'42501','forbidden','granja_id',f.farm_a); end if;
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then NULL; end;
    perform pg_temp.ok(pg_temp.state()=before_state,'authorization probes restore every row');
  end loop;
  for q in select unnest(array[f.owner_a,f.editor_a,f.viewer_a]) actor loop
    perform pg_temp.actor(q.actor); perform pg_temp.read_checked(f.farm_a,'native_financial_period',p,0,0);
  end loop;
  perform pg_temp.actor(f.owner_a);
  before_state:=pg_temp.state();
  begin
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.owner_a;
    perform pg_temp.read_checked(f.farm_a,'native_financial_period',p,0,0);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(pg_temp.state()=before_state,'actual farm owner READ does not require duplicate membership');
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'unknown',p),'22023','invalid_request','source_kind',NULL);
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',NULL),'22023','invalid_request','period_id',NULL);
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',gen_random_uuid()),'42501');
  -- Distinct generated IDs are a verified fixture premise, NOT cross-store uniqueness policy.
  perform pg_temp.ok(not exists(select 1 from economics_v2.group_financial_periods n join pg_temp.posture_admitted a
    on n.id=(a.value->>'id')::uuid),'fixture IDs distinct; common identity still requires source_kind');
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'posture_financial_period',p),'42501','forbidden','period_id',p);
  perform pg_temp.checked(pg_temp.link_sql(f.farm_a,(select (value->>'id')::uuid from pg_temp.posture_admitted),s.mixture_id,current_date,NULL),'42501');
  perform pg_temp.checked(format('select economics_v2.open_group_financial_period(%L::uuid,%L::uuid,%L::uuid,current_date)',
    f.farm_a,f.native_group,f.posture),'22023','invalid_request','purpose_id',f.posture);
  perform pg_temp.actor(f.owner_b);
  perform pg_temp.checked(pg_temp.read_sql(f.farm_b,'native_financial_period',p),'42501','forbidden','period_id',p);
  perform pg_temp.checked(pg_temp.link_sql(f.farm_b,p,s.mixture_id,current_date,NULL),'42501','forbidden','period_id',p);
  perform pg_temp.actor(f.owner_a);
end; $arguments_and_authority$;
do $live_sources$
declare f record; p uuid; s record; i record; q record; baseline jsonb; original jsonb; result jsonb;
begin
  select * into f from pg_temp.ids; select (value->>'period_id')::uuid into p from pg_temp.periods where label='main';
  select * into s from pg_temp.sources where label='first'; select * into i from pg_temp.ingredients where label='first' and n=1;
  original:=pg_temp.read_checked(f.farm_a,'native_financial_period',p,14,30); baseline:=pg_temp.state();
  begin
    update public.comida set precio=20.250,cantidad=999 where id=i.food_id;
    update public.mezcla_comida set cantidad=4.500 where id=i.component_id;
    update public.mezcla set fecha_inicio=current_date-32,fecha_termino=current_date-31 where id=s.mixture_id;
    update public.grupos set nombre=nombre||' renamed' where id=f.native_group;
    result:=pg_temp.read_checked(f.farm_a,'native_financial_period',p,16,40);
    perform pg_temp.ok(result->>'source_digest'<>original->>'source_digest','closed READ reflects valid source dates/prices/kg/names, no frozen ledger');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(pg_temp.state()=baseline,'valid corrections restore sources, fences, all state');
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.ok(pg_temp.read_checked(f.farm_a,'native_financial_period',p,14,30)=original,'typed UTC serialization independent of caller timezone');
  perform set_config('TimeZone','UTC',true);
  for q in select * from (values
    (format('update public.mezcla set grupo_id=%L where id=%L',f.other_group,s.mixture_id),'23503',NULL::text,NULL::text,NULL::uuid),
    (format('delete from public.mezcla where id=%L',(select mixture_id from pg_temp.sources where label='second')),'23503',NULL,NULL,NULL),
    (format('update public.mezcla_comida set granja_id=%L where id=%L',f.farm_b,i.component_id),'42501','forbidden','component_id',i.component_id),
    (format('update public.comida set granja_id=%L where id=%L',f.farm_b,i.food_id),'42501','forbidden','food_id',i.food_id),
    (format('update public.cat_comida set granja_id=%L where id=%L',f.farm_b,i.category_id),'42501','forbidden','category_id',i.category_id),
    (format('delete from public.mezcla_comida where mezcla_id=%L',s.mixture_id),'23514','invariant_violation','mixture_id',s.mixture_id),
    (format('update public.mezcla set updated_at=''infinity''::timestamptz where id=%L',s.mixture_id),'23514','invariant_violation','mixture_id',s.mixture_id),
    (format('update public.mezcla set fecha_inicio=current_date+1 where id=%L',s.mixture_id),'22023','invalid_request','occurred_on',s.mixture_id),
    (format('update public.mezcla_comida set granja_id=%L where id=%L',f.farm_b,
      (select component_id from pg_temp.ingredients where label='third' and n=1)),'42501','forbidden','component_id',
      (select component_id from pg_temp.ingredients where label='third' and n=1))) x(mutation,state,code,field,entity) loop
    begin
      if q.state='23503' then perform pg_temp.checked(q.mutation,q.state,NULL,NULL,NULL,
        (select conname from pg_constraint where conrelid='economics_v2.group_financial_period_feeds'::regclass and contype='f' and confrelid='public.mezcla'::regclass));
      else execute q.mutation; perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',p),q.state,q.code,q.field,q.entity); end if;
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then NULL; end;
    perform pg_temp.ok(pg_temp.state()=baseline,'native FK or current-source refusal restores every cell/fence');
  end loop;
  begin
    update public.mezcla set grupo_id=f.other_group where id=(select mixture_id from pg_temp.sources where label='unbound');
    perform pg_temp.ok(found,'unbound legacy source Group edit still allowed');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(pg_temp.state()=baseline,'unbound control restored');
  begin
    select * into s from pg_temp.sources where label='posture';
    delete from public.mezcla_comida where mezcla_id=s.mixture_id;
    perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'posture_financial_period',(select (value->>'id')::uuid from pg_temp.posture_admitted)),
      '23514','invariant_violation','mixture_id',s.mixture_id);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.ok(pg_temp.state()=baseline,'qualified posture empty-recipe refusal propagates unchanged');
end; $live_sources$;
create function pg_temp.fault() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('gff.fault',true)=tg_when||':'||tg_op then raise exception using errcode='ZF001',message='Injected binding fault'; end if;
  if current_setting('gff.fault',true)='BEFORE:SKIP' and tg_when='BEFORE' and tg_op='INSERT' then return NULL; end if;
  if current_setting('gff.fault',true)='BEFORE:SKIP_UPDATE' and tg_when='BEFORE' and tg_op='UPDATE' then return NULL; end if;
  if current_setting('gff.fault',true)='AFTER:CORRUPT' and tg_when='AFTER' and tg_op='INSERT' then
    update economics_v2.group_financial_period_feeds set created_by=NULL where id=new.id;
  end if;
  return new;
end; $$;
create trigger aaa_gff_fault before insert or update on economics_v2.group_financial_period_feeds for each row execute function pg_temp.fault();
create trigger zzz_gff_fault after insert or update on economics_v2.group_financial_period_feeds for each row execute function pg_temp.fault();
do $faults_and_raw$
declare f record; p uuid; m uuid; q record; mode text; b uuid;
begin
  select * into f from pg_temp.ids; select (value->>'period_id')::uuid into p from pg_temp.periods where label='empty';
  select mixture_id into m from pg_temp.sources where label='spare';
  perform pg_temp.link_checked(f.farm_a,p,(select mixture_id from pg_temp.sources where label='bounded'),current_date-5,current_date-4);
  perform pg_temp.link_checked(f.farm_a,p,(select mixture_id from pg_temp.sources where label='unbound'),current_date-3,NULL);
  for mode in select unnest(array['BEFORE:INSERT','AFTER:INSERT','BEFORE:UPDATE','AFTER:UPDATE','BEFORE:SKIP','BEFORE:SKIP_UPDATE','AFTER:CORRUPT']) loop
    perform set_config('gff.fault',mode,true);
    perform pg_temp.checked(pg_temp.link_sql(f.farm_a,p,m,current_date-1,NULL),case when mode in ('BEFORE:SKIP','BEFORE:SKIP_UPDATE','AFTER:CORRUPT') then '23514' else 'ZF001' end);
    perform set_config('gff.fault','',true);
  end loop;
  select id into b from economics_v2.group_financial_period_feeds where period_id=p and ends_on is null;
  perform pg_temp.checked(format('insert into economics_v2.group_financial_period_feeds(id,granja_id,period_id,mixture_id,starts_on) values(%L,%L,%L,%L,current_date)',
    gen_random_uuid(),f.farm_a,p,m),'23514');
  for q in select unnest(array['id=gen_random_uuid()','period_id='||quote_literal((select (value->>'period_id')::uuid from pg_temp.periods where label='main')),
    'granja_id='||quote_literal(f.farm_b),'group_id='||quote_literal(f.other_group),'mixture_id='||quote_literal(m),
    'starts_on=starts_on-1','created_at=created_at+interval ''1 second''','created_by=NULL',
    'updated_at=updated_at+interval ''1 second''','updated_by=NULL','ends_on=current_date-1']) assignment loop
    perform pg_temp.checked(format('update economics_v2.group_financial_period_feeds set %s where id=%L',q.assignment,b),'23514');
  end loop;
  perform pg_temp.checked(format('delete from economics_v2.group_financial_period_feeds where id=%L',b),'23514','invariant_violation','binding_id',b);
  perform pg_temp.checked('truncate economics_v2.group_financial_period_feeds','23514','invariant_violation','binding_id',NULL);
end; $faults_and_raw$;
do $structural_contract$
declare q record; r record; role_name text; target oid:='economics_v2.group_financial_period_feeds'::regclass; child smallint[]; parent smallint[];
begin
  perform pg_temp.ok((select array_agg(attname::text order by attnum)=array['id','granja_id','group_id','period_id','mixture_id',
    'starts_on','ends_on','created_at','updated_at','created_by','updated_by'] from pg_attribute where attrelid=target and attnum>0 and not attisdropped),'exact physical11');
  perform pg_temp.ok((select relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity from pg_class where oid=target)
    and not exists(select 1 from pg_policy where polrelid=target),'private postgres FORCE RLS/no policies');
  for q in select attname,atttypid,attnotnull from pg_attribute where attrelid=target and attnum>0 and not attisdropped loop
    perform pg_temp.ok(q.atttypid=case when q.attname in ('starts_on','ends_on') then 'date'::regtype
      when q.attname in ('created_at','updated_at') then 'timestamptz'::regtype else 'uuid'::regtype end
      and q.attnotnull=(q.attname<>'ends_on'),'exact binding column domains/nullability');
  end loop;
  for q in select unnest(array['id','created_by','updated_by']) col loop
    select array[attnum]::smallint[] into child from pg_attribute where attrelid=target and attname=q.col;
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=target and c.conkey=child and c.convalidated
      and (case when q.col='id' then c.contype='p' else c.contype='f' and c.confrelid='auth.users'::regclass
        and c.confkey=array[(select attnum from pg_attribute where attrelid='auth.users'::regclass and attname='id')]::smallint[]
        and c.confdeltype in ('a','r') and c.confupdtype in ('a','r') end)),'PK and actor noncascade FKs');
    perform pg_temp.ok(exists(select 1 from pg_index i where i.indrelid=target and i.indisvalid and i.indisready
      and i.indpred is null and i.indexprs is null and (select array_agg(a order by n) from unnest(i.indkey) with ordinality u(a,n) where n=1)=child),'PK/actor prefix indexes');
  end loop;
  for q in select * from (values('period_id','economics_v2.group_financial_periods','group_id'),('mixture_id','public.mezcla','grupo_id')) x(col,relation,parent_group) loop
    select array_agg(attnum order by array_position(array['granja_id','group_id',q.col],attname::text)) into child
      from pg_attribute where attrelid=target and attname=any(array['granja_id','group_id',q.col]);
    select array_agg(attnum order by array_position(array['granja_id',q.parent_group,'id'],attname::text)) into parent
      from pg_attribute where attrelid=q.relation::regclass and attname=any(array['granja_id',q.parent_group,'id']);
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=target and c.contype='f' and c.conkey=child
      and c.confrelid=q.relation::regclass and c.confkey=parent and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')
      and not c.condeferrable and c.convalidated),'exact immediate farm/Group/ID noncascade FK');
    perform pg_temp.ok(exists(select 1 from pg_index i where i.indrelid=q.relation::regclass and i.indisunique and i.indisvalid and i.indisready
      and i.indimmediate and i.indpred is null and i.indexprs is null and i.indnkeyatts=3
      and (select array_agg(a order by n) from unnest(i.indkey) with ordinality u(a,n) where n<=3)=parent),'parent triple unique support');
    perform pg_temp.ok(exists(select 1 from pg_index i where i.indrelid=target and i.indisvalid and i.indisready and i.indpred is null and i.indexprs is null
      and (select array_agg(a order by n) from unnest(i.indkey) with ordinality u(a,n) where n<=3)=child),'child FK prefix index');
  end loop;
  perform pg_temp.ok(exists(select 1 from pg_constraint c join pg_attribute a on a.attrelid=target and a.attname='mixture_id'
    where c.conrelid=target and c.contype='u' and c.conkey=array[a.attnum]::smallint[] and not c.condeferrable),'global native mixture UNIQUE');
  for q in select * from (values('link_group_financial_period_feed(uuid,uuid,uuid,date,date)','v',array['p_granja_id','p_period_id','p_mixture_id','p_starts_on','p_ends_on']),
    ('read_group_financial_period_feed_source(uuid,text,uuid)','s',array['p_granja_id','p_source_kind','p_period_id']),
    ('guard_group_financial_period_feed()','v',NULL::text[])) x(signature,volatility,args) loop
    select * into strict r from pg_proc where oid=('economics_v2.'||q.signature)::regprocedure;
    perform pg_temp.ok(r.proowner='postgres'::regrole and not r.prosecdef and r.provolatile=q.volatility::"char" and r.pronargdefaults=0
      and not r.proretset and not r.proisstrict and r.prokind='f' and r.pronargs=coalesce(cardinality(q.args),0)
      and r.proargnames is not distinct from q.args and cardinality(r.proconfig)=2 and r.proconfig @> array['search_path=""','TimeZone=UTC']
      and r.prorettype=case when q.args is null then 'trigger'::regtype else 'jsonb'::regtype end
      and (select count(*)=1 from pg_proc where pronamespace=r.pronamespace and proname=r.proname)
      and not exists(select 1 from aclexplode(coalesce(r.proacl,acldefault('f',r.proowner))) a where a.grantee=0),'exact private API/guard metadata');
    foreach role_name in array array['anon','authenticated','service_role'] loop
      perform pg_temp.ok(not has_function_privilege(role_name,r.oid,'EXECUTE'),'closed function execution');
    end loop;
  end loop;
  perform pg_temp.ok(not exists(select 1 from pg_class c cross join lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
    where c.oid=target and a.grantee=0) and not exists(select 1 from pg_attribute where attrelid=target and attacl is not null),'no PUBLIC/column ACL');
  foreach role_name in array array['anon','authenticated','service_role'] loop
    perform pg_temp.ok(not has_table_privilege(role_name,target,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not has_any_column_privilege(role_name,target,'SELECT,INSERT,UPDATE,REFERENCES'),'closed effective table/column ACL');
  end loop;
  for q in select unnest(array[31,29,34]) kind loop
    perform pg_temp.ok((select count(*)=1 from pg_trigger where tgrelid=target and tgtype=q.kind and not tgisinternal and tgenabled='O'
      and tgqual is null and tgattr::text='' and tgfoid='economics_v2.guard_group_financial_period_feed()'::regprocedure),'complete BEFORE/AFTER/TRUNCATE guards');
  end loop;
  perform pg_temp.ok((select economics_v2.read_group_posture_feed_source(farm_a,(admission.value->>'id')::uuid)=qualified.value
    from pg_temp.ids cross join pg_temp.posture_admitted admission cross join pg_temp.qualified_posture qualified),'qualified posture full context unchanged at end');
  set constraints all immediate;
end; $structural_contract$;
select jsonb_build_object('result','fixture_reached_end','marker',f.marker,'ids',to_jsonb(f),
  'sources',(select jsonb_agg(to_jsonb(s) order by label) from sources s),'ingredients',(select jsonb_agg(to_jsonb(i) order by label,n) from ingredients i),
  'native_periods',(select jsonb_agg(value order by label) from periods),'posture_period',(select value from posture_admitted),
  'bindings',(select jsonb_agg(to_jsonb(b) order by b.id) from economics_v2.group_financial_period_feeds b where b.granja_id=f.farm_a),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_native_financial_feed_link_read_only',
  'purpose_cardinality_policy',jsonb_build_object('postura','single','carne','sequential','ornamental','sequential','species_names_are_policy',false),
  'single_native_period_per_mixture',true,'link_crud_complete',false,'update_unlink_proven',false,'consumption_coverage',false,
  'historical_cost_coverage',false,'ledger_cache',false,'http_tested',false,'production_gateway_integrated',false,'concurrency_proven',false,
  'business_close_readiness',false,'settlement_snapshot',false,'native_ornamental_only',true,'native_public_api_integrated',false,
  'independent_review','pending','full_cycle_tab_replacement',false,'cleanup','ROLLBACK; marker/IDs for read-only absence checks') evidence from ids f;
rollback;
