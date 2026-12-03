begin;
set transaction isolation level read committed;
-- AUTHOR ONLY. Human isolated Sandbox: execute this WHOLE BEGIN/ROLLBACK, never fragments.
-- No SQL execution, installation, existing-file adaptation or GREEN claim by the author.
-- Human must first observe uncaught42883 at FIRST NEW CALL below, then separately consent
-- to producer authoring/installation. Existing qualified posture bodies remain immutable.
-- Scoped HARD MAX2000 WHOLE unit, not a blanket exception: runtime628 + fixture cap1172 +
-- coupled old review/adaptation40 + reused45 + contingency115 =2000. All physical lines count.
-- Original runtime800 allocation: preflight/schema/indexes/RLS/ACL/triggers/comments155, source85,
-- write-lock55, full guard155, CREATE90, UPDATE95, DELETE85, common READ80. No hidden helper.
-- Grounding: 20261021210000 READ82-180=99, UPDATE287-370=84; 20261021220000 full guard
-- 144-283=140, DELETE284-367=84; 20261022120000 global-ledger postconditions388-451=64.
-- Two shared native source/lock helpers replace repeated authorization/locking, not checks.
-- Single integrated setup/oracle/fault matrix replaces four redundant phase fixtures.
-- Reused45 ACTUAL: 20261002203000 error2-9=8, canonical30-46=17;
-- 20261022000000 common identity430-449=20. Qualified OPEN/CLOSE/posture APIs are external
-- setup/dispatch dependencies, not copied/redefined/recharged as entire old files.
-- Existing assert_group_writer_actor is membership-only: NEVER use it as expense owner auth.
-- Parent must compare installed FULL qualified sources before/after any future installation.
-- skill_resolution: .agents/skills/supabase/SKILL.md and
-- .agents/skills/supabase-postgres-best-practices/SKILL.md (exact injected paths, read first).
-- FROZEN private economics_v2 APIs, required arguments, no defaults/overloads:
-- create_group_financial_expense(p_granja_id uuid,p_period_id uuid,p_occurred_on date,
--   p_amount numeric,p_category text,p_note text) RETURNS uuid.
-- update_group_financial_expense(p_granja_id uuid,p_expense_id uuid,p_period_id uuid,
--   p_expected_updated_at timestamptz,p_occurred_on date,p_amount numeric,p_category text,
--   p_note text) RETURNS jsonb EXACT2 expense_id,updated_at.
-- delete_group_financial_expense(p_granja_id uuid,p_expense_id uuid,p_period_id uuid,
--   p_expected_updated_at timestamptz) RETURNS jsonb full physical OLD EXACT11.
-- read_group_financial_expenses(p_granja_id uuid,p_source_kind text,p_period_id uuid)
--   RETURNS jsonb STABLE; writers VOLATILE. All postgres INVOKER, empty path, UTC.
-- EXACT two additional helpers: read_group_financial_expense_scope(p_granja_id uuid,
-- p_period_id uuid,p_write boolean) RETURNS jsonb STABLE, native-only live source/auth;
-- lock_group_financial_expense_scope(p_granja_id uuid,p_period_id uuid) RETURNS jsonb
-- VOLATILE. Scope EXACT5 actor_id,period(native10),group(full),purpose(full),identity(common13).
-- Helpers never scan the expense ledger, call a writer or recursively invoke the guard.
-- Seventh function guard_group_financial_expense() RETURNS trigger VOLATILE. No DEFINER.
-- All seven postgres INVOKER UTC/empty path, EXECUTE closed PUBLIC/anon/authenticated/service_role.
-- Table economics_v2.group_financial_expenses EXACT11 ordered columns:
-- id,granja_id,group_id,period_id UUID; occurred_on DATE; amount NUMERIC without typmod;
-- category,note TEXT nullable; created_by UUID; created_at,updated_at TIMESTAMPTZ.
-- Other columns NOT NULL; no defaults/identity/generated fields. PK(id), immediate validated
-- noncascade FK(granja_id,group_id,period_id)->group_financial_periods(granja_id,group_id,id),
-- actor FK->auth.users(id). Existing group_financial_periods_feed_scope_key supplies uniqueness.
-- No new parent index/view FK/posture retarget. Child indexes (granja_id,group_id,period_id,
-- occurred_on,id), (created_by). CHECK group_financial_expense_{amount,date,text,clock}_check:
-- finite positive amount, finite occurred_on<=UTC today, trim/blank->NULL, finite updated>=created.
-- Postgres table owner, ENABLE/FORCE RLS, zero policies, no PUBLIC/client table/column rights.
-- Triggers group_financial_expense_before BEFORE ROW I/U/D, group_financial_expense_after
-- AFTER ROW I/U/D, group_financial_expense_truncate BEFORE STATEMENT TRUNCATE; same guard.
-- BEFORE INSERT rejects supplied id/group_id/actor/clocks, derives actual Group/UUID/auth.uid/
-- one equal clock; BEFORE UPDATE retains id/farm/Group/period/creator/created clock, rejects
-- supplied updated clock, derives greatest(clock_timestamp(),OLD.updated_at+1us), finite or23514.
-- Four mutable fields replace, not PATCH. Same-value UPDATE advances token. No updated_by or
-- fabricated full modifier history. DELETE validates OLD, never dereferences NEW; TRUNCATE23514.
-- No role/GUC/depth/call-stack bypass. Raw owner legal I/U/D guarded, NOT client-token protected.
-- Native writers ORNAMENTAL ONLY; actual Group/type/purpose ownership, code not names/species.
-- No additional active-purpose, animal, feed, population, tracking or coverage gate. Inactive
-- purpose and production_closed still allow expenses, period.start<=date<=UTC today inclusive.
-- READ authenticates actual farm owner OR current member owner/editor/viewer, plus enabled flag;
-- writes owner OR member owner/editor, including actual owner WITHOUT duplicate membership.
-- Historical creator needs valid auth.users FK, not current membership. Reauthorize after waits
-- and after ALL row/statement callbacks. Lock global population barrier -> farm advisory ->
-- farm/Group/type/purpose -> native period -> exact expense; fresh source/actor after waits.
-- Producers hold global barrier and verify FULL native expense table pre/post, not just SUM or
-- current period. Linear private validation overhead; raw/source writers can contend/abort.
-- No universal source-write/revocation fence, performance SLO or concurrency proof is claimed.
-- CREATE exact new row; UPDATE only requested4+server token; DELETE full OLD then absent and
-- exact preledger-minus-OLD. Every other expense, source metadata and actor must remain valid
-- and unchanged after statement callbacks. Native WHERE includes farm/period/id/expected token.
-- Common READ dispatches explicit native_financial_period/posture_financial_period ONLY.
-- Posture delegates unchanged read_group_posture_financial_expenses ONCE; native uses source
-- helper and validates ALL period candidates (never hide a corrupt farm/Group row by filtering).
-- Common result EXACT13: context_version='group-financial-expense-context.v1',actor_id,
-- granja_id,source_kind,period_id,ledger_scope='observed_only',historical_costs_complete=false,
-- observed_count,ledger_total,items,source_context(common13 identity),source_snapshot,source_digest.
-- Items ordered occurred_on,id; EXACT3 source_kind,expense_id,stable_key=kind||':'||expense UUID.
-- Snapshot EXACT6 source_version='group-financial-expense-source.v1',period(full native10 or
-- posture11),group(full),purpose(full),expenses(full native11/posture10 rows),qualified_context
-- (native NULL; posture full original9 envelope). No cross-store UUID uniqueness assumption.
-- All source values/NULLs retained; recursively trim_scale numbers, UTC typed serialization,
-- lowerhex SHA256(UTF8(snapshot::text)). No cross-model addition or duplicate cost contribution.
-- READ is one statement MVCC snapshot, no locks/DML/sequences/VOLATILE writer auth dependency.
-- Empty observed0 is NOT complete historical zero. Future native results/projections out of scope.
-- Errors DETAIL EXACT4 contract_version='group-economics.forward.v3',code,field,entity_id.
-- Native writer/guard message 'Invalid Group writer request'; native/common read message
-- 'Invalid Group economics read'; qualified posture refusals propagate unchanged.
-- Auth/flag42501 forbidden/granja_id/NULL; authenticated NULL farm22023 invalid_request/same.
-- NULL period22023 period_id/NULL. CREATE/READ absent/foreign period42501 period_id/requestedID.
-- UPDATE/DELETE NULL expense22023 expense_id/NULL; absent/foreign/wrong nonnull period42501
-- expense_id/requestedID BEFORE token validation. NULL/nonfinite token22023 invalid_request/
-- expected_updated_at/expenseID; wrong token40001 stale_write/same. Repeat DELETE42501.
-- Invalid date/amount22023 invalid_request/occurred_on|amount/periodID. Missing Group/type42501
-- group_id/GroupID; missing purpose42501 purpose_id/purposeID; wrong code22023 same; corrupt
-- native period23514 invariant_violation/period_id/ID; stored expense23514 expense_id/ID.
-- Derived-field forgery/suppression/rewrite/collateral23514 invariant_violation/expense_id/ID
-- (suppressed CREATE ID NULL). Unexpected source delta23514 period_id/ID. TRUNCATE expense_id/NULL.
-- Stronger isolation40001 stale_write/period_id/ID, not exercised by this atomic fixture.
-- No operation ID, HTTP dedup, uncertain-CREATE retry safety, receipt/tombstone/soft delete,
-- settlement, Cycle history import/backfill or mass deletion. Source DML never in producer DDL.
-- Coupled40 AFTER RED+separate consent: shared fixture381-384 preserves native-only0A000,
-- then explicit parent FIRST + feed child + expense child23514 period_id/NULL. No CASCADE,
-- disabled FKs, relaxed SQLSTATEs or altered parent bodies. Nativefeed fixture594 child-only
-- TRUNCATE unchanged. Required human graph regressions: shared identity + native feed; bounded
-- posture CRUD/common-read interop here, not a claim to rerun all12 historical qualifications.
set local timezone='UTC';
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() ornamental,gen_random_uuid() ornamental_b,
  gen_random_uuid() posture,gen_random_uuid() posture_group,gen_random_uuid() mixture_id;
