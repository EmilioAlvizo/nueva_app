begin;

-- HUMAN isolated Sandbox: review and execute this WHOLE BEGIN/ROLLBACK file.
-- Author-only proposal; no execution, installation or independent review is claimed.
-- MAX920 whole unit: actual fixture466 + COMPLETE implementation450 + remaining reserve4.
-- Implementation450 includes schema100, admission145, full guard/sync bodies165,
-- and declarations/RLS/ACL/comments40; no helper body or existing-function edit is free.
-- NEW contract: economics_v2.admit_group_posture_financial_period(p_granja_id uuid,
-- p_group_id uuid,p_purpose_id uuid,p_mixture_id uuid) RETURNS jsonb, private postgres
-- VOLATILE SECURITY INVOKER, search_path=''. No dates/totals/Cycle/operation IDs input.
-- Return EXACT11 current row: id,granja_id,group_id,purpose_id,mixture_id,starts_on,
-- status,ends_on,production_closed_on,created_at,updated_at. Repeat: same row, NO DML.
-- Proposed economics_v2.group_posture_financial_periods: server UUID PK; UUID farm,
-- Group,purpose,UNIQUE mixture; date starts_on/ends_on/production_closed_on; text
-- status(open|production_closed); timestamptz created_at/updated_at. Only bounds nullable.
-- Farm FK plus composite farm-matched Group/purpose/mixture FKs; no cascade deletion.
-- FORCE RLS, postgres owner, no policies or PUBLIC/anon/authenticated/service_role ACL.
-- Actual same-farm source Group and posture purpose required; derive actual source start.
-- Source dates finite, start<=today; end NULL or start<=end<=today. No active-bird gate.
-- Null/same-day end initially OPEN with null financial bounds; qualifying end>start
-- closes production: ends_on=end EXCLUSIVE, production_closed_on=end-1, birds untouched.
-- Retain legacy FIRST qualifying closure: later valid end corrections/null do not reopen
-- or retime closed finance. No new source-reopening ban. Identity remains immutable.
-- Legacy evidence: 20260923160000:454-501,526-571; not occupancy/position semantics.
-- Fresh assert_group_writer_actor before/after serialization: current owner/editor+flag.
-- Producer refusals: null22023/invalid_request/argument field; missing/foreign42501/
-- forbidden/reference field; nonpostura22023/invalid_request/purpose_id; bad source
-- dates22023/invalid_request/occurred_on; conflicting binding23514/binding_conflict/
-- mixture_id. DETAIL exact4: contract_version=group-economics.forward.v3,code,field,entity_id.
-- Table tamper/deletion23514/invariant_violation/period_id; bound source identity/delete
-- 23514/binding_conflict/mixture_id; parent identity/code23514/binding_conflict/group_id
-- or purpose_id. Owned-reference validation precedes binding conflict; then source match.
-- Trigger helpers: guard_group_posture_financial_period() INVOKER; only necessary
-- sync_group_posture_financial_mixture()/guard_group_posture_financial_metadata() DEFINER.
-- All private postgres VOLATILE empty path, no client/PUBLIC/service_role EXECUTE.
-- Source helper BEFORE UPDATE/DELETE validates, AFTER UPDATE synchronizes; table helper
-- BEFORE INSERT/UPDATE/DELETE; metadata helper BEFORE Group/purpose UPDATE/DELETE.
-- Trigger definers maintain invariants, never confer source writer rights or trust GUCs.
-- FIRST new-function reference below is an uncaught, named, typed call after real setup;
-- expected HUMAN RED42883. New table/guard metadata is inspected ONLY AFTER that call.

create temp table ids as select gen_random_uuid() owner_a,gen_random_uuid() owner_b,
  gen_random_uuid() editor_a,gen_random_uuid() viewer_a,gen_random_uuid() farm_a,
  gen_random_uuid() farm_b,gen_random_uuid() type_a,gen_random_uuid() type_b,
  gen_random_uuid() posture,gen_random_uuid() other_posture,gen_random_uuid() meat,
  gen_random_uuid() posture_b,gen_random_uuid() category_a,gen_random_uuid() category_b,
  gen_random_uuid() group_other;
create temp table sources as select label,gen_random_uuid() group_id,gen_random_uuid() mixture_id,
  gen_random_uuid() animal_id,gen_random_uuid() food_id,gen_random_uuid() component_id,
  current_date-8 starts_on,case label when 'ended' then current_date-3
    when 'same' then current_date-8 else null::date end ends_on
from unnest(array['open','ended','same','editor','foreign','unbound']) label;
create temp table assertions(label text not null);
create function pg_temp.ok(p_ok boolean,p_label text) returns void
language plpgsql security definer set search_path='' as $$
begin
  if p_ok is distinct from true then raise exception '%',p_label; end if;
  insert into pg_temp.assertions values(p_label);
