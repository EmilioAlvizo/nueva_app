begin;
-- HUMAN isolated Sandbox only: execute the WHOLE file; author has not executed it.
-- Original MAX950 CREATE/READ unit, not full CRUD: runtime331 included all schema,
-- bodies/preflight/RLS/ACL/comments. Incremental UPDATE is charged to its separate unit.
-- Original baseline: fixture493 + runtime331 + contingency60 =884/950; retained coverage.
-- DELETE adaptation: fixture532 physical lines; both old regressions require fresh human reruns.
-- Existing qualified financial-period admission/guards (20261021130000,316 lines)
-- are external setup dependencies, not copied new implementation. No new runtime helper.
-- Frozen NEW economics_v2.create_group_posture_financial_expense(p_granja_id uuid,
-- p_period_id uuid,p_occurred_on date,p_amount numeric,p_category text,p_note text)
-- RETURNS uuid; economics_v2.read_group_posture_financial_expenses(p_granja_id uuid,
-- p_period_id uuid) RETURNS jsonb. No defaults, overloads, operation IDs or deduplication.
-- Both postgres-owned private INVOKER, search_path='', TimeZone=UTC; CREATE VOLATILE,
-- READ STABLE. Revoke PUBLIC/anon/authenticated/service_role EXECUTE, including guard.
-- NEW table economics_v2.group_posture_financial_expenses EXACT10 columns:
-- id uuid PK, granja_id uuid FK public.granjas(id), period_id uuid FK financial-period(id),
-- occurred_on date, amount numeric WITHOUT typmod/rounding, category text NULL,
-- note text NULL, created_by uuid FK auth.users(id), created_at/updated_at timestamptz.
-- All except category/note NOT NULL. No cascades. No qualified-parent schema changes.
-- Indexes (granja_id,period_id,occurred_on,id) and (created_by); postgres owner;
-- ENABLE/FORCE RLS, NO policies, NO PUBLIC/anon/authenticated/service_role table rights.
-- NEW guard_group_posture_financial_expense() RETURNS trigger, private postgres
-- VOLATILE INVOKER, empty path, UTC. Triggers group_posture_expense_before BEFORE ROW
-- INSERT/UPDATE/DELETE; group_posture_expense_after AFTER ROW INSERT;
-- group_posture_expense_truncate BEFORE STATEMENT TRUNCATE, all execute that guard.
-- Incremental UPDATE validates four editable fields; private owner DELETE is guarded, TRUNCATE refuses.
-- Its separate AFTER UPDATE trigger and optimistic API have their own frozen fixture.
-- BEFORE INSERT rejects supplied id/created_by/clocks, then derives UUID/auth.uid()/one
-- clock_timestamp, created_at=updated_at. No defaults on those four derived columns.
-- Guard validates raw inputs BEFORE normalization and stored row AFTER insertion;
-- rejects farm/period misbinding, nonfinite/nonpositive amounts, invalid dates/clocks,
-- forged provenance. Trim category/note; blank->NULL, NULL allowed, opaque text retained.
-- CHECKs enforce finite positive amount, finite nonfuture date, normalized text and
-- finite updated_at>=created_at; CREATE clocks stay equal. Farm/period binding uses guard.
-- CHECK names: group_posture_expense_amount_check,group_posture_expense_date_check,
-- group_posture_expense_text_check,group_posture_expense_clock_check (all validated).
-- CREATE inline live owner/editor+flag auth before/after waits; READ owner/editor/viewer.
-- Read Committed CREATE only; farm advisory group-economics:<uuid>, then actual Group,
-- purpose, mixture, period locks, repeated source checks and reauth after row-lock waits.
-- No universal concurrency-fence claim. READ has no locks/DML/VOLATILE auth helper.
-- Both validate owned financial period, Group/type/purpose/mixture bindings even EMPTY;
-- actual purpose='postura', start/source match and retained first financial close valid.
-- Date finite, starts_on<=occurred_on<=UTC today; production_closed ALLOWS later expenses.
-- No occupancy admission, active population/tracking/coverage, settled state or upper
-- production-close bound. Legacy expense: 20260826213627:861-945; metrics lower bound:
-- 20260923160000:801-806. Egg-sales option C is unchanged, not implemented in this unit.
-- CREATE compares full INSERT RETURNING and physical post-AFTER reread to its request;
-- silent BEFORE suppression/rewrite and AFTER failures cannot become success.
-- READ validates EVERY typed row (not merely SUM), full bindings, positive finite amount,
-- date/text/provenance/clocks; returns EXACT9 keys: contract_version='group-economics.forward.v3',
-- granja_id,period_id,period=UTC to_jsonb(actual full period),ledger_scope='observed_only',
-- historical_costs_complete=false,observed_count integer,ledger_total numeric,expenses array.
-- expenses are EXACT10 full actual table rows ordered occurred_on ASC,id ASC, UTC +00:00.
-- Empty authorized ledger returns []/0/0, NEVER asserts complete historical costs.
-- Errors DETAIL EXACT4 contract_version,code,field,entity_id. Auth42501/forbidden/
-- granja_id/NULL; authenticated NULL farm22023/invalid_request/granja_id/NULL precedes scope.
-- NULL period22023/invalid_request/period_id/NULL; missing/foreign42501/forbidden/period_id/id.
-- Invalid date/amount22023/invalid_request/occurred_on|amount/period_id. Dirty Group/type
-- 42501/forbidden/group_id/group_id; corrupt stored fact23514/invariant_violation/expense_id/id.
-- Forged derived INSERT/immutable UPDATE23514/invariant_violation/expense_id/id; raw DELETE has no client token.
-- Editable UPDATE invalid inputs22023; TRUNCATE entity NULL. Isolation40001/stale_write/period_id/id.
-- Missing purpose/mixture42501/forbidden/purpose_id|mixture_id/id; nonpostura22023/
-- invalid_request/purpose_id/id; invalid source date22023/invalid_request/occurred_on/mixture_id;
-- corrupt period23514/invariant_violation/period_id/id; parent reads precede aggregation.
-- No GUC/depth/role authorization bypass or swallowed errors. Human first RED42883 below
-- must precede new table/function metadata assertions. Producer/install consent is separate.

