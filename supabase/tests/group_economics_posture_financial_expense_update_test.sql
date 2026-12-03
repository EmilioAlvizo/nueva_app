begin;
-- HUMAN isolated Sandbox only: execute the WHOLE file. Author has not executed SQL.
-- This fixture freezes a FUTURE private UPDATE, not an installation or production API.
-- MAX1100 whole unit: full READ100 + full guard155 + UPDATE120 + DDL/preflight/ACL55
-- = runtime430; future old-fixture adaptation60 + contingency40 are separately reserved.
-- Every new fixture line/helper/comment counts; fixture absolute cap570, target500.
-- DELETE adaptation: fixture533 physical lines; both old regressions require fresh human reruns.
-- Qualified external setup: 20261021130000 financial periods and 20261021200000
-- CREATE/READ expenses. Existing six-argument CREATE body is NOT replaced in this unit.
-- Full replacement bodies count, not changed lines; no uncharged new runtime helper.
-- NEW economics_v2.update_group_posture_financial_expense(p_granja_id uuid,
-- p_expense_id uuid,p_period_id uuid,p_expected_updated_at timestamptz,
-- p_occurred_on date,p_amount numeric,p_category text,p_note text) RETURNS jsonb.
-- EXACT2 result keys expense_id UUID, updated_at finite full-precision timestamptz.
-- Required eight arguments; no defaults/overload. postgres VOLATILE INVOKER,
-- search_path='', TimeZone=UTC; no PUBLIC/anon/authenticated/service_role EXECUTE.
-- Expected token comes from actual READ, never rounded milliseconds. UPDATE predicate
-- includes the token; mismatch must not overwrite. Four fields replace, not PATCH:
-- occurred_on,amount,category,note. NULL note clears. Trim opaque text; blank becomes NULL.
-- Immutable id/granja_id/period_id/created_by/created_at retain ORIGINAL creator.
-- Guard rejects caller-forged clocks; derives greatest(clock_timestamp(),OLD.updated_at
-- + interval '1 microsecond'), including no-op input. Finite monotonic clock, no strict
-- upper wall-clock bound on updated_at; overflow rejects, never caught as success.
-- Raw postgres UPDATE of four legal fields has NO client expected-token guarantee.
-- No role/GUC/trigger-depth authorization bypass in runtime. Private clients lack DML.
-- Live owner/editor + enabled flag before/after waits; viewer READ only. Lock order:
-- farm advisory -> Group/type/purpose/mixture -> period -> expense, fresh rechecks.
-- Metadata global->farm contention can abort; no global barrier/deadlock-immunity claim.
-- Authoritative farm/period/expense binding; no occupancy, invented settled state or
-- upper production-close date. Finite starts_on <= occurred_on <= UTC today.
-- Error DETAIL EXACT4: contract_version='group-economics.forward.v3',code,field,entity_id.
-- NULL/nonfinite token:22023/invalid_request/expected_updated_at/expense_id;
-- mismatch:40001/stale_write/expected_updated_at/expense_id. NULL expense:
-- 22023/invalid_request/expense_id/NULL. Missing/foreign/misbound row or nonnull period:
-- 42501/forbidden/expense_id/expense_id. NULL period:22023/invalid_request/period_id/NULL.
-- Farm/auth errors retain CREATE convention; invalid date/amount retain field/period_id.
-- Auth:42501/forbidden/granja_id/NULL; authenticated NULL farm:
-- 22023/invalid_request/granja_id/NULL. No disclosure of inaccessible foreign rows.
-- Forged immutable/derived row:23514/invariant_violation/expense_id/expense_id.
-- Stronger isolation retains40001/stale_write/period_id/period_id; not exercised here.
-- Source/period validation errors retain qualified READ conventions. AFTER fault must
-- fail closed; full RETURNING vs request and physical reread, actor/source rechecks.
-- Future DDL changes clock CHECK to finite updated_at>=created_at, replaces FULL READ
-- and INSERT+UPDATE guard, adds separate group_posture_expense_after_update AFTER ROW
-- UPDATE binding; retains existing BEFORE INSERT/UPDATE/DELETE, AFTER INSERT/TRUNCATE.
-- Private owner DELETE is guarded without client-token claim; TRUNCATE refuses. READ shape unchanged.
-- Deferred old fixture493: revise blanket UPDATE rejection410-414 within60 adapted
-- lines after human RED/producer consent; keep CREATE equal-clock oracle258-259 strict.
-- No old fixture green claim. First named UPDATE below must be uncaught human RED42883
-- before UPDATE metadata lookup. Sequential staleness only, not concurrent-session proof.
select set_config('TimeZone','UTC',true);
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() purpose_a,gen_random_uuid() purpose_b;
create temp table sources as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  null::uuid period_id,current_date-8 starts_on,
  case when label='closed' then current_date-3 else null::date end ends_on
