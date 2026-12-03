-- Private ornamental LINK/current-source READ; frozen 594-line fixture, parent installs separately.
-- Whole-unit MAX1250 includes this entire file, fixture594, reused43, coupled27, contingency30.
-- Reused43: 20261002203000:2-27 error/writer and30-46 canonical; no existing body replaced.
-- No source DML/backfill/public gateway/new DEFINER. Parent compares all old/new full bodies.
begin;
set local search_path='';
set local timezone='UTC';
do $preflight$
declare q record; r record; v_name text; v_columns smallint[]; v_parent regclass;
begin
  if current_user<>'postgres' or current_setting('server_version_num')::integer<150000
    or not exists(select 1 from pg_roles where rolname=current_user and (rolsuper or rolbypassrls)) then
    raise exception 'Qualified postgres/PG15+ FORCE-RLS bypass required';
  end if;
  foreach v_name in array array['economics_v2.group_financial_period_feeds','economics_v2.group_financial_period_feeds_pkey',
    'economics_v2.group_financial_period_feeds_mixture_key','economics_v2.group_financial_periods_feed_scope_key',
    'public.mezcla_financial_feed_scope_key','economics_v2.group_financial_period_feeds_period_idx',
    'economics_v2.group_financial_period_feeds_mixture_idx','economics_v2.group_financial_period_feeds_created_by_idx',
    'economics_v2.group_financial_period_feeds_updated_by_idx'] loop
    if to_regclass(v_name) is not null or to_regtype(v_name) is not null then raise exception 'New relation/type name occupied: %',v_name; end if;
  end loop;
  foreach v_name in array array['link_group_financial_period_feed','read_group_financial_period_feed_source','guard_group_financial_period_feed'] loop
    if exists(select 1 from pg_proc where pronamespace='economics_v2'::regnamespace and proname=v_name) then
      raise exception 'New function name occupied: %',v_name;
    end if;
  end loop;
  if exists(select 1 from pg_trigger where tgname in ('group_financial_period_feed_integrity',
    'zzzz_group_financial_period_feed_verified','group_financial_period_feed_truncate')) then raise exception 'New trigger name occupied'; end if;
  for q in select * from (values('raise_group_writer_error(text,text,text,uuid)','v','void',false,false),
    ('assert_group_writer_actor(uuid)','v','uuid',false,false),('canonical_group_request(jsonb)','i','jsonb',false,false),
    ('open_group_financial_period(uuid,uuid,uuid,date)','v','jsonb',false,true),
    ('close_group_financial_period(uuid,uuid,timestamptz,date)','v','jsonb',false,true),
    ('read_group_financial_period_identity(uuid,text,uuid)','s','jsonb',false,true),
    ('list_group_financial_period_identities(uuid,integer,date,text,uuid)','s','jsonb',false,true),
    ('guard_group_financial_period()','v','trigger',false,true),('guard_group_financial_metadata()','v','trigger',true,true),
    ('read_group_posture_feed_source(uuid,uuid)','s','jsonb',false,true)) x(signature,volatility,result_type,definer,utc) loop
    select * into r from pg_proc where oid=to_regprocedure('economics_v2.'||q.signature);
    if not found or r.proowner<>'postgres'::regrole or r.prosecdef<>q.definer or r.provolatile<>q.volatility::"char"
      or r.prorettype<>q.result_type::regtype or r.prokind<>'f' or r.proretset or r.proisstrict or r.proleakproof
      or r.pronargdefaults<>0 or r.proargmodes is not null or r.prolang<>(select oid from pg_language where lanname='plpgsql')
      or (select count(*) from pg_proc where pronamespace=r.pronamespace and proname=r.proname)<>1
      or (r.proconfig @> array['search_path=""']) is not true or cardinality(r.proconfig)<>(case when q.utc then 2 else 1 end)
      or (q.utc and (r.proconfig @> array['TimeZone=UTC']) is not true)
      or exists(select 1 from aclexplode(coalesce(r.proacl,acldefault('f',r.proowner))) a where a.grantee=0)
      or has_function_privilege('anon',r.oid,'EXECUTE') or has_function_privilege('authenticated',r.oid,'EXECUTE') then
      raise exception 'Incompatible qualified dependency: %',q.signature;
    end if;
  end loop;
  if not exists(select 1 from pg_proc where oid=to_regprocedure('auth.uid()') and prorettype='uuid'::regtype
    and provolatile='s' and not prosecdef and pronargs=0) then raise exception 'Qualified stable auth.uid required'; end if;
  for q in select * from (values('public.mezcla','id','uuid'),('public.mezcla','granja_id','uuid'),('public.mezcla','grupo_id','uuid'),
    ('public.mezcla','fecha_inicio','date'),('public.mezcla','fecha_termino','date'),('public.mezcla','created_at','timestamptz'),('public.mezcla','updated_at','timestamptz'),
    ('public.mezcla_comida','id','uuid'),('public.mezcla_comida','granja_id','uuid'),('public.mezcla_comida','mezcla_id','uuid'),
    ('public.mezcla_comida','comida_id','uuid'),('public.mezcla_comida','cantidad','numeric'),('public.comida','id','uuid'),('public.comida','granja_id','uuid'),
    ('public.comida','cat_comida_id','uuid'),('public.comida','cantidad','numeric'),('public.comida','precio','numeric'),
    ('public.cat_comida','id','uuid'),('public.cat_comida','granja_id','uuid'),('public.animales','granja_id','uuid'),
    ('public.animales','grupo_id','uuid'),('public.animales','proposito_id','uuid'),('public.granjas','id','uuid'),('public.granjas','owner_id','uuid'),
    ('public.grupos','id','uuid'),('public.grupos','granja_id','uuid'),('public.grupos','tipo_animal_id','uuid'),
    ('public.tipo_animal','id','uuid'),('public.tipo_animal','granja_id','uuid'),('public.cat_proposito_animal','id','uuid'),
    ('public.cat_proposito_animal','granja_id','uuid'),('public.cat_proposito_animal','codigo_calculo','text'),
    ('public.miembros_granja','granja_id','uuid'),('public.miembros_granja','user_id','uuid'),('public.miembros_granja','rol','public.rol_miembro'),
    ('economics_v2.feature_flags','granja_id','uuid'),('economics_v2.feature_flags','economics_v2_enabled','boolean')) x(relation,col,kind) loop
    if not exists(select 1 from pg_attribute where attrelid=to_regclass(q.relation) and attname=q.col
      and atttypid=q.kind::regtype and attnum>0 and not attisdropped
      and exists(select 1 from pg_class c where c.oid=attrelid and c.relkind in ('r','p'))) then raise exception 'Incompatible source column: %.%',q.relation,q.col; end if;
  end loop;
  if (select array_agg(attname::text order by attnum) from pg_attribute where attrelid='economics_v2.group_financial_periods'::regclass
    and attnum>0 and not attisdropped) is distinct from array['id','granja_id','group_id','purpose_id','starts_on','production_closed_on',
      'created_at','updated_at','created_by','updated_by'] then raise exception 'Qualified native rowtype mismatch'; end if;
  if exists(select 1 from pg_attribute where attrelid='economics_v2.group_financial_periods'::regclass and attnum>0 and not attisdropped
    and (atttypid<>(case when attname in ('starts_on','production_closed_on') then 'date'::regtype
      when attname in ('created_at','updated_at') then 'timestamptz'::regtype else 'uuid'::regtype end)
      or attnotnull<>(attname<>'production_closed_on')))
    or not exists(select 1 from pg_class where oid='economics_v2.group_financial_periods'::regclass
      and relowner='postgres'::regrole and relrowsecurity and relforcerowsecurity)
    or exists(select 1 from pg_policy where polrelid='economics_v2.group_financial_periods'::regclass) then
    raise exception 'Qualified native domains/private storage mismatch';
  end if;
  if (select array_agg(attname::text order by attnum) from pg_attribute where attrelid='economics_v2.group_posture_financial_periods'::regclass
    and attnum>0 and not attisdropped) is distinct from array['id','granja_id','group_id','purpose_id','mixture_id','starts_on','status',
      'ends_on','production_closed_on','created_at','updated_at'] then raise exception 'Qualified posture authority rowtype mismatch'; end if;
  if not exists(select 1 from pg_class where oid='economics_v2.group_financial_period_identities'::regclass and relkind='v'
    and relowner='postgres'::regrole and reloptions @> array['security_invoker=true']) or
    (select array_agg(attname::text order by attnum) from pg_attribute where attrelid='economics_v2.group_financial_period_identities'::regclass
      and attnum>0 and not attisdropped) is distinct from array['source_kind','period_id','stable_key','granja_id','group_id','purpose_id',
      'policy_code','starts_on','production_closed_on','ends_on','status','created_at','updated_at'] then raise exception 'Qualified common identity mismatch'; end if;
  foreach v_name in array array['economics_v2.group_financial_periods','public.mezcla','auth.users'] loop
    v_parent:=v_name::regclass;
    select array[attnum]::smallint[] into v_columns from pg_attribute where attrelid=v_parent and attname='id' and atttypid='uuid'::regtype and attnotnull;
    if not exists(select 1 from pg_index i where i.indrelid=v_parent and i.indisunique and i.indisvalid and i.indisready
      and i.indimmediate and i.indpred is null and i.indexprs is null and i.indnkeyatts=1
      and (select array_agg(a order by n) from unnest(i.indkey) with ordinality k(a,n) where n=1)=v_columns) then
      raise exception 'Qualified parent ID uniqueness required: %',v_name;
    end if;
    if v_name<>'auth.users' then
      select array_agg(attnum order by array_position(array['granja_id',
        case when v_name='public.mezcla' then 'grupo_id' else 'group_id' end,'id'],attname::text)) into v_columns
        from pg_attribute where attrelid=v_parent and attname=any(array['granja_id',
          case when v_name='public.mezcla' then 'grupo_id' else 'group_id' end,'id']) and not attisdropped;
      if exists(select 1 from pg_index i where i.indrelid=v_parent and i.indisunique and i.indpred is null and i.indexprs is null
        and i.indnkeyatts=3 and (select array_agg(a order by n) from unnest(i.indkey) with ordinality k(a,n) where n<=3)=v_columns) then
        raise exception 'Unexpected preexisting feed-scope key requires qualification: %',v_name;
      end if;
    end if;
  end loop;
  for q in select * from (values('group_financial_period_integrity',31),('zzzz_group_financial_period_verified',29),('group_financial_period_truncate',34)) x(name,kind) loop
    if not exists(select 1 from pg_trigger where tgrelid='economics_v2.group_financial_periods'::regclass and tgname=q.name and tgtype=q.kind
      and tgfoid='economics_v2.guard_group_financial_period()'::regprocedure and not tgisinternal and tgenabled='O' and tgqual is null and tgattr::text='') then
      raise exception 'Qualified native guard binding missing: %',q.name;
    end if;
  end loop;
  foreach v_name in array array['granjas','tipo_animal','grupos','cat_proposito_animal'] loop
    for q in select * from (values('group_financial_'||v_name||'_identity',27,'guard_group_financial_metadata()'),
      ('group_financial_'||v_name||'_truncate',34,'guard_group_financial_metadata()'),
      ('aa_gppt_'||v_name||'_barrier',62,'guard_group_posture_population_metadata()')) x(name,kind,signature) loop
      if not exists(select 1 from pg_trigger where tgrelid=('public.'||v_name)::regclass and tgname=q.name and tgtype=q.kind
        and tgfoid=to_regprocedure('economics_v2.'||q.signature) and not tgisinternal and tgenabled='O' and tgqual is null and tgattr::text='') then
        raise exception 'Qualified metadata/barrier trigger missing: %',q.name;
      end if;
    end loop;
  end loop;
