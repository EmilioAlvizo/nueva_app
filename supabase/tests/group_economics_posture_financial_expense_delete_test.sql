begin;
-- HUMAN isolated Sandbox only; execute WHOLE file, not individual statements. Author ran no SQL.
-- Direct fixture-first stage only. Genuine uncaught RED42883 precedes separate producer/install consent.
-- MAX1000 WHOLE: FULL replacement guard220 + DELETE125 + preflight/DDL/ACL/comments100
-- = runtime445; BOTH old-fixture review/adaptations70 + contingency50; new fixture cap435.
-- Grounding: qualified UPDATE migration20261021210000 guard181-286 is106 lines;220 reserves
-- all retained INSERT/UPDATE plus OLD-based DELETE validation/locks/AFTER absence. DELETE125
-- covers UPDATE287-370's84-line locking/error pattern plus full OLD/ledger postconditions.
-- DDL100 covers existing78-line preflight pattern plus all-schema incoming FK/dependency,
-- unexpected trigger/rule rejection, new binding and ACL. No runtime helper hidden off-budget.
-- Future preflight FAILS CLOSED on unexpected dependencies, not a no-incoming-FK assumption;
-- inspect every schema. No CASCADE, table/column/key changes or new stored-history objects.
-- CREATE/READ/UPDATE bodies remain UNCHANGED dependencies; parent must compare full installed
-- sources against qualified20261021200000/20261021210000 before any later installation.
-- NEW economics_v2.delete_group_posture_financial_expense(p_granja_id uuid,p_expense_id uuid,
-- p_period_id uuid,p_expected_updated_at timestamptz) RETURNS jsonb, EXACT10 full deleted OLD:
-- id,granja_id,period_id,occurred_on,amount,category,note,created_by,created_at,updated_at.
-- Required args, no defaults/overload; postgres VOLATILE INVOKER, search_path='',TimeZone=UTC;
-- no PUBLIC/anon/authenticated/service_role EXECUTE. Return preserves original provenance,
-- NOT stored history. No receipt/tombstone/soft delete/operation ID/deduplication/settlement.
-- Native full-precision expected token participates in DELETE WHERE farm+period+id+token.
-- Lock farm advisory -> Group/type/purpose/mixture -> financial period -> exact expense;
-- live owner/editor+enabled flag rechecked after waits and mutation, viewer reads only.
-- Read Committed only; stronger isolation40001/stale_write/period_id/periodID (not tested here).
-- NULL expense/period22023/invalid_request/expense_id|period_id/NULL; missing/foreign/wrong
-- period42501/forbidden/expense_id/expenseID BEFORE token checks; auth precedes all fields.
-- NULL/infinite token22023/invalid_request/expected_updated_at/expenseID; mismatch40001/
-- stale_write/expected_updated_at/expenseID; repeat after success42501, NOT idempotent success.
-- DETAIL EXACT4 contract_version='group-economics.forward.v3',code,field,entity_id.
-- Suppression/wrong RETURNING/surviving identity/unexpected remaining-ledger delta23514/
-- invariant_violation/expense_id/expenseID. Source/read corruption errors remain unchanged.
-- AFTER must prove OLD absent and valid source; function compares full OLD RETURNING, identity
-- absence, exact preledger minus OLD (rows/order/count/total), unchanged period metadata.
-- NEW group_posture_expense_after_delete AFTER ROW DELETE; preserve all four old bindings.
-- Full guard validates OLD on DELETE, no NEW dereference or GUC/role/depth/callstack bypass.
-- Raw authorized owner DELETE is guarded but CANNOT claim client-token protection. TRUNCATE refuses.
-- Actual mixture closure defines production_closed independently of birds; expenses after close
-- remain legal, finite starts_on<=occurred_on<=UTC today. No occupancy gate or closing-policy copy.
-- Legacy20260929153620:526-587 returns UUID;20261016180000:154-218 admits legacy_mixture only.
-- Meat20261016160000:112-123 informs token/RETURNING/absence only, NOT its receipt/open-only rules.
-- Deferred AFTER RED+consent: UPDATE fixture517:388 and CREATE/READ fixture510:432 replace
-- owner DELETE refusal with full OLD RETURNING/absence/remaining-ledger verified rollback.
-- Reserve70 includes BOTH review/header deltas; preserve UPDATE/forgery/TRUNCATE/client denials
-- and strict CREATE equal-clock oracle. CREATE checked() readonly mode must NOT wrap legal DELETE
-- (its observer is installed). Neither old fixture becomes retroactively GREEN; human reruns all3.
select set_config('TimeZone','UTC',true);
create temp table ids as select gen_random_uuid() marker,gen_random_uuid() owner_a,
  gen_random_uuid() owner_b,gen_random_uuid() editor_a,gen_random_uuid() viewer_a,
  gen_random_uuid() farm_a,gen_random_uuid() farm_b,gen_random_uuid() type_a,
  gen_random_uuid() type_b,gen_random_uuid() purpose_a,gen_random_uuid() purpose_b;