end; $$;
create function pg_temp.actor(p_actor uuid) returns void language plpgsql set search_path='' as $$
begin
  perform set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'role','authenticated')::text,true);
end; $$;
create function pg_temp.state(p_period uuid default null,p_source uuid default null,
  p_group uuid default null,p_financial boolean default true) returns jsonb
language plpgsql security definer set search_path='' as $$
declare t record; v_rows jsonb; v_result jsonb:='{}'; v_filter text;
begin
  for t in select n.nspname,c.relname,c.relkind from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users')) and c.relkind in ('r','p','S')
      and (p_financial or c.relname<>'group_posture_financial_periods')
    order by n.nspname,c.relname loop
    v_filter:='';
    if t.nspname='economics_v2' and t.relname='group_posture_financial_periods' then
      v_filter:=' where r.id is distinct from $1';
    elsif t.nspname='public' and t.relname='mezcla' then v_filter:=' where r.id is distinct from $2';
    elsif t.nspname='group_feed_integrity' and t.relname='fences' then
      v_filter:=' where not (r.scope=''group'' and r.entity_id is not distinct from $3)';
    end if;
    if t.relkind='S' then
      execute format('select jsonb_build_object(''last_value'',last_value,''is_called'',is_called) from %I.%I',
        t.nspname,t.relname) into v_rows;
    else
      execute format('select coalesce(jsonb_agg(to_jsonb(r) order by to_jsonb(r)::text),''[]''::jsonb) from %I.%I r%s',
        t.nspname,t.relname,v_filter) into v_rows using p_period,p_source,p_group;
    end if;
    v_result:=v_result||jsonb_build_object(t.nspname||'.'||t.relname,v_rows);
  end loop;
  return v_result;
end; $$;
insert into auth.users(id,aud,role,raw_user_meta_data)
select u,'authenticated','authenticated','{"fixture":"posture-financial-period"}'::jsonb
from ids cross join lateral unnest(array[owner_a,owner_b,editor_a,viewer_a]) u;
insert into public.granjas(id,owner_id,nombre,created_by)
select farm_a,owner_a,'Posture financial A',owner_a from ids
union all select farm_b,owner_b,'Posture financial B',owner_b from ids;
insert into public.miembros_granja(granja_id,user_id,rol)
select farm_a,editor_a,'editor'::public.rol_miembro from ids
union all select farm_a,viewer_a,'viewer'::public.rol_miembro from ids;
insert into economics_v2.feature_flags(granja_id,economics_v2_enabled)
select farm_a,true from ids union all select farm_b,true from ids;
insert into public.tipo_animal(id,granja_id,nombre,created_by)
select type_a,farm_a,'Posture type A',owner_a from ids union all select type_b,farm_b,'Posture type B',owner_b from ids;
insert into public.cat_proposito_animal(id,granja_id,nombre,codigo_calculo,created_by)
select p,farm_a,'Posture purpose '||p::text,case when p=meat then 'carne' else 'postura' end,owner_a
from ids cross join lateral unnest(array[posture,other_posture,meat]) p
union all select posture_b,farm_b,'Foreign posture','postura',owner_b from ids;
insert into public.grupos(id,granja_id,tipo_animal_id,nombre,created_by)
select s.group_id,case when label='foreign' then farm_b else farm_a end,
  case when label='foreign' then type_b else type_a end,'Posture '||label,
  case when label='foreign' then owner_b else owner_a end from ids cross join sources s
union all select group_other,farm_a,type_a,'Other empty Group',owner_a from ids;
insert into public.cat_comida(id,granja_id,nombre,created_by)
select category_a,farm_a,'Posture ingredient A',owner_a from ids
union all select category_b,farm_b,'Posture ingredient B',owner_b from ids;
-- Canonical real source rows, not a fake producer or a synthetic occupancy period.
insert into public.mezcla(id,granja_id,grupo_id,fecha_inicio,fecha_termino,created_by)
select mixture_id,case when label='foreign' then farm_b else farm_a end,group_id,starts_on,ends_on,
  case when label='foreign' then owner_b else owner_a end from ids cross join sources;
insert into public.comida(id,granja_id,cat_comida_id,cantidad,precio)
select food_id,case when label='foreign' then farm_b else farm_a end,
  case when label='foreign' then category_b else category_a end,2,10 from ids cross join sources;
insert into public.mezcla_comida(id,granja_id,mezcla_id,comida_id,cantidad)
select component_id,case when label='foreign' then farm_b else farm_a end,mixture_id,food_id,2 from ids cross join sources;
insert into public.animales(id,granja_id,tipo_animal_id,grupo_id,proposito_id,fecha_adquisicion,activo,created_by)
select animal_id,case when label='foreign' then farm_b else farm_a end,
  case when label='foreign' then type_b else type_a end,group_id,
  case when label='foreign' then posture_b else posture end,current_date-10,label<>'editor',
  case when label='foreign' then owner_b else owner_a end from ids cross join sources;