create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() purpose_a,gen_random_uuid() purpose_b;
create temp table sources as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  null::uuid period_id,case when label='today' then current_date else current_date-8 end starts_on,
  case when label='closed' then current_date-3 else null::date end ends_on
from unnest(array['today','closed','empty','foreign']) label;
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
-- Complete rows/metadata/sequences; successes exclude ONLY their returned expense UUID.
-- Generic row snapshot before first call does not inspect the proposed object's contract.
-- Fresh per-object count + SHA256 of sorted fixed-width row SHA256s replaces giant arrays.
-- Every to_jsonb(r) column/value/NULL and duplicate participates; no metadata cache/filter.
-- Integrity comparison assumes SHA256 collision resistance, not mathematical byte equality.
-- Sort only 64-character hex digests with C collation; empty sets hash the empty string.
-- Sequence last_value/is_called stay literal. Fingerprints never appear in diagnostics.
create function pg_temp.state(p_skip uuid[] default '{}',p_catalog boolean default true)
returns jsonb language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; v_rows jsonb; v_result jsonb:='{}'; v_filter text;
  v_snapshot text:=$snapshot$
    with row_hashes as materialized (
      select encode(sha256(convert_to(to_jsonb(r)::text,'UTF8')),'hex') h from %I.%I r%s
    )
    select jsonb_build_object('row_count',count(*),'sha256',
      encode(sha256(convert_to(coalesce(string_agg(h,'' order by h collate "C"),''),'UTF8')),'hex'))
    from row_hashes
  $snapshot$;
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity')
      or (n.nspname='auth' and c.relname='users')) and c.relkind in ('r','p','S')
    order by n.nspname,c.relname loop
    v_filter:=case when t.nspname='economics_v2' and t.relname='group_posture_financial_expenses'
      then ' where not (r.id=any($1))' else '' end;
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into v_rows;
    else
      execute format(v_snapshot,t.nspname,t.relname,v_filter) into v_rows using p_skip;
    end if;
    v_result:=v_result||jsonb_build_object(t.nspname||'.'||t.relname,v_rows);
  end loop;
  if p_catalog then
    for t in select unnest(array['pg_class','pg_attribute','pg_constraint','pg_trigger','pg_proc','pg_policy','pg_index']) name loop
      execute format(v_snapshot,'pg_catalog',t.name,'') into v_rows;
      v_result:=v_result||jsonb_build_object('catalog.'||t.name,v_rows);
    end loop;
  end if;
  return v_result;
end; $$;
select pg_temp.ok(current_user='postgres','human private owner-controlled fixture');
select set_config('TimeZone','UTC',true);
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Expense fixture A',owner_a from ids
union all select farm_b,owner_b,'Expense fixture B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Expense type A',owner_a from ids union all select type_b,farm_b,'Expense type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select purpose_a,farm_a,'Actual posture A','postura',owner_a from ids
union all select purpose_b,farm_b,'Actual posture B','postura',owner_b from ids;
do $setup$ declare f record; s record; v_farm uuid; v_actor uuid; v_period jsonb; begin
  select * into f from pg_temp.ids;
  for s in select * from pg_temp.sources order by label loop
    v_farm:=case when s.label='foreign' then f.farm_b else f.farm_a end;
    v_actor:=case when s.label='foreign' then f.owner_b else f.owner_a end;
    perform pg_temp.actor(v_actor); -- Real source INSERT guards require current auth, too.
    insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
    values(s.group_id,v_farm,case when s.label='foreign' then f.type_b else f.type_a end,'Expense '||s.label,v_actor);
    insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
    values(s.mixture_id,v_farm,s.group_id,s.starts_on,s.ends_on,v_actor);
    v_period:=economics_v2.admit_group_posture_financial_period(p_granja_id=>v_farm,
      p_group_id=>s.group_id,p_purpose_id=>case when s.label='foreign' then f.purpose_b else f.purpose_a end,p_mixture_id=>s.mixture_id);
    update pg_temp.sources set period_id=(v_period->>'id')::uuid where label=s.label;
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $setup$;
set constraints all immediate;
create temp table before_first as select pg_temp.state('{}',false) value,clock_timestamp() started;
-- FIRST NEW runtime reference: valid setup and named typed call; uncaught human RED42883.
create temp table first_create as
select economics_v2.create_group_posture_financial_expense(p_granja_id=>f.farm_a::uuid,
  p_period_id=>s.period_id::uuid,p_occurred_on=>current_date::date,p_amount=>12.345::numeric,
  p_category=>'  Veterinary  '::text,p_note=>'   '::text) id
