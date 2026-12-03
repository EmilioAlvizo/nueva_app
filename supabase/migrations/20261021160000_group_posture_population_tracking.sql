-- Complete private activation/capture unit; frozen fixture443, reused actor22/canonical17/error8.
-- Author only. Parent-controlled Sandbox installation; no execution or concurrency proof here.
-- New objects only; three tables, five indexes, six functions, eighteen trigger bindings.
begin;
do $dependencies$
declare d record;
begin
  for d in select * from (values
    ('economics_v2.assert_group_posture_population_actor(uuid)','uuid','v'),
    ('economics_v2.canonical_group_request(jsonb)','jsonb','i'),
    ('economics_v2.raise_group_writer_error(text,text,text,uuid)','void','v')) x(signature,result_type,volatility) loop
    if not exists(select 1 from pg_catalog.pg_proc p where p.oid=pg_catalog.to_regprocedure(d.signature)
      and p.proowner='postgres'::pg_catalog.regrole and not p.prosecdef and p.provolatile::text=d.volatility
      and p.prorettype=d.result_type::pg_catalog.regtype and p.proconfig @> array['search_path=""']
      and not exists(select 1 from pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a where a.grantee=0)
      and not pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE')
      and not pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE')
      and not pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE')) then
      raise exception using errcode='55000',message='Missing or incompatible posture tracking dependency: '||d.signature;
    end if;
  end loop;
  if not exists(select 1 from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('auth.uid()') and prorettype='uuid'::pg_catalog.regtype) then
    raise exception using errcode='55000',message='Missing posture tracking dependency: auth.uid()';
  end if;
end;
$dependencies$;
create table economics_v2.group_posture_population_tracking (
  id uuid primary key, operation_id uuid not null unique,
  granja_id uuid not null references public.granjas(id), group_id uuid not null, purpose_id uuid not null,
  actor_id uuid not null references auth.users(id), activated_on date not null, activated_at timestamptz not null,
  bird_count integer not null, source_snapshot jsonb not null, source_digest text not null,
  version bigint not null, current_bird_count integer not null,
  unique(granja_id,group_id,purpose_id),
  foreign key(granja_id,group_id) references public.grupos(granja_id,id),
  foreign key(granja_id,purpose_id) references public.cat_proposito_animal(granja_id,id),
  check(pg_catalog.isfinite(activated_at) and pg_catalog.isfinite(activated_on) and activated_on=(activated_at at time zone 'UTC')::date),
  check(bird_count>=0 and current_bird_count>=0 and version>=0), check(source_digest ~ '^[0-9a-f]{64}$'),
  check(pg_catalog.jsonb_typeof(source_snapshot)='object'
    and source_snapshot ?& array['source_version','group','purpose','animals']
    and source_snapshot-array['source_version','group','purpose','animals']='{}'::jsonb
    and source_snapshot @> '{"source_version":"group-posture-population-tracking.v1"}'::jsonb
    and pg_catalog.jsonb_typeof(source_snapshot->'group') is not distinct from 'object'
    and pg_catalog.jsonb_typeof(source_snapshot->'purpose') is not distinct from 'object'
    and pg_catalog.jsonb_typeof(source_snapshot->'animals') is not distinct from 'array'
    and bird_count=pg_catalog.jsonb_array_length(source_snapshot->'animals'))
);
create table economics_v2.group_posture_population_sources (
  animal_id uuid primary key, granja_id uuid not null references public.granjas(id), source_row jsonb,
  check(source_row is null or (pg_catalog.jsonb_typeof(source_row)='object'
    and source_row @> pg_catalog.jsonb_build_object('id',animal_id,'granja_id',granja_id)))
);
create table economics_v2.group_posture_population_changes (
  id uuid primary key, tracking_id uuid not null references economics_v2.group_posture_population_tracking(id),
  position bigint not null, animal_id uuid not null, actor_id uuid not null references auth.users(id),
  saved_at timestamptz not null, effective_on date not null, old_source jsonb, new_source jsonb,
  delta integer not null, source_digest text not null, unique(tracking_id,position),
  check(position>0 and delta between -1 and 1), check(source_digest ~ '^[0-9a-f]{64}$'),
  check(pg_catalog.isfinite(saved_at) and pg_catalog.isfinite(effective_on) and effective_on=(saved_at at time zone 'UTC')::date),
  check((old_source is not null or new_source is not null)
    and (old_source is null or pg_catalog.jsonb_typeof(old_source)='object')
    and (new_source is null or pg_catalog.jsonb_typeof(new_source)='object'))
);
create index gppt_tracking_purpose_idx on economics_v2.group_posture_population_tracking(granja_id,purpose_id);
create index gppt_tracking_actor_idx on economics_v2.group_posture_population_tracking(actor_id);
create index gppt_sources_farm_idx on economics_v2.group_posture_population_sources(granja_id);
create index gppt_changes_animal_idx on economics_v2.group_posture_population_changes(animal_id);
create index gppt_changes_actor_idx on economics_v2.group_posture_population_changes(actor_id);

create function economics_v2.guard_group_posture_population_tracking()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_group jsonb; v_purpose jsonb; v_animals jsonb; v_animal jsonb; v_type_farm uuid;
  v_field text; v_count bigint; v_position bigint; v_delta bigint;
begin
  if tg_relid<>'economics_v2.group_posture_population_tracking'::pg_catalog.regclass or tg_when<>'BEFORE' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  if tg_op='TRUNCATE' then perform economics_v2.raise_group_writer_error('23514','invariant_violation','tracking_id',null); end if;
  if tg_op='DELETE' then perform economics_v2.raise_group_writer_error('23514','invariant_violation','tracking_id',old.id); end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',new.granja_id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||new.granja_id::text,0));
  if tg_op='UPDATE' then
    select count(*),coalesce(max(c.position),0),coalesce(sum(c.delta),0) into v_count,v_position,v_delta
      from economics_v2.group_posture_population_changes c where c.tracking_id=old.id;
    if pg_catalog.to_jsonb(new)-array['version','current_bird_count'] is distinct from pg_catalog.to_jsonb(old)-array['version','current_bird_count']
      or new.version is distinct from old.version+1 or new.version is distinct from v_count
      or new.version is distinct from v_position or new.current_bird_count is distinct from old.bird_count+v_delta then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','tracking_id',old.id);
    end if;
    return new;
  end if;
  if new.source_snapshot is not null or pg_catalog.jsonb_strip_nulls(pg_catalog.to_jsonb(new)-array['granja_id','group_id','purpose_id','operation_id'])<>'{}'::jsonb then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','tracking_id',new.id);
  end if;
  perform economics_v2.assert_group_posture_population_actor(new.granja_id);
  foreach v_field in array array['group_id','purpose_id','operation_id'] loop
    if pg_catalog.to_jsonb(new)->>v_field is null then perform economics_v2.raise_group_writer_error('22023','invalid_request',v_field,null); end if;
  end loop;
  select pg_catalog.to_jsonb(g),pg_catalog.to_jsonb(p),t.granja_id,
    (select coalesce(pg_catalog.jsonb_agg(pg_catalog.to_jsonb(a) order by a.id),'[]'::jsonb)
      from public.animales a where a.grupo_id=new.group_id and a.proposito_id=new.purpose_id and a.activo)
    into v_group,v_purpose,v_type_farm,v_animals from (values(1)) seed(n)
    left join public.grupos g on g.id=new.group_id left join public.tipo_animal t on t.id=g.tipo_animal_id
    left join public.cat_proposito_animal p on p.id=new.purpose_id;
  if v_group->>'id' is null or (v_group->>'granja_id')::uuid is distinct from new.granja_id or v_type_farm is distinct from new.granja_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',new.group_id);
  end if;
  if v_purpose->>'id' is null or (v_purpose->>'granja_id')::uuid is distinct from new.granja_id then
    perform economics_v2.raise_group_writer_error('42501','forbidden','purpose_id',new.purpose_id);
  end if;
  if v_purpose->>'codigo_calculo' is distinct from 'postura' then perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',new.purpose_id); end if;
  for v_animal in select value from pg_catalog.jsonb_array_elements(v_animals) loop
    if (v_animal->>'granja_id')::uuid is distinct from new.granja_id or v_animal->>'tipo_animal_id' is distinct from v_group->>'tipo_animal_id' then
      perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',(v_animal->>'id')::uuid);
    end if;
  end loop;
  if not exists(select 1 from economics_v2.group_posture_population_tracking t where t.granja_id=new.granja_id) then
    insert into economics_v2.group_posture_population_sources(animal_id,granja_id)
      select a.id,a.granja_id from public.animales a where a.granja_id=new.granja_id
        and not exists(select 1 from economics_v2.group_posture_population_sources s where s.animal_id=a.id) order by a.id;
  end if;
  if exists(select 1 from public.animales a full join economics_v2.group_posture_population_sources s on s.animal_id=a.id
    where (a.granja_id=new.granja_id or s.granja_id=new.granja_id)
      and (s.source_row is distinct from economics_v2.canonical_group_request(pg_catalog.to_jsonb(a))
        or (a.id is not null and s.granja_id is distinct from a.granja_id))) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','tracking_id',null);
  end if;
  new.id:=pg_catalog.gen_random_uuid(); new.actor_id:=economics_v2.assert_group_posture_population_actor(new.granja_id);
  new.activated_at:=pg_catalog.clock_timestamp(); new.activated_on:=(new.activated_at at time zone 'UTC')::date;
  new.bird_count:=pg_catalog.jsonb_array_length(v_animals); new.version:=0; new.current_bird_count:=new.bird_count;
  new.source_snapshot:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
    'source_version','group-posture-population-tracking.v1','group',v_group,'purpose',v_purpose,'animals',v_animals));
  new.source_digest:=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(new.source_snapshot::text,'UTF8')),'hex');
  return new;