select set_config('request.jwt.claim.sub',owner_a::text,true),
  set_config('request.jwt.claims',jsonb_build_object('sub',owner_a,'role','authenticated')::text,true) from ids;
set constraints all immediate;
select pg_temp.ok(current_user='postgres','human owner-controlled private-producer fixture role');
create temp table before_first as select pg_temp.state(null,null,null,false) value,clock_timestamp() started;
create temp table first_admission as
select economics_v2.admit_group_posture_financial_period(p_granja_id=>f.farm_a::uuid,
  p_group_id=>s.group_id::uuid,p_purpose_id=>f.posture::uuid,p_mixture_id=>s.mixture_id::uuid) result
from ids f cross join sources s where s.label='open';
select pg_temp.ok(pg_temp.state(null,null,null,false)=b.value,'first admission preserves legacy/auth/source rows and sequences; later admissions also watch finance') from before_first b;
select pg_temp.ok(a.result=to_jsonb(p) and p.id is not null and p.granja_id=f.farm_a
  and p.group_id=s.group_id and p.purpose_id=f.posture and p.mixture_id=s.mixture_id
  and p.starts_on=current_date-8 and p.status='open' and p.ends_on is null and p.production_closed_on is null
  and isfinite(p.created_at) and p.created_at>=b.started and p.updated_at>=p.created_at and p.updated_at<=clock_timestamp()
  and (select count(*)=11 from jsonb_object_keys(a.result)), 'exact11 actual derived open identity and bounded server clocks')
from first_admission a cross join ids f cross join sources s cross join before_first b
left join economics_v2.group_posture_financial_periods p on p.id=(a.result->>'id')::uuid where s.label='open';

create function pg_temp.admit_sql(p_farm uuid,p_group uuid,p_purpose uuid,p_mixture uuid) returns text
language sql set search_path='' as $$
  select format('select economics_v2.admit_group_posture_financial_period(p_granja_id=>%L::uuid,p_group_id=>%L::uuid,p_purpose_id=>%L::uuid,p_mixture_id=>%L::uuid)',
    p_farm,p_group,p_purpose,p_mixture);
$$;
create function pg_temp.checked(p_sql text,p_state text default null,p_code text default null,
  p_field text default null,p_no_dml boolean default true) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare v_before jsonb; v_result jsonb; v_state text; v_detail text;
begin
  v_before:=pg_temp.state();
  perform set_config('gpf.block_dml',case when p_no_dml then 'on' else 'off' end,true);
  begin execute p_sql into v_result;
  exception when others then
    if p_state is null then raise; end if;
    get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
  end;
  perform set_config('gpf.block_dml','off',true);
  if p_state is not null or p_no_dml then
    perform pg_temp.ok(pg_temp.state()=v_before,'exact full state/versions/sequences restored or unchanged');
  end if;
  if p_state is not null then
    perform pg_temp.ok(v_state=p_state,'expected '||p_state||': '||p_sql);
    if p_code is not null then
      perform pg_temp.ok(v_detail::jsonb @> jsonb_build_object('contract_version','group-economics.forward.v3',
        'code',p_code,'field',p_field) and v_detail::jsonb ? 'entity_id'
        and (select count(*)=4 from jsonb_object_keys(v_detail::jsonb)),'exact4 typed refusal');
    end if;
  end if;
  return v_result;
end; $$;
create function pg_temp.observe_dml() returns trigger language plpgsql set search_path='' as $$
begin
  if current_setting('gpf.block_dml',true)='on' then raise exception using errcode='ZD001',message='Unexpected persistent DML attempt'; end if;
  if tg_table_name='group_posture_financial_periods' and current_setting('gpf.fault',true)=tg_op then
    raise exception using errcode='ZF001',message='Injected financial persistence fault';
  end if;
  return null;
end; $$;
do $observers$ declare t record; begin
  for t in select n.nspname,c.relname from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where (n.nspname in ('public','economics_v2','group_feed_integrity') or (n.nspname='auth' and c.relname='users')) and c.relkind in ('r','p') loop
    execute format('create trigger gpf_no_dml before insert or update or delete on %I.%I for each statement execute function pg_temp.observe_dml()',t.nspname,t.relname);
  end loop;
end; $observers$;
create trigger gpf_fault after insert or update on economics_v2.group_posture_financial_periods
for each statement execute function pg_temp.observe_dml();
-- These flags only instrument failure/DML observation; they NEVER authorize a producer.
do $temp_acl$ begin execute format('grant usage on schema %I to authenticated,anon,service_role',pg_my_temp_schema()::regnamespace::text); end; $temp_acl$;
grant execute on function pg_temp.ok(boolean,text),pg_temp.state(uuid,uuid,uuid,boolean),
  pg_temp.checked(text,text,text,text,boolean) to authenticated,anon,service_role;