end; $preflight$;
create unique index group_financial_periods_feed_scope_key on economics_v2.group_financial_periods(granja_id,group_id,id);
create unique index mezcla_financial_feed_scope_key on public.mezcla(granja_id,grupo_id,id);
create table economics_v2.group_financial_period_feeds (
  id uuid primary key,
  granja_id uuid not null,
  group_id uuid not null,
  period_id uuid not null,
  mixture_id uuid not null,
  starts_on date not null,
  ends_on date,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  created_by uuid not null constraint group_financial_period_feeds_created_by_fk references auth.users(id),
  updated_by uuid not null constraint group_financial_period_feeds_updated_by_fk references auth.users(id),
  constraint group_financial_period_feeds_mixture_key unique(mixture_id),
  constraint group_financial_period_feeds_period_fk foreign key(granja_id,group_id,period_id)
    references economics_v2.group_financial_periods(granja_id,group_id,id),
  constraint group_financial_period_feeds_mixture_fk foreign key(granja_id,group_id,mixture_id) references public.mezcla(granja_id,grupo_id,id),
  constraint group_financial_period_feeds_dates_check check(isfinite(starts_on) and starts_on<=current_date
    and (ends_on is null or (isfinite(ends_on) and ends_on>starts_on and ends_on<=current_date))),
  constraint group_financial_period_feeds_audit_check check(isfinite(created_at) and isfinite(updated_at) and updated_at>=created_at)
);
alter table economics_v2.group_financial_period_feeds owner to postgres;
alter table economics_v2.group_financial_period_feeds enable row level security;
alter table economics_v2.group_financial_period_feeds force row level security;
revoke all on table economics_v2.group_financial_period_feeds from public,anon,authenticated,service_role;
create index group_financial_period_feeds_period_idx on economics_v2.group_financial_period_feeds(granja_id,group_id,period_id);
create index group_financial_period_feeds_mixture_idx on economics_v2.group_financial_period_feeds(granja_id,group_id,mixture_id);
create index group_financial_period_feeds_created_by_idx on economics_v2.group_financial_period_feeds(created_by);
create index group_financial_period_feeds_updated_by_idx on economics_v2.group_financial_period_feeds(updated_by);
comment on table economics_v2.group_financial_period_feeds is 'Private native ornamental attribution, not consumption, historical costs, readiness or settlement.';