create temp table sources as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  null::uuid period_id,current_date-8 starts_on,
  case when label='closed' then current_date-3 else null::date end ends_on
from unnest(array['closed','open','foreign']) label;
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
-- Fresh count+sorted SHA256 FULL-row multiset fingerprints; collision resistance assumed.
-- Every column/NULL/duplicate participates. UTC serialization; no cached catalog/giant arrays.
create function pg_temp.state(p_skip uuid default null) returns jsonb
language plpgsql set search_path='' set timezone='UTC' as $$
declare t record; v_rows jsonb; v_result jsonb:='{}'; v_filter text;
  v_snapshot text:=$s$select jsonb_build_object('row_count',count(*),'sha256',
    encode(sha256(convert_to(coalesce(string_agg(h,'' order by h collate "C"),''),'UTF8')),'hex'))
    from (select encode(sha256(convert_to(to_jsonb(r)::text,'UTF8')),'hex') h from %I.%I r%s) x$s$;
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users'))
      and c.relkind in ('r','p','S') order by n.nspname,c.relname loop
    v_filter:=case when t.nspname='economics_v2' and t.relname='group_posture_financial_expenses'
      then ' where r.id is distinct from $1' else '' end;
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',t.nspname,t.relname) into v_rows;
    else execute format(v_snapshot,t.nspname,t.relname,v_filter) into v_rows using p_skip; end if;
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
    select jsonb_agg(jsonb_build_object('object',coalesce(b.key,a.key),'before_count',b.value->'row_count',
      'after_count',a.value->'row_count') order by coalesce(b.key,a.key)) into v_diff
    from jsonb_each(p_before) b full join jsonb_each(p_after) a on a.key=b.key where b.value is distinct from a.value;
    raise exception using message='Unexpected persistent state change',
      detail=jsonb_build_object('differing_object_count',jsonb_array_length(v_diff),'objects',v_diff)::text;
  end if;
  perform pg_temp.ok(true,'all source/auth/legacy rows, metadata, ACLs and sequences preserved except exact target');