create temp table sources as select label,gen_random_uuid() group_id,NULL::uuid period_id,
  case when label='today' then current_date else current_date-8 end starts_on
from unnest(array['today','closed','other','empty','foreign']) label;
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
-- Full-row count+sorted SHA256 multiset, every cell/NULL/duplicate; no giant JSON/cache.
-- SHA256 collision resistance is assumed. Literal sequence state is never filtered.
-- Original serial implementation, retained only for two bounded human equivalence checks.
create function pg_temp.state_serial_reference(p_skip uuid[] default '{}',p_posture_skip uuid default NULL) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; v jsonb; result jsonb:='{}'; predicate text;
  snapshot text:=$s$select jsonb_build_object('row_count',count(*),'sha256',
    encode(sha256(convert_to(coalesce(string_agg(h,'' order by h collate "C"),''),'UTF8')),'hex'))
    from (select encode(sha256(convert_to(to_jsonb(r)::text,'UTF8')),'hex') h from %I.%I r%s) q$s$;
begin
  for t in select n.nspname,c.relname,c.relkind from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in ('r','p','S') and n.nspname in ('public','economics_v2','group_feed_integrity','auth') order by 1,2 loop
    predicate:=case when t.nspname='economics_v2' and t.relname='group_financial_expenses'
      then ' where not (r.id=any($1))' when t.nspname='economics_v2' and t.relname='group_posture_financial_expenses'
      then ' where r.id is distinct from $2' else '' end;
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into v;
    else execute format(snapshot,t.nspname,t.relname,predicate) into v using p_skip,p_posture_skip; end if;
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
    ('pg_rewrite','r.ev_class in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_policy','true'),('pg_description','true'),('pg_default_acl','true'),('pg_auth_members','true'),('pg_roles','true'),
    ('pg_type','true'),('pg_depend','true'),('pg_shdepend','true'),('pg_attrdef','true'),('pg_enum','true'),
    ('pg_language','true'),('pg_extension','true')) x(name,filter) loop
    execute format(snapshot,'pg_catalog',t.name,' where '||t.filter) into v;
    result:=result||jsonb_build_object('catalog.'||t.name,v);
  end loop;
  return result;
end; $$;
-- Fresh discovery and full per-object aggregates on EVERY capture; no cached SQL or data.
-- UNION ALL carries only object manifests, never raw rows or a global JSON row array.
-- Each branch materializes fixed-width row hashes once, preserving the original C order.
-- One aggregate execution replaces per-object EXECUTEs and incremental JSONB concatenation.
-- Discovery is still separate: this is not stronger isolation or a concurrent-DDL proof.
create function pg_temp.state(p_skip uuid[] default '{}',p_posture_skip uuid default NULL) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; result jsonb; predicate text; branches text[]:='{}';
  snapshot text:=$s$select %L::text as key, (with row_hashes as materialized (
    select encode(sha256(convert_to(to_jsonb(r)::text,'UTF8')),'hex') h from %I.%I r%s)
    select jsonb_build_object('row_count',count(*),'sha256',
      encode(sha256(convert_to(coalesce(string_agg(h,'' order by h collate "C"),''),'UTF8')),'hex'))
    from row_hashes) as value$s$;
begin
  for t in select n.nspname,c.relname,c.relkind from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in ('r','p','S') and n.nspname in ('public','economics_v2','group_feed_integrity','auth') order by 1,2 loop
    predicate:=case when t.nspname='economics_v2' and t.relname='group_financial_expenses'
      then ' where not (r.id=any($1))' when t.nspname='economics_v2' and t.relname='group_posture_financial_expenses'
      then ' where r.id is distinct from $2' else '' end;
    if t.relkind='S' then
      branches:=array_append(branches,format('select %L::text as key, jsonb_build_object(''last_value'',last_value,''is_called'',is_called) as value from %I.%I',
        t.nspname||'.'||t.relname,t.nspname,t.relname));
    else
      branches:=array_append(branches,format(snapshot,t.nspname||'.'||t.relname,t.nspname,t.relname,predicate));
    end if;
  end loop;
  for t in select * from (values
    ('pg_namespace','r.nspname !~ ''^pg_(toast_)?temp_'''),
    ('pg_class','r.relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'),
    ('pg_proc','r.pronamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'),
    ('pg_attribute','r.attrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_constraint','r.connamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_'')'),
    ('pg_index','r.indrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_trigger','r.tgrelid in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_rewrite','r.ev_class in (select oid from pg_class where relnamespace in (select oid from pg_namespace where nspname !~ ''^pg_(toast_)?temp_''))'),
    ('pg_policy','true'),('pg_description','true'),('pg_default_acl','true'),('pg_auth_members','true'),('pg_roles','true'),
    ('pg_type','true'),('pg_depend','true'),('pg_shdepend','true'),('pg_attrdef','true'),('pg_enum','true'),
    ('pg_language','true'),('pg_extension','true')) x(name,filter) loop
    branches:=array_append(branches,format(snapshot,'catalog.'||t.name,'pg_catalog',t.name,' where '||t.filter));
  end loop;
  execute 'select jsonb_object_agg(key,value) from ('||array_to_string(branches,' union all ')||') objects'
    into result using p_skip,p_posture_skip;
  return result;
end; $$;
create function pg_temp.same_state(b jsonb,a jsonb) returns void language plpgsql set search_path='' as $$
declare differences jsonb;
begin
  if b is distinct from a then
    select jsonb_agg(jsonb_build_object('object',coalesce(x.key,y.key),'before_count',x.value->'row_count',
      'after_count',y.value->'row_count') order by coalesce(x.key,y.key)) into differences
    from jsonb_each(b) x full join jsonb_each(a) y on y.key=x.key where x.value is distinct from y.value;
    raise exception using message='Unexpected persistent state change',detail=jsonb_build_object(
      'differing_object_count',jsonb_array_length(differences),'objects',differences)::text;
  end if;
  perform pg_temp.ok(true,'every unrelated full row/catalog/body/ACL/sequence unchanged');
end; $$;
select pg_temp.ok(current_user='postgres','human private postgres fixture');
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Native expense A',owner_a from ids union all select farm_b,owner_b,'Native expense B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Hens',owner_a from ids union all select type_b,farm_b,'Foreign hens',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select ornamental,farm_a,'Ornamental','ornamental',owner_a from ids
union all select ornamental_b,farm_b,'Foreign ornamental','ornamental',owner_b from ids
union all select posture,farm_a,'Egg purpose','postura',owner_a from ids;
do $setup$ declare f record; s record; farm uuid; actor uuid; p jsonb; begin
  select * into f from pg_temp.ids;
  for s in select * from pg_temp.sources order by label loop
    farm:=case when s.label='foreign' then f.farm_b else f.farm_a end;
    actor:=case when s.label='foreign' then f.owner_b else f.owner_a end;
    perform pg_temp.actor(actor);
    insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
    values(s.group_id,farm,case when s.label='foreign' then f.type_b else f.type_a end,'Expense '||s.label,actor);
    p:=economics_v2.open_group_financial_period(farm,s.group_id,
      case when s.label='foreign' then f.ornamental_b else f.ornamental end,s.starts_on);
    if s.label='closed' then p:=economics_v2.close_group_financial_period(farm,(p->>'period_id')::uuid,
      (p->>'updated_at')::timestamptz,current_date-3); end if;
    update pg_temp.sources set period_id=(p->>'period_id')::uuid where label=s.label;
  end loop;
  perform pg_temp.actor(f.owner_a);
  insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
  values(f.posture_group,f.farm_a,f.type_a,'Qualified posture',f.owner_a);
  insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
  values(f.mixture_id,f.farm_a,f.posture_group,current_date-8,current_date-3,f.owner_a);
end; $setup$;
create temp table posture_period as select economics_v2.admit_group_posture_financial_period(
  farm_a,posture_group,posture,mixture_id) value from ids;
create temp table posture_expense as select economics_v2.create_group_posture_financial_expense(
  farm_a,(p.value->>'id')::uuid,current_date,7.125,' Old cost ',' unchanged ') id from ids cross join posture_period p;
create temp table posture_expected (like economics_v2.group_posture_financial_expenses);
insert into posture_expected select e.* from economics_v2.group_posture_financial_expenses e join posture_expense x using(id);
-- OPEN uses the old membership-only helper. Remove owner membership ONLY AFTER all OPENs.
delete from public.miembros_granja where (granja_id,user_id) in (select farm_a,owner_a from ids);
select pg_temp.ok(not exists(select 1 from public.miembros_granja m join ids f on m.granja_id=f.farm_a and m.user_id=f.owner_a),
  'actual owner has no duplicate membership before native expense operations');
set constraints all immediate;
create temp table first_create(id uuid,started timestamptz,finished timestamptz);
do $first_create$ declare f record; p uuid; b jsonb; started timestamptz; result uuid; begin
  select * into f from pg_temp.ids; select period_id into p from pg_temp.sources where label='today';
  b:=pg_temp.state(); started:=clock_timestamp();
  -- FIRST NEW CALL: actual authorized TODAY native OPEN, valid named six typed arguments.
  -- EXPECTED HUMAN RED42883 IS UNCAUGHT; no new table/helper/common READ/metadata before it.
  result:=economics_v2.create_group_financial_expense(p_granja_id=>f.farm_a::uuid,
    p_period_id=>p::uuid,p_occurred_on=>current_date::date,p_amount=>2.500::numeric,
    p_category=>'  Veterinary  '::text,p_note=>'   '::text);
  insert into pg_temp.first_create values(result,started,clock_timestamp());
  perform pg_temp.same_state(b,pg_temp.state(array[result]));