create function economics_v2.read_group_financial_period_feed_source(p_granja_id uuid,p_source_kind text,p_period_id uuid)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare v_actor uuid:=auth.uid(); v_identity jsonb; v_group public.grupos; v_purpose public.cat_proposito_animal;
  v_mix public.mezcla; b economics_v2.group_financial_period_feeds; c record; v_old jsonb; v_group_json jsonb; v_purpose_json jsonb;
  v_bindings jsonb:='[]'; v_components jsonb; v_snapshot jsonb; v_origin jsonb; v_metrics jsonb;
  v_start date; v_end date; v_covered datemultirange:='{}'; v_gaps jsonb; v_contributes boolean;
  v_count bigint:=0; v_quantity numeric:=0; v_cost numeric:=0; v_mc bigint; v_mq numeric; v_mp numeric;
  v_state text:='42501'; v_code text:='forbidden'; v_field text:='granja_id'; v_entity uuid:=p_granja_id;
begin
  <<read_source>>
  begin
    if p_source_kind='posture_financial_period' then
      -- Exactly one qualified call; original refusals escape without translation.
      v_old:=economics_v2.read_group_posture_feed_source(p_granja_id,p_period_id);
    else
      if v_actor is null then exit read_source; end if;
      if p_granja_id is null then v_state:='22023'; v_code:='invalid_request'; exit read_source; end if;
      if not exists(select 1 from public.granjas f join economics_v2.feature_flags flag on flag.granja_id=f.id and flag.economics_v2_enabled
        where f.id=p_granja_id and (f.owner_id=v_actor or exists(select 1 from public.miembros_granja m
          where m.granja_id=f.id and m.user_id=v_actor and m.rol::text in ('owner','editor','viewer')))) then exit read_source; end if;
      if p_source_kind is distinct from 'native_financial_period' then
        v_state:='22023'; v_code:='invalid_request'; v_field:='source_kind'; v_entity:=null; exit read_source;
      end if;
      v_field:='period_id'; v_entity:=p_period_id;
      if p_period_id is null then v_state:='22023'; v_code:='invalid_request'; exit read_source; end if;
    end if;
    v_field:='period_id'; v_entity:=p_period_id;
    select to_jsonb(v) into v_identity from economics_v2.group_financial_period_identities v
      where v.granja_id=p_granja_id and v.source_kind=p_source_kind and v.period_id=p_period_id;
    if not found then exit read_source; end if;
    v_start:=(v_identity->>'starts_on')::date; v_end:=coalesce((v_identity->>'ends_on')::date,current_date+1);
    if v_old is not null then
      v_group_json:=v_old#>'{source_snapshot,group}'; v_purpose_json:=v_old#>'{source_snapshot,purpose}';
      v_bindings:=jsonb_build_array(jsonb_build_object('binding',null,'mixture',v_old#>'{source_snapshot,mixture}',
        'components',v_old#>'{source_snapshot,components}','in_financial_window',true));
      v_metrics:=jsonb_build_object('mixture_count',v_old->'mixture_count','component_count',v_old->'component_count',
        'quantity_kg',v_old->'quantity_kg','total_cost',v_old->'total_cost');
      v_origin:=jsonb_build_object('model',p_source_kind,'reader_context_version',v_old->'context_version','reader_source_digest',v_old->'source_digest');
      v_gaps:='[]';
    else
      v_state:='23514'; v_code:='invariant_violation';
      if v_start is null or not isfinite(v_start) or v_start>current_date or not isfinite(v_end) or v_end<=v_start
        or (v_identity->>'created_at')::timestamptz is null or (v_identity->>'updated_at')::timestamptz is null
        or not isfinite((v_identity->>'created_at')::timestamptz) or not isfinite((v_identity->>'updated_at')::timestamptz)
        or (v_identity->>'updated_at')::timestamptz<(v_identity->>'created_at')::timestamptz then exit read_source; end if;
      if (v_identity->>'production_closed_on') is null then
        if v_identity->>'status'<>'open' or v_identity->>'ends_on' is not null then exit read_source; end if;
      elsif v_identity->>'status'<>'production_closed' or not isfinite((v_identity->>'production_closed_on')::date)
        or (v_identity->>'production_closed_on')::date<v_start or (v_identity->>'production_closed_on')::date>current_date
        or (v_identity->>'ends_on')::date is distinct from (v_identity->>'production_closed_on')::date+1 then exit read_source; end if;
      v_state:='42501'; v_code:='forbidden'; v_field:='group_id'; v_entity:=(v_identity->>'group_id')::uuid;
      select g.* into v_group from public.grupos g where g.id=v_entity and g.granja_id=p_granja_id;
      if not found or not exists(select 1 from public.tipo_animal t where t.id=v_group.tipo_animal_id and t.granja_id=p_granja_id) then exit read_source; end if;
      v_field:='purpose_id'; v_entity:=(v_identity->>'purpose_id')::uuid;
      select p.* into v_purpose from public.cat_proposito_animal p where p.id=v_entity and p.granja_id=p_granja_id;
      if not found then exit read_source; end if;
      if v_purpose.codigo_calculo is distinct from 'ornamental' then v_state:='22023'; v_code:='invalid_request'; exit read_source; end if;
      v_group_json:=to_jsonb(v_group); v_purpose_json:=to_jsonb(v_purpose);
      begin
        for b in select x.* from economics_v2.group_financial_period_feeds x where x.period_id=p_period_id order by x.starts_on,x.id loop
          v_state:='23514'; v_code:='invariant_violation'; v_field:='binding_id'; v_entity:=b.id;
          if b.granja_id is distinct from p_granja_id or b.group_id is distinct from v_group.id or b.starts_on<v_start
            or not isfinite(b.starts_on) or b.starts_on>current_date or (b.ends_on is not null and
              (not isfinite(b.ends_on) or b.ends_on<=b.starts_on or b.ends_on>current_date))
            or not isfinite(b.created_at) or not isfinite(b.updated_at) or b.updated_at<b.created_at then exit read_source; end if;
          v_state:='42501'; v_code:='forbidden'; v_field:='mixture_id'; v_entity:=b.mixture_id;
          select m.* into v_mix from public.mezcla m where m.id=b.mixture_id;
          if not found or v_mix.granja_id is distinct from p_granja_id or v_mix.grupo_id is distinct from v_group.id then exit read_source; end if;
          v_state:='22023'; v_code:='invalid_request'; v_field:='occurred_on';
          if v_mix.fecha_inicio is null or not isfinite(v_mix.fecha_inicio) or v_mix.fecha_inicio>current_date
            or (v_mix.fecha_termino is not null and (not isfinite(v_mix.fecha_termino)
              or v_mix.fecha_termino<v_mix.fecha_inicio or v_mix.fecha_termino>current_date)) then exit read_source; end if;
          v_state:='23514'; v_code:='invariant_violation'; v_field:='mixture_id';
          if v_mix.created_at is null or v_mix.updated_at is null or not isfinite(v_mix.created_at)
            or not isfinite(v_mix.updated_at) or v_mix.updated_at<v_mix.created_at then exit read_source; end if;
          v_components:='[]'; v_mc:=0; v_mq:=0; v_mp:=0;
          -- UUID-only LEFT joins retain malformed candidates for explicit ownership refusals.
          for c in select mc.id component_id,mc.granja_id component_farm,mc.cantidad kg,
            food.id food_id,food.granja_id food_farm,food.cantidad stock,food.precio price,
            cat.id category_id,cat.granja_id category_farm,to_jsonb(mc) component_row,to_jsonb(food) food_row,to_jsonb(cat) category_row
            from public.mezcla_comida mc left join public.comida food on food.id=mc.comida_id
            left join public.cat_comida cat on cat.id=food.cat_comida_id where mc.mezcla_id=v_mix.id order by mc.id,food.id loop
            v_state:='42501'; v_code:='forbidden'; v_field:='component_id'; v_entity:=c.component_id;
            if c.component_farm is distinct from p_granja_id then exit read_source; end if;
            v_state:='23514'; v_code:='invariant_violation'; v_field:='mixture_id'; v_entity:=v_mix.id;
            if c.food_id is null then exit read_source; end if;
            v_state:='42501'; v_code:='forbidden'; v_field:='food_id'; v_entity:=c.food_id;
            if c.food_farm is distinct from p_granja_id then exit read_source; end if;
            v_state:='23514'; v_code:='invariant_violation'; v_field:='mixture_id'; v_entity:=v_mix.id;
            if c.category_id is null then exit read_source; end if;
            v_state:='42501'; v_code:='forbidden'; v_field:='category_id'; v_entity:=c.category_id;
            if c.category_farm is distinct from p_granja_id then exit read_source; end if;
            v_state:='23514'; v_code:='invariant_violation'; v_field:='mixture_id'; v_entity:=v_mix.id;
            if (c.kg is not null and (c.kg<=0 or c.kg in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)))
              or (c.price is not null and (c.price<0 or c.price in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)))
              or c.stock is null or c.stock<=0 or c.stock in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then exit read_source; end if;
            v_mc:=v_mc+1; v_mq:=v_mq+coalesce(c.kg,0); v_mp:=v_mp+coalesce(c.price,0);
            v_components:=v_components||jsonb_build_array(jsonb_build_object('component',c.component_row,'food',c.food_row,'category',c.category_row));
          end loop;
          if v_mc=0 or v_mq<=0 or v_mq in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
            or v_mp<0 or v_mp in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric) then exit read_source; end if;
          v_contributes:=b.starts_on<v_end and coalesce(b.ends_on,v_end)>v_start;
          if v_contributes then
            v_count:=v_count+v_mc; v_quantity:=v_quantity+v_mq; v_cost:=v_cost+v_mp;
            v_covered:=v_covered+datemultirange(daterange(greatest(b.starts_on,v_start),least(coalesce(b.ends_on,v_end),v_end),'[)'));
          end if;
          v_bindings:=v_bindings||jsonb_build_array(jsonb_build_object('binding',to_jsonb(b),'mixture',to_jsonb(v_mix),
            'components',v_components,'in_financial_window',v_contributes));
        end loop;
      exception when numeric_value_out_of_range then
        v_state:='23514'; v_code:='invariant_violation'; v_field:='mixture_id'; v_entity:=v_mix.id; exit read_source;
      end;
      select coalesce(jsonb_agg(jsonb_build_object('starts_on',lower(g),'ends_on',upper(g)) order by lower(g)),'[]') into v_gaps
        from unnest(datemultirange(daterange(v_start,v_end,'[)'))-v_covered) g;
      v_metrics:=jsonb_build_object('mixture_count',jsonb_array_length(v_bindings),'component_count',v_count,'quantity_kg',v_quantity,'total_cost',v_cost);
      v_origin:=jsonb_build_object('model',p_source_kind,'reader_context_version',null,'reader_source_digest',null);
    end if;
    v_snapshot:=economics_v2.canonical_group_request(jsonb_build_object('source_version','group-financial-feed-source.v1',
      'period',v_identity,'group',v_group_json,'purpose',v_purpose_json,'bindings',v_bindings,
      'window',jsonb_build_object('starts_on',v_start,'ends_on',v_end,'uncovered_intervals',v_gaps,'interpretation','observed_bindings_only')));
    return v_metrics||jsonb_build_object('context_version','group-financial-feed-context.v1','actor_id',v_actor,'granja_id',p_granja_id,
      'source_kind',p_source_kind,'period_id',p_period_id,'source_snapshot',v_snapshot,'source_provenance',v_origin,
      'source_digest',encode(sha256(convert_to(v_snapshot::text,'UTF8')),'hex'));
  end read_source;
  raise exception using errcode=v_state,message='Invalid Group economics read',detail=jsonb_build_object(
    'contract_version','group-economics.forward.v3','code',v_code,'field',v_field,'entity_id',v_entity)::text;