end; $$;
select pg_temp.ok(current_user='postgres','human postgres-controlled private fixture');
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated',jsonb_build_object('fixture',marker)
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Delete fixture A',owner_a from ids union all select farm_b,owner_b,'Delete fixture B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Delete type A',owner_a from ids union all select type_b,farm_b,'Delete type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select purpose_a,farm_a,'Actual posture A','postura',owner_a from ids union all select purpose_b,farm_b,'Actual posture B','postura',owner_b from ids;
create temp table expected (like economics_v2.group_posture_financial_expenses);
create temp table expense_labels(label text primary key,id uuid,initial_token timestamptz);
do $setup$ declare f record; s record; v_farm uuid; v_actor uuid; v_period jsonb; v_id uuid; begin
  select * into f from pg_temp.ids;
  for s in select * from pg_temp.sources order by label loop
    v_farm:=case when s.label='foreign' then f.farm_b else f.farm_a end;
    v_actor:=case when s.label='foreign' then f.owner_b else f.owner_a end; perform pg_temp.actor(v_actor);
    insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
    values(s.group_id,v_farm,case when s.label='foreign' then f.type_b else f.type_a end,'Delete '||s.label,v_actor);
    insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
    values(s.mixture_id,v_farm,s.group_id,s.starts_on,s.ends_on,v_actor);
    v_period:=economics_v2.admit_group_posture_financial_period(p_granja_id=>v_farm,p_group_id=>s.group_id,
      p_purpose_id=>case when s.label='foreign' then f.purpose_b else f.purpose_a end,p_mixture_id=>s.mixture_id);
    update pg_temp.sources set period_id=(v_period->>'id')::uuid where label=s.label;
    v_id:=economics_v2.create_group_posture_financial_expense(v_farm,(v_period->>'id')::uuid,current_date,0.005,' Cost ',' original ');
    insert into pg_temp.expected select * from economics_v2.group_posture_financial_expenses where id=v_id;
    insert into pg_temp.expense_labels select s.label,id,updated_at from pg_temp.expected where id=v_id;
    if s.label='closed' then
      v_id:=economics_v2.create_group_posture_financial_expense(v_farm,(v_period->>'id')::uuid,s.starts_on,2.650,null,null);
      insert into pg_temp.expected select * from economics_v2.group_posture_financial_expenses where id=v_id;
      insert into pg_temp.expense_labels select 'witness',id,updated_at from pg_temp.expected where id=v_id;
    end if;
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $setup$;
create function pg_temp.ledger(p_farm uuid,p_period uuid) returns jsonb language plpgsql set timezone='UTC' as $$
declare v_result jsonb; v_expected jsonb;
begin
  select jsonb_build_object('contract_version','group-economics.forward.v3','granja_id',p_farm,'period_id',p_period,
    'period',(select to_jsonb(p) from economics_v2.group_posture_financial_periods p where id=p_period),
    'ledger_scope','observed_only','historical_costs_complete',false,'observed_count',count(*),
    'ledger_total',coalesce(sum(amount),0),'expenses',coalesce(jsonb_agg(to_jsonb(e) order by occurred_on,id),'[]'))
  into v_expected from pg_temp.expected e where granja_id=p_farm and period_id=p_period;
  v_result:=economics_v2.read_group_posture_financial_expenses(p_granja_id=>p_farm,p_period_id=>p_period);
  perform pg_temp.ok(v_result=v_expected,'independent EXACT9 ledger with ordered full EXACT10 rows/count/unrounded sum/period');
  return v_result;
end; $$;
create function pg_temp.accept(p_id uuid,p_result jsonb) returns void language plpgsql set timezone='UTC' as $$
declare e pg_temp.expected%rowtype;
begin
  select * into strict e from pg_temp.expected where id=p_id;
  perform pg_temp.ok(p_result=to_jsonb(e) and (select count(*)=10 from jsonb_object_keys(p_result)),
    'EXACT10 full OLD, original creator and both original full-precision clocks');
  perform pg_temp.ok(not exists(select 1 from economics_v2.group_posture_financial_expenses where id=p_id),'physical target identity absent');
  delete from pg_temp.expected where id=p_id;
  perform pg_temp.ledger(e.granja_id,e.period_id);
end; $$;
set constraints all immediate;
do $first_delete$ declare f record; e pg_temp.expected%rowtype; v_read jsonb; v_before jsonb; v_result jsonb; v_token timestamptz;
begin
  select * into f from pg_temp.ids;
  select * into strict e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='closed');
  v_read:=pg_temp.ledger(e.granja_id,e.period_id);
  select (r->>'updated_at')::timestamptz into strict v_token from jsonb_array_elements(v_read->'expenses') r where r->>'id'=e.id::text;
  perform pg_temp.ok(v_read->'ledger_total'='2.655'::jsonb and v_read->'observed_count'='2'::jsonb
    and v_read#>>'{period,status}'='production_closed' and e.occurred_on>(v_read#>>'{period,ends_on}')::date,
    'real closed source, expense after production close and literal precision0.005');
  v_before:=pg_temp.state(e.id);
  -- FIRST NEW runtime reference: valid actual READ token, uncaught human RED42883.
  v_result:=economics_v2.delete_group_posture_financial_expense(p_granja_id=>f.farm_a::uuid,
    p_expense_id=>e.id::uuid,p_period_id=>e.period_id::uuid,p_expected_updated_at=>v_token::timestamptz);
  perform pg_temp.same_state(v_before,pg_temp.state(e.id));
  perform pg_temp.accept(e.id,v_result);
  perform pg_temp.ok(pg_temp.ledger(e.granja_id,e.period_id)->'ledger_total'='2.650'::jsonb,'literal surviving witness total2.650');