from unnest(array['closed','other','foreign']) label;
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
-- Fresh full-row multiset fingerprints, no giant JSON arrays or cached metadata.
-- SHA256 collision resistance is assumed; all duplicates/columns/NULLs participate.
-- UTC typed serialization precedes JSON, independent of the caller's timezone.
create function pg_temp.state(p_skip uuid default null) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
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
      then ' where r.id is distinct from $1' else '' end;
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into v_rows;
    else execute format(v_snapshot,t.nspname,t.relname,v_filter) into v_rows using p_skip;
    end if;
    v_result:=v_result||jsonb_build_object(t.nspname||'.'||t.relname,v_rows);
  end loop;
  for t in select unnest(array['pg_class','pg_attribute','pg_constraint','pg_trigger','pg_proc',
    'pg_policy','pg_index','pg_namespace','pg_description','pg_default_acl','pg_auth_members']) name loop
    execute format(v_snapshot,'pg_catalog',t.name,'') into v_rows;
    v_result:=v_result||jsonb_build_object('catalog.'||t.name,v_rows);
  end loop;
  return v_result;
end; $$;
create function pg_temp.same_state(p_before jsonb,p_after jsonb) returns void language plpgsql as $$
declare v_diff jsonb;
begin
  if p_before is distinct from p_after then
    select jsonb_agg(jsonb_build_object('object',coalesce(b.key,a.key),
      'before_count',b.value->'row_count','after_count',a.value->'row_count') order by coalesce(b.key,a.key))
    into v_diff from jsonb_each(p_before) b full join jsonb_each(p_after) a on a.key=b.key
    where b.value is distinct from a.value;
    raise exception using message='Unexpected persistent state change',
      detail=jsonb_build_object('differing_object_count',jsonb_array_length(v_diff),'objects',v_diff)::text;
  end if;
  perform pg_temp.ok(true,'all business rows, metadata, bodies, ACLs and sequences invariant except exact target');
end; $$;
select pg_temp.ok(current_user='postgres','human postgres-controlled private fixture');
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Update fixture A',owner_a from ids
union all select farm_b,owner_b,'Update fixture B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Update type A',owner_a from ids union all select type_b,farm_b,'Update type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select purpose_a,farm_a,'Actual posture A','postura',owner_a from ids
union all select purpose_b,farm_b,'Actual posture B','postura',owner_b from ids;
create temp table expected (like economics_v2.group_posture_financial_expenses);
create temp table expense_labels(label text primary key,id uuid not null,initial_token timestamptz not null);
do $setup$ declare f record; s record; v_farm uuid; v_actor uuid; v_period jsonb;
  v_id uuid; v_day date; v_amount numeric; v_started timestamptz;
begin
  select * into f from pg_temp.ids;
  for s in select * from pg_temp.sources order by label loop
    v_farm:=case when s.label='foreign' then f.farm_b else f.farm_a end;
    v_actor:=case when s.label='foreign' then f.owner_b else f.owner_a end;
    perform pg_temp.actor(v_actor);
    insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
    values(s.group_id,v_farm,case when s.label='foreign' then f.type_b else f.type_a end,'Update '||s.label,v_actor);
    insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
    values(s.mixture_id,v_farm,s.group_id,s.starts_on,s.ends_on,v_actor);
    v_period:=economics_v2.admit_group_posture_financial_period(p_granja_id=>v_farm,
      p_group_id=>s.group_id,p_purpose_id=>case when s.label='foreign' then f.purpose_b else f.purpose_a end,p_mixture_id=>s.mixture_id);
    update pg_temp.sources set period_id=(v_period->>'id')::uuid where label=s.label;
    v_day:=s.starts_on; v_amount:=3.125; v_started:=clock_timestamp();
    v_id:=economics_v2.create_group_posture_financial_expense(v_farm,(v_period->>'id')::uuid,v_day,v_amount,'  Cost  ','  original  ');
    insert into pg_temp.expected select * from economics_v2.group_posture_financial_expenses where id=v_id;
    perform pg_temp.ok((select row(granja_id,period_id,occurred_on,amount,category,note,created_by)
      is not distinct from row(v_farm,(v_period->>'id')::uuid,v_day,v_amount,'Cost'::text,'original'::text,v_actor)
      and isfinite(created_at) and created_at between v_started and clock_timestamp() and updated_at=created_at
      from pg_temp.expected where id=v_id),'qualified CREATE literal row, trim, original actor and equal finite clocks');
    insert into pg_temp.expense_labels select s.label,v_id,updated_at from pg_temp.expected where id=v_id;
    if s.label='closed' then
      v_id:=economics_v2.create_group_posture_financial_expense(v_farm,(v_period->>'id')::uuid,s.starts_on+2,2.650,null,null);
      insert into pg_temp.expected select * from economics_v2.group_posture_financial_expenses where id=v_id;
      perform pg_temp.ok((select row(granja_id,period_id,occurred_on,amount,category,note,created_by)
        is not distinct from row(v_farm,(v_period->>'id')::uuid,s.starts_on+2,2.650,null::text,null::text,v_actor)
        and isfinite(created_at) and created_at between v_started and clock_timestamp() and updated_at=created_at
        from pg_temp.expected where id=v_id),'second literal CREATE full row and finite equal clocks');
    end if;
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $setup$;
create function pg_temp.assert_rows() returns void language plpgsql set timezone='UTC' as $$
begin
  perform pg_temp.ok(not exists(select 1 from pg_temp.expected e
    left join economics_v2.group_posture_financial_expenses x on x.id=e.id
    where x.id is null or x is distinct from e),'EXACT10 typed literal expected rows including immutable provenance');