end; $first_create$;
create temp table expected (like economics_v2.group_financial_expenses);
create temp table expense_labels(label text primary key,id uuid,initial_token timestamptz);
create function pg_temp.normalize(v jsonb) returns jsonb language plpgsql set search_path='' as $$
declare result jsonb;
begin
  case jsonb_typeof(v)
    when 'number' then return to_jsonb(trim_scale((v#>>'{}')::numeric));
    when 'array' then select coalesce(jsonb_agg(pg_temp.normalize(value) order by n),'[]') into result
      from jsonb_array_elements(v) with ordinality x(value,n);
    when 'object' then select coalesce(jsonb_object_agg(key,pg_temp.normalize(value)),'{}') into result from jsonb_each(v);
    else return v;
  end case;
  return result;
end; $$;
create function pg_temp.create_sql(f uuid,p uuid,d date default current_date,a numeric default 1,c text default NULL,n text default NULL)
returns text language sql set search_path='' as $$
  select format('select to_jsonb(economics_v2.create_group_financial_expense(p_granja_id=>%L::uuid,p_period_id=>%L::uuid,p_occurred_on=>%L::date,p_amount=>%L::numeric,p_category=>%L::text,p_note=>%L::text))',f,p,d,a,c,n);
$$;
create function pg_temp.update_sql(f uuid,e uuid,p uuid,t timestamptz,d date,a numeric,c text,n text)
returns text language sql set search_path='' as $$
  select format('select economics_v2.update_group_financial_expense(p_granja_id=>%L::uuid,p_expense_id=>%L::uuid,p_period_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_occurred_on=>%L::date,p_amount=>%L::numeric,p_category=>%L::text,p_note=>%L::text)',f,e,p,t,d,a,c,n);
$$;
create function pg_temp.delete_sql(f uuid,e uuid,p uuid,t timestamptz) returns text language sql set search_path='' as $$
  select format('select economics_v2.delete_group_financial_expense(p_granja_id=>%L::uuid,p_expense_id=>%L::uuid,p_period_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz)',f,e,p,t);
$$;
create function pg_temp.read_sql(f uuid,k text,p uuid) returns text language sql set search_path='' as $$
  select format('select economics_v2.read_group_financial_expenses(p_granja_id=>%L::uuid,p_source_kind=>%L::text,p_period_id=>%L::uuid)',f,k,p);
$$;
create function pg_temp.checked(sql_text text,wanted text default NULL,code text default NULL,field text default NULL,
  entity uuid default NULL,target uuid default NULL,creating boolean default false,client_role text default NULL,
  reading boolean default false,dynamic_entity boolean default false,expected_constraint text default NULL)
returns jsonb language plpgsql set search_path='' as $$
declare b jsonb; result jsonb; actual text; detail_text text; actual_constraint text; error_message text; new_id uuid; skip uuid[];
  caller text:=current_user; tz text:=current_setting('TimeZone'); old_observer text:=current_setting('nfe.readonly',true);
  jwt_sub text:=current_setting('request.jwt.claim.sub',true); jwt_claims text:=current_setting('request.jwt.claims',true);
begin
  skip:=case when wanted is null and target is not null then array[target] else '{}'::uuid[] end;
  b:=pg_temp.state(skip);
  perform set_config('nfe.readonly',case when reading then 'on' else 'off' end,true);
  begin
    if client_role is not null then execute format('set local role %I',client_role); end if;
    execute sql_text into result;
  exception when others then get stacked diagnostics actual=returned_sqlstate,detail_text=pg_exception_detail,
    actual_constraint=constraint_name,error_message=message_text; end;
  reset role;
  perform set_config('nfe.readonly',coalesce(old_observer,''),true);
  if actual is distinct from wanted then
    raise exception using message='Unexpected SQLSTATE',detail=jsonb_build_object('expected',wanted,'actual',actual,
      'sql_shape',regexp_replace(sql_text,$r$'([^']|'')*'$r$,'?','g'),'caller_role',caller,'requested_role',client_role,
      'caller_timezone',tz,'target_id',target)::text;
  end if;
  if code is not null then
    if dynamic_entity then
      perform pg_temp.ok(jsonb_typeof(detail_text::jsonb->'entity_id')='string'
        and (detail_text::jsonb->>'entity_id')::uuid is not null,'unknown server-assigned fault UUID remains typed');
      entity:=(detail_text::jsonb->>'entity_id')::uuid;
    end if;
    perform pg_temp.ok(detail_text::jsonb=jsonb_build_object('contract_version','group-economics.forward.v3',
      'code',code,'field',field,'entity_id',entity),'exact typed four-field refusal');
    if sql_text not like '%''posture_financial_period''%' then
      perform pg_temp.ok(error_message=case when reading then 'Invalid Group economics read' else 'Invalid Group writer request' end,
        'exact native operation error message');
    end if;
  end if;
  if expected_constraint is not null then perform pg_temp.ok(actual_constraint=expected_constraint,'actual CHECK/FK preempts guard; no relaxed SQLSTATE'); end if;
  if wanted is null and creating then
    new_id:=(result#>>'{}')::uuid; perform pg_temp.ok(new_id is not null,'CREATE returns nonnull JSON scalar UUID');
    skip:=array[new_id];
  end if;
  perform pg_temp.same_state(b,pg_temp.state(skip));
  perform pg_temp.ok(current_user=caller and current_setting('TimeZone')=tz,'caller SQL role and timezone restored');
  perform pg_temp.ok(current_setting('request.jwt.claim.sub',true) is not distinct from jwt_sub
    and current_setting('request.jwt.claims',true) is not distinct from jwt_claims,'complete current actor claims retained after success/refusal');
  return result;
end; $$;
-- Observer is fixture-only instrumentation, never a runtime bypass. AFTER STATEMENT cannot
-- mask legitimate BEFORE ROW domain validation with its own diagnostic SQLSTATE.
create function pg_temp.observe() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('nfe.readonly',true)='on' then raise exception using errcode='ZD001',message='Unexpected READ DML'; end if;
  return NULL;
end; $$;
-- Observer DDL is limited to the three business schemas; managed auth tables are not targets.
-- Do not assume TRIGGER permission on auth.users or other protected Supabase relations.
-- state() retains its full business/auth/catalog/sequence fingerprints without exclusions.
-- Outside observer scope, snapshots detect persistent changes, not transient/reverted DML attempts.
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relkind in ('r','p') and n.nspname in ('public','economics_v2','group_feed_integrity') loop
    execute format('create trigger nfe_observer after insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe()',t.nspname,t.relname);
  end loop;
end; $observers$;
create function pg_temp.assert_rows() returns void language plpgsql set search_path='' set timezone='UTC' as $$
begin
  perform pg_temp.ok(not exists(select 1 from pg_temp.expected e left join economics_v2.group_financial_expenses x using(id)
    where x.id is null or x is distinct from e),'all expected full native11 typed rows, no dropped provenance');
end; $$;
create function pg_temp.accept_create(e uuid,f uuid,p uuid,d date,a numeric,c text,n text,started timestamptz,finished timestamptz)
returns void language plpgsql set search_path='' set timezone='UTC' as $$
declare x economics_v2.group_financial_expenses;
begin
  select * into strict x from economics_v2.group_financial_expenses where id=e;
  perform pg_temp.ok(row(x.granja_id,x.group_id,x.period_id,x.occurred_on,x.amount,x.category,x.note,x.created_by)
    is not distinct from row(f,(select group_id from economics_v2.group_financial_periods where id=p),p,d,a,
      nullif(btrim(c),''),nullif(btrim(n),''),auth.uid()) and isfinite(x.created_at)
    and x.created_at between started and finished and x.updated_at=x.created_at,'literal CREATE row, Group/actor/trim/exact amount/equal bounded clocks');
  insert into pg_temp.expected values(x.*);
  perform pg_temp.assert_rows();
end; $$;
create function pg_temp.add_expense(label text,p uuid,d date,a numeric,c text,n text) returns uuid
language plpgsql set search_path='' as $$
declare f uuid:=(select farm_a from pg_temp.ids); e uuid; started timestamptz:=clock_timestamp();
begin
  e:=(pg_temp.checked(pg_temp.create_sql(f,p,d,a,c,n),creating=>true)#>>'{}')::uuid;
  perform pg_temp.accept_create(e,f,p,d,a,c,n,started,clock_timestamp());
  insert into pg_temp.expense_labels select label,e,updated_at from pg_temp.expected where id=e;
  return e;
end; $$;
create function pg_temp.oracle(f uuid,k text,p uuid) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare identity_row jsonb; source_period jsonb; rows jsonb; qualified jsonb; g jsonb; purpose jsonb;
  items jsonb; snapshot jsonb; total numeric; observed bigint;
begin
  select to_jsonb(v) into strict identity_row from economics_v2.group_financial_period_identities v
    where v.granja_id=f and v.source_kind=k and v.period_id=p;
  select to_jsonb(x) into strict g from public.grupos x where id=(identity_row->>'group_id')::uuid;
  select to_jsonb(x) into strict purpose from public.cat_proposito_animal x where id=(identity_row->>'purpose_id')::uuid;
  if k='native_financial_period' then
    select to_jsonb(x) into strict source_period from economics_v2.group_financial_periods x where id=p;
    select coalesce(jsonb_agg(to_jsonb(x) order by occurred_on,id),'[]'),count(*),coalesce(sum(amount),0)
      into rows,observed,total from pg_temp.expected x where granja_id=f and period_id=p;
  else
    select to_jsonb(x) into strict source_period from economics_v2.group_posture_financial_periods x where id=p;
    select coalesce(jsonb_agg(to_jsonb(x) order by occurred_on,id),'[]'),count(*),coalesce(sum(amount),0)
      into rows,observed,total from pg_temp.posture_expected x where granja_id=f and period_id=p;
    qualified:=jsonb_build_object('contract_version','group-economics.forward.v3','granja_id',f,'period_id',p,
      'period',source_period,'ledger_scope','observed_only','historical_costs_complete',false,
      'observed_count',observed,'ledger_total',total,'expenses',rows);
  end if;
  select coalesce(jsonb_agg(jsonb_build_object('source_kind',k,'expense_id',r->'id',
    'stable_key',k||':'||(r->>'id')) order by n),'[]') into items from jsonb_array_elements(rows) with ordinality x(r,n);
  snapshot:=pg_temp.normalize(jsonb_build_object('source_version','group-financial-expense-source.v1',
    'period',source_period,'group',g,'purpose',purpose,'expenses',rows,'qualified_context',qualified));
  return jsonb_build_object('context_version','group-financial-expense-context.v1','actor_id',auth.uid(),'granja_id',f,
    'source_kind',k,'period_id',p,'ledger_scope','observed_only','historical_costs_complete',false,
    'observed_count',observed,'ledger_total',total,'items',items,'source_context',identity_row,
    'source_snapshot',snapshot,'source_digest',encode(sha256(convert_to(snapshot::text,'UTF8')),'hex'));
end; $$;
create function pg_temp.ledger(f uuid,k text,p uuid,wanted_count bigint,wanted_total numeric) returns jsonb
language plpgsql set search_path='' as $$
declare result jsonb; expected jsonb;
begin
  perform pg_temp.assert_rows(); expected:=pg_temp.oracle(f,k,p);
  result:=pg_temp.checked(pg_temp.read_sql(f,k,p),reading=>true);
  perform pg_temp.ok(result=expected and (result->'source_snapshot')::text=(expected->'source_snapshot')::text,
    'exact common13/context13/full source period/ordered raw rows/UTC canonical SHA256');
  perform pg_temp.ok((select count(*)=13 from jsonb_object_keys(result->'source_context'))
    and (select count(*)=6 from jsonb_object_keys(result->'source_snapshot'))
    and (select count(*)=case when k='native_financial_period' then 10 else 11 end from jsonb_object_keys(result#>'{source_snapshot,period}'))
    and not exists(select 1 from jsonb_array_elements(result#>'{source_snapshot,expenses}') r
      where (select count(*) from jsonb_object_keys(r))<>case when k='native_financial_period' then 11 else 10 end)
    and (k='native_financial_period' or (select count(*)=9 from jsonb_object_keys(result#>'{source_snapshot,qualified_context}'))),
    'complete common13/native period10/posture period11/native row11/posture row10/qualified9 parsing');
  perform pg_temp.ok((result->>'observed_count')::bigint=wanted_count and (result->>'ledger_total')::numeric=wanted_total,
    'independent literal observed count and unrounded total');
  return result;
end; $$;
create function pg_temp.token(e uuid) returns timestamptz language plpgsql set search_path='' as $$
declare x pg_temp.expected; result jsonb; token timestamptz;
begin
  select * into strict x from pg_temp.expected where id=e;
  result:=pg_temp.checked(pg_temp.read_sql(x.granja_id,'native_financial_period',x.period_id),reading=>true);
  perform pg_temp.ok(result=pg_temp.oracle(x.granja_id,'native_financial_period',x.period_id),'actual current COMMON READ supplies token');
  select (r->>'updated_at')::timestamptz into strict token from jsonb_array_elements(result#>'{source_snapshot,expenses}') r where r->>'id'=e::text;
  return token;
end; $$;
create function pg_temp.accept_update(e uuid,result jsonb,d date,a numeric,c text,n text) returns void
language plpgsql set search_path='' set timezone='UTC' as $$
declare x pg_temp.expected; token timestamptz;
begin
  select * into strict x from pg_temp.expected where id=e; token:=(result->>'updated_at')::timestamptz;
  perform pg_temp.ok(result=jsonb_build_object('expense_id',e,'updated_at',token) and isfinite(token)
    and token>=x.updated_at+interval '1 microsecond','exact2/full precision UTC strictly advancing server token');
  update pg_temp.expected set occurred_on=d,amount=a,category=nullif(btrim(c),''),note=nullif(btrim(n),''),updated_at=token where id=e;
  perform pg_temp.assert_rows();
end; $$;
create function pg_temp.change(e uuid,d date,a numeric,c text,n text) returns void language plpgsql set search_path='' as $$
declare x pg_temp.expected; result jsonb;
begin
  select * into strict x from pg_temp.expected where id=e;
  result:=pg_temp.checked(pg_temp.update_sql(x.granja_id,e,x.period_id,pg_temp.token(e),d,a,c,n),target=>e);
  perform pg_temp.accept_update(e,result,d,a,c,n);
end; $$;
create function pg_temp.accept_delete(e uuid,result jsonb) returns void
language plpgsql set search_path='' set timezone='UTC' as $$
declare x pg_temp.expected;
begin
  select * into strict x from pg_temp.expected where id=e;
  perform pg_temp.ok(result=to_jsonb(x) and (select count(*)=11 from jsonb_object_keys(result))
    and not exists(select 1 from economics_v2.group_financial_expenses where id=e),'exact full OLD11 and physical identity absent');
  delete from pg_temp.expected where id=e;
  perform pg_temp.assert_rows();
  perform pg_temp.ok(pg_temp.checked(pg_temp.read_sql(x.granja_id,'native_financial_period',x.period_id),reading=>true)
    =pg_temp.oracle(x.granja_id,'native_financial_period',x.period_id),'DELETE exact surviving rows/count/sum/identity/source provenance');
end; $$;
do $positive_crud$ declare f record; p uuid; closed uuid; e uuid; peer uuid; original timestamptz; result jsonb; begin
  select * into f from pg_temp.ids; select period_id into p from pg_temp.sources where label='today';
  select period_id into closed from pg_temp.sources where label='closed';
  select id into e from pg_temp.first_create;
  perform pg_temp.accept_create(e,f.farm_a,p,current_date,2.500,'  Veterinary  ','   ',
    (select started from pg_temp.first_create),(select finished from pg_temp.first_create));
  insert into pg_temp.expense_labels select 'first',id,updated_at from pg_temp.expected where id=e;
  perform pg_temp.add_expense('precision',p,current_date,0.005,NULL,'  opaque / cost  ');
  perform pg_temp.ledger(f.farm_a,'native_financial_period',p,2,2.505);
  perform pg_temp.ledger(f.farm_a,'native_financial_period',(select period_id from pg_temp.sources where label='empty'),0,0);
  perform pg_temp.ok(not exists(select 1 from public.animales a join pg_temp.sources s on a.grupo_id=s.group_id)
    and not exists(select 1 from economics_v2.group_financial_period_feeds b join pg_temp.sources s on b.period_id=s.period_id),
    'native expense requires neither population nor feed binding');
  e:=pg_temp.add_expense('closed_target',closed,current_date-8,2.500,'  Cost  ',' owner original ');
  peer:=pg_temp.add_expense('closed_peer',closed,current_date-5,0.005,NULL,NULL);
  perform pg_temp.add_expense('other', (select period_id from pg_temp.sources where label='other'),current_date,4.125,NULL,NULL);
  perform pg_temp.ledger(f.farm_a,'native_financial_period',closed,2,2.505);
  original:=pg_temp.token(e); perform pg_temp.actor(f.editor_a);
  perform pg_temp.change(e,current_date,7.875,'   ','  editor replacement  ');
  result:=pg_temp.ledger(f.farm_a,'native_financial_period',closed,2,7.880);
  perform pg_temp.ok(result#>>'{items,1,expense_id}'=e::text and result#>>'{source_context,status}'='production_closed'
    and (select occurred_on>production_closed_on from pg_temp.expected x join economics_v2.group_financial_periods p on p.id=x.period_id where x.id=e)
    and (select created_by=f.owner_a from pg_temp.expected where id=e),'editor preserves creator; expenses after real past production boundary reorder live ledger');
  perform pg_temp.checked(pg_temp.update_sql(f.farm_a,e,closed,original,current_date,1,NULL,NULL),'40001','stale_write','expected_updated_at',e);
  perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,e,closed,original),'40001','stale_write','expected_updated_at',e);
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.change(e,(current_timestamp at time zone 'UTC')::date,7.875,NULL,NULL);
  original:=pg_temp.token(e);
  perform pg_temp.change(e,(current_timestamp at time zone 'UTC')::date,7.875,NULL,NULL);
  perform pg_temp.ok(pg_temp.token(e)>original,'true identical-four-field UPDATE still advances native token');
  perform pg_temp.checked(pg_temp.update_sql(f.farm_a,e,closed,original,(current_timestamp at time zone 'UTC')::date,7.875,NULL,NULL),'40001','stale_write','expected_updated_at',e);
  perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,e,closed,original),'40001','stale_write','expected_updated_at',e);
  perform pg_temp.ledger(f.farm_a,'native_financial_period',closed,2,7.880);
  perform pg_temp.ok(current_setting('TimeZone')='Pacific/Auckland','actual caller Auckland survives native DML and typed UTC oracle');
  perform set_config('TimeZone','UTC',true);
  perform pg_temp.actor(f.viewer_a); perform pg_temp.ledger(f.farm_a,'native_financial_period',closed,2,7.880);
  perform pg_temp.actor(f.owner_a);
  result:=pg_temp.checked(pg_temp.delete_sql(f.farm_a,e,closed,pg_temp.token(e)),target=>e);
  perform pg_temp.accept_delete(e,result); perform pg_temp.ledger(f.farm_a,'native_financial_period',closed,1,0.005);
  perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,e,closed,NULL),'42501','forbidden','expense_id',e);
  perform pg_temp.add_expense('fault_target',closed,current_date,2.500,NULL,'target');
end; $positive_crud$;
-- Human-only equivalence, not a benchmark: both implementations already exist before capture.
-- Full manifests must match, including all catalogs and literal sequences. Diagnostics use
-- same_state(): ALL differing object names/counts only, never row values, credentials or hashes.
-- Requires the same isolated Sandbox as the fixture; concurrent unrelated writes can differ.
do $snapshot_equivalence$ declare b jsonb; skip uuid[]; posture_skip uuid; begin
  b:=pg_temp.state_serial_reference();
  perform pg_temp.same_state(b,pg_temp.state());
  select array_agg(id order by id) into skip from (select id from pg_temp.expected order by id limit 2) x;
  select id into strict posture_skip from pg_temp.posture_expense;
  perform pg_temp.ok(cardinality(skip)=2,'snapshot equivalence includes multiple native UUIDs and a posture UUID');
  b:=pg_temp.state_serial_reference(skip,posture_skip);
  perform pg_temp.same_state(b,pg_temp.state(skip,posture_skip));
end; $snapshot_equivalence$;
do $editor_creator$ declare f record; p uuid; e uuid; peer uuid; b jsonb; result jsonb; begin
  select * into f from pg_temp.ids; select period_id into p from pg_temp.sources where label='empty'; b:=pg_temp.state();
  begin
    perform pg_temp.actor(f.editor_a);
    e:=pg_temp.add_expense('editor_temporary',p,current_date,0.005,NULL,NULL);
    peer:=pg_temp.add_expense('editor_deleted',p,current_date,2.500,NULL,NULL);
    result:=pg_temp.checked(pg_temp.delete_sql(f.farm_a,peer,p,pg_temp.token(peer)),target=>peer);
    perform pg_temp.accept_delete(peer,result);
    perform pg_temp.actor(f.owner_a);
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.editor_a;
    perform pg_temp.change(e,current_date,2.500,' Historical creator ',NULL);
    perform pg_temp.ok((select created_by=f.editor_a from pg_temp.expected where id=e),
      'actual owner updates historical editor creation after creator membership revoked');
    result:=pg_temp.checked(pg_temp.delete_sql(f.farm_a,e,p,pg_temp.token(e)),target=>e);
    perform pg_temp.accept_delete(e,result);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state()); perform pg_temp.actor(f.owner_a);
end; $editor_creator$;
do $arguments$ declare f record; x pg_temp.expected; q record; p uuid; k text; begin
  select * into f from pg_temp.ids; select * into x from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='fault_target');
  for q in select unnest(array[NULL::date,current_date-9,current_date+1,'infinity'::date,'-infinity'::date]) as tested_date loop
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,x.period_id,q.tested_date),'22023','invalid_request','occurred_on',x.period_id);
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,x.period_id,x.updated_at,q.tested_date,1,NULL,NULL),'22023','invalid_request','occurred_on',x.period_id);
  end loop;
  for q in select unnest(array[NULL::numeric,0,-1,'NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric]) amount loop
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,x.period_id,current_date,q.amount),'22023','invalid_request','amount',x.period_id);
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,x.period_id,x.updated_at,current_date,q.amount,NULL,NULL),'22023','invalid_request','amount',x.period_id);
  end loop;
  for q in select unnest(array[NULL::timestamptz,'infinity'::timestamptz,'-infinity'::timestamptz]) token loop
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,x.period_id,q.token,current_date,1,NULL,NULL),'22023','invalid_request','expected_updated_at',x.id);
    perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,x.id,x.period_id,q.token),'22023','invalid_request','expected_updated_at',x.id);
  end loop;
  for q in select unnest(array[x.updated_at-interval '1 microsecond',x.updated_at+interval '1 day']) token loop
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,x.period_id,q.token,current_date,1,NULL,NULL),'40001','stale_write','expected_updated_at',x.id);
    perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,x.id,x.period_id,q.token),'40001','stale_write','expected_updated_at',x.id);
  end loop;
  for q in select unnest(array[NULL::uuid,gen_random_uuid(),(select period_id from pg_temp.sources where label='foreign'),
    (select (value->>'id')::uuid from pg_temp.posture_period)]) period loop
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,q.period),case when q.period is null then '22023' else '42501' end,
      case when q.period is null then 'invalid_request' else 'forbidden' end,'period_id',q.period);
    perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',q.period),case when q.period is null then '22023' else '42501' end,
      case when q.period is null then 'invalid_request' else 'forbidden' end,'period_id',q.period,reading=>true);
  end loop;
  for q in select unnest(array[NULL::uuid,gen_random_uuid(),(select id from pg_temp.posture_expense)]) expense loop
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,q.expense,x.period_id,NULL,current_date,1,NULL,NULL),
      case when q.expense is null then '22023' else '42501' end,case when q.expense is null then 'invalid_request' else 'forbidden' end,'expense_id',q.expense);
    perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,q.expense,x.period_id,NULL),
      case when q.expense is null then '22023' else '42501' end,case when q.expense is null then 'invalid_request' else 'forbidden' end,'expense_id',q.expense);
  end loop;
  for q in select unnest(array[NULL::uuid,gen_random_uuid(),(select period_id from pg_temp.sources where label='other'),
    (select period_id from pg_temp.sources where label='foreign')]) period loop
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,q.period,NULL,current_date,1,NULL,NULL),
      case when q.period is null then '22023' else '42501' end,case when q.period is null then 'invalid_request' else 'forbidden' end,
      case when q.period is null then 'period_id' else 'expense_id' end,case when q.period is null then NULL else x.id end);
    perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,x.id,q.period,NULL),
      case when q.period is null then '22023' else '42501' end,case when q.period is null then 'invalid_request' else 'forbidden' end,
      case when q.period is null then 'period_id' else 'expense_id' end,case when q.period is null then NULL else x.id end);
  end loop;
  for q in select unnest(array[NULL::uuid,gen_random_uuid(),f.farm_b]) farm loop
    perform pg_temp.checked(pg_temp.create_sql(q.farm,x.period_id),case when q.farm is null then '22023' else '42501' end,
      case when q.farm is null then 'invalid_request' else 'forbidden' end,'granja_id',NULL);
    perform pg_temp.checked(pg_temp.update_sql(q.farm,x.id,x.period_id,NULL,current_date,1,NULL,NULL),case when q.farm is null then '22023' else '42501' end,
      case when q.farm is null then 'invalid_request' else 'forbidden' end,'granja_id',NULL);
    perform pg_temp.checked(pg_temp.delete_sql(q.farm,x.id,x.period_id,NULL),case when q.farm is null then '22023' else '42501' end,
      case when q.farm is null then 'invalid_request' else 'forbidden' end,'granja_id',NULL);
    perform pg_temp.checked(pg_temp.read_sql(q.farm,'native_financial_period',x.period_id),case when q.farm is null then '22023' else '42501' end,
      case when q.farm is null then 'invalid_request' else 'forbidden' end,'granja_id',NULL,reading=>true);
  end loop;
  for k in select unnest(array[NULL::text,'unknown','native_financial_period ']) loop
    perform pg_temp.checked(pg_temp.read_sql(f.farm_a,k,x.period_id),'22023','invalid_request','source_kind',NULL,reading=>true);
  end loop;
  perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'posture_financial_period',x.period_id),'42501','forbidden','period_id',x.period_id,reading=>true);
