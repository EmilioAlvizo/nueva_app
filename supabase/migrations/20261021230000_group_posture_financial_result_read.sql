-- Complete private actual result; parent-controlled Sandbox installation, not author-executed.
-- Frozen fixture540 + complete producer<=305 + existing canonical17 <=862/900 target.
-- Parent must byte-compare qualified feed20261021140000 and expense READ20261021210000
-- and canonical20261002203000 before installation; verify this entire body afterwards.
-- Latest expense DELETE guard20261021220000 is retained, never replaced or probed here.
begin;
set local search_path='';
set local timezone='UTC';
do $preflight$
declare p record; q record; t text;
begin
  if current_user<>'postgres' or pg_catalog.to_regnamespace('economics_v2') is null
    or exists(select 1 from pg_catalog.pg_proc where pronamespace=pg_catalog.to_regnamespace('economics_v2')
      and proname='read_group_posture_financial_result') then
    raise exception 'Private postgres installation and absent result reader name required';
  end if;
  if not exists(select 1 from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure('auth.uid()')
    and prorettype='uuid'::regtype and provolatile='s' and not prosecdef and pronargs=0) then
    raise exception 'Qualified stable invoker auth.uid required';
  end if;
  for q in select * from (values
    ('read_group_posture_feed_source','uuid,uuid','s',array['p_granja_id','p_period_id']),
    ('read_group_posture_financial_expenses','uuid,uuid','s',array['p_granja_id','p_period_id']),
    ('canonical_group_request','jsonb','i',array['p_value'])) x(name,args,volatility,argnames) loop
    select * into p from pg_catalog.pg_proc where oid=pg_catalog.to_regprocedure(format('economics_v2.%s(%s)',q.name,q.args));
    if not found or p.proowner<>'postgres'::regrole or p.prosecdef or p.prokind<>'f' or p.proisstrict or p.proleakproof
      or p.provolatile::text<>q.volatility or p.prorettype<>'jsonb'::regtype or p.proretset
      or p.pronargdefaults<>0 or p.proargmodes is not null or p.proargnames is distinct from q.argnames
      or p.pronargs<>cardinality(q.argnames) or p.prolang<>(select oid from pg_catalog.pg_language where lanname='plpgsql')
      or (p.proconfig @> array['search_path=""']) is not true
      or (q.volatility='s' and (p.proconfig @> array['TimeZone=UTC']) is not true)
      or cardinality(p.proconfig)<>(case when q.volatility='s' then 2 else 1 end)
      or (select count(*) from pg_catalog.pg_proc where pronamespace='economics_v2'::regnamespace and proname=q.name)<>1
      or exists(select 1 from pg_catalog.aclexplode(coalesce(p.proacl,pg_catalog.acldefault('f',p.proowner))) a
        where a.grantee=0 and a.privilege_type='EXECUTE')
      or pg_catalog.has_function_privilege('anon',p.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('authenticated',p.oid,'EXECUTE')
      or pg_catalog.has_function_privilege('service_role',p.oid,'EXECUTE') then
      raise exception 'Incompatible qualified private dependency: %',q.name;
    end if;
  end loop;
  foreach t in array array['public.recoleccion_huevo','public.venta_huevo'] loop
    if not exists(select 1 from pg_catalog.pg_class where oid=pg_catalog.to_regclass(t) and relkind='r')
      or (select count(*) from pg_catalog.pg_attribute where attrelid=t::regclass and attnum>0 and not attisdropped)<>8 then
      raise exception 'Qualified physical egg source required: %',t;
    end if;
    for q in select * from (values ('id','uuid'),('granja_id','uuid'),('grupo_id','uuid'),
      ('created_by','uuid'),('created_at','timestamptz'),
      (case when t='public.venta_huevo' then 'fecha_venta' else 'fecha_recoleccion' end,'date'),
      (case when t='public.venta_huevo' then 'cantidad' else 'buenos' end,'integer'),
      (case when t='public.venta_huevo' then 'precio' else 'rotos' end,
        case when t='public.venta_huevo' then 'numeric' else 'integer' end)) x(col,kind) loop
      if not exists(select 1 from pg_catalog.pg_attribute where attrelid=t::regclass and attname=q.col
        and atttypid=q.kind::regtype and atttypmod=-1 and not attisdropped) then
        raise exception 'Incompatible egg source column: %.%',t,q.col;
      end if;
    end loop;
    if not exists(select 1 from pg_catalog.pg_constraint c where c.conrelid=t::regclass
      and c.contype='p' and c.convalidated and not c.condeferrable
      and c.conkey=array[(select attnum from pg_catalog.pg_attribute where attrelid=t::regclass and attname='id')]::smallint[]) then
      raise exception 'Qualified egg source primary identity required: %',t;
    end if;
    for q in select * from (values ('granja_id','public.granjas'),('grupo_id','public.grupos'),
      ('created_by','public.perfiles')) x(col,parent) loop
      if not exists(select 1 from pg_catalog.pg_constraint c where c.conrelid=t::regclass
        and c.contype='f' and c.convalidated and not c.condeferrable and c.confrelid=q.parent::regclass
        and c.conkey=array[(select attnum from pg_catalog.pg_attribute where attrelid=t::regclass and attname=q.col)]::smallint[]
        and c.confkey=array[(select attnum from pg_catalog.pg_attribute where attrelid=q.parent::regclass and attname='id')]::smallint[]) then
        raise exception 'Qualified actual egg source identity FK required: %.%',t,q.col;
      end if;
    end loop;
  end loop;
end; $preflight$;
create function economics_v2.read_group_posture_financial_result(p_granja_id uuid,p_period_id uuid)
returns jsonb language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare
  v_actor uuid := auth.uid();
  v_period economics_v2.group_posture_financial_periods%rowtype;
  v_collection public.recoleccion_huevo%rowtype;
  v_sale public.venta_huevo%rowtype;
  v_feed jsonb;
  v_expense jsonb;
  v_feed_source jsonb;
  v_collections jsonb := '[]';
  v_sales jsonb := '[]';
  v_snapshot jsonb;
  v_result jsonb;
  v_as_of date := current_date;
  v_end date;
  v_good numeric := 0;
  v_broken numeric := 0;
  v_sold numeric := 0;
  v_revenue numeric := 0;
  v_feed_cost numeric;
  v_direct_cost numeric;
  v_total numeric;
  v_profit numeric;
  v_realized numeric;
  v_state text := '23514';
  v_code text := 'invariant_violation';
  v_field text := 'period_id';
  v_entity uuid := p_period_id;
begin
  -- Exactly one call each, outside numeric exception translation: native errors survive.
  v_feed:=economics_v2.read_group_posture_feed_source(p_granja_id,p_period_id);
  v_expense:=economics_v2.read_group_posture_financial_expenses(p_granja_id,p_period_id);
  <<read_result>>
  begin
    if pg_catalog.jsonb_typeof(v_feed) is distinct from 'object'
      or pg_catalog.jsonb_typeof(v_expense) is distinct from 'object' then exit read_result; end if;
    if (v_feed ?& array['context_version','actor_id','granja_id','period_id','mixture_id','mixture_count',
        'component_count','quantity_kg','total_cost','source_snapshot','source_digest']) is not true
      or v_feed-array['context_version','actor_id','granja_id','period_id','mixture_id','mixture_count',
        'component_count','quantity_kg','total_cost','source_snapshot','source_digest']<>'{}'::jsonb
      or (v_expense ?& array['contract_version','granja_id','period_id','period','ledger_scope',
        'historical_costs_complete','observed_count','ledger_total','expenses']) is not true
      or v_expense-array['contract_version','granja_id','period_id','period','ledger_scope',
        'historical_costs_complete','observed_count','ledger_total','expenses']<>'{}'::jsonb then exit read_result; end if;
    v_feed_source:=v_feed->'source_snapshot';
    if pg_catalog.jsonb_typeof(v_feed_source) is distinct from 'object' then exit read_result; end if;
    if (v_feed_source ?& array['source_version','period','group','purpose','mixture','components']) is not true
      or v_feed_source-array['source_version','period','group','purpose','mixture','components']<>'{}'::jsonb
      or v_feed->>'context_version' is distinct from 'group-posture-feed-source-context.v1'
      or v_feed_source->>'source_version' is distinct from 'group-posture-feed-source.v1'
      or v_expense->>'contract_version' is distinct from 'group-economics.forward.v3'
      or v_expense->>'ledger_scope' is distinct from 'observed_only'
      or v_expense->'historical_costs_complete' is distinct from 'false'::jsonb
      or v_feed->'actor_id' is distinct from pg_catalog.to_jsonb(v_actor)
      or v_feed->'granja_id' is distinct from pg_catalog.to_jsonb(p_granja_id)
      or v_expense->'granja_id' is distinct from pg_catalog.to_jsonb(p_granja_id)
      or v_feed->'period_id' is distinct from pg_catalog.to_jsonb(p_period_id)
      or v_expense->'period_id' is distinct from pg_catalog.to_jsonb(p_period_id) then exit read_result; end if;
    select p.* into v_period from economics_v2.group_posture_financial_periods p
    where p.id=p_period_id and p.granja_id=p_granja_id;
    if not found or v_feed_source->'period' is distinct from pg_catalog.to_jsonb(v_period)
      or v_expense->'period' is distinct from pg_catalog.to_jsonb(v_period)
      or v_feed->'mixture_id' is distinct from pg_catalog.to_jsonb(v_period.mixture_id)
      or v_feed->'mixture_count' is distinct from '1'::jsonb then exit read_result; end if;
    -- Full actual parent rows, not a partial identity projection or historical-purpose claim.
    if v_feed_source->'group' is distinct from (select pg_catalog.to_jsonb(g) from public.grupos g
        join public.tipo_animal t on t.id=g.tipo_animal_id and t.granja_id=p_granja_id
        where g.id=v_period.group_id and g.granja_id=p_granja_id)
      or v_feed_source->'purpose' is distinct from (select pg_catalog.to_jsonb(p) from public.cat_proposito_animal p
        where p.id=v_period.purpose_id and p.granja_id=p_granja_id and p.codigo_calculo='postura')
      or v_feed_source->'mixture' is distinct from (select pg_catalog.to_jsonb(m) from public.mezcla m
        where m.id=v_period.mixture_id and m.granja_id=p_granja_id and m.grupo_id=v_period.group_id
          and m.fecha_inicio=v_period.starts_on) then exit read_result; end if;
    if pg_catalog.jsonb_typeof(v_feed_source->'components') is distinct from 'array'
      or pg_catalog.jsonb_typeof(v_expense->'expenses') is distinct from 'array'
      or pg_catalog.jsonb_typeof(v_feed->'total_cost') is distinct from 'number'
      or pg_catalog.jsonb_typeof(v_feed->'quantity_kg') is distinct from 'number'
      or pg_catalog.jsonb_typeof(v_expense->'ledger_total') is distinct from 'number' then exit read_result; end if;
    if v_feed->'component_count' is distinct from pg_catalog.to_jsonb(pg_catalog.jsonb_array_length(v_feed_source->'components'))
      or v_expense->'observed_count' is distinct from pg_catalog.to_jsonb(pg_catalog.jsonb_array_length(v_expense->'expenses'))
      or v_feed->>'source_digest' is distinct from pg_catalog.encode(pg_catalog.sha256(
        pg_catalog.convert_to(v_feed_source::text,'UTF8')),'hex') then exit read_result; end if;
    v_end:=least(coalesce(v_period.ends_on,v_as_of+1),v_as_of+1);
    begin
      v_feed_cost:=(v_feed->>'total_cost')::numeric;
      v_direct_cost:=(v_expense->>'ledger_total')::numeric;
      if v_feed_cost<0 or v_direct_cost<0 or (v_feed->>'quantity_kg')::numeric<=0 then exit read_result; end if;
      -- A: no farm filter can hide a corrupt included row; no population witness required.
      for v_collection in select c.* from public.recoleccion_huevo c
        where c.grupo_id=v_period.group_id and c.fecha_recoleccion>=v_period.starts_on
          and c.fecha_recoleccion<v_end order by c.fecha_recoleccion,c.id loop
        v_field:='collection_id'; v_entity:=v_collection.id; v_state:='42501'; v_code:='forbidden';
        if v_collection.granja_id is distinct from p_granja_id then exit read_result; end if;
        v_state:='23514'; v_code:='invariant_violation';
        if v_collection.id is null or v_collection.grupo_id is distinct from v_period.group_id
          or v_collection.fecha_recoleccion is null or not pg_catalog.isfinite(v_collection.fecha_recoleccion)
          or v_collection.fecha_recoleccion<v_period.starts_on or v_collection.fecha_recoleccion>=v_end
          or v_collection.buenos<0 or v_collection.rotos<0 or v_collection.created_at is null
          or not pg_catalog.isfinite(v_collection.created_at) or v_collection.created_at>pg_catalog.clock_timestamp()
          or (v_collection.created_by is not null and not exists(select 1 from public.perfiles p
            where p.id=v_collection.created_by)) then exit read_result; end if;
        v_good:=v_good+coalesce(v_collection.buenos,0)::numeric;
        v_broken:=v_broken+coalesce(v_collection.rotos,0)::numeric;
        v_collections:=v_collections||pg_catalog.jsonb_build_array(pg_catalog.to_jsonb(v_collection));
      end loop;
      -- C: lower bound ONLY, including finite future sales; NULL/other Group unattributed.
      for v_sale in select s.* from public.venta_huevo s
        where s.grupo_id=v_period.group_id and s.fecha_venta>=v_period.starts_on order by s.fecha_venta,s.id loop
        v_field:='sale_id'; v_entity:=v_sale.id; v_state:='42501'; v_code:='forbidden';
        if v_sale.granja_id is distinct from p_granja_id then exit read_result; end if;
        v_state:='23514'; v_code:='invariant_violation';
        if v_sale.id is null or v_sale.grupo_id is distinct from v_period.group_id
          or v_sale.fecha_venta is null or not pg_catalog.isfinite(v_sale.fecha_venta)
          or v_sale.fecha_venta<v_period.starts_on or v_sale.cantidad is null or v_sale.cantidad<0
          or v_sale.precio is null or v_sale.precio<0
          or v_sale.precio in ('NaN'::numeric,'Infinity'::numeric,'-Infinity'::numeric)
          or v_sale.created_at is null or not pg_catalog.isfinite(v_sale.created_at)
          or v_sale.created_at>pg_catalog.clock_timestamp()
          or (v_sale.created_by is not null and not exists(select 1 from public.perfiles p
            where p.id=v_sale.created_by)) then exit read_result; end if;
        v_sold:=v_sold+v_sale.cantidad::numeric;
        v_revenue:=v_revenue+v_sale.cantidad::numeric*v_sale.precio;
        v_sales:=v_sales||pg_catalog.jsonb_build_array(pg_catalog.to_jsonb(v_sale));
      end loop;
      v_field:='period_id'; v_entity:=p_period_id;
      v_total:=v_feed_cost+v_direct_cost;
      v_profit:=v_revenue-v_total;
      v_realized:=case when v_good>0 and v_revenue>0 then v_revenue/v_good else null end;
      v_result:=pg_catalog.jsonb_build_object('kind','actual','purpose_code','postura',
        'production_basis','good_eggs','calculation_version','group-posture-financial-actual.v1',
        'good_eggs',v_good,'broken_eggs',v_broken,'production_units',v_good,'sold_units',v_sold,
        'revenue',v_revenue,'feed_cost',v_feed_cost,'direct_cost',v_direct_cost,'acquisition_cost',0,
        'total_cost',v_total,'profit',v_profit,'margin',v_profit,
        'margin_percentage',case when v_revenue>0 then v_profit*100/v_revenue else null end,
        'unit_cost',case when v_good>0 then v_total/v_good else null end,
        'realized_unit_price',v_realized,'break_even',case when v_realized>0 then v_total/v_realized else null end,
        'average_sale_price',case when v_sold>0 then v_revenue/v_sold else 0 end);
      v_snapshot:=economics_v2.canonical_group_request(pg_catalog.jsonb_build_object(
        'source_version','group-posture-financial-result-source.v1','production_policy','direct_group_date',
        'sales_policy','group_date_lower_bound_only','production_starts_on',v_period.starts_on,
        'production_end_exclusive',v_end,'sales_starts_on',v_period.starts_on,'sales_end_exclusive',null,
        'feed_context',v_feed,'expense_context',v_expense,'collections',v_collections,'sales',v_sales));
      return pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
        'context_version','group-posture-financial-result-context.v1','actor_id',v_actor,'granja_id',p_granja_id,
        'period_id',p_period_id,'group_id',v_period.group_id,'purpose_id',v_period.purpose_id,
        'mixture_id',v_period.mixture_id,'as_of',v_as_of,'production_starts_on',v_period.starts_on,
        'production_end_exclusive',v_end,'status',v_period.status,'result',v_result,
        'coverage',pg_catalog.jsonb_build_object('production_attribution','direct_group_date',
          'membership_witness_required',false,'purpose_unproven',true,'window_overlap_possible',true,
          'sales_upper_bound',null,'ledger_scope','observed_only','historical_costs_complete',false,'result_mode','live'),
        'source_snapshot',v_snapshot,
        'source_digest',pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(v_snapshot::text,'UTF8')),'hex'));
    exception when numeric_value_out_of_range then
      v_state:='23514'; v_code:='invariant_violation'; v_field:='period_id'; v_entity:=p_period_id;
      exit read_result;
    end;
  end read_result;
  raise exception using errcode=v_state,message='Invalid Group posture financial result',
    detail=pg_catalog.jsonb_build_object('contract_version','group-economics.forward.v3',
      'code',v_code,'field',v_field,'entity_id',v_entity)::text;
end;
$$;
alter function economics_v2.read_group_posture_financial_result(uuid,uuid) owner to postgres;
revoke all on function economics_v2.read_group_posture_financial_result(uuid,uuid)
from public,anon,authenticated,service_role;
-- Live statement provenance, including production_closed: no settlement/HTTP/concurrency proof.
commit;