end;
$$;
create function economics_v2.activate_group_posture_population_tracking(
  p_granja_id uuid,p_group_id uuid,p_purpose_id uuid,p_operation_id uuid
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_row economics_v2.group_posture_population_tracking%rowtype; v_stored economics_v2.group_posture_population_tracking%rowtype; v_field text;
begin
  perform economics_v2.assert_group_posture_population_actor(p_granja_id);
  for v_field in select k from (values('group_id',p_group_id),('purpose_id',p_purpose_id),('operation_id',p_operation_id)) x(k,v) where v is null loop
    perform economics_v2.raise_group_writer_error('22023','invalid_request',v_field,null);
  end loop;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',p_granja_id); end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_posture_population_actor(p_granja_id);
  select * into v_row from economics_v2.group_posture_population_tracking t where t.operation_id=p_operation_id;
  if found then
    if row(v_row.granja_id,v_row.group_id,v_row.purpose_id) is distinct from row(p_granja_id,p_group_id,p_purpose_id) then
      perform economics_v2.raise_group_writer_error('23514','operation_conflict','operation_id',p_operation_id);
    end if;
    return pg_catalog.to_jsonb(v_row)-array['version','current_bird_count'];
  end if;
  if exists(select 1 from economics_v2.group_posture_population_tracking t where t.granja_id=p_granja_id and t.group_id=p_group_id and t.purpose_id=p_purpose_id) then
    perform economics_v2.raise_group_writer_error('23514','tracking_conflict','group_id',p_group_id);
  end if;
  insert into economics_v2.group_posture_population_tracking(granja_id,group_id,purpose_id,operation_id)
    values(p_granja_id,p_group_id,p_purpose_id,p_operation_id) returning * into v_row;
  select * into v_stored from economics_v2.group_posture_population_tracking t where t.id=v_row.id;
  if not found or v_stored is distinct from v_row then perform economics_v2.raise_group_writer_error('23514','invariant_violation','tracking_id',v_row.id); end if;
  perform economics_v2.assert_group_posture_population_actor(p_granja_id);
  return pg_catalog.to_jsonb(v_stored)-array['version','current_bird_count'];
end;
$$;

create function economics_v2.guard_group_posture_population_sources()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_old jsonb; v_live jsonb; v_scope record; v_event economics_v2.group_posture_population_changes%rowtype;
  v_stored jsonb; v_started timestamptz;
begin
  if tg_relid<>'economics_v2.group_posture_population_sources'::pg_catalog.regclass or tg_when<>'BEFORE' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  if tg_op='TRUNCATE' then perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',null); end if;
  if tg_op='DELETE' then perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',old.animal_id); end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||new.granja_id::text,0));
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',new.granja_id); end if;
  if tg_op='INSERT' then
    if new.source_row is not null then perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',new.animal_id); end if;
  elsif new is distinct from old then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',new.animal_id);
  end if;
  if tg_op='UPDATE' then v_old:=old.source_row; end if;
  select economics_v2.canonical_group_request(pg_catalog.to_jsonb(a)) into v_live from public.animales a where a.id=new.animal_id;
  if (v_live is not null and (v_live->>'granja_id')::uuid is distinct from new.granja_id) or (tg_op='INSERT' and v_live is null) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',new.animal_id);
  end if;
  if tg_op='UPDATE' and v_old is null and v_live is not null then perform economics_v2.raise_group_writer_error('23514','binding_conflict','animal_id',new.animal_id); end if;
  if v_old is distinct from v_live then
    for v_scope in select t.id from economics_v2.group_posture_population_tracking t
      where v_old @> pg_catalog.jsonb_build_object('grupo_id',t.group_id,'proposito_id',t.purpose_id,'activo',true)
        or v_live @> pg_catalog.jsonb_build_object('grupo_id',t.group_id,'proposito_id',t.purpose_id,'activo',true) order by t.id loop
      v_started:=pg_catalog.clock_timestamp();
      insert into economics_v2.group_posture_population_changes(tracking_id,animal_id) values(v_scope.id,new.animal_id) returning * into v_event;
      select pg_catalog.to_jsonb(c) into v_stored from economics_v2.group_posture_population_changes c where c.id=v_event.id;
      if not found or v_stored is distinct from pg_catalog.to_jsonb(v_event)
        or v_event.old_source is distinct from v_old or v_event.new_source is distinct from v_live
        or v_event.saved_at is null or v_event.saved_at not between v_started and pg_catalog.clock_timestamp() then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',new.animal_id);
      end if;
    end loop;
  end if;
  new.source_row:=v_live;
  return new;
end;
$$;
create function economics_v2.guard_group_posture_population_change()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_tracking economics_v2.group_posture_population_tracking%rowtype; v_after jsonb; v_old jsonb; v_live jsonb;
  v_key jsonb; v_old_member boolean; v_new_member boolean; v_actor uuid; v_farm uuid; v_digest text;
begin
  if tg_relid<>'economics_v2.group_posture_population_changes'::pg_catalog.regclass then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  if tg_op='TRUNCATE' then perform economics_v2.raise_group_writer_error('23514','invariant_violation','change_id',null); end if;
  if tg_op in ('UPDATE','DELETE') then perform economics_v2.raise_group_writer_error('23514','invariant_violation','change_id',old.id); end if;
  if tg_when='BEFORE' and (new.old_source is not null or new.new_source is not null
    or pg_catalog.jsonb_strip_nulls(pg_catalog.to_jsonb(new)-array['tracking_id','animal_id'])<>'{}'::jsonb) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','change_id',new.id);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  select t.granja_id into v_farm from economics_v2.group_posture_population_tracking t where t.id=new.tracking_id;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','change_id',new.id); end if;
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',v_farm); end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||v_farm::text,0));
  select * into v_tracking from economics_v2.group_posture_population_tracking t where t.id=new.tracking_id for update;
  v_actor:=economics_v2.assert_group_posture_population_actor(v_farm);
  select s.source_row into v_old from economics_v2.group_posture_population_sources s where s.animal_id=new.animal_id;
  select economics_v2.canonical_group_request(pg_catalog.to_jsonb(a)) into v_live from public.animales a where a.id=new.animal_id;
  v_key:=pg_catalog.jsonb_build_object('granja_id',v_farm,'grupo_id',v_tracking.group_id,'proposito_id',v_tracking.purpose_id,
    'tipo_animal_id',v_tracking.source_snapshot#>'{group,tipo_animal_id}','activo',true);
  v_old_member:=coalesce(v_old @> v_key,false); v_new_member:=coalesce(v_live @> v_key,false);
  if v_old is not distinct from v_live or not (v_old_member or v_new_member) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','change_id',new.id);
  end if;
  v_digest:=pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(pg_catalog.jsonb_build_object(
    'source_version','group-posture-population-change.v1','old',v_old,'new',v_live)::text,'UTF8')),'hex');
  if tg_when='AFTER' then
    select pg_catalog.to_jsonb(c) into v_after from economics_v2.group_posture_population_changes c where c.id=new.id;
    if v_after is distinct from pg_catalog.to_jsonb(new) or new.position is distinct from v_tracking.version+1
      or new.actor_id is distinct from v_actor or new.old_source is distinct from v_old or new.new_source is distinct from v_live
      or new.delta is distinct from v_new_member::integer-v_old_member::integer or new.source_digest is distinct from v_digest
      or new.saved_at is null or new.saved_at<v_tracking.activated_at or new.saved_at>pg_catalog.clock_timestamp()
      or new.effective_on is distinct from (new.saved_at at time zone 'UTC')::date then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','change_id',new.id);
    end if;
    update economics_v2.group_posture_population_tracking set version=new.position,current_bird_count=v_tracking.current_bird_count+new.delta where id=new.tracking_id;
    select pg_catalog.to_jsonb(t) into v_after from economics_v2.group_posture_population_tracking t where t.id=new.tracking_id;
    if v_after is distinct from (pg_catalog.to_jsonb(v_tracking)||pg_catalog.jsonb_build_object('version',new.position,'current_bird_count',v_tracking.current_bird_count+new.delta)) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','tracking_id',new.tracking_id);
    end if;
    return new;
  end if;
  new.id:=pg_catalog.gen_random_uuid(); new.position:=v_tracking.version+1; new.actor_id:=v_actor;
  new.saved_at:=pg_catalog.clock_timestamp(); new.effective_on:=(new.saved_at at time zone 'UTC')::date;
  new.old_source:=v_old; new.new_source:=v_live; new.delta:=v_new_member::integer-v_old_member::integer;
  new.source_digest:=v_digest;
  return new;