end; $arguments$;
do $live_authority$ declare f record; x pg_temp.expected; q record; b jsonb; result jsonb; begin
  select * into f from pg_temp.ids; select * into x from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='fault_target');
  for q in select * from (values
    ('viewer',NULL::text,f.viewer_a),('foreign',NULL,f.owner_b),('anonymous',NULL,NULL::uuid),
    ('disabled',format('update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=%L',f.farm_a),f.owner_a),
    ('revoked',format('delete from public.miembros_granja where granja_id=%L and user_id=%L',f.farm_a,f.editor_a),f.editor_a),
    ('demoted',format('update public.miembros_granja set rol=''viewer'' where granja_id=%L and user_id=%L',f.farm_a,f.editor_a),f.editor_a),
    ('viewer_revoked',format('delete from public.miembros_granja where granja_id=%L and user_id=%L',f.farm_a,f.viewer_a),f.viewer_a),
    ('owner_changed',format('update public.granjas set owner_id=%L where id=%L',f.owner_b,f.farm_a),f.owner_a)) y(label,mutation,actor) loop
    b:=pg_temp.state();
    begin
      if q.mutation is not null then execute q.mutation; end if;
      perform pg_temp.actor(q.actor);
      perform pg_temp.checked(pg_temp.create_sql(f.farm_a,x.period_id),'42501','forbidden','granja_id',NULL);
      perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,x.period_id,NULL,current_date,1,NULL,NULL),'42501','forbidden','granja_id',NULL);
      perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,x.id,x.period_id,NULL),'42501','forbidden','granja_id',NULL);
      if q.label not in ('viewer','demoted') then
        perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',x.period_id),'42501','forbidden','granja_id',NULL,reading=>true);
      end if;
      if q.label='anonymous' then
        perform pg_temp.checked(pg_temp.create_sql(NULL,NULL),'42501','forbidden','granja_id',NULL);
        perform pg_temp.checked(pg_temp.read_sql(NULL,NULL,NULL),'42501','forbidden','granja_id',NULL,reading=>true);
      end if;
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then NULL; end;
    perform pg_temp.same_state(b,pg_temp.state());
  end loop;
  perform pg_temp.actor(f.owner_b);
  perform pg_temp.checked(pg_temp.update_sql(f.farm_b,x.id,x.period_id,NULL,current_date,1,NULL,NULL),'42501','forbidden','expense_id',x.id);
  perform pg_temp.checked(pg_temp.delete_sql(f.farm_b,x.id,x.period_id,NULL),'42501','forbidden','expense_id',x.id);
  perform pg_temp.checked(pg_temp.read_sql(f.farm_b,'native_financial_period',x.period_id),'42501','forbidden','period_id',x.period_id,reading=>true);
  perform pg_temp.actor(f.owner_a); b:=pg_temp.state();
  begin
    update public.cat_proposito_animal set activo=false where id=f.ornamental;
    perform pg_temp.change(x.id,x.occurred_on,x.amount,x.category,' inactive purpose ');
    perform pg_temp.add_expense('inactive',x.period_id,current_date,0.005,NULL,NULL);
    result:=pg_temp.checked(pg_temp.delete_sql(f.farm_a,x.id,x.period_id,pg_temp.token(x.id)),target=>x.id);
    perform pg_temp.accept_delete(x.id,result);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state());
