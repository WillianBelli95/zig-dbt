

with cte_acquirer_trans as (
    select tu.id
    , tu.date
    , tu.eventid
    , tu.nsu
    , tu.authorization_code
    , tu.acquirer
    , tu.brand
    , tu.type
    , tu.system_origin 
    , tu.terminal_serial_number
    , tu.amount
    from {{ ref('data_int__acquirer_transaction_union') }} as tu
    where 1=1
        and to_char(tu.date - interval '3 hours','YYYY-MM-DD')::date
            between date_trunc('month', current_date - interval '12 month') and current_date - interval '1 day'
        and tu.amount is not null
        and tu.amount > 0
        and tu.system_origin = 'zig'
        and not tu.isclientec
)
, cte_places as (
    select rfd_organizations."name" as organization_name
        , rfd_places."name" as place_name
        , case
            when rfd_place_configs."ishouse" = 1 then 'casa'
            else 'evento'
          end as casa_evento
        , rfd_events.id as eventid
    from {{ ref('rfd_organizations') }}
    join {{ ref('rfd_places') }} on rfd_organizations.id = rfd_places.organizationid
    join {{ ref('rfd_events') }} on rfd_places.id = rfd_events.placeid
    join {{ ref('rfd_place_configs') }} on rfd_place_configs.placeid = rfd_places.id
    join {{ ref('rfd_countries') }} on rfd_countries.id = rfd_organizations.countryid
    where 1=1
        and not rfd_organizations.istest
        and not rfd_organizations.isdeleted
        and not rfd_places.isdeleted
        and rfd_countries.name not in ('Brazil')
)select
	tu.nsu as unique_id,
    to_char(tu.date, 'YYYY-MM-DD')::date  as data,
    --ca.nome as user_name,
    cn.cliente as organization_name,
    cn.evento as place_name,
    case
        when cn.tipoevento in ('Casa Fixa', 'Escola', 'Restaurante', 'Bar') then 'casa'
        else 'evento'
    end as casa_evento,
    lower(tu.acquirer) as adquirente,
    case
        when lower(tu.brand) like '%elo%' then 'elo'
        when lower(tu.brand) like '%master%' then 'mastercard'
        when lower(tu.brand) like '%hiper%' then 'hipercard'
        when lower(tu.brand) like '%amex%' then 'american express'
        when lower(tu.brand) like '%visa%' then 'visa'
        when lower(tu.brand) = 'brand' then 'não identificado'
        when lower(tu.brand) = '' then 'não identificado'
        else lower(tu.brand)
    end as card_brand,
    case
        when tu.type like '%DEBITO%' then 'debit'
        when tu.type like '%CREDITO%' then 'credit'
        else lower(tu.type) 
    end as payment_type,
    tu.terminal_fisico as terminal,
    case
        when tu.terminal_fisico = '' then 'online'
        else 'mundo_fisico'
    end fisico_online,
	tu.system_origin as zig_net,
    sum(tu.amount)::float8 as value
from {{ ref('data_int__acquirer_transaction_union') }} as tu
inner join {{ ref('fin_net_contratos') }} cn on cn.codevento = tu.placeid 
where 1=1
    and to_char(tu.date, 'YYYY-MM-DD')::date  between date_trunc('month', current_date - interval '12 month') and current_date - interval '1 day'
    and tu.amount is not null
    and tu.operacao not in ('CANCELAMENTO/ESTORNO AVULSO','CANCELAMENTO/ESTORNO','CANCEL. RECARGA','CANCEL. ATIVA?O')
    and cn.tipoadquirencia not in ('Sem adquirencia','Adquirencia separada','Adquirência do Cliente')
    and cn.paisevento = 'Brasil'
    and tu.system_origin = 'net'
    and tu.amount > 0
    group by 1,2,3,4,5,6,7,8,9,10,11--,12
union all
select a.nsu as unique_id,
    to_char(a.date - interval '3 hours','YYYY-MM-DD')::date as data,
    p.organization_name,
    p.place_name,
    p.casa_evento,
    lower(a.acquirer) as adquirente,
    case
        when lower(a.brand) like '%elo%' then 'elo'
        when lower(a.brand) like '%master%' then 'mastercard'
        when lower(a.brand) like '%hiper%' then 'hipercard'
        when lower(a.brand) like '%amex%' then 'american express'
        when lower(a.brand) like '%visa%' then 'visa'
        when lower(a.brand) = '' then 'não identificado'
        else lower(lower(a.brand))
    end as card_brand,
	a.type as payment_type,
    a.terminal_serial_number as terminal,
    case
        when a.terminal_serial_number is null then 'online'
        when a.terminal_serial_number = '' then 'online'
        else 'mundo_fisico'
    end as fisico_online,
	a.system_origin as zig_net,
    sum(a.amount)::float8 as value
from cte_acquirer_trans as a
left join cte_places as p on a.eventid = p.eventid
group by 1,2,3,4,5,6,7,8,9,10,11
order by 2