end; $$;

create function economics_v2.guard_group_financial_period_feed()
returns trigger language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_period economics_v2.group_financial_periods; v_actor uuid; v_type uuid; v_live jsonb; v_now timestamptz;
  v_state text; v_detail text;
begin
  if tg_table_schema<>'economics_v2' or tg_table_name<>'group_financial_period_feeds' then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','scope',null);
  end if;
  if tg_op='TRUNCATE' then perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',null);
  elsif tg_op='DELETE' then perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',old.id); end if;
  if tg_op='UPDATE' then
    if row(new.id,new.granja_id,new.group_id,new.period_id,new.mixture_id,new.starts_on,new.created_at,new.created_by)
      is distinct from row(old.id,old.granja_id,old.group_id,old.period_id,old.mixture_id,old.starts_on,old.created_at,old.created_by)
      or old.ends_on is not null or new.ends_on is null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',old.id);
    end if;
  end if;
  if tg_when='AFTER' then
    select to_jsonb(x) into v_live from economics_v2.group_financial_period_feeds x where x.id=new.id;
    if v_live is distinct from to_jsonb(new) or new.updated_by is distinct from auth.uid() or new.updated_at>clock_timestamp() then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',new.id);
    end if;
    if tg_op='INSERT' then
      if new.created_by is distinct from auth.uid() or new.created_at is distinct from new.updated_at then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',new.id);
      end if;
      -- The inserted peer is storage evidence for the only permitted prior-link end UPDATE.
      update economics_v2.group_financial_period_feeds set ends_on=new.starts_on
        where period_id=new.period_id and granja_id=new.granja_id and id<>new.id and ends_on is null and starts_on<new.starts_on;
    elsif new.updated_at<=old.updated_at then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',new.id);
    end if;
    if exists(select 1 from economics_v2.group_financial_period_feeds a join economics_v2.group_financial_period_feeds b
      on b.period_id=a.period_id and a.id<b.id where a.period_id=new.period_id
      and a.starts_on<coalesce(b.ends_on,'infinity'::date) and b.starts_on<coalesce(a.ends_on,'infinity'::date)) then
      perform economics_v2.raise_group_writer_error('23514','binding_conflict','starts_on',new.period_id);
    end if;
    begin
      perform economics_v2.read_group_financial_period_feed_source(new.granja_id,'native_financial_period',new.period_id);
    exception when invalid_parameter_value or check_violation or insufficient_privilege then
      get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
      raise exception using errcode=v_state,message='Invalid Group writer request',detail=v_detail;
    end;
    perform economics_v2.assert_group_writer_actor(new.granja_id);
    return new;
  end if;
  if tg_op='INSERT' then
    if new.id is not null or new.group_id is not null or new.created_at is not null or new.updated_at is not null
      or new.created_by is not null or new.updated_by is not null then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',new.id);
    end if;
  elsif row(new.updated_at,new.updated_by) is distinct from row(old.updated_at,old.updated_by) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',old.id);
  end if;
  if new.granja_id is null or new.period_id is null or new.mixture_id is null or new.starts_on is null
    or not isfinite(new.starts_on) or new.starts_on>current_date or (new.ends_on is not null
      and (not isfinite(new.ends_on) or new.ends_on<=new.starts_on or new.ends_on>current_date)) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',new.id);
  end if;
  v_actor:=economics_v2.assert_group_writer_actor(new.granja_id);
  if current_setting('transaction_isolation')<>'read committed' then
    perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',new.period_id);
  end if;
  perform pg_advisory_xact_lock(hashtextextended('group-posture-population-barrier',0));
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||new.granja_id::text,0));
  select * into v_period from economics_v2.group_financial_periods where id=new.period_id and granja_id=new.granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',new.period_id); end if;
  perform f.id from public.granjas f where f.id=new.granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','granja_id',new.granja_id); end if;
  select g.tipo_animal_id into v_type from public.grupos g where g.id=v_period.group_id and g.granja_id=new.granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_period.group_id); end if;
  perform t.id from public.tipo_animal t where t.id=v_type and t.granja_id=new.granja_id for share;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','group_id',v_period.group_id); end if;
  perform p.id from public.cat_proposito_animal p where p.id=v_period.purpose_id and p.granja_id=new.granja_id and p.codigo_calculo='ornamental' for share;
  if not found then perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id); end if;
  select * into v_period from economics_v2.group_financial_periods where id=new.period_id and granja_id=new.granja_id for update;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',new.period_id); end if;
  if v_period.production_closed_on is not null then
    perform economics_v2.raise_group_writer_error('23514','closed_period_immutable','period_id',new.period_id);
  end if;
  if new.starts_on<v_period.starts_on then perform economics_v2.raise_group_writer_error('22023','invalid_request','starts_on',new.period_id); end if;
  perform m.id from public.mezcla m where m.id=new.mixture_id or exists(select 1 from economics_v2.group_financial_period_feeds b
    where b.period_id=new.period_id and b.mixture_id=m.id) order by m.id for share;
  if not exists(select 1 from public.mezcla m where m.id=new.mixture_id and m.granja_id=new.granja_id and m.grupo_id=v_period.group_id) then
    perform economics_v2.raise_group_writer_error('42501','forbidden','mixture_id',new.mixture_id);
  end if;
  perform a.id from public.animales a where a.granja_id=new.granja_id and a.grupo_id=v_period.group_id
    and a.proposito_id=v_period.purpose_id order by a.id limit 1 for share;
  if not found then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','purpose_id',v_period.purpose_id);
  end if;
  if tg_op='UPDATE' then
    if not exists(select 1 from economics_v2.group_financial_period_feeds peer where peer.period_id=old.period_id
      and peer.granja_id=old.granja_id and peer.id<>old.id and peer.starts_on=new.ends_on) then
      perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',old.id);
    end if;
  else new.group_id:=v_period.group_id;
  end if;
  v_actor:=economics_v2.assert_group_writer_actor(new.granja_id); v_now:=clock_timestamp();
  if tg_op='INSERT' then new.id:=gen_random_uuid(); new.created_at:=v_now; new.created_by:=v_actor;
  elsif v_now<=old.updated_at then perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',new.period_id); end if;
  new.updated_at:=v_now; new.updated_by:=v_actor;
  return new;