end; $$;
create function pg_temp.assert_read(p_farm uuid,p_period uuid) returns jsonb
language plpgsql set timezone='UTC' as $$
declare v_result jsonb; v_expected jsonb; v_before jsonb;
begin
  perform pg_temp.assert_rows(); v_before:=pg_temp.state();
  perform set_config('expense_update.readonly','on',true);
  v_result:=economics_v2.read_group_posture_financial_expenses(p_granja_id=>p_farm,p_period_id=>p_period);
  perform set_config('expense_update.readonly','off',true);
  perform pg_temp.same_state(v_before,pg_temp.state());
  select jsonb_build_object('contract_version','group-economics.forward.v3','granja_id',p_farm,
    'period_id',p_period,'period',(select to_jsonb(p) from economics_v2.group_posture_financial_periods p where p.id=p_period),
    'ledger_scope','observed_only','historical_costs_complete',false,'observed_count',count(*),
    'ledger_total',coalesce(sum(e.amount),0),'expenses',coalesce(jsonb_agg(to_jsonb(e) order by e.occurred_on,e.id),'[]'))
  into v_expected from pg_temp.expected e where e.granja_id=p_farm and e.period_id=p_period;
  perform pg_temp.ok(v_result=v_expected,'EXACT9 read, ordered EXACT10 rows and independent observed total');
  return v_result;