end; $first_delete$;
create function pg_temp.delete_sql(p_farm uuid,p_id uuid,p_period uuid,p_token timestamptz) returns text language sql as $$
  select format('select economics_v2.delete_group_posture_financial_expense(p_granja_id=>%L::uuid,p_expense_id=>%L::uuid,p_period_id=>%L::uuid,p_expected_updated_at=>%L::timestamptz)',p_farm,p_id,p_period,p_token);
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_code text default null,p_field text default null,
  p_entity uuid default null,p_target uuid default null,p_role text default null) returns jsonb language plpgsql as $$
declare v_before jsonb; v_result jsonb; v_state text; v_detail text; v_timezone text:=current_setting('TimeZone');
begin
  v_before:=pg_temp.state(p_target);
  begin
    if p_role is not null then execute format('set local role %I',p_role); end if;
    execute p_sql into v_result;
  exception when others then get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail; end;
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
  perform pg_temp.ok(current_setting('TimeZone')=v_timezone,'callee restores caller timezone');
  return v_result;
end; $$;
-- READ observer AFTER STATEMENT never masks legitimate BEFORE ROW guard refusals.
create function pg_temp.observe() returns trigger language plpgsql as $$
begin
  if current_setting('expense_delete.readonly',true)='on' then raise exception using errcode='ZD001',message='Unexpected READ DML'; end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users')) and c.relkind in ('r','p') loop
    execute format('create trigger expense_delete_observer after insert or update or delete or truncate on %I.%I for each statement execute function pg_temp.observe()',t.nspname,t.relname);
  end loop;
end; $observers$;
do $refusals$ declare f record; e pg_temp.expected%rowtype; q record; v_deleted uuid; begin
  select * into f from pg_temp.ids; select * into strict e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='open');
  select id into v_deleted from pg_temp.expense_labels where label='closed';
  perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,v_deleted,(select period_id from pg_temp.sources where label='closed'),null),'42501','forbidden','expense_id',v_deleted);
  for q in select unnest(array[null::timestamptz,'infinity'::timestamptz,'-infinity'::timestamptz]) token loop
    perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,e.period_id,q.token),'22023','invalid_request','expected_updated_at',e.id);
  end loop;
  for q in select unnest(array[null::uuid,gen_random_uuid(),(select id from pg_temp.expense_labels where label='foreign')]) id loop
    perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,q.id,e.period_id,null),case when q.id is null then '22023' else '42501' end,
      case when q.id is null then 'invalid_request' else 'forbidden' end,'expense_id',q.id);
  end loop;
  for q in select unnest(array[null::uuid,gen_random_uuid(),(select period_id from pg_temp.sources where label='closed'),
    (select period_id from pg_temp.sources where label='foreign')]) id loop
    perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,q.id,null),case when q.id is null then '22023' else '42501' end,
      case when q.id is null then 'invalid_request' else 'forbidden' end,case when q.id is null then 'period_id' else 'expense_id' end,
      case when q.id is null then null else e.id end);
  end loop;
  perform pg_temp.checked(pg_temp.delete_sql(null,e.id,e.period_id,null),'22023','invalid_request','granja_id',null);
  perform pg_temp.actor(f.owner_b);
  perform pg_temp.checked(pg_temp.delete_sql(f.farm_b,e.id,e.period_id,null),'42501','forbidden','expense_id',e.id);
  for q in select unnest(array[f.viewer_a,f.owner_b,null::uuid]) actor loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,null,null,null),'42501','forbidden','granja_id',null);
  end loop;
  perform pg_temp.actor(f.viewer_a); perform set_config('expense_delete.readonly','on',true);
  perform pg_temp.checked(format('select pg_temp.ledger(%L::uuid,%L::uuid)',e.granja_id,e.period_id));
  perform set_config('expense_delete.readonly','off',true); perform pg_temp.actor(f.owner_a);