from ids f cross join sources s where s.label='today';
select pg_temp.ok(pg_temp.state(array[c.id],false)=b.value,'first CREATE changes exactly its returned expense; no source/auth/sequence changes')
from first_create c cross join before_first b;
create temp table expected(id uuid primary key,farm uuid,period uuid,day date,amount numeric,
  category text,note text,actor uuid,started timestamptz,finished timestamptz);
insert into expected select c.id,f.farm_a,s.period_id,current_date,12.345,'Veterinary',null,
  f.owner_a,b.started,clock_timestamp() from first_create c cross join ids f cross join before_first b cross join sources s where s.label='today';
create function pg_temp.create_sql(p_farm uuid,p_period uuid,p_day date default current_date,
  p_amount numeric default 1,p_category text default null,p_note text default null)
returns text language sql as $$
  select format('select to_jsonb(economics_v2.create_group_posture_financial_expense(p_granja_id=>%L::uuid,p_period_id=>%L::uuid,p_occurred_on=>%L::date,p_amount=>%L::numeric,p_category=>%L::text,p_note=>%L::text))',p_farm,p_period,p_day,p_amount,p_category,p_note);
$$;
create function pg_temp.read_sql(p_farm uuid,p_period uuid) returns text language sql as $$
  select format('select economics_v2.read_group_posture_financial_expenses(p_granja_id=>%L::uuid,p_period_id=>%L::uuid)',p_farm,p_period);
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_code text default null,
  p_field text default null,p_entity uuid default null,p_create boolean default false,p_role text default null)
returns jsonb language plpgsql as $$
declare v_before jsonb; v_result jsonb; v_state text; v_detail text; v_id uuid;
  v_after jsonb; v_diff jsonb; v_role text:=current_user; v_timezone text:=current_setting('TimeZone');
begin
  v_before:=pg_temp.state(); perform set_config('expense_fixture.readonly',case when p_create then 'off' else 'on' end,true);
  begin
    if p_role is not null then execute format('set local role %I',p_role); end if;
    execute p_sql into v_result;
  exception when others then
    get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
  end;
  reset role;
  perform set_config('expense_fixture.readonly','off',true);
  if p_state is null and v_state is not null then raise exception 'Unexpected %: %; %',v_state,p_sql,v_detail; end if;
  if p_state is not null then
    perform pg_temp.ok(v_state=p_state,'typed refusal '||p_state||': '||p_sql);
    if p_code is not null then
      perform pg_temp.ok(v_detail::jsonb=jsonb_build_object('contract_version','group-economics.forward.v3',
        'code',p_code,'field',p_field,'entity_id',p_entity),'EXACT4 error detail, including entity');
    end if;
  elsif p_create then
    v_id:=(v_result#>>'{}')::uuid;
    perform pg_temp.ok(v_id is not null,'CREATE returns real nonnull UUID');
  end if;
  v_after:=pg_temp.state(case when v_id is null then '{}'::uuid[] else array[v_id] end);
  -- Failure-only diagnostics: no row values, auth data, result payloads or hashes.
  if (v_after=v_before) is not true then
    select coalesce(jsonb_agg(jsonb_build_object(
      'object',coalesce(b.key,a.key),'before_present',b.key is not null,'after_present',a.key is not null,
      'before_type',coalesce(jsonb_typeof(b.value),'missing'),'after_type',coalesce(jsonb_typeof(a.value),'missing'),
      'before_count',case jsonb_typeof(b.value)
        when 'array' then jsonb_array_length(b.value)
        when 'object' then coalesce((b.value->>'row_count')::bigint,(select count(*) from jsonb_object_keys(b.value))) else null end,
      'after_count',case jsonb_typeof(a.value)
        when 'array' then jsonb_array_length(a.value)
        when 'object' then coalesce((a.value->>'row_count')::bigint,(select count(*) from jsonb_object_keys(a.value))) else null end
      ) order by coalesce(b.key,a.key)),'[]'::jsonb) into v_diff
    from jsonb_each(v_before) b full join jsonb_each(v_after) a on a.key=b.key
    where b.value is distinct from a.value;
    raise exception using errcode='P0001',
      message='all business rows, metadata and sequences unchanged except exactly returned new expense',
      detail=jsonb_build_object('diagnostic','expense_fixture_state_mismatch',
        'sql_shape',regexp_replace(p_sql,$redact$'([^']|'')*'$redact$,'?','g'),
        'create_mode',p_create,'excluded_expense_id',v_id,'result_type',jsonb_typeof(v_result),
        'caller_role',v_role,'requested_role',p_role,'role_after_reset',current_user,
        'caller_timezone',v_timezone,'timezone_after',current_setting('TimeZone'),
        'differing_object_count',jsonb_array_length(v_diff),'differing_objects',v_diff)::text;
  end if;
  perform pg_temp.ok(v_after=v_before,
    'all business rows, metadata and sequences unchanged except exactly returned new expense');
  return v_result;