do $admission$
declare f record; s record; q record; v_before jsonb; v_result jsonb; v_first jsonb; v_sql text;
begin
  select * into f from pg_temp.ids; select result into v_first from pg_temp.first_admission;
  select * into s from pg_temp.sources where label='open';
  v_sql:=pg_temp.admit_sql(f.farm_a,s.group_id,f.posture,s.mixture_id);
  perform pg_temp.ok(pg_temp.checked(v_sql)=v_first,'owner equivalent repeat exact row, zero DML');
  for q in select * from (values
    (f.farm_a,null::uuid,f.posture,s.mixture_id,'22023','invalid_request','group_id'),
    (f.farm_a,s.group_id,null::uuid,s.mixture_id,'22023','invalid_request','purpose_id'),
    (f.farm_a,s.group_id,f.posture,null::uuid,'22023','invalid_request','mixture_id'),
    (null::uuid,s.group_id,f.posture,s.mixture_id,'22023','invalid_request','granja_id'),
    (f.farm_a,gen_random_uuid(),f.posture,s.mixture_id,'42501','forbidden','group_id'),
    (f.farm_a,s.group_id,gen_random_uuid(),s.mixture_id,'42501','forbidden','purpose_id'),
    (f.farm_a,s.group_id,f.posture,gen_random_uuid(),'42501','forbidden','mixture_id'),
    (f.farm_b,s.group_id,f.posture,s.mixture_id,'42501','forbidden','granja_id'),
    (f.farm_a,s.group_id,f.posture_b,s.mixture_id,'42501','forbidden','purpose_id'),
    (f.farm_a,s.group_id,f.meat,s.mixture_id,'22023','invalid_request','purpose_id'),
    (f.farm_a,s.group_id,f.other_posture,s.mixture_id,'23514','binding_conflict','mixture_id'),
    (f.farm_a,f.group_other,f.posture,s.mixture_id,'23514','binding_conflict','mixture_id'),
    (f.farm_a,s.group_id,f.posture,(select mixture_id from pg_temp.sources where label='foreign'),'42501','forbidden','mixture_id'),
    (f.farm_a,(select group_id from pg_temp.sources where label='foreign'),f.posture,s.mixture_id,'42501','forbidden','group_id'))
    x(farm,g,p,m,state,code,field) loop
    perform pg_temp.checked(pg_temp.admit_sql(q.farm,q.g,q.p,q.m),q.state,q.code,q.field);
  end loop;
  for s in select * from pg_temp.sources where label in ('ended','same','editor') order by label loop
    v_before:=pg_temp.state();
    perform pg_temp.actor(case when s.label='editor' then f.editor_a else f.owner_a end);
    v_result:=pg_temp.checked(pg_temp.admit_sql(f.farm_a,s.group_id,f.posture,s.mixture_id),null,null,null,false);
    perform pg_temp.ok(pg_temp.state((v_result->>'id')::uuid)=v_before,'admission preserves all other financial and nonfinancial rows');
    perform pg_temp.ok(v_result=(select to_jsonb(p) from economics_v2.group_posture_financial_periods p where p.id=(v_result->>'id')::uuid)
      and v_result @> jsonb_build_object('granja_id',f.farm_a,'group_id',s.group_id,'purpose_id',f.posture,'mixture_id',s.mixture_id,
        'starts_on',current_date-8,'status',case when s.label='ended' then 'production_closed' else 'open' end,
        'ends_on',case when s.label='ended' then current_date-3 else null::date end,
        'production_closed_on',case when s.label='ended' then current_date-4 else null::date end), 'actual ended/same-day/inactive-bird editor admission');
    perform pg_temp.ok(pg_temp.checked(pg_temp.admit_sql(f.farm_a,s.group_id,f.posture,s.mixture_id))=v_result,'equivalent full-row repeat');
  end loop;
  perform pg_temp.actor(f.owner_a);
  for q in select * from (values(f.viewer_a),(f.owner_b),(null::uuid)) x(actor) loop
    perform pg_temp.actor(q.actor);
    perform pg_temp.checked(v_sql,'42501','forbidden','granja_id');
  end loop;
  perform pg_temp.actor(f.owner_a);
  v_before:=pg_temp.state();
  begin
    update economics_v2.feature_flags set economics_v2_enabled=false where granja_id=f.farm_a;
    perform pg_temp.checked(v_sql,'42501','forbidden','granja_id');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'disabled-flag probe fully restored');
  begin
    delete from public.miembros_granja where granja_id=f.farm_a and user_id=f.editor_a;
    perform pg_temp.actor(f.editor_a);
    perform pg_temp.checked(v_sql,'42501','forbidden','granja_id');
    raise exception using errcode='ZX001';
  exception when sqlstate 'ZX001' then null; end;
  perform pg_temp.ok(pg_temp.state()=v_before,'fresh revoked-editor refusal fully restored');