end; $live_authority$;
-- Faults never change runtime source bodies. Fixture GUCs select injected callbacks only.
create function pg_temp.fault() returns trigger language plpgsql set search_path='' as $$
declare mode text:=current_setting('nfe.fault',true); collateral uuid;
begin
  if tg_when='BEFORE' then
    if mode='before' then raise exception using errcode='ZF001',message='Injected BEFORE fault'; end if;
    if mode='skip' then return NULL; end if;
    if tg_op='DELETE' then
      if mode='wrong_old' then old.note:='Ignored nonnull DELETE tuple'; end if;
      return old;
    end if;
    if mode='rewrite' then new.amount:=new.amount+1; end if;
    if mode='date' then new.occurred_on:=new.occurred_on-1; end if;
    if mode='forge' then new.created_by:=(select owner_b from pg_temp.ids); end if;
    -- Finite future clock passes the table CHECK so the guard/producer, not that CHECK,
    -- must reject it. Nonfinite raw clocks are separately covered below.
    if mode='clock' then new.updated_at:=clock_timestamp()+interval '1 day'; end if;
    return new;
  end if;
  if tg_level='ROW' and mode='row_after' then
    update public.grupos set nombre='Must roll back row fault' where id=(select group_id from pg_temp.sources where label='closed');
    raise exception using errcode='ZF001',message='Injected AFTER ROW fault';
  end if;
  if tg_level='STATEMENT' then
    if mode='statement_after' then
      update public.grupos set nombre='Must roll back statement fault' where id=(select group_id from pg_temp.sources where label='closed');
      raise exception using errcode='ZF001',message='Injected AFTER STATEMENT fault';
    elsif mode in ('same_collateral','other_collateral','physical') then
      perform set_config('nfe.fault','',true);
      if mode='physical' and tg_op<>'DELETE' then
        select id into collateral from economics_v2.group_financial_expenses order by created_at desc,id limit 1;
      else select id into collateral from pg_temp.expense_labels where label=case when mode='same_collateral' then 'closed_peer' else 'other' end;
      end if;
      update economics_v2.group_financial_expenses set note='Unexpected collateral rewrite' where id=collateral;
    elsif mode='actor' then perform pg_temp.actor((select viewer_a from pg_temp.ids));
    elsif mode='flag' then update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=(select farm_a from pg_temp.ids);
    elsif mode='role' then delete from public.miembros_granja where granja_id=(select farm_a from pg_temp.ids) and user_id=auth.uid();
    elsif mode='source' then update public.grupos set nombre='Unexpected valid source change' where id=(select group_id from pg_temp.sources where label='closed');
    end if;
  end if;
  return NULL;