end; $$;
-- Snapshot excludes the SAME one target on BOTH sides; separate full-row oracle follows.
create function pg_temp.accept(p_id uuid,p_result jsonb,p_day date,p_amount numeric,p_category text,p_note text)
returns void language plpgsql set timezone='UTC' as $$
declare v_old pg_temp.expected%rowtype; v_token timestamptz;
begin
  select * into strict v_old from pg_temp.expected where id=p_id;
  perform pg_temp.ok(jsonb_typeof(p_result)='object' and p_result ?& array['expense_id','updated_at']
    and (select count(*)=2 from jsonb_object_keys(p_result)) and p_result->>'expense_id'=p_id::text
    and jsonb_typeof(p_result->'updated_at')='string','EXACT2 update result, UUID identity and timestamp string');
  v_token:=(p_result->>'updated_at')::timestamptz;
  perform pg_temp.ok(v_token is not null and isfinite(v_token) and v_token>=v_old.updated_at+interval '1 microsecond'
    and p_result->>'updated_at'=(to_jsonb(v_token)#>>'{}'),'full-precision finite strictly advancing UTC token');
  update pg_temp.expected set occurred_on=p_day,amount=p_amount,category=nullif(btrim(p_category),''),
    note=nullif(btrim(p_note),''),updated_at=v_token where id=p_id;
  perform pg_temp.assert_rows();
  perform pg_temp.assert_read(v_old.granja_id,v_old.period_id);
end; $$;
set constraints all immediate;
do $first_update$ declare f record; s record; v_id uuid; v_read jsonb; v_token timestamptz; v_before jsonb; v_result jsonb;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='closed';
  select id into v_id from pg_temp.expense_labels where label='closed';
  v_read:=pg_temp.assert_read(f.farm_a,s.period_id);
  select (r->>'updated_at')::timestamptz into strict v_token
    from jsonb_array_elements(v_read->'expenses') r where r->>'id'=v_id::text;
  perform pg_temp.ok(v_read->'ledger_total'='5.775'::jsonb and v_read#>>'{expenses,0,id}'=v_id::text
    and v_read#>>'{period,status}'='production_closed','literal original total/order and real production closure');
  v_before:=pg_temp.state(v_id);
  -- FIRST NEW runtime reference: named valid UPDATE; expected uncaught human RED42883.
  v_result:=economics_v2.update_group_posture_financial_expense(p_granja_id=>f.farm_a::uuid,
    p_expense_id=>v_id::uuid,p_period_id=>s.period_id::uuid,p_expected_updated_at=>v_token::timestamptz,
    p_occurred_on=>current_date::date,p_amount=>0.005::numeric,p_category=>'  Veterinary  '::text,p_note=>'   '::text);
  perform pg_temp.same_state(v_before,pg_temp.state(v_id));
  perform pg_temp.accept(v_id,v_result,current_date,0.005,'  Veterinary  ','   ');
  v_read:=pg_temp.assert_read(f.farm_a,s.period_id);
  perform pg_temp.ok(v_read->'ledger_total'='2.655'::jsonb and v_read#>>'{expenses,1,id}'=v_id::text,
    'literal unrounded changed total and changed date ordering after production closure');
end; $first_update$;
create function pg_temp.update_sql(p_farm uuid,p_id uuid,p_period uuid,p_token timestamptz,
  p_date date,p_amount numeric,p_category text,p_note text) returns text language sql as $$
  select format('select economics_v2.update_group_posture_financial_expense(p_granja_id=>%L::uuid,p_expense_id=>%L::uuid,p_period_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz,p_occurred_on=>%L::date,p_amount=>%L::numeric,p_category=>%L::text,p_note=>%L::text)',
    p_farm,p_id,p_period,p_token,p_date,p_amount,p_category,p_note);
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_code text default null,
  p_field text default null,p_entity uuid default null,p_target uuid default null,p_role text default null)
returns jsonb language plpgsql as $$
declare v_before jsonb; v_result jsonb; v_state text; v_detail text; v_timezone text:=current_setting('TimeZone');
begin
  v_before:=pg_temp.state(p_target);
  begin
    if p_role is not null then execute format('set local role %I',p_role); end if;
    execute p_sql into v_result;
  exception when others then get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
  end;
  reset role;
  if p_state is null and v_state is not null then raise exception 'Unexpected SQLSTATE %',v_state; end if;
  if p_state is not null then
    perform pg_temp.ok(v_state=p_state,'expected typed refusal '||p_state);
    if p_code is not null then
      perform pg_temp.ok(v_detail::jsonb=jsonb_build_object('contract_version','group-economics.forward.v3',
        'code',p_code,'field',p_field,'entity_id',p_entity),'EXACT4 error detail');
    end if;
  end if;
  perform pg_temp.same_state(v_before,pg_temp.state(p_target));
  perform pg_temp.ok(current_setting('TimeZone')=v_timezone,'callee UTC restores caller timezone');
  return v_result;
end; $$;
create function pg_temp.change(p_id uuid,p_day date,p_amount numeric,p_category text,p_note text)
returns void language plpgsql as $$
declare e pg_temp.expected%rowtype; v_result jsonb;
begin
  select * into strict e from pg_temp.expected where id=p_id;
  v_result:=pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,e.updated_at,p_day,p_amount,p_category,p_note),p_target=>e.id);
  perform pg_temp.accept(e.id,v_result,p_day,p_amount,p_category,p_note);
end; $$;
-- AFTER STATEMENT observes attempted READ side effects without masking row-guard errors.
create function pg_temp.observe() returns trigger language plpgsql as $$
begin
  if current_setting('expense_update.readonly',true)='on' then
    raise exception using errcode='ZD001',message='Unexpected READ persistent DML attempt';
  end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users'))
      and c.relkind in ('r','p') loop
    execute format('create trigger expense_update_observer after insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe()',t.nspname,t.relname);
  end loop;
end; $observers$;
do $successes$ declare f record; e pg_temp.expected%rowtype; v_id uuid; v_token timestamptz; v_read jsonb; v_result jsonb;
begin
  select * into f from pg_temp.ids; select id into v_id from pg_temp.expense_labels where label='closed';
  perform pg_temp.actor(f.editor_a);
  perform pg_temp.change(v_id,current_date-8,7.875,'  Opaque / veterinary  ','  editor note  ');
  perform pg_temp.ok((select created_by=f.owner_a and note='editor note' from pg_temp.expected where id=v_id),
    'editor changes preserve original owner creator; inclusive actual financial start');
  perform pg_temp.change(v_id,current_date,0.005,null,null);
  select * into e from pg_temp.expected where id=v_id; v_token:=e.updated_at;
  perform set_config('TimeZone','Pacific/Auckland',true);
  -- Literal offset represents the SAME native instant, retaining all microseconds.
  v_result:=pg_temp.checked(format('select economics_v2.update_group_posture_financial_expense(%L::uuid,%L::uuid,%L::uuid,%L::timestamptz,%L::date,%L::numeric,NULL::text,NULL::text)',
    e.granja_id,e.id,e.period_id,to_char(e.updated_at at time zone 'Pacific/Auckland','YYYY-MM-DD"T"HH24:MI:SS.US')||to_char(e.updated_at,'TZH:TZM'),e.occurred_on,e.amount),p_target=>v_id);
  perform pg_temp.accept(v_id,v_result,e.occurred_on,e.amount,null,null);
  perform pg_temp.ok(current_setting('TimeZone')='Pacific/Auckland'
    and (select updated_at>v_token and note is null from pg_temp.expected where id=v_id),'same-field no-op advances token; explicit NULL clears; timezone restored');
  perform set_config('TimeZone','UTC',true); perform pg_temp.actor(f.viewer_a);
  v_read:=pg_temp.assert_read(e.granja_id,e.period_id);
  perform pg_temp.actor(f.owner_a);