end; $admission$;

do $unbound_validation$
declare f record; s record; q record; v_before jsonb; v_sql text;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='unbound';
  v_sql:=pg_temp.admit_sql(f.farm_a,s.group_id,f.posture,s.mixture_id);
  for q in select * from (values('future_start'),('infinite_start'),('before_start'),('future_end'),('infinite_end'),
    ('missing'),('reassigned'),('changed_purpose'),('fault')) x(mode) loop
    v_before:=pg_temp.state();
    begin
      if q.mode='missing' then delete from public.mezcla where id=s.mixture_id;
      elsif q.mode='reassigned' then update public.mezcla set grupo_id=f.group_other where id=s.mixture_id;
      elsif q.mode='changed_purpose' then update public.cat_proposito_animal set codigo_calculo='carne' where id=f.other_posture;
      elsif q.mode='fault' then perform set_config('gpf.fault','INSERT',true);
      else update public.mezcla set fecha_inicio=case q.mode when 'future_start' then current_date+1 when 'infinite_start' then 'infinity'::date else s.starts_on end,
        fecha_termino=case q.mode when 'before_start' then s.starts_on-1 when 'future_end' then current_date+1 when 'infinite_end' then 'infinity'::date else null end where id=s.mixture_id;
      end if;
      perform pg_temp.checked(case when q.mode='changed_purpose' then pg_temp.admit_sql(f.farm_a,s.group_id,f.other_posture,s.mixture_id) else v_sql end,
        case when q.mode in ('missing','reassigned') then '42501' when q.mode='fault' then 'ZF001' else '22023' end,
        case when q.mode in ('missing','reassigned') then 'forbidden' when q.mode='fault' then null else 'invalid_request' end,
        case when q.mode in ('missing','reassigned') then 'mixture_id' when q.mode='changed_purpose' then 'purpose_id' else 'occurred_on' end,q.mode<>'fault');
      raise exception using errcode='ZX001';
    exception when sqlstate 'ZX001' then null; end;
    perform pg_temp.ok(pg_temp.state()=v_before,'source/fault probe exact rollback: '||q.mode);
  end loop;
end; $unbound_validation$;