end; $$;
-- AFTER STATEMENT observers cannot mask a BEFORE ROW domain refusal with ZD001.
create function pg_temp.observe() returns trigger language plpgsql as $$
begin
  if current_setting('expense_fixture.readonly',true)='on' then
    raise exception using errcode='ZD001',message='Unexpected persistent DML attempt';
  end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users'))
      and c.relkind in ('r','p') loop
    execute format('create trigger expense_fixture_observer after insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe()',t.nspname,t.relname);
  end loop;
end; $observers$;
create function pg_temp.assert_rows() returns void language plpgsql set timezone='UTC' as $$
begin
  perform pg_temp.ok(not exists(select 1 from pg_temp.expected e
    left join economics_v2.group_posture_financial_expenses x on x.id=e.id
    where x.id is null or row(x.granja_id,x.period_id,x.occurred_on,x.amount,x.category,x.note,x.created_by)
      is distinct from row(e.farm,e.period,e.day,e.amount,e.category,e.note,e.actor)
      or x.created_at is null or not isfinite(x.created_at) or x.created_at<e.started
      or x.created_at>e.finished or x.updated_at is distinct from x.created_at),'literal rows, actor, precision, normalized texts and bounded equal server clocks');
end; $$;
create function pg_temp.assert_read(p_farm uuid,p_period uuid,p_actual jsonb default null) returns jsonb
language plpgsql set timezone='UTC' as $$
declare v_actual jsonb; v_rows jsonb; v_period jsonb; v_total numeric; v_count integer;
begin
  perform pg_temp.assert_rows();
  v_actual:=coalesce(p_actual,pg_temp.checked(pg_temp.read_sql(p_farm,p_period)));
  select coalesce(jsonb_agg(jsonb_build_object('id',e.id,'granja_id',e.farm,'period_id',e.period,
    'occurred_on',e.day,'amount',e.amount,'category',e.category,'note',e.note,'created_by',e.actor,
    'created_at',x.created_at,'updated_at',x.updated_at) order by e.day,e.id),'[]'::jsonb),coalesce(sum(e.amount),0),count(*)
  into v_rows,v_total,v_count from pg_temp.expected e join economics_v2.group_posture_financial_expenses x on x.id=e.id
  where e.farm=p_farm and e.period=p_period;
  select to_jsonb(p) into v_period from economics_v2.group_posture_financial_periods p where p.id=p_period;
  perform pg_temp.ok(v_actual=jsonb_build_object('contract_version','group-economics.forward.v3',
    'granja_id',p_farm,'period_id',p_period,'period',v_period,'ledger_scope','observed_only',
    'historical_costs_complete',false,'observed_count',v_count,'ledger_total',v_total,'expenses',v_rows),
    'EXACT9 envelope; literal ordered EXACT10 rows; total is observed ledger only');
  return v_actual;