end; $successes$;
do $refusals$ declare f record; e pg_temp.expected%rowtype; q record; v_sql text; v_id uuid;
begin
  select * into f from pg_temp.ids; select id into v_id from pg_temp.expense_labels where label='closed';
  select * into e from pg_temp.expected where id=v_id;
  for q in select unnest(array[null::timestamptz,'infinity'::timestamptz,'-infinity'::timestamptz]) token loop
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,q.token,current_date,1,null,null),
      '22023','invalid_request','expected_updated_at',e.id);
  end loop;
  for q in select unnest(array[(select initial_token from pg_temp.expense_labels where id=e.id),e.updated_at-interval '1 microsecond',e.updated_at+interval '1 day']) token loop
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,q.token,current_date,1,null,null),
      '40001','stale_write','expected_updated_at',e.id);
  end loop;
  for q in select unnest(array[null::date,current_date-9,current_date+1,'infinity'::date,'-infinity'::date]) as tested_date loop
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,e.updated_at,q.tested_date,1,null,null),
      '22023','invalid_request','occurred_on',e.period_id);
  end loop;
  for q in select unnest(array[null::numeric,0,-1,'NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric]) amount loop
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,e.updated_at,current_date,q.amount,null,null),
      '22023','invalid_request','amount',e.period_id);
  end loop;
  for q in select unnest(array[null::uuid,gen_random_uuid(),(select id from pg_temp.expense_labels where label='foreign')]) expense loop
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,q.expense,e.period_id,e.updated_at,current_date,1,null,null),
      case when q.expense is null then '22023' else '42501' end,
      case when q.expense is null then 'invalid_request' else 'forbidden' end,'expense_id',q.expense);
  end loop;
  for q in select unnest(array[null::uuid,gen_random_uuid(),(select period_id from pg_temp.sources where label='foreign'),
    (select period_id from pg_temp.sources where label='other')]) period loop
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,q.period,e.updated_at,current_date,1,null,null),
      case when q.period is null then '22023' else '42501' end,
      case when q.period is null then 'invalid_request' else 'forbidden' end,
      case when q.period is null then 'period_id' else 'expense_id' end,case when q.period is null then null else e.id end);
  end loop;
  for q in select unnest(array[null::uuid,gen_random_uuid(),f.farm_b]) farm loop
    perform pg_temp.checked(pg_temp.update_sql(q.farm,e.id,e.period_id,e.updated_at,current_date,1,null,null),
      case when q.farm is null then '22023' else '42501' end,
      case when q.farm is null then 'invalid_request' else 'forbidden' end,'granja_id',null);
  end loop;
  perform pg_temp.actor(f.owner_b);
  perform pg_temp.checked(pg_temp.update_sql(f.farm_b,e.id,e.period_id,e.updated_at,current_date,1,null,null),'42501','forbidden','expense_id',e.id);
  for q in select unnest(array[f.viewer_a,f.owner_b,null::uuid]) actor loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,e.updated_at,current_date,1,null,null),'42501','forbidden','granja_id',null);
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $refusals$;
do $fresh_scope$ declare f record; e pg_temp.expected%rowtype; q record; v_before jsonb;
begin
  select * into f from pg_temp.ids; select * into e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='closed');
  for q in select * from (values
    (format('update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=%L',f.farm_a),f.owner_a,'granja_id',null::uuid),
    (format('delete from public.miembros_granja where granja_id=%L and user_id=%L',f.farm_a,f.editor_a),f.editor_a,'granja_id',null::uuid),
    (format('update public.miembros_granja set rol=''viewer'' where granja_id=%L and user_id=%L',f.farm_a,f.editor_a),f.editor_a,'granja_id',null::uuid),
    (format('update public.grupos set tipo_animal_id=%L where id=%L',f.type_b,(select group_id from pg_temp.sources where label='closed')),f.owner_a,'group_id',(select group_id from pg_temp.sources where label='closed'))
  ) x(mutation,actor,field,entity) loop
    v_before:=pg_temp.state();
    begin
      execute q.mutation; perform pg_temp.actor(q.actor);
      perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,e.updated_at,current_date,1,null,null),'42501','forbidden',q.field,q.entity);
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.same_state(v_before,pg_temp.state());
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $fresh_scope$;
do $raw_guard$ declare e pg_temp.expected%rowtype; q record; v_before jsonb; v_result jsonb;
  v_scope jsonb; v_scoped jsonb; v_rows jsonb;