do $source_roles$
declare f record; s record; p record; v_before jsonb; v_row jsonb; v_source jsonb; v_fence jsonb; q record; v_result jsonb;
begin
  select * into f from pg_temp.ids; select * into s from pg_temp.sources where label='open';
  select * into p from economics_v2.group_posture_financial_periods where mixture_id=s.mixture_id;
  v_before:=pg_temp.state();
  perform set_config('gpf.fault','UPDATE',true);
  perform pg_temp.checked(format('update public.mezcla set fecha_termino=current_date-2 where id=%L returning to_jsonb(mezcla)',s.mixture_id),'ZF001',null,null,false);
  perform set_config('gpf.fault','',true);
  perform pg_temp.ok(pg_temp.state()=v_before,'actual source and financial closure fault roll back together');
  v_before:=pg_temp.state(p.id,s.mixture_id,s.group_id); v_row:=to_jsonb(p);
  select to_jsonb(m) into v_source from public.mezcla m where id=s.mixture_id;
  select to_jsonb(x) into v_fence from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id;
  set local role authenticated;
  perform pg_temp.checked(format('update public.mezcla set fecha_termino=current_date-2 where id=%L returning to_jsonb(mezcla)',s.mixture_id),null,null,null,false);
  reset role;
  select x.* into p from economics_v2.group_posture_financial_periods x where x.id=p.id;
  perform pg_temp.ok((to_jsonb(p)-'updated_at')=((v_row-'updated_at')||jsonb_build_object('status','production_closed',
    'ends_on',current_date-2,'production_closed_on',current_date-3)) and p.updated_at>=(v_row->>'updated_at')::timestamptz
    and p.updated_at<=clock_timestamp(),'client source update synchronizes exact financial closure without producer EXECUTE');
  perform pg_temp.ok((select to_jsonb(m)-'fecha_termino'=v_source-'fecha_termino' from public.mezcla m where id=s.mixture_id)
    and (select to_jsonb(x)=v_fence||jsonb_build_object('revision',(v_fence->>'revision')::bigint+1)
      from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id)
    and pg_temp.state(p.id,s.mixture_id,s.group_id)=v_before,'all unrelated rows/animals/occupancy/basis/snapshots/positions unchanged');
  for q in select * from (values('null'),('current_date-1'),('current_date-8')) x(boundary) loop
    v_before:=pg_temp.state(p.id,s.mixture_id,s.group_id); v_row:=to_jsonb(p);
    select to_jsonb(m) into v_source from public.mezcla m where id=s.mixture_id;
    select to_jsonb(x) into v_fence from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id;
    set local role authenticated;
    v_result:=pg_temp.checked(format('update public.mezcla set fecha_termino=%s where id=%L returning to_jsonb(mezcla)',q.boundary,s.mixture_id),null,null,null,false);
    reset role;
    perform pg_temp.ok((select to_jsonb(x)=v_row from economics_v2.group_posture_financial_periods x where id=p.id)
      and (v_result-'fecha_termino')=(v_source-'fecha_termino')
      and (select to_jsonb(x)=v_fence||jsonb_build_object('revision',(v_fence->>'revision')::bigint+1)
        from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id)
      and pg_temp.state(p.id,s.mixture_id,s.group_id)=v_before,'legacy end correction never reopens/retimes closed finance');
  end loop;
  perform pg_temp.ok(pg_temp.checked(pg_temp.admit_sql(f.farm_a,s.group_id,f.posture,s.mixture_id))=to_jsonb(p),'closed current-row replay without DML');
  select * into s from pg_temp.sources where label='same';
  select to_jsonb(x) into v_row from economics_v2.group_posture_financial_periods x where mixture_id=s.mixture_id;
  select to_jsonb(m) into v_source from public.mezcla m where id=s.mixture_id;
  select to_jsonb(x) into v_fence from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id;
  v_before:=pg_temp.state((select id from economics_v2.group_posture_financial_periods where mixture_id=s.mixture_id),s.mixture_id,s.group_id);
  perform pg_temp.actor(f.editor_a);
  set local role authenticated;
  v_result:=pg_temp.checked(format('update public.mezcla set fecha_termino=current_date-1 where id=%L returning to_jsonb(mezcla)',s.mixture_id),null,null,null,false);
  reset role;
  perform pg_temp.actor(f.owner_a);
  perform pg_temp.ok((select (to_jsonb(x)-'updated_at')=((v_row-'updated_at')||jsonb_build_object('status','production_closed',
      'ends_on',current_date-1,'production_closed_on',current_date-2)) and x.updated_at>=(v_row->>'updated_at')::timestamptz
      and x.updated_at<=clock_timestamp() from economics_v2.group_posture_financial_periods x where mixture_id=s.mixture_id)
    and v_result=v_source||jsonb_build_object('fecha_termino',current_date-1)
    and (select to_jsonb(x)=v_fence||jsonb_build_object('revision',(v_fence->>'revision')::bigint+1)
      from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id)
    and pg_temp.state((select id from economics_v2.group_posture_financial_periods where mixture_id=s.mixture_id),s.mixture_id,s.group_id)=v_before,'same-day open can later genuinely close with birds remaining');
  select * into s from pg_temp.sources where label='unbound';
  v_before:=pg_temp.state(null,s.mixture_id,s.group_id);
  select to_jsonb(m) into v_source from public.mezcla m where id=s.mixture_id;
  select to_jsonb(x) into v_fence from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id;
  set local role authenticated;
  v_result:=pg_temp.checked(format('update public.mezcla set fecha_termino=current_date-1 where id=%L returning to_jsonb(mezcla)',s.mixture_id),null,null,null,false);
  reset role;
  perform pg_temp.ok(v_result=v_source||jsonb_build_object('fecha_termino',current_date-1)
    and (select to_jsonb(x)=v_fence||jsonb_build_object('revision',(v_fence->>'revision')::bigint+1)
      from group_feed_integrity.fences x where scope='group' and entity_id=s.group_id)
    and pg_temp.state(null,s.mixture_id,s.group_id)=v_before,'unbound legacy client write exact effect, no private access or financial writes');
  for q in select * from (values
    (format('update public.mezcla set id=gen_random_uuid() where id=%L',p.mixture_id),'23514','binding_conflict','mixture_id'),
    (format('update public.mezcla set granja_id=%L where id=%L',f.farm_b,p.mixture_id),'23514','binding_conflict','mixture_id'),
    (format('update public.mezcla set grupo_id=%L where id=%L',f.group_other,p.mixture_id),'23514','binding_conflict','mixture_id'),
    (format('update public.mezcla set fecha_inicio=current_date-9 where id=%L',p.mixture_id),'23514','binding_conflict','mixture_id'),
    (format('delete from public.mezcla where id=%L',p.mixture_id),'23514','binding_conflict','mixture_id'),
    (format('update public.mezcla set fecha_termino=current_date+1 where id=%L',p.mixture_id),'22023','invalid_request','occurred_on'),
    (format('update public.mezcla set fecha_termino=''infinity''::date where id=%L',p.mixture_id),'22023','invalid_request','occurred_on'),
    (format('update public.mezcla set fecha_termino=current_date-9 where id=%L',p.mixture_id),'22023','invalid_request','occurred_on'),
    (format('update public.cat_proposito_animal set granja_id=%L where id=%L',f.farm_b,f.posture),'23514','binding_conflict','purpose_id'),
    (format('update public.grupos set granja_id=%L where id=%L',f.farm_b,p.group_id),'23514','binding_conflict','group_id'),
    (format('update public.cat_proposito_animal set id=gen_random_uuid() where id=%L',f.posture),'23514','binding_conflict','purpose_id'),
    (format('update public.grupos set id=gen_random_uuid() where id=%L',p.group_id),'23514','binding_conflict','group_id'),
    (format('update public.cat_proposito_animal set codigo_calculo=''carne'' where id=%L',f.posture),'23514','binding_conflict','purpose_id'),
    (format('delete from public.cat_proposito_animal where id=%L',f.posture),'23514','binding_conflict','purpose_id'),
    (format('delete from public.grupos where id=%L',p.group_id),'23514','binding_conflict','group_id')) x(sql,state,code,field) loop
    set local role authenticated;
    perform pg_temp.checked(q.sql,q.state,q.code,q.field,false);
    reset role;
  end loop;
  set local role authenticated;
  perform pg_temp.checked(pg_temp.admit_sql(f.farm_a,p.group_id,f.posture,p.mixture_id),'42501');
  perform pg_temp.checked('select to_jsonb(p) from economics_v2.group_posture_financial_periods p','42501');
  perform pg_temp.checked('select economics_v2.sync_group_posture_financial_mixture()','42501');
  perform pg_temp.checked('select economics_v2.guard_group_posture_financial_metadata()','42501');
  reset role;