end; $$;
create trigger zz_nfe_before before insert or update or delete on economics_v2.group_financial_expenses
  for each row execute function pg_temp.fault();
create trigger zz_nfe_row after insert or update or delete on economics_v2.group_financial_expenses
  for each row execute function pg_temp.fault();
create trigger zz_nfe_statement after insert or update or delete on economics_v2.group_financial_expenses
  for each statement execute function pg_temp.fault();
do $faults$ declare f record; x pg_temp.expected; op text; mode text; sql_text text; expected_state text;
  expected_code text; expected_field text; expected_entity uuid; b jsonb; result jsonb;
begin
  select * into f from pg_temp.ids; select * into x from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='fault_target');
  for op in select unnest(array['create','update','delete']) loop
    for mode in select unnest(array['before','skip','rewrite','date','forge','clock','row_after','statement_after',
      'same_collateral','other_collateral','physical','actor','flag','role','source']) loop
      if op='delete' and mode in ('rewrite','date','forge','clock','physical') then continue; end if;
      perform pg_temp.actor(case when mode='role' then f.editor_a else f.owner_a end);
      sql_text:=case op when 'create' then pg_temp.create_sql(f.farm_a,x.period_id,current_date,1,NULL,NULL)
        when 'update' then pg_temp.update_sql(f.farm_a,x.id,x.period_id,x.updated_at,current_date,1,NULL,NULL)
        else pg_temp.delete_sql(f.farm_a,x.id,x.period_id,x.updated_at) end;
      expected_state:=case when mode in ('before','row_after','statement_after') then 'ZF001'
        when mode in ('actor','flag','role') then '42501' else '23514' end;
      expected_code:=case when expected_state='ZF001' then NULL when expected_state='42501' then 'forbidden' else 'invariant_violation' end;
      expected_field:=case when expected_state='42501' then 'granja_id' when mode='source' then 'period_id' else 'expense_id' end;
      expected_entity:=case when expected_state='42501' or op='create' and mode<>'source' then NULL when mode='source' then x.period_id else x.id end;
      perform set_config('nfe.fault',mode,true);
      -- CREATE can assign a real UUID before a later fault. Validate its typed four-key
      -- detail without pretending that unpredictable UUID was supplied by the caller.
      if op='create' and expected_state='23514' and mode<>'skip' and mode<>'source' then
        perform pg_temp.checked(sql_text,expected_state,expected_code,expected_field,dynamic_entity=>true);
      else perform pg_temp.checked(sql_text,expected_state,expected_code,expected_field,expected_entity); end if;
      perform set_config('nfe.fault','',true);
      perform pg_temp.assert_rows();
    end loop;
  end loop;
  perform pg_temp.actor(f.owner_a); perform set_config('nfe.fault','wrong_old',true); b:=pg_temp.state();
  -- PostgreSQL ignores the contents of a NONNULL BEFORE DELETE return tuple. Require
  -- actual original physical OLD/success, NOT an artificial23514. Verify and roll back.
  begin
    result:=pg_temp.checked(pg_temp.delete_sql(f.farm_a,x.id,x.period_id,pg_temp.token(x.id)),target=>x.id);
    perform pg_temp.accept_delete(x.id,result);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state()); perform set_config('nfe.fault','',true);
end; $faults$;
do $raw_and_corruption$ declare f record; x pg_temp.expected; q record; b jsonb; scoped jsonb; result jsonb; new_id uuid; started timestamptz;
begin
  select * into f from pg_temp.ids; select * into x from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='fault_target');
  for q in select * from (values('id',gen_random_uuid()::text),('group_id',x.group_id::text),('created_by',f.owner_b::text),
    ('created_at','2000-01-01T00:00:00+00'),('updated_at','infinity')) y(col,value) loop
    perform pg_temp.checked(format('insert into economics_v2.group_financial_expenses(granja_id,period_id,occurred_on,amount,%I) values(%L,%L,current_date,1,%L)',
      q.col,f.farm_a,x.period_id,q.value),'23514','invariant_violation','expense_id',case when q.col='id' then q.value::uuid else NULL end);
  end loop;
  for q in select unnest(array['id=gen_random_uuid()','granja_id='||quote_literal(f.farm_b),'group_id=gen_random_uuid()',
    'period_id='||quote_literal((select period_id from pg_temp.sources where label='other')),'created_by='||quote_literal(f.editor_a),
    'created_at=created_at+interval ''1 microsecond''','updated_at=NULL','updated_at=''infinity''','updated_at=updated_at+interval ''1 second''']) assignment loop
    perform pg_temp.checked(format('update economics_v2.group_financial_expenses set %s where id=%L',q.assignment,x.id),
      '23514','invariant_violation','expense_id',x.id);
  end loop;
  perform pg_temp.checked('truncate economics_v2.group_financial_expenses','23514','invariant_violation','expense_id',NULL);
  -- One legal raw I/U/D lifecycle, scoped full-state oracles and verified rollback. No
  -- token is supplied to raw SQL; no optimistic-version protection is claimed for it.
  b:=pg_temp.state();
  begin
    started:=clock_timestamp(); scoped:=pg_temp.state();
    insert into economics_v2.group_financial_expenses(granja_id,period_id,occurred_on,amount,category,note)
      values(f.farm_a,x.period_id,current_date,0.005,' Raw ',' owner ') returning id into new_id;
    perform pg_temp.same_state(scoped,pg_temp.state(array[new_id]));
    perform pg_temp.accept_create(new_id,f.farm_a,x.period_id,current_date,0.005,' Raw ',' owner ',started,clock_timestamp());
    scoped:=pg_temp.state(array[new_id]);
    update economics_v2.group_financial_expenses set note=' changed ' where id=new_id
      returning jsonb_build_object('expense_id',id,'updated_at',updated_at) into result;
    perform pg_temp.same_state(scoped,pg_temp.state(array[new_id]));
    perform pg_temp.accept_update(new_id,result,current_date,0.005,'Raw',' changed ');
    delete from economics_v2.group_financial_expenses where id=new_id returning to_jsonb(group_financial_expenses.*) into result;
    perform pg_temp.same_state(scoped,pg_temp.state(array[new_id])); perform pg_temp.accept_delete(new_id,result);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state());
  -- Negative stored-row probes only: temporarily disable private guard inside rolled-back
  -- subtransactions. CHECK/FK constraints stay enabled; no positive forged provenance.
  for q in select * from (values('category='' unnormalized ''','group_financial_expense_text_check','23514'),
    ('amount=-1','group_financial_expense_amount_check','23514'),
    ('group_id=gen_random_uuid()','group_financial_expenses_period_fk','23503'),
    ('occurred_on=current_date-9',NULL::text,NULL::text),('created_at=clock_timestamp()+interval ''1 day'',updated_at=clock_timestamp()+interval ''1 day''',NULL,NULL)) y(assignment,con,state) loop
    b:=pg_temp.state();
    begin
      alter table economics_v2.group_financial_expenses disable trigger group_financial_expense_before;
      alter table economics_v2.group_financial_expenses disable trigger group_financial_expense_after;
      if q.state is not null then
        perform pg_temp.checked(format('update economics_v2.group_financial_expenses set %s where id=%L',q.assignment,x.id),
          q.state,expected_constraint=>q.con);
      else
        execute format('update economics_v2.group_financial_expenses set %s where id=%L',q.assignment,x.id);
        perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',x.period_id),'23514','invariant_violation','expense_id',x.id,reading=>true);
      end if;
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then NULL; end;
    perform pg_temp.same_state(b,pg_temp.state());
  end loop;
  b:=pg_temp.state();
  begin
    -- Negative clock-overflow probe only. No forged creation UUID/actor/time and no
    -- positive audit claim. Restore enabled guards BEFORE actual COMMON READ/token use.
    alter table economics_v2.group_financial_expenses disable trigger group_financial_expense_before;
    alter table economics_v2.group_financial_expenses disable trigger group_financial_expense_after;
    update economics_v2.group_financial_expenses set updated_at='294276-12-31T23:59:59.999999+00'::timestamptz where id=x.id;
    alter table economics_v2.group_financial_expenses enable trigger group_financial_expense_before;
    alter table economics_v2.group_financial_expenses enable trigger group_financial_expense_after;
    update pg_temp.expected set updated_at='294276-12-31T23:59:59.999999+00'::timestamptz where id=x.id;
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,x.period_id,pg_temp.token(x.id),current_date,1,NULL,NULL),
      '23514','invariant_violation','expense_id',x.id);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state());