end; $$;
create function pg_temp.add_expense(p_period uuid,p_day date,p_amount numeric,p_category text,p_note text)
returns uuid language plpgsql as $$
declare f record; v_id uuid; v_started timestamptz:=clock_timestamp();
begin
  select * into f from pg_temp.ids;
  v_id:=(pg_temp.checked(pg_temp.create_sql(f.farm_a,p_period,p_day,p_amount,p_category,p_note),p_create=>true)#>>'{}')::uuid;
  insert into pg_temp.expected values(v_id,f.farm_a,p_period,p_day,p_amount,nullif(btrim(p_category),''),
    nullif(btrim(p_note),''),auth.uid(),v_started,clock_timestamp());
  perform pg_temp.assert_rows();
  return v_id;
end; $$;
do $positive$ declare f record; s record; v_before jsonb; v_result jsonb; v_id uuid; begin
  select * into f from pg_temp.ids;
  perform pg_temp.assert_rows();
  select * into s from pg_temp.sources where label='today';
  perform pg_temp.add_expense(s.period_id,current_date,0.005,null,'  actual expense  ');
  perform pg_temp.actor(f.editor_a);
  perform pg_temp.add_expense(s.period_id,current_date,2.650,'   ',null);
  perform pg_temp.assert_read(f.farm_a,s.period_id);
  perform pg_temp.ok((select array_agg(amount order by amount)=array[0.005,2.650,12.345]::numeric[] from pg_temp.expected),
    'three literal unrounded amounts total exactly 15, not rounded cents');
  perform pg_temp.actor(f.viewer_a);
  v_result:=pg_temp.assert_read(f.farm_a,s.period_id);
  perform pg_temp.ok(v_result->'ledger_total'='15.000'::jsonb,'independent literal total15');
  perform pg_temp.actor(f.owner_a);
  perform pg_temp.assert_read(f.farm_a,(select period_id from pg_temp.sources where label='empty'));
  select * into s from pg_temp.sources where label='closed';
  perform pg_temp.ok((select status='production_closed' and starts_on=current_date-8 and ends_on=current_date-3
    from economics_v2.group_posture_financial_periods where id=s.period_id),'real past closed production');
  perform pg_temp.add_expense(s.period_id,s.starts_on,3.125,'Cost',null);
  perform pg_temp.add_expense(s.period_id,current_date,7.875,null,null);
  v_result:=pg_temp.assert_read(f.farm_a,s.period_id);
  perform pg_temp.ok(v_result->'ledger_total'='11'::jsonb,'start inclusive and today AFTER production close, total11');
  perform set_config('TimeZone','Pacific/Auckland',true);
  perform pg_temp.ok(pg_temp.assert_read(f.farm_a,s.period_id,pg_temp.checked(pg_temp.read_sql(f.farm_a,s.period_id)))=v_result,'ambient caller read compared to separately typed UTC oracle');
  perform pg_temp.ok(current_setting('TimeZone')='Pacific/Auckland','function UTC settings restore caller timezone');
  perform set_config('TimeZone','UTC',true);
end; $positive$;
do $refusals$ declare f record; s record; q record; v_sql text; begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='closed';
  for q in select unnest(array[null::date,s.starts_on-1,current_date+1,'infinity'::date,'-infinity'::date]) as tested_date loop
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,s.period_id,q.tested_date),'22023','invalid_request','occurred_on',s.period_id);
  end loop;
  for q in select unnest(array[null::numeric,0,-1,'NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric]) amount loop
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,s.period_id,current_date,q.amount),'22023','invalid_request','amount',s.period_id);
  end loop;
  for q in select unnest(array[null::uuid,gen_random_uuid(),(select period_id from pg_temp.sources where label='foreign')]) period loop
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,q.period),case when q.period is null then '22023' else '42501' end,
      case when q.period is null then 'invalid_request' else 'forbidden' end,'period_id',q.period);
    perform pg_temp.checked(pg_temp.read_sql(f.farm_a,q.period),case when q.period is null then '22023' else '42501' end,
      case when q.period is null then 'invalid_request' else 'forbidden' end,'period_id',q.period);
  end loop;
  for q in select unnest(array[null::uuid,gen_random_uuid(),f.farm_b]) farm loop
    perform pg_temp.checked(pg_temp.create_sql(q.farm,s.period_id),case when q.farm is null then '22023' else '42501' end,
      case when q.farm is null then 'invalid_request' else 'forbidden' end,'granja_id',null);
    perform pg_temp.checked(pg_temp.read_sql(q.farm,s.period_id),case when q.farm is null then '22023' else '42501' end,
      case when q.farm is null then 'invalid_request' else 'forbidden' end,'granja_id',null);
  end loop;
  for q in select unnest(array[f.viewer_a,f.owner_b,null::uuid]) actor loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,s.period_id),'42501','forbidden','granja_id',null);
    if q.actor is distinct from f.viewer_a then
      perform pg_temp.checked(pg_temp.read_sql(f.farm_a,s.period_id),'42501','forbidden','granja_id',null);
    end if;
  end loop;
  perform pg_temp.checked(pg_temp.read_sql(null,null),'42501','forbidden','granja_id',null);
  perform pg_temp.checked(pg_temp.create_sql(null,null),'42501','forbidden','granja_id',null);
  perform pg_temp.actor(f.owner_a);
end; $refusals$;
do $live_scope$ declare f record; s record; q record; v_before jsonb; begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='empty';
  for q in select * from (values
    ('flag',format('update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=%L',f.farm_a),f.owner_a,'granja_id',null::uuid),
    ('revoked editor',format('delete from public.miembros_granja where granja_id=%L and user_id=%L',f.farm_a,f.editor_a),f.editor_a,'granja_id',null::uuid),
    ('revoked viewer',format('delete from public.miembros_granja where granja_id=%L and user_id=%L',f.farm_a,f.viewer_a),f.viewer_a,'granja_id',null::uuid),
    ('dirty type',format('update public.grupos set tipo_animal_id=%L where id=%L',f.type_b,s.group_id),f.owner_a,'group_id',s.group_id)) x(label,mutation,actor,field,entity) loop
    v_before:=pg_temp.state();
    begin
      execute q.mutation; perform pg_temp.actor(q.actor);
      perform pg_temp.checked(pg_temp.create_sql(f.farm_a,s.period_id),'42501','forbidden',q.field,q.entity);
      perform pg_temp.checked(pg_temp.read_sql(f.farm_a,s.period_id),'42501','forbidden',q.field,q.entity);
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.actor(f.owner_a);
    perform pg_temp.ok(pg_temp.state()=v_before,'live empty-ledger scope probe fully restored: '||q.label);
  end loop;