end; $refusals$;
do $live_scope$ declare f record; e pg_temp.expected%rowtype; q record; v_before jsonb; begin
  select * into f from pg_temp.ids; select * into strict e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='open');
  for q in select * from (values
    (format('update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=%L',f.farm_a),f.owner_a,'granja_id',null::uuid),
    (format('delete from public.miembros_granja where granja_id=%L and user_id=%L',f.farm_a,f.editor_a),f.editor_a,'granja_id',null::uuid),
    (format('update public.grupos set tipo_animal_id=%L where id=%L',f.type_b,(select group_id from pg_temp.sources where label='open')),
      f.owner_a,'group_id',(select group_id from pg_temp.sources where label='open'))
  ) x(mutation,actor,field,entity) loop
    v_before:=pg_temp.state();
    begin
      execute q.mutation; perform pg_temp.actor(q.actor);
      perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,e.period_id,e.updated_at),'42501','forbidden',q.field,q.entity);
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.same_state(v_before,pg_temp.state());
  end loop;
  perform pg_temp.actor(f.owner_a);
end; $live_scope$;
create function pg_temp.fault() returns trigger language plpgsql as $$
declare v_mode text:=current_setting('expense_delete.fault',true);
begin
  if tg_when='BEFORE' then
    if v_mode='skip' then return null; end if;
    if v_mode='wrong_old' then old.note:='Forged deleted provenance'; end if;
    return old;
  end if;
  if v_mode='after' then
    update public.grupos set nombre='Must roll back' where id=(select group_id from pg_temp.sources where label='open');
    raise exception using errcode='ZF001',message='Injected AFTER failure with source mutation';
  elsif v_mode='collateral' then
    perform set_config('expense_delete.fault','',true);
    delete from economics_v2.group_posture_financial_expenses where id=(select id from pg_temp.expense_labels where label='witness');
  end if;
  return null;
end; $$;
create trigger zz_expense_delete_before before delete on economics_v2.group_posture_financial_expenses for each row execute function pg_temp.fault();
-- STATEMENT timing deliberately runs AFTER the producer's row-guard absence check.
create trigger zz_expense_delete_after after delete on economics_v2.group_posture_financial_expenses for each statement execute function pg_temp.fault();
do $faults$ declare e pg_temp.expected%rowtype; q record; v_before jsonb; v_result jsonb; begin
  select * into strict e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='witness');
  -- Target and collateral witness must be DISTINCT in the SAME ledger.
  insert into pg_temp.expense_labels select 'fault_target',economics_v2.create_group_posture_financial_expense(e.granja_id,e.period_id,current_date,0.005,null,null),null;
  insert into pg_temp.expected select * from economics_v2.group_posture_financial_expenses where id=(select id from pg_temp.expense_labels where label='fault_target');
  select * into strict e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='fault_target');
  for q in select unnest(array['skip','after','collateral']) mode loop
    perform set_config('expense_delete.fault',q.mode,true);
    perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,e.period_id,e.updated_at),
      case when q.mode='after' then 'ZF001' else '23514' end,case when q.mode='after' then null else 'invariant_violation' end,'expense_id',e.id);
    perform pg_temp.ledger(e.granja_id,e.period_id);
  end loop;
  -- PostgreSQL15 plpgsql-trigger: nonnull BEFORE DELETE return value has no direct effect.
  -- A forged returned OLD is NOT a forged DELETE RETURNING row; require original physical OLD.
  -- https://www.postgresql.org/docs/15/plpgsql-trigger.html#PLPGSQL-DML-TRIGGER
  perform set_config('expense_delete.fault','wrong_old',true); v_before:=pg_temp.state();
  begin
    v_result:=pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,e.period_id,e.updated_at),p_target=>e.id);
    perform pg_temp.accept(e.id,v_result);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same_state(v_before,pg_temp.state());
  perform pg_temp.ledger(e.granja_id,e.period_id);
  perform set_config('expense_delete.fault','',true);