end; $raw_and_corruption$;
do $negative_source_clock$ declare f record; p uuid; b jsonb; begin
  select * into f from pg_temp.ids; select period_id into p from pg_temp.sources where label='empty'; b:=pg_temp.state();
  begin
    -- A NEGATIVE source probe only, never a positive fixture with fabricated audit facts.
    -- Only qualified private period guards are disabled; constraints/metadata guards stay.
    alter table economics_v2.group_financial_periods disable trigger group_financial_period_integrity;
    alter table economics_v2.group_financial_periods disable trigger zzzz_group_financial_period_verified;
    update economics_v2.group_financial_periods set created_at=clock_timestamp()+interval '1 day',
      updated_at=clock_timestamp()+interval '1 day' where id=p;
    perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',p),'23514','invariant_violation','period_id',p,reading=>true);
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,p),'23514','invariant_violation','period_id',p);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state());
end; $negative_source_clock$;
do $posture_interop_and_live_context$ declare f record; p uuid; e uuid; old_row pg_temp.posture_expected; result jsonb; original jsonb; b jsonb; scoped jsonb;
begin
  select * into f from pg_temp.ids; select (value->>'id')::uuid into p from pg_temp.posture_period;
  select * into strict old_row from pg_temp.posture_expected; e:=old_row.id;
  original:=pg_temp.ledger(f.farm_a,'posture_financial_period',p,1,7.125);
  perform pg_temp.ok(original#>'{source_snapshot,qualified_context}'=economics_v2.read_group_posture_financial_expenses(f.farm_a,p)
    and original#>>'{items,0,stable_key}'='posture_financial_period:'||e::text,'qualified old9/row10 retained losslessly; no cloned native row');
  perform pg_temp.ok(not exists(select 1 from economics_v2.group_financial_expenses where id=e)
    and not exists(select 1 from pg_temp.expected n join pg_temp.posture_expected o using(id)),
    'real fixture IDs distinct; source-kind prefixes remain required, collision NOT claimed tested');
  b:=pg_temp.state();
  begin
    -- Only this qualified old target may change during interop; native operations never
    -- exclude ANY posture row. No whole-table/metadata exception on either side.
    scoped:=pg_temp.state('{}',e);
    result:=economics_v2.update_group_posture_financial_expense(f.farm_a,e,p,old_row.updated_at,current_date,0.005,NULL,' old editor ');
    perform pg_temp.same_state(scoped,pg_temp.state('{}',e));
    perform pg_temp.ok(result=jsonb_build_object('expense_id',e,'updated_at',(result->>'updated_at')::timestamptz)
      and (result->>'updated_at')::timestamptz>old_row.updated_at,'qualified old UPDATE exact token interop');
    old_row.amount:=0.005; old_row.category:=NULL; old_row.note:='old editor'; old_row.updated_at:=(result->>'updated_at')::timestamptz;
    update pg_temp.posture_expected set amount=old_row.amount,category=NULL,note=old_row.note,updated_at=old_row.updated_at where id=e;
    perform pg_temp.ledger(f.farm_a,'posture_financial_period',p,1,0.005);
    result:=economics_v2.delete_group_posture_financial_expense(f.farm_a,e,p,old_row.updated_at);
    perform pg_temp.same_state(scoped,pg_temp.state('{}',e));
    perform pg_temp.ok(result=to_jsonb(old_row) and not exists(select 1 from economics_v2.group_posture_financial_expenses where id=e),'qualified old DELETE full OLD10/physical absence');
    delete from pg_temp.posture_expected where id=e;
    perform pg_temp.ledger(f.farm_a,'posture_financial_period',p,0,0);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state()); perform pg_temp.ledger(f.farm_a,'posture_financial_period',p,1,7.125);
  select period_id into p from pg_temp.sources where label='closed'; original:=pg_temp.ledger(f.farm_a,'native_financial_period',p,2,2.505); b:=pg_temp.state();
  begin
    update public.grupos set nombre='Valid current rename' where id=(select group_id from pg_temp.sources where label='closed');
    result:=pg_temp.ledger(f.farm_a,'native_financial_period',p,2,2.505);
    perform pg_temp.ok(result->>'source_digest'<>original->>'source_digest','live source name correction changes provenance, not observed costs');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then NULL; end;
  perform pg_temp.same_state(b,pg_temp.state());
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.ok(pg_temp.ledger(f.farm_a,'native_financial_period',p,2,2.505)=original,'UTC source snapshot bytes independent of Auckland caller');
  perform set_config('TimeZone','UTC',true);
end; $posture_interop_and_live_context$;
create function pg_temp.scope_oracle(f uuid,p uuid) returns jsonb language sql set search_path='' set timezone='UTC' as $$
  select jsonb_build_object('actor_id',auth.uid(),'period',to_jsonb(n),'group',to_jsonb(g),'purpose',to_jsonb(c),'identity',to_jsonb(v))
  from economics_v2.group_financial_periods n join public.grupos g on g.id=n.group_id and g.granja_id=n.granja_id
  join public.cat_proposito_animal c on c.id=n.purpose_id and c.granja_id=n.granja_id
  join economics_v2.group_financial_period_identities v on v.source_kind='native_financial_period' and v.period_id=n.id
  where n.id=p and n.granja_id=f;
$$;
do $structural_contract$ declare target oid:='economics_v2.group_financial_expenses'::regclass; q record; r record; role_name text;
  child smallint[]; parent smallint[]; expression text; valid boolean; f record; x pg_temp.expected; source text;