end; $$;

create function economics_v2.link_group_financial_period_feed(
  p_granja_id uuid,p_period_id uuid,p_mixture_id uuid,p_starts_on date,p_ends_on date
) returns jsonb language plpgsql volatile security invoker set search_path='' set timezone='UTC' as $$
declare v_period economics_v2.group_financial_periods; v_link economics_v2.group_financial_period_feeds;
  v_before jsonb; v_after jsonb; v_expected jsonb; v_live jsonb; r record; v_row jsonb; v_result jsonb;
  v_started timestamptz:=clock_timestamp(); v_state text; v_detail text;
begin
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  if p_period_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','period_id',null); end if;
  if p_mixture_id is null then perform economics_v2.raise_group_writer_error('22023','invalid_request','mixture_id',null); end if;
  if p_starts_on is null or not isfinite(p_starts_on) or p_starts_on>current_date then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','starts_on',p_period_id);
  end if;
  if p_ends_on is not null and (not isfinite(p_ends_on) or p_ends_on<=p_starts_on or p_ends_on>current_date) then
    perform economics_v2.raise_group_writer_error('22023','invalid_request','ends_on',p_period_id);
  end if;
  if current_setting('transaction_isolation')<>'read committed' then perform economics_v2.raise_group_writer_error('40001','stale_write','period_id',p_period_id); end if;
  perform pg_advisory_xact_lock(hashtextextended('group-posture-population-barrier',0));
  perform pg_advisory_xact_lock(hashtextextended('group-economics:'||p_granja_id::text,0));
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select * into v_period from economics_v2.group_financial_periods where id=p_period_id and granja_id=p_granja_id;
  if not found then perform economics_v2.raise_group_writer_error('42501','forbidden','period_id',p_period_id); end if;
  -- Transient full-ledger verification, not a stored snapshot; linear private-write overhead.
  select coalesce(jsonb_object_agg(x.id::text,to_jsonb(x)),'{}') into v_before from economics_v2.group_financial_period_feeds x;
  insert into economics_v2.group_financial_period_feeds(granja_id,period_id,mixture_id,starts_on,ends_on)
    values(p_granja_id,p_period_id,p_mixture_id,p_starts_on,p_ends_on) returning * into v_link;
  if not found then perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',null); end if;
  -- Fresh SPI statement after all row callbacks; never certify only INSERT RETURNING.
  select coalesce(jsonb_object_agg(x.id::text,to_jsonb(x)),'{}') into v_after from economics_v2.group_financial_period_feeds x;
  v_live:=v_after->v_link.id::text; v_expected:=v_before;
  if v_live is distinct from to_jsonb(v_link) or v_link.id is null or v_before ? v_link.id::text
    or row(v_link.granja_id,v_link.group_id,v_link.period_id,v_link.mixture_id,v_link.starts_on,v_link.ends_on)
      is distinct from row(p_granja_id,v_period.group_id,p_period_id,p_mixture_id,p_starts_on,p_ends_on)
    or v_link.created_by is distinct from auth.uid() or v_link.updated_by is distinct from auth.uid()
    or v_link.created_at is distinct from v_link.updated_at or v_link.created_at<v_started or v_link.updated_at>clock_timestamp() then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',v_link.id);
  end if;
  for r in select key,value from jsonb_each(v_before) loop
    if (r.value->>'period_id')::uuid=p_period_id and r.value->'ends_on'='null'::jsonb and (r.value->>'starts_on')::date<p_starts_on then
      v_row:=v_after->r.key;
      if v_row is null or (v_row-'ends_on'-'updated_at'-'updated_by') is distinct from (r.value-'ends_on'-'updated_at'-'updated_by')
        or (v_row->>'ends_on')::date is distinct from p_starts_on or (v_row->>'updated_by')::uuid is distinct from auth.uid()
        or (v_row->>'updated_at')::timestamptz< v_started or (v_row->>'updated_at')::timestamptz<=(r.value->>'updated_at')::timestamptz
        or (v_row->>'updated_at')::timestamptz>clock_timestamp() then
        perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',(r.value->>'id')::uuid);
      end if;
      v_expected:=jsonb_set(v_expected,array[r.key],v_row);
    end if;
  end loop;
  v_expected:=v_expected||jsonb_build_object(v_link.id::text,to_jsonb(v_link));
  if v_after is distinct from v_expected or (select to_jsonb(p) from economics_v2.group_financial_periods p where p.id=p_period_id) is distinct from to_jsonb(v_period) then
    perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',v_link.id);
  end if;
  begin
    perform economics_v2.read_group_financial_period_feed_source(p_granja_id,'native_financial_period',p_period_id);
  exception when invalid_parameter_value or check_violation or insufficient_privilege then
    get stacked diagnostics v_state=returned_sqlstate,v_detail=pg_exception_detail;
    raise exception using errcode=v_state,message='Invalid Group writer request',detail=v_detail;
  end;
  perform economics_v2.assert_group_writer_actor(p_granja_id);
  select to_jsonb(v) into v_result from economics_v2.group_financial_period_identities v where v.source_kind='native_financial_period' and v.period_id=p_period_id;
  if v_result is null then perform economics_v2.raise_group_writer_error('23514','invariant_violation','binding_id',v_link.id); end if;
  return jsonb_build_object('context_version','group-financial-feed-link.v1','period',v_result,'binding',v_live);
end; $$;
do $acl$
declare v_signature text;
begin
  foreach v_signature in array array['read_group_financial_period_feed_source(uuid,text,uuid)',
    'guard_group_financial_period_feed()','link_group_financial_period_feed(uuid,uuid,uuid,date,date)'] loop
    execute 'alter function economics_v2.'||v_signature||' owner to postgres';
    execute 'revoke all on function economics_v2.'||v_signature||' from public,anon,authenticated,service_role';
  end loop;
end; $acl$;
create trigger group_financial_period_feed_integrity before insert or update or delete on economics_v2.group_financial_period_feeds
  for each row execute function economics_v2.guard_group_financial_period_feed();
create trigger zzzz_group_financial_period_feed_verified after insert or update or delete on economics_v2.group_financial_period_feeds
  for each row execute function economics_v2.guard_group_financial_period_feed();
create trigger group_financial_period_feed_truncate before truncate on economics_v2.group_financial_period_feeds
  for each statement execute function economics_v2.guard_group_financial_period_feed();
-- Current provenance only. Lock contention may abort; no HTTP, complete CRUD or concurrency claim.
commit;