end; $faults$;
do $stale_and_success$ declare f record; e pg_temp.expected%rowtype; v_old timestamptz; v_result jsonb; v_before jsonb; begin
  select * into f from pg_temp.ids; select * into strict e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='open');
  v_old:=e.updated_at; perform pg_temp.actor(f.editor_a); v_before:=pg_temp.state(e.id);
  v_result:=economics_v2.update_group_posture_financial_expense(e.granja_id,e.id,e.period_id,e.updated_at,e.occurred_on,e.amount,e.category,' editor note ');
  perform pg_temp.same_state(v_before,pg_temp.state(e.id));
  e.note:='editor note'; e.updated_at:=(v_result->>'updated_at')::timestamptz;
  perform pg_temp.ok(e.updated_at>v_old and e.created_by=f.owner_a,'real same-ID UPDATE advances native token preserving original creator');
  update pg_temp.expected set note=e.note,updated_at=e.updated_at where id=e.id;
  perform pg_temp.ledger(e.granja_id,e.period_id);
  perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,e.period_id,v_old),'40001','stale_write','expected_updated_at',e.id);
  perform set_config('TimeZone','Pacific/Auckland',true);
  v_result:=pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,e.period_id,e.updated_at),p_target=>e.id);
  perform pg_temp.accept(e.id,v_result);
  perform pg_temp.ok(current_setting('TimeZone')='Pacific/Auckland','same native token instant with caller offset, UTC oracle, restored caller');
  perform pg_temp.checked(pg_temp.delete_sql(e.granja_id,e.id,e.period_id,e.updated_at),'42501','forbidden','expense_id',e.id);
  perform set_config('TimeZone','UTC',true); perform pg_temp.actor(f.owner_a);
end; $stale_and_success$;
do $raw_guard$ declare e pg_temp.expected%rowtype; v_before jsonb; v_scoped jsonb; v_deleted jsonb; begin
  select * into strict e from pg_temp.expected where id=(select id from pg_temp.expense_labels where label='witness');
  perform pg_temp.checked('truncate economics_v2.group_posture_financial_expenses','23514','invariant_violation','expense_id',null);
  v_before:=pg_temp.state();
  begin
    v_scoped:=pg_temp.state(e.id);
    delete from economics_v2.group_posture_financial_expenses where id=e.id returning to_jsonb(group_posture_financial_expenses.*) into v_deleted;
    perform pg_temp.same_state(v_scoped,pg_temp.state(e.id));
    perform pg_temp.accept(e.id,v_deleted);
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.same_state(v_before,pg_temp.state());
  perform pg_temp.ledger(e.granja_id,e.period_id);