begin
  select * into e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='closed');
  for q in select * from (values ('id',gen_random_uuid()::text),('granja_id',(select farm_b::text from pg_temp.ids)),
    ('period_id',(select period_id::text from pg_temp.sources where label='other')),('created_by',(select editor_a::text from pg_temp.ids)),
    ('created_at','2000-01-01T00:00:00+00'),('created_by',null::text),('updated_at',null::text),
    ('updated_at','infinity'),('updated_at',(clock_timestamp()+interval '1 day')::text),
    ('updated_at','2000-01-01T00:00:00+00')) x(col,value) loop
    perform pg_temp.checked(format('update economics_v2.group_posture_financial_expenses set %I=%L where id=%L',q.col,q.value,e.id),
      '23514','invariant_violation','expense_id',e.id);
  end loop;
  for q in select unnest(array[null::numeric,0,-1,'NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric]) amount loop
    perform pg_temp.checked(format('update economics_v2.group_posture_financial_expenses set amount=%L::numeric where id=%L',q.amount,e.id),
      '22023','invalid_request','amount',e.period_id);
  end loop;
  for q in select unnest(array[null::date,current_date-9,current_date+1,'infinity'::date,'-infinity'::date]) as tested_date loop
    perform pg_temp.checked(format('update economics_v2.group_posture_financial_expenses set occurred_on=%L::date where id=%L',q.tested_date,e.id),
      '22023','invalid_request','occurred_on',e.period_id);
  end loop;
  perform pg_temp.actor((select owner_a from pg_temp.ids));
  v_scope:=economics_v2.read_group_posture_financial_expenses(e.granja_id,e.period_id);
  v_before:=pg_temp.state(); v_scoped:=pg_temp.state(e.id);
  begin
    delete from economics_v2.group_posture_financial_expenses where id=e.id returning to_jsonb(group_posture_financial_expenses.*) into v_result;
    perform pg_temp.ok(v_result=to_jsonb(e) and not exists(select 1 from economics_v2.group_posture_financial_expenses where id=e.id),
      'raw DELETE full OLD and physical absence, no client-token guarantee');
    perform pg_temp.same_state(v_scoped,pg_temp.state(e.id));
    select coalesce(jsonb_agg(r order by n),'[]'::jsonb) into v_rows
      from jsonb_array_elements(v_scope->'expenses') with ordinality x(r,n) where (r->>'id')::uuid<>e.id;
    perform pg_temp.ok(economics_v2.read_group_posture_financial_expenses(e.granja_id,e.period_id)=
      (v_scope||jsonb_build_object('expenses',v_rows,'observed_count',(v_scope->>'observed_count')::integer-1,
        'ledger_total',(v_scope->>'ledger_total')::numeric-e.amount)),'raw DELETE exact remaining ledger and period metadata');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same_state(v_before,pg_temp.state());
  perform pg_temp.checked('truncate economics_v2.group_posture_financial_expenses','23514','invariant_violation','expense_id',null);
  -- Legal owner raw SQL is guarded, but intentionally NOT claimed version-checked.
  v_before:=pg_temp.state(e.id);
  update economics_v2.group_posture_financial_expenses set note='  raw owner  ' where id=e.id
    returning jsonb_build_object('expense_id',id,'updated_at',updated_at) into v_result;
  perform pg_temp.same_state(v_before,pg_temp.state(e.id));
  perform pg_temp.accept(e.id,v_result,e.occurred_on,e.amount,e.category,'  raw owner  ');
end; $raw_guard$;
create function pg_temp.fault() returns trigger language plpgsql as $$
declare v_mode text:=current_setting('expense_update.fault',true);
begin
  if tg_when='BEFORE' then
    if v_mode='skip' then return null; end if;
    if v_mode='rewrite' then new.amount:=new.amount+1; end if;
    if v_mode='forge' then new.created_by:=(select owner_b from pg_temp.ids); end if;
    if v_mode='clock' then new.updated_at:=old.updated_at; end if;
    if v_mode='before' then raise exception using errcode='ZF001',message='Injected BEFORE failure'; end if;
    return new;
  end if;
  if v_mode='after' then
    update public.grupos set nombre='Must roll back' where id=(select group_id from pg_temp.sources where label='closed');
    raise exception using errcode='ZF001',message='Injected AFTER failure with source DML';
  elsif v_mode='actor' then perform pg_temp.actor((select viewer_a from pg_temp.ids));
  elsif v_mode='source' then
    update public.grupos set tipo_animal_id=(select type_b from pg_temp.ids) where id=(select group_id from pg_temp.sources where label='closed');
  elsif v_mode='physical' then
    perform set_config('expense_update.fault','',true);
    update economics_v2.group_posture_financial_expenses set note='Unexpected physical rewrite' where id=new.id;
  end if;
  return null;
end; $$;
create trigger zz_expense_update_before before update on economics_v2.group_posture_financial_expenses
for each row execute function pg_temp.fault();
create trigger zz_expense_update_after after update on economics_v2.group_posture_financial_expenses
for each row execute function pg_temp.fault();
do $faults$ declare e pg_temp.expected%rowtype; q record; v_group uuid;
begin
  select * into e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='closed');
  select group_id into v_group from pg_temp.sources where label='closed';
  for q in select unnest(array['before','after','skip','rewrite','forge','clock','actor','source','physical']) mode loop
    perform set_config('expense_update.fault',q.mode,true);
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,e.updated_at,current_date,1,null,null),
      case when q.mode in ('before','after') then 'ZF001' when q.mode in ('actor','source') then '42501' else '23514' end,
      case when q.mode in ('before','after') then null when q.mode in ('actor','source') then 'forbidden' else 'invariant_violation' end,
      case when q.mode='actor' then 'granja_id' when q.mode='source' then 'group_id' else 'expense_id' end,
      case when q.mode='actor' then null when q.mode='source' then v_group else e.id end);
  end loop;
  perform set_config('expense_update.fault','',true);
  perform pg_temp.assert_rows();