begin
  select * into f from pg_temp.ids; select * into x from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='fault_target');
  for q in select unnest(array[f.owner_a,f.editor_a,f.viewer_a]) actor loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.ok(pg_temp.checked(format('select economics_v2.read_group_financial_expense_scope(%L::uuid,%L::uuid,false)',
      f.farm_a,x.period_id),reading=>true)=pg_temp.scope_oracle(f.farm_a,x.period_id),'actual helper exact5 scope/native10/common13 for each reader role');
  end loop;
  perform pg_temp.actor(f.owner_a);
  perform pg_temp.ok((select array_agg(attname::text order by attnum)=array['id','granja_id','group_id','period_id','occurred_on',
    'amount','category','note','created_by','created_at','updated_at'] from pg_attribute where attrelid=target and attnum>0 and not attisdropped),'exact physical native11');
  perform pg_temp.ok((select relkind='r' and not relispartition and relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity
    from pg_class where oid=target) and not exists(select 1 from pg_policy where polrelid=target),'postgres private FORCE RLS/no policies');
  for q in select * from pg_attribute where attrelid=target and attnum>0 and not attisdropped loop
    perform pg_temp.ok(q.atttypid=case when q.attname='occurred_on' then 'date'::regtype when q.attname='amount' then 'numeric'::regtype
      when q.attname in ('category','note') then 'text'::regtype when q.attname in ('created_at','updated_at') then 'timestamptz'::regtype else 'uuid'::regtype end
      and q.atttypmod=-1 and q.attnotnull=(q.attname not in ('category','note')) and not q.atthasdef
      and q.attidentity='' and q.attgenerated='','exact type/nullability/no rounding/default/identity/generated value');
  end loop;
  -- NO INHERIT is checked for CHECK constraints, not the naturally noninherited PK/FKs.
  perform pg_temp.ok((select count(*)=7 from pg_constraint where conrelid=target)
    and not exists(select 1 from pg_constraint where conrelid=target and (not convalidated or condeferrable or (contype='c' and connoinherit))),
    'exact seven validated immediate PK/two FKs/four CHECKs');
  for q in select * from (values('id','p',NULL::text),('created_by','f','auth.users')) y(col,kind,relation) loop
    select array[attnum]::smallint[] into child from pg_attribute where attrelid=target and attname=q.col;
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=target and c.contype::text=q.kind and c.conkey=child
      and (q.kind='p' or c.confrelid=q.relation::regclass and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')
        and c.confkey=array[(select attnum from pg_attribute where attrelid=c.confrelid and attname='id')]::smallint[])),'exact PK/creator noncascade FK');
  end loop;
  select array_agg(attnum order by array_position(array['granja_id','group_id','period_id'],attname::text)) into child
    from pg_attribute where attrelid=target and attname=any(array['granja_id','group_id','period_id']);
  select array_agg(attnum order by array_position(array['granja_id','group_id','id'],attname::text)) into parent
    from pg_attribute where attrelid='economics_v2.group_financial_periods'::regclass and attname=any(array['granja_id','group_id','id']);
  perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=target and c.conname='group_financial_expenses_period_fk'
    and c.contype='f' and c.conkey=child and c.confkey=parent and c.confrelid='economics_v2.group_financial_periods'::regclass
    and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')),'exact farm/Group/native period triple noncascade FK, never view/posture');
  perform pg_temp.ok(exists(select 1 from pg_index i where i.indexrelid='economics_v2.group_financial_periods_feed_scope_key'::regclass
    and i.indrelid='economics_v2.group_financial_periods'::regclass and i.indisunique and i.indisvalid and i.indisready and i.indimmediate
    and i.indpred is null and i.indexprs is null and i.indnkeyatts=3
    and (select array_agg(a order by n) from unnest(i.indkey) with ordinality u(a,n))=parent),'reuse actual existing parent triple unique support');
  perform pg_temp.ok((select count(*)=3 from pg_index where indrelid=target),'exact three child indexes');
  for q in select * from (values(array['id']), (array['granja_id','group_id','period_id','occurred_on','id']), (array['created_by'])) y(cols) loop
    perform pg_temp.ok(exists(select 1 from pg_index i where i.indrelid=target and i.indisvalid and i.indisready and i.indpred is null and i.indexprs is null
      and (select array_agg(a.attname::text order by n) from unnest(i.indkey) with ordinality u(att,n)
        join pg_attribute a on a.attrelid=target and a.attnum=u.att)=q.cols),'exact PK/triple FK-prefix+read/creator indexes');
  end loop;
  for q in select * from (values('amount',array['amount']),('date',array['occurred_on']),('text',array['category','note']),
    ('clock',array['created_at','updated_at'])) y(suffix,cols) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=target and c.contype='c'
      and c.conname='group_financial_expense_'||q.suffix||'_check' and (select array_agg(a.attname::text order by a.attnum)
        from unnest(c.conkey) k(att) join pg_attribute a on a.attrelid=target and a.attnum=k.att)=q.cols),'named structured finite amount/date/text/clock CHECK');
  end loop;
  select pg_get_expr(conbin,conrelid) into strict expression from pg_constraint where conrelid=target and conname='group_financial_expense_clock_check';
  for q in select * from (values('2020-01-01T00:00:00+00','2020-01-01T00:00:00+00',true),
    ('2020-01-01T00:00:00+00','2020-01-01T00:00:00.000001+00',true),('2020-01-01T00:00:00+00','2019-12-31T23:59:59+00',false),
    ('infinity','infinity',false),('-infinity','2020-01-01T00:00:00+00',false)) y(created,updated,accepted) loop
    execute format('select (%s) from (select $1::timestamptz created_at,$2::timestamptz updated_at) r',expression) into valid using q.created,q.updated;
    perform pg_temp.ok(valid is not distinct from q.accepted,'actual clock CHECK typed truth table');
  end loop;
  for q in select * from (values
    ('create_group_financial_expense(uuid,uuid,date,numeric,text,text)','uuid','v',array['p_granja_id','p_period_id','p_occurred_on','p_amount','p_category','p_note']),
    ('update_group_financial_expense(uuid,uuid,uuid,timestamptz,date,numeric,text,text)','jsonb','v',array['p_granja_id','p_expense_id','p_period_id','p_expected_updated_at','p_occurred_on','p_amount','p_category','p_note']),
    ('delete_group_financial_expense(uuid,uuid,uuid,timestamptz)','jsonb','v',array['p_granja_id','p_expense_id','p_period_id','p_expected_updated_at']),
    ('read_group_financial_expenses(uuid,text,uuid)','jsonb','s',array['p_granja_id','p_source_kind','p_period_id']),
    ('read_group_financial_expense_scope(uuid,uuid,boolean)','jsonb','s',array['p_granja_id','p_period_id','p_write']),
    ('lock_group_financial_expense_scope(uuid,uuid)','jsonb','v',array['p_granja_id','p_period_id']),
    ('guard_group_financial_expense()','trigger','v',NULL::text[])) y(signature,result,volatility,args) loop
    select * into strict r from pg_proc where oid=('economics_v2.'||q.signature)::regprocedure;
    perform pg_temp.ok(r.proowner='postgres'::regrole and not r.prosecdef and r.provolatile=q.volatility::"char"
      and r.prorettype=q.result::regtype and r.pronargs=coalesce(cardinality(q.args),0) and r.pronargdefaults=0 and r.proargmodes is null
      and r.proargnames is not distinct from q.args and not r.proretset and not r.proisstrict and not r.proleakproof and r.prokind='f'
      and r.prolang=(select oid from pg_language where lanname='plpgsql') and length(r.prosrc)>0
      and cardinality(r.proconfig)=2 and r.proconfig @> array['search_path=""','TimeZone=UTC']
      and (select count(*)=1 from pg_proc where pronamespace=r.pronamespace and proname=r.proname)
      and not exists(select 1 from aclexplode(coalesce(r.proacl,acldefault('f',r.proowner))) a where a.grantee=0),'all seven exact private API/helper/guard contracts');
    foreach role_name in array array['anon','authenticated','service_role'] loop
      perform pg_temp.ok(not has_function_privilege(role_name,r.oid,'EXECUTE'),'no client/service function execution');
    end loop;
    if q.volatility='s' then
      source:=lower(r.prosrc);
      perform pg_temp.ok(source !~ '\m(insert|update|delete|truncate|nextval|setval|pg_advisory_xact_lock|lock_group_financial_expense_scope|assert_group_writer_actor)\M'
        and source !~ '\mfor\s+(share|update)\M','STABLE reader/source helper has no writer/locking path; full-source human review still required');
    end if;
    if q.signature='read_group_financial_expenses(uuid,text,uuid)' then
      perform pg_temp.ok((select count(*)=1 from regexp_matches(lower(r.prosrc),
        'economics_v2\.read_group_posture_financial_expenses\s*\(','g')),'common READ has exactly one qualified posture dispatch call site');
    end if;
    if q.signature in ('read_group_financial_expense_scope(uuid,uuid,boolean)','lock_group_financial_expense_scope(uuid,uuid)') then
      perform pg_temp.ok(lower(r.prosrc) !~ '\mgroup_financial_expenses\M'
        and lower(r.prosrc) !~ '\mread_group_financial_expenses\M','source/lock helper never scans whole ledger or recurses through common reader');
    end if;
    perform pg_temp.ok(lower(r.prosrc) !~ '\m(pg_trigger_depth|current_user|session_user|pg_context)\M'
      and position('nfe.' in lower(r.prosrc))=0,'no role/depth/call-stack/fixture-GUC internal authorization bypass');
  end loop;
  for q in select * from (values('group_financial_expense_before',31),('group_financial_expense_after',29),('group_financial_expense_truncate',34)) y(name,kind) loop
    perform pg_temp.ok(exists(select 1 from pg_trigger where tgrelid=target and tgname=q.name and tgtype=q.kind and tgenabled='O'
      and not tgisinternal and tgconstraint=0 and not tgdeferrable and not tginitdeferred and tgnargs=0 and tgqual is null and tgattr::text=''
      and tgfoid='economics_v2.guard_group_financial_expense()'::regprocedure),'exact enabled BEFORE/AFTER IUD and TRUNCATE guard bindings');
  end loop;
  perform pg_temp.ok(not exists(select 1 from pg_class c cross join lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
    where c.oid=target and a.grantee=0) and not exists(select 1 from pg_attribute where attrelid=target and attacl is not null),'closed PUBLIC/table column ACL');
  foreach role_name in array array['anon','authenticated','service_role'] loop
    perform pg_temp.ok(not has_table_privilege(role_name,target,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not has_any_column_privilege(role_name,target,'SELECT,INSERT,UPDATE,REFERENCES'),'no effective SQL table/column rights');
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,x.period_id),'42501',client_role=>role_name);
    perform pg_temp.checked(pg_temp.update_sql(f.farm_a,x.id,x.period_id,x.updated_at,current_date,1,NULL,NULL),'42501',client_role=>role_name);
    perform pg_temp.checked(pg_temp.delete_sql(f.farm_a,x.id,x.period_id,x.updated_at),'42501',client_role=>role_name);
    perform pg_temp.checked(pg_temp.read_sql(f.farm_a,'native_financial_period',x.period_id),'42501',client_role=>role_name,reading=>true);
    for q in select unnest(array['select to_jsonb(x) from economics_v2.group_financial_expenses x',
      'insert into economics_v2.group_financial_expenses default values','update economics_v2.group_financial_expenses set note=NULL',
      'delete from economics_v2.group_financial_expenses','truncate economics_v2.group_financial_expenses']) sql_text loop
      perform pg_temp.checked(q.sql_text,'42501',client_role=>role_name);
    end loop;
  end loop;
end; $structural_contract$;
set constraints all immediate;
select pg_temp.assert_rows();
select jsonb_build_object('result','fixture_reached_end','marker',f.marker,'ids',to_jsonb(f),
  'native_periods',(select jsonb_agg(to_jsonb(s) order by label) from sources s),
  'posture_period',(select value from posture_period),'posture_expense_ids',(select jsonb_agg(id) from posture_expense),
  'native_expense_ids',(select jsonb_agg(to_jsonb(e) order by label) from expense_labels e),
  'assertion_count',(select count(*) from assertions),'proof_scope','private_native_financial_expense_crud_read_only',
  'operations_fixture_reached',true,'current_read_proven',true,'sequential_stale_tokens',true,
  'source_kind_dispatch_actual_posture_unmodified',true,'posture_api_interop_scope','bounded verified rollback, not all historical tests',
  'request_idempotency',false,'historical_costs_complete',false,'http_tested',false,'public_gateway_integrated',false,
  'production_gateway_integrated',false,'concurrency_proven',false,'stronger_isolation_tested',false,'independent_review','pending',
  'native_source_policy','ornamental_only','full_cycle_tab_replacement',false,
  'required_old_regressions',jsonb_build_object('shared_financial_identity','pending','native_financial_feed','pending'),
  'cleanup','ROLLBACK; marker/UUIDs for read-only absence checks, never cleanup DELETEs') evidence from ids f;
rollback;