end; $raw_guard$;
do $private_contract$ declare p record; q record; t record; v_table oid:='economics_v2.group_posture_financial_expenses'::regclass; begin
  select * into strict p from pg_proc where oid='economics_v2.delete_group_posture_financial_expense(uuid,uuid,uuid,timestamptz)'::regprocedure;
  perform pg_temp.ok(p.proowner='postgres'::regrole and not p.prosecdef and p.provolatile='v' and p.prorettype='jsonb'::regtype
    and not p.proretset and p.pronargs=4 and p.pronargdefaults=0 and p.proargmodes is null
    and p.proargnames=array['p_granja_id','p_expense_id','p_period_id','p_expected_updated_at']
    and p.proconfig @> array['search_path=""','TimeZone=UTC'] and length(p.prosrc)>0
    and p.prolang=(select oid from pg_language where lanname='plpgsql')
    and (select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname=p.proname)
    and not exists(select 1 from aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a where a.grantee=0 and a.privilege_type='EXECUTE'),
    'exact private DELETE signature/ownership/volatility/config/no PUBLIC/defaults/overloads');
  select * into strict t from pg_class where oid=v_table;
  perform pg_temp.ok(t.relowner='postgres'::regrole and t.relrowsecurity and t.relforcerowsecurity
    and not exists(select 1 from pg_policy where polrelid=v_table)
    and not exists(select 1 from aclexplode(coalesce(t.relacl,acldefault('r',t.relowner))) a where a.grantee=0),'private FORCE RLS and no PUBLIC table ACL');
  perform pg_temp.ok((select array_agg(attname::text order by attnum)=array['id','granja_id','period_id','occurred_on',
    'amount','category','note','created_by','created_at','updated_at'] from pg_attribute
    where attrelid=v_table and attnum>0 and not attisdropped),'EXACT10 unchanged storage columns');
  perform pg_temp.ok((select count(*)=5 from pg_trigger where tgrelid=v_table and not tgisinternal
    and tgfoid='economics_v2.guard_group_posture_financial_expense()'::regprocedure),'exactly five user guard bindings');
  for q in select * from (values ('group_posture_expense_before',31),('group_posture_expense_after',5),
    ('group_posture_expense_after_update',17),('group_posture_expense_after_delete',9),('group_posture_expense_truncate',34)) x(name,kind) loop
    perform pg_temp.ok(exists(select 1 from pg_trigger where tgrelid=v_table and tgname=q.name and tgtype=q.kind and tgenabled='O'
      and not tgisinternal and tgconstraint=0 and not tgdeferrable and not tginitdeferred and tgnargs=0 and tgqual is null
      and tgfoid='economics_v2.guard_group_posture_financial_expense()'::regprocedure),'five exact enabled guard bindings');
  end loop;
  for q in select * from (values
    ('create_group_posture_financial_expense','uuid,uuid,date,numeric,text,text','uuid','v'),
    ('read_group_posture_financial_expenses','uuid,uuid','jsonb','s'),
    ('update_group_posture_financial_expense','uuid,uuid,uuid,timestamptz,date,numeric,text,text','jsonb','v'),
    ('guard_group_posture_financial_expense','','trigger','v')) x(name,args,result,volatility) loop
    select * into strict t from pg_proc where oid=format('economics_v2.%s(%s)',q.name,q.args)::regprocedure;
    perform pg_temp.ok(t.proowner='postgres'::regrole and not t.prosecdef and t.provolatile::text=q.volatility
      and t.prorettype=q.result::regtype and not t.proretset and t.pronargdefaults=0
      and t.proconfig @> array['search_path=""','TimeZone=UTC'] and length(t.prosrc)>0
      and (select count(*)=1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname=q.name)
      and not exists(select 1 from aclexplode(coalesce(t.proacl,acldefault('f',t.proowner))) a where a.grantee=0 and a.privilege_type='EXECUTE')
      and not has_function_privilege('anon',t.oid,'EXECUTE') and not has_function_privilege('authenticated',t.oid,'EXECUTE')
      and not has_function_privilege('service_role',t.oid,'EXECUTE'),'retained private dependency/guard contracts');
  end loop;
  for q in select unnest(array['anon','authenticated','service_role']) role_name loop
    perform pg_temp.ok(not has_function_privilege(q.role_name,p.oid,'EXECUTE')
      and not has_table_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
      and not has_any_column_privilege(q.role_name,v_table,'SELECT,INSERT,UPDATE,REFERENCES'),'no client/service DELETE function/table/column rights');
    perform pg_temp.checked('select economics_v2.delete_group_posture_financial_expense(null::uuid,null::uuid,null::uuid,null::timestamptz)','42501',p_role=>q.role_name);
    perform pg_temp.checked('delete from economics_v2.group_posture_financial_expenses','42501',p_role=>q.role_name);
  end loop;
end; $private_contract$;
set constraints all immediate;
select pg_temp.ledger(f.farm_a,s.period_id) from ids f cross join sources s where s.label in ('closed','open');
select jsonb_build_object('result','fixture_reached_end','marker',f.marker,'ids',to_jsonb(f),
  'financial_periods',(select jsonb_agg(to_jsonb(s) order by label) from sources s),
  'expense_ids',(select jsonb_agg(id order by label) from expense_labels),'assertion_count',(select count(*) from assertions),
  'proof_scope','private_posture_expense_delete_only','runtime_assertions_reached',true,'sequential_stale_token_proven',true,
  'concurrent_sessions_proven',false,'stronger_isolation_tested',false,'expense_crud_complete',false,
  'historical_costs_complete',false,'idempotency_proven',false,'http_tested',false,'public_gateway_integrated',false,
  'production_gateway_integrated',false,'independent_review','pending','required_old_regressions','both pending separate human reruns',
  'cleanup','ROLLBACK; IDs for read-only absence checks, never cleanup DELETEs') evidence from ids f;
rollback;