end; $live_scope$;
create function pg_temp.fault() returns trigger language plpgsql as $$
declare v_mode text:=current_setting('expense_fixture.fault',true);
begin
  if tg_when='BEFORE' then
    if v_mode='skip' then return null; end if;
    if v_mode='rewrite' then new.amount:=new.amount+1; end if;
    if v_mode='forge' then new.created_by:=(select owner_b from pg_temp.ids); end if;
    if v_mode='before' then raise exception using errcode='ZF001',message='Injected BEFORE fault'; end if;
    return new;
  end if;
  if v_mode='after' then
    update public.grupos set nombre='Must roll back AFTER failure' where id=(select group_id from pg_temp.sources where label='closed');
    raise exception using errcode='ZF001',message='Injected AFTER fault including source write';
  end if;
  return null;
end; $$;
create trigger zz_expense_fixture_before before insert on economics_v2.group_posture_financial_expenses
for each row execute function pg_temp.fault();
create trigger zz_expense_fixture_after after insert on economics_v2.group_posture_financial_expenses
for each statement execute function pg_temp.fault();
do $faults_and_tamper$ declare f record; s record; q record; v_id uuid; v_sql text; v_before jsonb;
  v_scope jsonb; v_scoped jsonb; v_rows jsonb; v_observer text;
  v_original economics_v2.group_posture_financial_expenses%rowtype; v_changed economics_v2.group_posture_financial_expenses%rowtype; begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='closed';
  select id into v_id from pg_temp.expected order by id limit 1;
  for q in select unnest(array['before','after','skip','rewrite','forge']) mode loop
    perform set_config('expense_fixture.fault',q.mode,true);
    perform pg_temp.checked(pg_temp.create_sql(f.farm_a,s.period_id),
      case when q.mode in ('before','after') then 'ZF001' else '23514' end,p_create=>true);
  end loop;
  perform set_config('expense_fixture.fault','',true);
  for q in select * from (values ('id',gen_random_uuid()::text),('created_by',f.owner_b::text),
    ('created_at','2000-01-01T00:00:00+00'),('updated_at','infinity')) x(col,value) loop
    v_sql:=format('insert into economics_v2.group_posture_financial_expenses(granja_id,period_id,occurred_on,amount,%I) values(%L,%L,current_date,1,%L)',q.col,f.farm_a,s.period_id,q.value);
    perform pg_temp.checked(v_sql,'23514','invariant_violation','expense_id',case when q.col='id' then q.value::uuid else null end);
  end loop;
  perform pg_temp.checked(format('insert into economics_v2.group_posture_financial_expenses(granja_id,period_id,occurred_on,amount) values(%L,%L,current_date,1)',
    f.farm_a,(select period_id from pg_temp.sources where label='foreign')),'42501','forbidden','period_id',(select period_id from pg_temp.sources where label='foreign'));
  for q in select unnest(array[null::numeric,0,-1,'NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric]) amount loop
    perform pg_temp.checked(format('insert into economics_v2.group_posture_financial_expenses(granja_id,period_id,occurred_on,amount) values(%L,%L,current_date,%L::numeric)',
      f.farm_a,s.period_id,q.amount),'22023','invalid_request','amount',s.period_id);
  end loop;
  for q in select unnest(array[null::date,s.starts_on-1,current_date+1,'infinity'::date,'-infinity'::date]) as tested_date loop
    perform pg_temp.checked(format('insert into economics_v2.group_posture_financial_expenses(granja_id,period_id,occurred_on,amount) values(%L,%L,%L::date,1)',
      f.farm_a,s.period_id,q.tested_date),'22023','invalid_request','occurred_on',s.period_id);
  end loop;
  for q in select * from (values ('amount=0','amount'),('amount=-1','amount'),
    ('amount=''NaN''','amount'),('amount=''Infinity''','amount'),('occurred_on=current_date+1','occurred_on')) x(assignment,field) loop
    perform pg_temp.checked(format('update economics_v2.group_posture_financial_expenses set %s where id=%L',q.assignment,v_id),
      '22023','invalid_request',q.field,(select period_id from economics_v2.group_posture_financial_expenses where id=v_id));
  end loop;
  for q in select unnest(array['created_by=null','created_at=''infinity''','period_id=null']) assignment loop
    perform pg_temp.checked(format('update economics_v2.group_posture_financial_expenses set %s where id=%L',q.assignment,v_id),
      '23514','invariant_violation','expense_id',v_id);
  end loop;
  -- Legal raw owner UPDATE has no expected-token claim; roll it back before CREATE oracles.
  select * into strict v_original from economics_v2.group_posture_financial_expenses where id=v_id;
  v_before:=pg_temp.state();
  begin
    update economics_v2.group_posture_financial_expenses set note='changed' where id=v_id returning * into v_changed;
    perform pg_temp.ok(v_changed.updated_at is not null and isfinite(v_changed.updated_at)
      and v_changed.updated_at>v_original.updated_at,'legal UPDATE derives an advancing finite token');
    v_original.note:='changed'; v_original.updated_at:=v_changed.updated_at;
    perform pg_temp.ok(v_changed is not distinct from v_original,'legal UPDATE changes exactly note and server clock');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'legal UPDATE rollback restores all business/catalog/sequence state');
  perform pg_temp.actor(f.owner_a);
  select * into strict v_original from economics_v2.group_posture_financial_expenses where id=v_id;
  v_scope:=economics_v2.read_group_posture_financial_expenses(v_original.granja_id,v_original.period_id);
  v_before:=pg_temp.state(); v_scoped:=pg_temp.state(array[v_id]); v_observer:=current_setting('expense_fixture.readonly',true);
  begin
    perform set_config('expense_fixture.readonly','off',true); -- Fixture observer only, never production authorization.
    delete from economics_v2.group_posture_financial_expenses where id=v_id returning * into v_changed;
    perform pg_temp.ok(v_changed is not distinct from v_original and not exists(
      select 1 from economics_v2.group_posture_financial_expenses where id=v_id),'raw DELETE full OLD and physical absence');
    perform pg_temp.ok(pg_temp.state(array[v_id])=v_scoped,'raw DELETE preserves every unrelated row/catalog/sequence');
    select coalesce(jsonb_agg(r order by n),'[]'::jsonb) into v_rows
      from jsonb_array_elements(v_scope->'expenses') with ordinality x(r,n) where (r->>'id')::uuid<>v_id;
    perform pg_temp.ok(economics_v2.read_group_posture_financial_expenses(v_original.granja_id,v_original.period_id)=
      (v_scope||jsonb_build_object('expenses',v_rows,'observed_count',(v_scope->>'observed_count')::integer-1,
        'ledger_total',(v_scope->>'ledger_total')::numeric-v_original.amount)),'raw DELETE exact remaining ledger and period metadata');
    perform set_config('expense_fixture.readonly',coalesce(v_observer,''),true);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before and current_setting('expense_fixture.readonly',true) is not distinct from v_observer,
    'raw DELETE verified rollback restores full baseline and fixture observer');
  perform pg_temp.checked('truncate economics_v2.group_posture_financial_expenses','23514','invariant_violation','expense_id',null);
  perform pg_temp.assert_read(f.farm_a,s.period_id);