end; $faults$;
do $private_contract$ declare p record; q record; t record; v_table oid; v_names text[]; e pg_temp.expected%rowtype;
  v_clock_expression text; v_valid boolean;
begin
  v_table:='economics_v2.group_posture_financial_expenses'::regclass;
  select * into e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='closed');
  select * into t from pg_class where oid=v_table;
  perform pg_temp.ok(t.relowner='postgres'::regrole and t.relrowsecurity and t.relforcerowsecurity
    and not exists(select 1 from pg_policy where polrelid=v_table)
    and not exists(select 1 from aclexplode(coalesce(t.relacl,acldefault('r',t.relowner))) a where a.grantee=0),'private FORCE RLS, no policies/PUBLIC rights');
  select array_agg(attname::text order by attnum) into v_names from pg_attribute where attrelid=v_table and attnum>0 and not attisdropped;
  perform pg_temp.ok(v_names=array['id','granja_id','period_id','occurred_on','amount','category','note','created_by','created_at','updated_at'],'EXACT10 physical columns');
  for q in select * from (values ('id','uuid'),('granja_id','uuid'),('period_id','uuid'),('occurred_on','date'),('amount','numeric'),
    ('category','text'),('note','text'),('created_by','uuid'),('created_at','timestamp with time zone'),('updated_at','timestamp with time zone')) x(col,kind) loop
    perform pg_temp.ok((select atttypid=q.kind::regtype and atttypmod=-1 and attnotnull=(q.col not in ('category','note'))
      and (q.col not in ('id','created_by','created_at','updated_at') or not atthasdef)
      from pg_attribute where attrelid=v_table and attname=q.col),'exact physical type/nullability/default');
  end loop;
  for q in select * from (values ('group_posture_expense_amount_check',array['amount']),('group_posture_expense_date_check',array['occurred_on']),
    ('group_posture_expense_text_check',array['category','note']),('group_posture_expense_clock_check',array['created_at','updated_at'])) x(name,cols) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint c where c.conrelid=v_table and c.contype='c' and c.conname=q.name
      and c.convalidated and not c.connoinherit and (select array_agg(a.attname::text order by a.attnum)
        from unnest(c.conkey) k(att) join pg_attribute a on a.attrelid=v_table and a.attnum=k.att)=q.cols),'structured validated CHECK binding');
  end loop;
  -- Evaluate the actual CHECK against typed values; never compare deparser spelling.
  select pg_get_expr(conbin,conrelid) into strict v_clock_expression from pg_constraint
    where conrelid=v_table and conname='group_posture_expense_clock_check' and contype='c';
  for q in select * from (values
    ('2020-01-01T00:00:00+00','2020-01-01T00:00:00+00',true),
    ('2020-01-01T00:00:00+00','2020-01-01T00:00:00.000001+00',true),
    ('2020-01-01T00:00:00+00','2019-12-31T23:59:59.999999+00',false),
    ('2020-01-01T00:00:00+00','infinity',false),('infinity','infinity',false),
    ('-infinity','2020-01-01T00:00:00+00',false)) x(created,updated,accepted) loop
    execute format('select (%s) from (select $1::timestamptz created_at,$2::timestamptz updated_at) r',v_clock_expression)
      into v_valid using q.created,q.updated;
    perform pg_temp.ok(v_valid is not distinct from q.accepted,'actual finite >= clock CHECK truth table');
  end loop;
  for q in select * from (values
    ('update_group_posture_financial_expense','uuid,uuid,uuid,timestamp with time zone,date,numeric,text,text','jsonb','v',array['p_granja_id','p_expense_id','p_period_id','p_expected_updated_at','p_occurred_on','p_amount','p_category','p_note']),
    ('create_group_posture_financial_expense','uuid,uuid,date,numeric,text,text','uuid','v',array['p_granja_id','p_period_id','p_occurred_on','p_amount','p_category','p_note']),
    ('read_group_posture_financial_expenses','uuid,uuid','jsonb','s',array['p_granja_id','p_period_id']),
    ('guard_group_posture_financial_expense','','trigger','v','{}'::text[])) x(name,args,result,volatility,argnames) loop
    select * into strict p from pg_proc where oid=format('economics_v2.%s(%s)',q.name,q.args)::regprocedure;
    perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile::text=q.volatility
      and p.prorettype=q.result::regtype and not p.proretset and p.pronargdefaults=0
      and coalesce(p.proargnames,'{}')=q.argnames and p.proconfig @> array['search_path=""','TimeZone=UTC']
      and length(p.prosrc)>0 and p.prolang=(select oid from pg_language where lanname='plpgsql')
      and (select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname=q.name)
      and not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a where a.grantee=0 and a.privilege_type='EXECUTE'),'exact private function signature/body/config/ACL');
    for t in select unnest(array['anon','authenticated','service_role']) role_name loop
      perform pg_temp.ok(not has_function_privilege(t.role_name,p.oid,'EXECUTE'),'no client/service function execution');
    end loop;
  end loop;
  for q in select * from (values ('group_posture_expense_before',31),('group_posture_expense_after',5),
    ('group_posture_expense_after_update',17),('group_posture_expense_after_delete',9),('group_posture_expense_truncate',34)) x(name,kind) loop
    perform pg_temp.ok(exists(select 1 from pg_trigger where tgrelid=v_table and tgname=q.name and tgtype=q.kind
      and tgenabled='O' and not tgisinternal and tgconstraint=0 and not tgdeferrable and not tginitdeferred
      and tgnargs=0 and tgqual is null and tgfoid='economics_v2.guard_group_posture_financial_expense()'::regprocedure),
      'separate exact UPDATE binding and preserved INSERT/DELETE/TRUNCATE bindings');
  end loop;
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    perform pg_temp.ok(not has_table_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not has_any_column_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,REFERENCES'),'no client table/column access');
    perform pg_temp.checked(pg_temp.update_sql(e.granja_id,e.id,e.period_id,e.updated_at,current_date,1,null,null),'42501',p_role=>q.role_name);
    perform pg_temp.checked('select to_jsonb(x) from economics_v2.group_posture_financial_expenses x','42501',p_role=>q.role_name);
    perform pg_temp.checked('update economics_v2.group_posture_financial_expenses set note=NULL','42501',p_role=>q.role_name);
  end loop;
end; $private_contract$;
set constraints all immediate;
select pg_temp.assert_rows();
select pg_temp.assert_read(f.farm_a,s.period_id) from ids f cross join sources s where s.label in ('closed','other');
select jsonb_build_object('result','fixture_reached_end','marker',f.marker,'ids',to_jsonb(f),
  'financial_periods',(select jsonb_agg(to_jsonb(s) order by label) from sources s),
  'expense_ids',(select jsonb_agg(id order by id) from expected),'assertion_count',(select count(*) from assertions),
  'proof_scope','private_posture_expense_update_only','sequential_stale_token_proven',true,
  'concurrent_sessions_proven',false,'stronger_isolation_tested',false,'expense_crud_complete',false,
  'historical_costs_complete',false,'idempotency_proven',false,'http_tested',false,
  'public_gateway_integrated',false,'production_gateway_integrated',false,'independent_review','pending',
  'cleanup','ROLLBACK; IDs are for read-only absence checks, never cleanup DELETEs') evidence from ids f;
rollback;