end;
$$;

create function economics_v2.capture_group_posture_population_animal()
returns trigger language plpgsql volatile security definer set search_path='' set timezone='UTC' as $$
declare v_old jsonb; v_new jsonb; v_live jsonb; v_farm uuid; v_id uuid; v_has boolean;
  v_cache economics_v2.group_posture_population_sources%rowtype; v_stored jsonb;
begin
  if tg_table_schema<>'public' or tg_table_name<>'animales' then perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null); end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  -- Even an absent scope must not be read through a pre-barrier repeatable snapshot.
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',null); end if;
  if tg_level='STATEMENT' then
    if tg_op='TRUNCATE' and exists(select 1 from economics_v2.group_posture_population_tracking) then perform economics_v2.raise_group_writer_error('23514','binding_conflict','scope',null); end if;
    return null;
  end if;
  v_old:=(case when tg_op='INSERT' then null else economics_v2.canonical_group_request(pg_catalog.to_jsonb(old)) end);
  v_new:=(case when tg_op='DELETE' then null else economics_v2.canonical_group_request(pg_catalog.to_jsonb(new)) end);
  v_id:=coalesce((v_new->>'id')::uuid,(v_old->>'id')::uuid);
  for v_farm in select distinct f from pg_catalog.unnest(array[(v_old->>'granja_id')::uuid,(v_new->>'granja_id')::uuid]) f where f is not null order by f loop
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||v_farm::text,0));
  end loop;
  select * into v_cache from economics_v2.group_posture_population_sources s where s.animal_id=coalesce((v_old->>'id')::uuid,v_id); v_has:=found;
  if tg_when='BEFORE' then
    if (tg_op='INSERT' and v_has) or (tg_op='UPDATE' and row(v_old->>'id',v_old->>'granja_id') is distinct from row(v_new->>'id',v_new->>'granja_id')
      and exists(select 1 from economics_v2.group_posture_population_tracking t where t.granja_id in ((v_old->>'granja_id')::uuid,(v_new->>'granja_id')::uuid))) then
      perform economics_v2.raise_group_writer_error('23514','binding_conflict','animal_id',coalesce((v_old->>'id')::uuid,v_id));
    end if;
    if tg_op='UPDATE' and v_old->>'tipo_animal_id' is distinct from v_new->>'tipo_animal_id' and exists(
      select 1 from economics_v2.group_posture_population_tracking t where v_old @> pg_catalog.jsonb_build_object('grupo_id',t.group_id,'proposito_id',t.purpose_id,'activo',true)
        or v_new @> pg_catalog.jsonb_build_object('grupo_id',t.group_id,'proposito_id',t.purpose_id,'activo',true)) then
      perform economics_v2.raise_group_writer_error('23514','binding_conflict','animal_id',(v_old->>'id')::uuid);
    end if;
    if exists(select 1 from economics_v2.group_posture_population_tracking t
      where v_new @> pg_catalog.jsonb_build_object('grupo_id',t.group_id,'proposito_id',t.purpose_id,'activo',true)
        and ((v_new->>'granja_id')::uuid is distinct from t.granja_id or v_new->>'tipo_animal_id' is distinct from t.source_snapshot#>>'{group,tipo_animal_id}')) then
      perform economics_v2.raise_group_writer_error('42501','forbidden','animal_id',v_id);
    end if;
  end if;
  if tg_op<>'INSERT' and (v_has or exists(select 1 from economics_v2.group_posture_population_tracking t where t.granja_id=(v_old->>'granja_id')::uuid))
    and (not v_has or v_cache.source_row is distinct from v_old or v_cache.granja_id is distinct from (v_old->>'granja_id')::uuid) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',(v_old->>'id')::uuid);
  end if;
  if tg_when='AFTER' and (v_has or exists(select 1 from economics_v2.group_posture_population_tracking t where t.granja_id=(v_new->>'granja_id')::uuid)) then
    select economics_v2.canonical_group_request(pg_catalog.to_jsonb(a)) into v_live from public.animales a where a.id=v_id;
    if v_live is distinct from v_new then perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id); end if;
    if v_old is distinct from v_new then
      if v_has then update economics_v2.group_posture_population_sources set animal_id=animal_id where animal_id=v_id;
      else insert into economics_v2.group_posture_population_sources(animal_id,granja_id) values(v_id,(v_new->>'granja_id')::uuid); end if;
    end if;
    select pg_catalog.to_jsonb(s) into v_stored from economics_v2.group_posture_population_sources s where s.animal_id=v_id;
    if v_stored is distinct from pg_catalog.jsonb_build_object('animal_id',v_id,'granja_id',coalesce(v_new->'granja_id',v_old->'granja_id'),'source_row',v_new) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','animal_id',v_id);
    end if;
  end if;
  if tg_op='DELETE' then return old; end if;
  return new;
end;
$$;
create function economics_v2.guard_group_posture_population_metadata()
returns trigger language plpgsql volatile security definer set search_path='' set timezone='UTC' as $$
declare v_old jsonb; v_new jsonb; v_keys text[]; v_field text; v_farm uuid;
begin
  if tg_table_schema<>'public' or tg_table_name not in ('granjas','tipo_animal','grupos','cat_proposito_animal') then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-posture-population-barrier',0));
  if pg_catalog.current_setting('transaction_isolation')<>'read committed' then perform economics_v2.raise_group_writer_error('40001','stale_write','granja_id',null); end if;
  if tg_level='STATEMENT' then
    if tg_op='TRUNCATE' and exists(select 1 from economics_v2.group_posture_population_tracking) then perform economics_v2.raise_group_writer_error('23514','binding_conflict','scope',null); end if;
    return null;
  end if;
  v_old:=pg_catalog.to_jsonb(old); v_new:=(case when tg_op='DELETE' then null else pg_catalog.to_jsonb(new) end);
  for v_farm in select distinct f from pg_catalog.unnest(array[
    (v_old->>(case when tg_table_name='granjas' then 'id' else 'granja_id' end))::uuid,
    (v_new->>(case when tg_table_name='granjas' then 'id' else 'granja_id' end))::uuid]) f where f is not null order by f loop
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('group-economics:'||v_farm::text,0));
  end loop;
  v_keys:=(case tg_table_name when 'granjas' then array['id'] when 'grupos' then array['id','granja_id','tipo_animal_id']
    when 'cat_proposito_animal' then array['id','granja_id','codigo_calculo'] else array['id','granja_id'] end);
  if tg_op='UPDATE' and not exists(select 1 from pg_catalog.unnest(v_keys) k where v_old->k is distinct from v_new->k) then return new; end if;
  v_field:=(case tg_table_name when 'granjas' then 'granja_id' when 'grupos' then 'group_id' when 'tipo_animal' then 'type_id' else 'purpose_id' end);
  if exists(select 1 from economics_v2.group_posture_population_tracking t where (case tg_table_name
    when 'granjas' then t.granja_id=(v_old->>'id')::uuid when 'grupos' then t.group_id=(v_old->>'id')::uuid
    when 'tipo_animal' then t.source_snapshot#>>'{group,tipo_animal_id}'=v_old->>'id' else t.purpose_id=(v_old->>'id')::uuid end)) then
    perform economics_v2.raise_group_writer_error('23514','binding_conflict',v_field,(v_old->>'id')::uuid);
  end if;
  if tg_op='DELETE' then return old; end if;
  return new;
end;
$$;

-- Explicit object inventory; no existing function, grant, policy or trigger is replaced.
do $bindings$
declare n text; f text;
begin
  foreach n in array array['group_posture_population_tracking','group_posture_population_sources','group_posture_population_changes'] loop
    execute pg_catalog.format('alter table economics_v2.%I owner to postgres',n);
    execute pg_catalog.format('alter table economics_v2.%I enable row level security',n);
    execute pg_catalog.format('alter table economics_v2.%I force row level security',n);
    execute pg_catalog.format('revoke all on table economics_v2.%I from public,anon,authenticated,service_role',n);
    execute pg_catalog.format('comment on table economics_v2.%I is %L',n,'Private activation/capture state; UTC save-day only, no past coverage or public gateway.');
    f:=(case n when 'group_posture_population_tracking' then 'guard_group_posture_population_tracking'
      when 'group_posture_population_sources' then 'guard_group_posture_population_sources' else 'guard_group_posture_population_change' end);
    execute pg_catalog.format('create trigger %I before insert or update or delete on economics_v2.%I for each row execute function economics_v2.%I()',n||'_gppt_integrity',n,f);
    execute pg_catalog.format('create trigger %I before truncate on economics_v2.%I for each statement execute function economics_v2.%I()',n||'_gppt_truncate',n,f);
  end loop;
  foreach f in array array['activate_group_posture_population_tracking(uuid,uuid,uuid,uuid)',
    'guard_group_posture_population_tracking()','guard_group_posture_population_sources()',
    'guard_group_posture_population_change()','capture_group_posture_population_animal()','guard_group_posture_population_metadata()'] loop
    execute 'alter function economics_v2.'||f||' owner to postgres';
    execute 'revoke all on function economics_v2.'||f||' from public,anon,authenticated,service_role';
  end loop;
  foreach n in array array['granjas','tipo_animal','grupos','cat_proposito_animal'] loop
    execute pg_catalog.format('create trigger %I before insert or update or delete or truncate on public.%I for each statement execute function economics_v2.guard_group_posture_population_metadata()',
      'aa_gppt_'||n||'_barrier',n);
    execute pg_catalog.format('create trigger %I before update or delete on public.%I for each row execute function economics_v2.guard_group_posture_population_metadata()',
      'aa_gppt_'||n||'_identity',n);
  end loop;
end;
$bindings$;
create trigger group_posture_population_changes_gppt_advance after insert on economics_v2.group_posture_population_changes
  for each row execute function economics_v2.guard_group_posture_population_change();
create trigger aa_gppt_animal_barrier before insert or update or delete or truncate on public.animales
  for each statement execute function economics_v2.capture_group_posture_population_animal();
create trigger aa_gppt_animal_identity before insert or update or delete on public.animales
  for each row execute function economics_v2.capture_group_posture_population_animal();
create trigger zz_gppt_animal_capture after insert or update or delete on public.animales
  for each row execute function economics_v2.capture_group_posture_population_animal();
-- Existing transactions may hold other locks first: deadlock/stale failures abort, never skip.
-- Privileged DDL can remove guards. No GUC, SQL-role, depth or feature-flag bypass exists here.
commit;