end; $faults_and_tamper$;
do $private_contract$ declare p record; q record; t record; v_table oid; v_names text[]; begin
  v_table:='economics_v2.group_posture_financial_expenses'::regclass;
  select * into t from pg_class where oid=v_table;
  perform pg_temp.ok(t.relowner='postgres'::regrole and t.relrowsecurity and t.relforcerowsecurity
    and not exists(select 1 from pg_policy where polrelid=v_table)
    and not exists(select 1 from aclexplode(coalesce(t.relacl,acldefault('r',t.relowner))) a where a.grantee=0),'private FORCE RLS, no policy/PUBLIC rights');
  select array_agg(attname::text order by attnum) into v_names from pg_attribute where attrelid=v_table and attnum>0 and not attisdropped;
  perform pg_temp.ok(v_names=array['id','granja_id','period_id','occurred_on','amount','category','note','created_by','created_at','updated_at'], 'EXACT10 physical columns');
  for q in select * from (values ('id','uuid'),('granja_id','uuid'),('period_id','uuid'),('occurred_on','date'),('amount','numeric'),
    ('category','text'),('note','text'),('created_by','uuid'),('created_at','timestamp with time zone'),('updated_at','timestamp with time zone')) x(col,type_name) loop
    perform pg_temp.ok((select atttypid=q.type_name::regtype and atttypmod=-1 and attnotnull=(q.col not in ('category','note'))
      and (q.col not in ('id','created_by','created_at','updated_at') or not atthasdef)
      from pg_attribute where attrelid=v_table and attname=q.col),'exact type/nullability/no derived default: '||q.col);
  end loop;
  perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=v_table and c.contype='p'
    and c.conkey=array[(select attnum from pg_attribute where attrelid=v_table and attname='id')]::smallint[]),'UUID primary key');
  for q in select * from (values ('group_posture_expense_amount_check',array['amount']),
    ('group_posture_expense_date_check',array['occurred_on']),('group_posture_expense_text_check',array['category','note']),
    ('group_posture_expense_clock_check',array['created_at','updated_at'])) x(name,cols) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=v_table and c.contype='c'
      and c.conname=q.name and c.convalidated and not c.connoinherit
      and (select array_agg(a.attname::text order by a.attnum) from unnest(c.conkey) k(att)
        join pg_attribute a on a.attrelid=v_table and a.attnum=k.att)=q.cols),'structured validated CHECK columns: '||q.name);
  end loop;
  for q in select * from (values ('granja_id','public.granjas'),('period_id','economics_v2.group_posture_financial_periods'),('created_by','auth.users')) x(col,parent) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=v_table and c.contype='f' and c.convalidated
      and c.confrelid=q.parent::regclass and c.confdeltype in ('a','r') and c.confupdtype in ('a','r')
      and c.conkey=array[(select attnum from pg_attribute where attrelid=v_table and attname=q.col)]::smallint[]
      and c.confkey=array[(select attnum from pg_attribute where attrelid=q.parent::regclass and attname='id')]::smallint[]),'structured noncascading FK: '||q.col);
  end loop;
  for q in select * from (values (array['granja_id','period_id','occurred_on','id']), (array['created_by'])) x(cols) loop
    perform pg_temp.ok(exists(select 1 from pg_index i where i.indrelid=v_table and i.indisvalid and i.indisready and i.indpred is null
      and (select array_agg(a.attname::text order by k.n) from unnest(i.indkey::smallint[]) with ordinality k(att,n)
        join pg_attribute a on a.attrelid=v_table and a.attnum=k.att)=q.cols),'ordered FK/read index');
  end loop;
  for q in select * from (values
    ('create_group_posture_financial_expense','uuid,uuid,date,numeric,text,text','uuid','v',array['p_granja_id','p_period_id','p_occurred_on','p_amount','p_category','p_note']),
    ('read_group_posture_financial_expenses','uuid,uuid','jsonb','s',array['p_granja_id','p_period_id']),
    ('guard_group_posture_financial_expense','','trigger','v','{}'::text[])) x(name,args,result,volatility,argnames) loop
    select * into strict p from pg_proc where oid=format('economics_v2.%s(%s)',q.name,q.args)::regprocedure;
    perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile::text=q.volatility
      and p.prorettype=q.result::regtype and not p.proretset and p.pronargdefaults=0
      and coalesce(p.proargnames,'{}')=q.argnames and p.proconfig @> array['search_path=""','TimeZone=UTC']
      and (select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname=q.name)
      and not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a where a.grantee=0 and a.privilege_type='EXECUTE'),'exact private function contract: '||q.name);
    for t in select unnest(array['anon','authenticated','service_role']) role_name loop
      perform pg_temp.ok(not has_function_privilege(t.role_name,p.oid,'EXECUTE'),'no client/service EXECUTE');
    end loop;
  end loop;
  for q in select * from (values ('group_posture_expense_before',31),('group_posture_expense_after',5),
    ('group_posture_expense_after_update',17),('group_posture_expense_after_delete',9),('group_posture_expense_truncate',34)) x(name,kind) loop
    perform pg_temp.ok(exists(select 1 from pg_trigger where tgrelid=v_table and tgname=q.name and tgtype=q.kind
      and tgenabled='O' and not tgisinternal and tgfoid='economics_v2.guard_group_posture_financial_expense()'::regprocedure),'exact enabled integrity trigger: '||q.name);
  end loop;
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    perform pg_temp.ok(not has_table_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not has_any_column_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,REFERENCES'),'no table or column privileges');
    perform pg_temp.checked(pg_temp.read_sql((select farm_a from pg_temp.ids),(select period_id from pg_temp.sources where label='empty')),'42501',p_role=>q.role_name);
    perform pg_temp.checked(pg_temp.create_sql((select farm_a from pg_temp.ids),(select period_id from pg_temp.sources where label='empty')),'42501',p_role=>q.role_name);
    perform pg_temp.checked('select to_jsonb(x) from economics_v2.group_posture_financial_expenses x','42501',p_role=>q.role_name);
    perform pg_temp.checked('insert into economics_v2.group_posture_financial_expenses default values','42501',p_role=>q.role_name);
    perform pg_temp.checked('update economics_v2.group_posture_financial_expenses set amount=1','42501',p_role=>q.role_name);
    perform pg_temp.checked('delete from economics_v2.group_posture_financial_expenses','42501',p_role=>q.role_name);
    perform pg_temp.checked('truncate economics_v2.group_posture_financial_expenses','42501',p_role=>q.role_name);
  end loop;
end; $private_contract$;
set constraints all immediate;
select pg_temp.assert_rows();
select jsonb_build_object('result','fixture_reached_end','marker',f.marker,'ids',to_jsonb(f),
  'financial_periods',(select jsonb_agg(to_jsonb(s) order by label) from sources s),
  'expense_ids',(select jsonb_agg(id order by id) from expected),'assertion_count',(select count(*) from assertions),
  'proof_scope','private_posture_expense_create_read_only','expense_crud_complete',false,
  'historical_costs_complete',false,'idempotency_proven',false,'http_tested',false,
  'production_gateway_integrated',false,'concurrency_proven',false,'independent_review','pending',
  'cleanup','ROLLBACK; IDs are for read-only absence checks, never cleanup DELETEs') evidence from ids f;
rollback;