end; $source_roles$;

do $table_and_acl$
declare p record; f record; q record; proc_rec record; v_sql text; v_oid oid; v_before jsonb;
begin
  select * into f from pg_temp.ids;
  select x.* into p from economics_v2.group_posture_financial_periods x join pg_temp.sources s on s.mixture_id=x.mixture_id where s.label='ended';
  for q in select unnest(array['id=gen_random_uuid()','granja_id='||quote_literal(f.farm_b),
    'group_id='||quote_literal(f.group_other),'purpose_id='||quote_literal(f.other_posture),
    'mixture_id='||quote_literal(gen_random_uuid()),'starts_on=starts_on-1','status=''open'',ends_on=null,production_closed_on=null',
    'ends_on=ends_on+1','production_closed_on=production_closed_on+1','created_at=created_at+interval ''1 day''','updated_at=updated_at+interval ''1 day''']) assignment loop
    perform pg_temp.checked(format('update economics_v2.group_posture_financial_periods set %s where id=%L',q.assignment,p.id),'23514','invariant_violation','period_id',false);
  end loop;
  perform pg_temp.checked(format('delete from economics_v2.group_posture_financial_periods where id=%L',p.id),'23514','invariant_violation','period_id',false);
  for v_sql in select unnest(array['update economics_v2.group_posture_financial_periods set id=gen_random_uuid()',
    'update economics_v2.group_posture_financial_periods set ends_on=current_date,production_closed_on=current_date-1,status=''production_closed''',
    'delete from economics_v2.group_posture_financial_periods']) loop
    perform pg_temp.checked(v_sql||' where status=''open''','23514','invariant_violation','period_id',false);
  end loop;
  perform pg_temp.checked(format('insert into economics_v2.group_posture_financial_periods '
    ||'select gen_random_uuid(),granja_id,group_id,purpose_id,mixture_id,starts_on,status,ends_on,production_closed_on,created_at,updated_at '
    ||'from economics_v2.group_posture_financial_periods where id=%L',p.id),'23505',null,null,false);
  perform pg_temp.checked(format('insert into economics_v2.group_posture_financial_periods(id,granja_id,group_id,purpose_id,mixture_id,starts_on,status) '
    ||'select gen_random_uuid(),%L::uuid,group_id,%L::uuid,mixture_id,starts_on+1,''open'' '
    ||'from pg_temp.sources where label=''unbound''',f.farm_a,f.posture),'23514','invariant_violation','period_id',false);
  v_oid:='economics_v2.group_posture_financial_periods'::regclass;
  for q in select * from (values('id','uuid',true),('granja_id','uuid',true),('group_id','uuid',true),('purpose_id','uuid',true),
    ('mixture_id','uuid',true),('starts_on','date',true),('status','text',true),('ends_on','date',false),('production_closed_on','date',false),
    ('created_at','timestamp with time zone',true),('updated_at','timestamp with time zone',true)) x(field,data_type,not_null) loop
    perform pg_temp.ok(exists(select 1 from pg_attribute where attrelid=v_oid and attname=q.field and not attisdropped
      and format_type(atttypid,atttypmod)=q.data_type and attnotnull=q.not_null),'exact column type/nullability: '||q.field);
  end loop;
  perform pg_temp.ok(exists(select 1 from pg_constraint where conrelid=v_oid and contype='p' and pg_get_constraintdef(oid)='PRIMARY KEY (id)')
    and exists(select 1 from pg_constraint where conrelid=v_oid and contype='f' and confrelid='public.granjas'::regclass
      and pg_get_constraintdef(oid) like 'FOREIGN KEY (granja_id) REFERENCES %'),'financial primary key and farm reference');
  perform pg_temp.ok((select relrowsecurity and relforcerowsecurity and relowner='postgres'::regrole from pg_class where oid=v_oid)
    and not exists(select 1 from pg_policy where polrelid=v_oid)
    and not exists(select 1 from pg_class c, lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
      where c.oid=v_oid and a.grantee=0),'private postgres forced-RLS table without client policies/PUBLIC ACL');
  for q in select * from (values
    ('admit_group_posture_financial_period(uuid,uuid,uuid,uuid)',false,'jsonb'),
    ('guard_group_posture_financial_period()',false,'trigger'),
    ('sync_group_posture_financial_mixture()',true,'trigger'),
    ('guard_group_posture_financial_metadata()',true,'trigger')) x(signature,definer,result_type) loop
    select * into proc_rec from pg_proc where oid=('economics_v2.'||q.signature)::regprocedure;
    perform pg_temp.ok(proc_rec.proowner='postgres'::regrole and proc_rec.prosecdef=q.definer and proc_rec.provolatile='v'
      and proc_rec.prorettype=q.result_type::regtype and proc_rec.proconfig @> array['search_path=""']
      and not exists(select 1 from aclexplode(coalesce(proc_rec.proacl,acldefault('f',proc_rec.proowner))) a where a.grantee=0 and a.privilege_type='EXECUTE'),'exact function authority/path/owner/PUBLIC ACL: '||q.signature);
    for v_sql in select unnest(array['anon','authenticated','service_role']) loop
      perform pg_temp.ok(not has_function_privilege(v_sql,proc_rec.oid,'EXECUTE') and not has_table_privilege(v_sql,v_oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'),'no private function/table grants: '||v_sql);
    end loop;
  end loop;
  for q in select * from (values('group_id','public.grupos'),('purpose_id','public.cat_proposito_animal'),('mixture_id','public.mezcla')) x(field,parent) loop
    perform pg_temp.ok(exists(select 1 from pg_constraint k where k.conrelid=v_oid and k.contype='f'
      and k.confrelid=q.parent::regclass and k.confdeltype in ('a','r')
      and pg_get_constraintdef(k.oid) like ('FOREIGN KEY (granja_id, '||q.field||') REFERENCES %')
      and pg_get_constraintdef(k.oid) like '%(granja_id, id)%'),'exact farm-matched noncascading FK: '||q.field);
  end loop;
  perform pg_temp.ok(exists(select 1 from pg_constraint where conrelid=v_oid and contype='u'
    and pg_get_constraintdef(oid)='UNIQUE (mixture_id)'),'unique actual mixture');
  for q in select * from (values
    ('guard_group_posture_financial_period()','economics_v2.group_posture_financial_periods',31),
    ('sync_group_posture_financial_mixture()','public.mezcla',27),
    ('sync_group_posture_financial_mixture()','public.mezcla',17),
    ('guard_group_posture_financial_metadata()','public.grupos',27),
    ('guard_group_posture_financial_metadata()','public.cat_proposito_animal',27)) x(signature,relation,kind) loop
    perform pg_temp.ok((select count(*)=1 from pg_trigger t where t.tgrelid=q.relation::regclass
      and t.tgfoid=('economics_v2.'||q.signature)::regprocedure and t.tgtype=q.kind
      and t.tgenabled='O' and not t.tgisinternal and t.tgqual is null and t.tgattr::text=''
      and (q.relation<>'public.mezcla' or q.kind<>27 or t.tgname<'mezcla_forward_header_guard')),
      'complete enabled row-trigger binding/order: '||q.signature||q.relation||q.kind);
  end loop;
  perform pg_temp.ok((select count(*)=6 from public.animales a join pg_temp.sources s on s.animal_id=a.id)
    and (select bool_and(a.activo=(s.label<>'editor') and a.grupo_id=s.group_id and a.baja_id is null)
      from public.animales a join pg_temp.sources s on s.animal_id=a.id),'actual birds remain in their Groups with original active/inactive state');
  for q in select * from (values('anon'),('service_role')) x(role_name) loop
    execute format('set local role %I',q.role_name);
    perform pg_temp.checked('select economics_v2.admit_group_posture_financial_period(null::uuid,null::uuid,null::uuid,null::uuid)','42501');
    perform pg_temp.checked('select to_jsonb(p) from economics_v2.group_posture_financial_periods p','42501');
    reset role;
  end loop;
  set constraints all immediate;
end; $table_and_acl$;
select jsonb_build_object('result','fixture_reached_end','assertion_count',(select count(*) from assertions),
  'proof_scope','private_posture_financial_period_only','locking_evidence','sequential_only',
  'independent_review','pending','http_tested',false,'production_gateway_integrated',false,
  'full_group_integration_proven',false,'cycle_tab_retired',false) evidence;
rollback;
